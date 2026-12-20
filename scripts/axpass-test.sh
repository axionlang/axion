#!/usr/bin/env bash
# Behavioral test for the Axión `axpass` rewrite (examples/axpass/axpass.axi), Phase B:
# `ls` and `show`. Stands up a THROWAWAY GnuPG keyring + password store (never
# touches the user's real ~/.gnupg or ~/.password-store), encrypts a few entries to a
# passphraseless test key, then checks the tool's output on every available backend.
# Skips cleanly if gpg/find are missing (e.g. a minimal CI image).
#
#   ./scripts/axpass-test.sh
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/toolchain.sh"   # cargo on PATH (nix) if missing
cd "$(dirname "$0")/.."

AXIONC="${AXIONC:-axionc/target/debug/axionc}"
. "$(dirname "${BASH_SOURCE[0]}")/lib/fresh-axionc.sh"
PASS="examples/axpass/axpass.axi"

# By default this test SKIPS cleanly on a host without gpg/find (e.g. a minimal image). In CI we
# WANT it to actually run — a silent skip there is false confidence (exactly how the behavioral
# suite rotted undetected). Set PASS_TEST_REQUIRE=1 to turn every skip into a hard FAILURE.
skip_or_fail() { # message
  if [ -n "${PASS_TEST_REQUIRE:-}" ]; then
    echo "FATAL (PASS_TEST_REQUIRE): $1" >&2
    exit 1
  fi
  echo "$1 — skipping axpass-test"
  exit 0
}

if ! command -v gpg >/dev/null 2>&1 || ! command -v find >/dev/null 2>&1; then
  skip_or_fail "gpg/find not available"
fi
if [ ! -x "$AXIONC" ]; then
  echo "building axionc…"
  (cd axionc && cargo build -q) || { echo "build failed"; exit 2; }
fi

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
export GNUPGHOME="$WORK/gnupg"
mkdir -p "$GNUPGHOME"
chmod 700 "$GNUPGHOME"
export PASSWORD_STORE_DIR="$WORK/store"

# A throwaway passphraseless key, so decryption is non-interactive.
cat >"$WORK/keygen" <<'EOF'
%no-protection
Key-Type: eddsa
Key-Curve: ed25519
Subkey-Type: ecdh
Subkey-Curve: cv25519
Name-Real: Axion Pass Test
Name-Email: pass-test@axion.local
Expire-Date: 0
%commit
EOF
if ! gpg --batch --quiet --gen-key "$WORK/keygen" 2>/dev/null; then
  skip_or_fail "could not generate a test gpg key"
fi

mkdir -p "$PASSWORD_STORE_DIR/github" "$PASSWORD_STORE_DIR/email"
echo "pass-test@axion.local" >"$PASSWORD_STORE_DIR/.gpg-id"
enc() { printf '%s' "$2" | gpg --batch --yes --quiet -r pass-test@axion.local -e -o "$PASSWORD_STORE_DIR/$1.gpg" 2>/dev/null; }
enc "wifi" 'correcthorsebatterystaple'
enc "email/personal" $'hunter2\nuser: me@example.com'
enc "github/work" $'ghp_worktoken123\nuser: workacct'

# `ls` renders a TREE (upstream shells to tree(1); we render it natively). Root entries
# sorted (LC_ALL=C): email/, github/, wifi.gpg — dotfiles (.gpg-id) hidden.
EXPECT_LS=$'Password Store\n├── email\n│   └── personal\n├── github\n│   └── work\n└── wifi'
EXPECT_FIND='github/work'
EXPECT_GREP=$'github/work:\n  user: workacct'

# Drive each command through scripts/axi-check.sh (the blessed pattern): it runs the program
# on every available backend, asserts they AGREE, and checks the output — all against the
# throwaway GNUPGHOME/PASSWORD_STORE_DIR exported above, which it inherits.
fail=0
check() { # label expected -- prog args...
  local label="$1" expect="$2"
  shift 2
  [ "${1:-}" = "--" ] && shift
  ./scripts/axi-check.sh --label "$label" --expect "$expect" "$PASS" -- "$@" || fail=1
}

# STDOUT content (deterministic → the all-backends-agree harness). `show`/bare now CLIP by
# default (checked below), so content is asserted through `-s` (print the whole entry).
check "pass ls"                     "$EXPECT_LS"                    -- ls
check "pass show -s wifi"           'correcthorsebatterystaple'    -- show -s wifi
check "pass -s wifi"                'correcthorsebatterystaple'    -- -s wifi
check "pass show -s email/personal" $'hunter2\nuser: me@example.com' -- show -s email/personal
check "pass find git"               "$EXPECT_FIND"                  -- find git
check "pass grep acct"              "$EXPECT_GREP"                  -- grep workacct

# CLIPBOARD behaviour (the login-swap default). The default `show`/bare `pass <name>` is Wayland's
# login-then-password swap: copy the LOGIN (line 2, "key:" prefix stripped), then — once pasted —
# swap the clipboard to the PASSWORD (line 1). `show -c` still copies a raw line (default 1 = pw).
# The swap's two writes come from a BACKGROUNDED subshell (wl-copy --foreground --paste-once holds
# the login until a paste; the mock can't block, so it records both writes in order), so we poll
# for them. Each run gets its OWN log/cur files (via env) so a lingering 45s-restore subshell from
# an earlier run can't corrupt a later assertion. A mock fzf selects the first candidate.
mkdir -p "$WORK/bin"
cat > "$WORK/bin/wl-copy" <<'EOF'
#!/bin/sh
d=$(cat)
printf '%s\n' "$d" >> "$CLIPLOG"
printf '%s' "$d" > "$CLIPCUR"
EOF
cat > "$WORK/bin/wl-paste" <<'EOF'
#!/bin/sh
cat "$CLIPCUR" 2>/dev/null
EOF
# A mock fzf. With NO --query it picks the first candidate (the bare `show` picker). With --query <q>
# it substring-filters the candidate list and emulates fzf's `-1`/`-0`: exactly one match → that match;
# none → empty + exit 1. This keeps the fuzzy-keyword tests hermetic (no real fzf needed in CI).
cat > "$WORK/bin/fzf" <<'EOF'
#!/bin/sh
q=
while [ $# -gt 0 ]; do
  case "$1" in
    --query) q=$2; shift 2 ;;
    --query=*) q=${1#--query=}; shift ;;
    -q) q=$2; shift 2 ;;
    *) shift ;;
  esac
done
if [ -z "$q" ]; then head -n1; exit 0; fi
m=$(grep -iF -- "$q")
[ -z "$m" ] && exit 1
printf '%s\n' "$m" | head -n1
EOF
chmod +x "$WORK/bin/wl-copy" "$WORK/bin/wl-paste" "$WORK/bin/fzf"

clip_n=0
clip_run() { # args...
  clip_n=$((clip_n + 1))
  export CLIPLOG="$WORK/log.$clip_n" CLIPCUR="$WORK/cur.$clip_n"
  rm -f "$CLIPLOG" "$CLIPCUR"
  PATH="$WORK/bin:$PATH" "$AXIONC" run --backend interp "$PASS" -- "$@" >/dev/null 2>&1
}
wait_writes() { # n — poll for the backgrounded swap to record n clipboard writes
  i=0
  while [ "$([ -f "$CLIPLOG" ] && wc -l < "$CLIPLOG" || echo 0)" -lt "$1" ] && [ "$i" -lt 100 ]; do
    sleep 0.05; i=$((i + 1))
  done
}
assert_log() { # label expected (newline-separated writes, in order)
  local got; got="$(cat "$CLIPLOG" 2>/dev/null)"
  if [ "$got" = "$2" ]; then echo "✓ $1"
  else echo "✗ $1: log=$(printf '%q' "$got") expected=$(printf '%q' "$2")"; fail=1; fi
}
clip_run show email/personal;    wait_writes 2; assert_log "show default: login (stripped) then password" $'me@example.com\nhunter2'
clip_run email/personal;         wait_writes 2; assert_log "bare name: login (stripped) then password"     $'me@example.com\nhunter2'
clip_run show -c email/personal;                assert_log "show -c: password only (raw line 1)"           'hunter2'
clip_run show;                   wait_writes 2; assert_log "show fzf-pick: login (stripped) then password"  $'me@example.com\nhunter2'
# FUZZY KEYWORD: a bare `axpass <keyword>` that is NOT an exact entry resolves through fzf. `personal`
# matches the single entry `email/personal`, which fzf (`-1`) auto-selects → the login-swap default runs
# on it. (The mock fzf honours --query; the entry list is filtered to the one match.)
clip_run personal;               wait_writes 2; assert_log "bare keyword (fuzzy, 1 match): login then password" $'me@example.com\nhunter2'

# `-q` renders the selected line as a QR code. With qrencode present the ANSI QR art is non-empty
# on stdout; without it the command fails GRACEFULLY. The secret never touches argv either way.
if command -v qrencode >/dev/null 2>&1; then
  out="$(PATH="$WORK/bin:$PATH" "$AXIONC" run --backend interp "$PASS" -- show -q wifi 2>/dev/null)"
  if [ -n "$out" ]; then echo "✓ show -q wifi: rendered a QR code"
  else echo "✗ show -q wifi: empty output"; fail=1; fi
else
  err="$("$AXIONC" run --backend interp "$PASS" -- show -q wifi 2>&1 >/dev/null)"
  if printf '%s' "$err" | grep -q "qrencode not found"; then echo "✓ show -q wifi: graceful error (no qrencode)"
  else echo "✗ show -q wifi: expected a graceful 'qrencode not found' error"; fail=1; fi
fi

# `show <keyword>` (the collision-safe form): a non-exact name is a fuzzy keyword, so this is also how you
# search a keyword that clashes with a command word — `axpass show <word>`. `personal` is not an exact
# entry (email/personal is), so it resolves via fzf to the single match and prints it.
out="$(PATH="$WORK/bin:$PATH" "$AXIONC" run --backend interp "$PASS" -- show -s personal 2>/dev/null)"
if [ "$out" = $'hunter2\nuser: me@example.com' ]; then echo "✓ show -s <keyword>: fuzzy-resolved to the single match"
else echo "✗ show -s <keyword>: got $(printf '%q' "$out")"; fail=1; fi

# `show <missing>` is an ERROR: the message goes to stderr and the exit code is non-zero (stdout stays
# empty), so it can't use the stdout-agreement harness above. With fzf present (the mock) a keyword with
# NO match exits empty (`-0`) → the same "not in the password store" death as an exact miss.
AXIONC="${AXIONC:-axionc/target/debug/axionc}"
err="$(PATH="$WORK/bin:$PATH" "$AXIONC" run --backend interp "$PASS" -- show zzznomatch 2>&1 >/dev/null)"; code=$?
if [ "$code" -eq 0 ] || ! printf '%s' "$err" | grep -q "is not in the password store"; then
  echo "✗ fuzzy no-match: expected a stderr error + non-zero exit (got code=$code err=$(printf '%q' "$err"))"; fail=1
else
  echo "✓ fuzzy no-match: error on stderr, exit $code"
fi

if [ "$fail" -eq 0 ]; then
  echo "OK: read paths behave correctly, and all backends agree, across ls/show/find/grep"
else
  echo "FAIL: differences above"
  exit 1
fi

# ── Phase C: write paths (rm/mv/cp/generate) ────────────────────────────────────
# These MUTATE the store and `generate` is random, so the all-backends-agree harness
# doesn't fit. Instead run each command on every available backend against its OWN
# freshly-seeded store and assert the on-disk effect (files gone/created, decrypted
# contents), proving each backend actually performs the mutation.
backends=(interp)
"$AXIONC" --emit clif "$PASS" >/dev/null 2>&1 && backends+=(cranelift)
command -v clang >/dev/null 2>&1 && backends+=(llvm)

run_be() { # backend -- args...   → program stdout
  local be="$1"; shift
  [ "${1:-}" = "--" ] && shift
  "$AXIONC" run --backend "$be" "$PASS" ${@:+-- "$@"} 2>/dev/null
}
decrypt() { gpg -d --quiet "$1" 2>/dev/null; }
seed() { # store-dir
  local d="$1"
  rm -rf "$d"; mkdir -p "$d/email"
  echo "pass-test@axion.local" >"$d/.gpg-id"
  printf '%s' 'correcthorsebatterystaple' | gpg --batch --yes --quiet -r pass-test@axion.local -e -o "$d/wifi.gpg" 2>/dev/null
  printf '%s' 'movemenow'                  | gpg --batch --yes --quiet -r pass-test@axion.local -e -o "$d/mvsrc.gpg" 2>/dev/null
  printf '%s' $'hunter2\nuser: me'         | gpg --batch --yes --quiet -r pass-test@axion.local -e -o "$d/email/personal.gpg" 2>/dev/null
}

wfail=0
for be in "${backends[@]}"; do
  S="$WORK/w-$be"; export PASSWORD_STORE_DIR="$S"; seed "$S"

  out="$(run_be "$be" -- rm wifi)"
  if [ -e "$S/wifi.gpg" ] || [ "$out" != "Removed wifi" ]; then
    echo "✗ [$be] rm wifi (out=$(printf '%q' "$out"))"; wfail=1
  else echo "✓ [$be] rm"; fi

  run_be "$be" -- mv mvsrc moved/here >/dev/null
  if [ -e "$S/mvsrc.gpg" ] || [ "$(decrypt "$S/moved/here.gpg")" != "movemenow" ]; then
    echo "✗ [$be] mv mvsrc moved/here"; wfail=1
  else echo "✓ [$be] mv (into a new subdir)"; fi

  run_be "$be" -- cp email/personal email/copy >/dev/null
  if [ "$(decrypt "$S/email/copy.gpg")" != "$(decrypt "$S/email/personal.gpg")" ]; then
    echo "✗ [$be] cp email/personal email/copy"; wfail=1
  else echo "✓ [$be] cp"; fi

  pw="$(run_be "$be" -- generate gen/new 20 | tail -1)"
  dec="$(decrypt "$S/gen/new.gpg")"
  if [ -z "$dec" ] || [ "$pw" != "$dec" ] || [ "${#dec}" -ne 20 ]; then
    echo "✗ [$be] generate (printed=$(printf '%q' "$pw") decrypted=$(printf '%q' "$dec"))"; wfail=1
  else echo "✓ [$be] generate (printed == decrypted, 20 chars)"; fi

  # insert: the passphrase is fed twice on stdin (echo-off degrades to a plain read on
  # a pipe). The secret must round-trip, and never appear in the process's argv.
  printf 'topsecret\ntopsecret\n' | run_be "$be" -- insert web/new >/dev/null
  if [ "$(decrypt "$S/web/new.gpg")" != "topsecret" ]; then
    echo "✗ [$be] insert web/new"; wfail=1
  else echo "✓ [$be] insert (echo-off, round-trips)"; fi
  # a mismatch must abort without writing the entry.
  printf 'aaa\nbbb\n' | run_be "$be" -- insert web/mismatch >/dev/null
  if [ -e "$S/web/mismatch.gpg" ]; then
    echo "✗ [$be] insert mismatch should not write"; wfail=1
  else echo "✓ [$be] insert (mismatch aborts)"; fi
  # the plaintext scratch file must not linger.
  if [ -e "$S/.pass-insert.tmp" ]; then
    echo "✗ [$be] insert left plaintext tmpfile behind"; wfail=1
  else echo "✓ [$be] insert (no plaintext tmpfile left)"; fi

  # injection safety: show/insert are shell-free (execvp), so an entry name full of
  # shell metacharacters is just a filename — a command substitution must NOT run, and
  # the entry must round-trip byte-for-byte.
  inj="a\$(touch $S/PWNED) b'c"
  printf 'sekret\nsekret\n' | run_be "$be" -- insert "$inj" >/dev/null
  got="$(run_be "$be" -- show -s "$inj")"   # -s prints (default `show` now clips)
  if [ -e "$S/PWNED" ] || [ "$got" != "sekret" ]; then
    echo "✗ [$be] injection-safety (canary=$([ -e "$S/PWNED" ] && echo HIT) got=$(printf '%q' "$got"))"; wfail=1
  else echo "✓ [$be] shell-free: metachar name round-trips, no command injection"; fi

  # insert -m: read a MULTILINE body from stdin until EOF (via `cat` under runCapture) and
  # store it verbatim. The first line is the password; extra lines are metadata.
  printf 'first-line-pw\nuser: bob\nurl: example.com\n' | run_be "$be" -- insert -m multi/entry >/dev/null
  if [ "$(decrypt "$S/multi/entry.gpg")" != $'first-line-pw\nuser: bob\nurl: example.com' ]; then
    echo "✗ [$be] insert -m multi/entry (got=$(printf '%q' "$(decrypt "$S/multi/entry.gpg")"))"; wfail=1
  else echo "✓ [$be] insert -m (multiline body round-trips)"; fi

  # edit: decrypt into $EDITOR (scripted non-interactively here) on a RAMFS temp, then
  # re-encrypt on save. Cover: (1) an existing entry gets new content; (2) a NEW name starts
  # empty and is created; (3) an unchanged edit rewrites nothing; (4) no plaintext temp lingers.
  cat > "$WORK/ed-write" <<'E'
#!/bin/sh
printf 'edited-pw\nmeta: changed\n' > "$1"
E
  chmod +x "$WORK/ed-write"
  EDITOR="$WORK/ed-write" run_be "$be" -- edit email/personal >/dev/null
  if [ "$(decrypt "$S/email/personal.gpg")" != $'edited-pw\nmeta: changed' ]; then
    echo "✗ [$be] edit existing (got=$(printf '%q' "$(decrypt "$S/email/personal.gpg")"))"; wfail=1
  else echo "✓ [$be] edit (existing entry re-encrypts new content)"; fi
  EDITOR="$WORK/ed-write" run_be "$be" -- edit fresh/made >/dev/null
  if [ "$(decrypt "$S/fresh/made.gpg")" != $'edited-pw\nmeta: changed' ]; then
    echo "✗ [$be] edit new"; wfail=1
  else echo "✓ [$be] edit (new entry created from empty)"; fi
  before="$(decrypt "$S/email/personal.gpg")"
  out="$(EDITOR=true run_be "$be" -- edit email/personal)"
  if [ "$(decrypt "$S/email/personal.gpg")" != "$before" ] || ! printf '%s' "$out" | grep -q "unchanged"; then
    echo "✗ [$be] edit unchanged (out=$(printf '%q' "$out"))"; wfail=1
  else echo "✓ [$be] edit (unchanged → no rewrite)"; fi
  if ls /dev/shm/pass-axi-* >/dev/null 2>&1 || ls "${TMPDIR:-/tmp}"/pass-axi-* >/dev/null 2>&1; then
    echo "✗ [$be] edit left a plaintext temp behind"; wfail=1
  else echo "✓ [$be] edit (RAMFS temp cleaned up)"; fi

  # git passthrough: make the store a repo (so mutations auto-commit), do a mutation, then
  # `pass git log` must show that commit — proving the argv is forwarded to git in the store.
  # GIT_* identity is exported so the child git (spawned shell-free by pass) can commit.
  git -C "$S" init -q 2>/dev/null
  export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t.t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t.t
  git -C "$S" add -A >/dev/null 2>&1; git -C "$S" commit -qm seed >/dev/null 2>&1
  run_be "$be" -- generate gitgen 12 >/dev/null      # auto-commits "Generate gitgen"
  if ! run_be "$be" -- git log --oneline 2>/dev/null | grep -q "Generate gitgen"; then
    echo "✗ [$be] git passthrough (log lacks the auto-commit)"; wfail=1
  else echo "✓ [$be] git (passthrough shows the store's own history)"; fi

  # injection safety, shell-STRING paths: find/grep/generate build an `sh -c` pipeline,
  # so every interpolated user value is single-quoted through `shQuote`. A term that
  # closes the quote and runs a command substitution must be treated as a LITERAL
  # pattern — the canary file must never appear on any of the three.
  rm -f "$S/PWNED_FIND" "$S/PWNED_GREP" "$S/PWNED_GEN"
  run_be "$be" -- find   "x'; touch $S/PWNED_FIND; echo '"  >/dev/null 2>&1
  run_be "$be" -- grep   "x'; touch $S/PWNED_GREP; echo '"  >/dev/null 2>&1
  run_be "$be" -- generate "n'; touch $S/PWNED_GEN; echo '" 8 >/dev/null 2>&1
  if [ -e "$S/PWNED_FIND" ] || [ -e "$S/PWNED_GREP" ] || [ -e "$S/PWNED_GEN" ]; then
    echo "✗ [$be] shell-string injection (find=$([ -e "$S/PWNED_FIND" ] && echo HIT) grep=$([ -e "$S/PWNED_GREP" ] && echo HIT) gen=$([ -e "$S/PWNED_GEN" ] && echo HIT))"; wfail=1
  else echo "✓ [$be] shell-string: shQuote blocks find/grep/generate injection"; fi
done

if [ "$wfail" -eq 0 ]; then
  echo "OK: write paths (rm/mv/cp/generate) perform the right effect on every backend"
else
  echo "FAIL: write-path differences above"
  exit 1
fi
