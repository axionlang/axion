#!/usr/bin/env bash
# Phase A′ regression oracle: the `--emit core` dump is nondeterministic in the
# ORDER of its drop sites and function blocks (HashSet iteration, per-process
# RandomState), so a raw diff is noise. Sorting the lines makes the comparison
# deterministic: if the multiset of lines is unchanged, only ordering moved.
# The sort is pinned to `LC_ALL=C` so the byte ordering is LOCALE-INDEPENDENT — a
# snapshot stored on one machine (e.g. pt_PT.UTF-8) matches the check on another
# (CI runners), which otherwise collate differently and mismatch EVERY fixture.
#
#   ./scripts/dump-oracle.sh             # compare vs the stored snapshot
#   ./scripts/dump-oracle.sh --snapshot  # (re)store the snapshot (changed fixtures must verify)
#   ./scripts/dump-oracle.sh [--snapshot] FILE...   # only these files (e.g. one changed example)
#
# Uses the SAME binary for the snapshot and the check; the snapshot records the
# current behavior, so store it at a known-good state, then every change must
# keep the oracle green BEFORE the sanitize/differential gates.
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/toolchain.sh"   # cargo on PATH (nix) if missing
cd "$(dirname "$0")/.."
# note: `pipefail` off below — rejection fixtures exit non-zero BY DESIGN, and
# the comparison is by content, not by the compiler's exit status.
set +o pipefail

AXIONC_DEFAULT="axionc/target/release/axionc"
AXIONC="${AXIONC:-$AXIONC_DEFAULT}"
SNAP="axionc/tests/coresnap"
# ALWAYS (re)build the default axionc (the release build, the one the gate and the fuzzer use) —
# never reuse whatever happens to be on disk. `cargo build` is incremental (a no-op when sources are
# unchanged), so this is cheap, and it closes a real trap: a STALE binary silently ran once and
# infinite-looped on a source the current compiler handles fine. A caller that pins AXIONC to a
# specific binary is not rebuilt, but one older than the compiler's sources is refused
# (AXION_ALLOW_STALE=1 runs it anyway).
if [ "$AXIONC" = "$AXIONC_DEFAULT" ]; then
  echo "building axionc…"
  (cd axionc && cargo build --release -q) || { echo "build failed"; exit 2; }
fi
[ -x "$AXIONC" ] || { echo "axionc not found at $AXIONC"; exit 2; }
if [ -z "${AXION_ALLOW_STALE:-}" ]; then
  newer=$(find axionc/src axionc/build.rs axionc/Cargo.toml -type f -newer "$AXIONC" -print -quit)
  [ -z "$newer" ] || { echo "$AXIONC is older than $newer: rebuild it, or set AXION_ALLOW_STALE=1"; exit 2; }
fi
mkdir -p "$SNAP"

snapshot=0
[ "${1:-}" = "--snapshot" ] && { snapshot=1; shift; }
ONLY=("$@")
inputs() {
  if [ "${#ONLY[@]}" -gt 0 ]; then printf '%s\n' "${ONLY[@]}"
  else ls axionc/tests/fixtures/*.axi examples/*.axi 2>/dev/null; fi
}

# A fixture whose Core changed is only recorded if the drop-balance verifier still accepts it:
# re-snapshotting must never bless a double free (it once did: the oracle stayed green over three
# fixtures the verifier rejected). Same rules as verify-gate.sh: corruption, or a leak outside a
# synthetic `*$step` worker, refuses; the deliberate negative fixtures are exempt.
verify_refuses() {
  case "$(basename "$1")" in
    recover_partial.axi | user_alias_borrow.axi | closure_lent_and_given.axi) return 1 ;;
  esac
  local out
  out=$(./"$AXIONC" --emit verify "$1" 2>&1)
  if echo "$out" | grep -q "^FAIL:"; then
    echo "$out" | grep -E "Free|Alias|Unbalanced|WrongDropKey" | head -3 | sed 's/^/    /'
    return 0
  fi
  if echo "$out" | grep "^Leak:" | grep -qv '\$step`'; then
    echo "$out" | grep "^Leak:" | grep -v '\$step`' | head -3 | sed 's/^/    /'
    return 0
  fi
  return 1
}

# Each fixture is independent, so they run JOBS at a time (default: one per core; AXION_JOBS
# overrides). A worker prints one status line per fixture (a refusal's details go out in the same
# single write, so lines of different workers never interleave); the summary is built from them.
JOBS="${AXION_JOBS:-$(nproc 2>/dev/null || echo 4)}"
export AXIONC SNAP

# compare mode, one fixture: `DIFF: <f>` when its sorted Core differs from the snapshot
check_one() {
  if ! ./"$AXIONC" --emit core "$1" 2>/dev/null | LC_ALL=C sort | cmp -s - "$SNAP/$(basename "$1")"; then
    echo "DIFF: $1"
  fi
}

# snapshot mode, one fixture: `SAME:`, `CHANGED:` (recorded) or `REFUSED:` (kept, with details)
snap_one() {
  local f="$1" dest tmp report
  dest="$SNAP/$(basename "$f")"
  tmp="$(mktemp)"
  ./"$AXIONC" --emit core "$f" 2>/dev/null | LC_ALL=C sort > "$tmp"
  if [ -f "$dest" ] && cmp -s "$tmp" "$dest"; then
    echo "SAME: $f"
  elif report=$(verify_refuses "$f"); then
    printf 'REFUSED: %s — its new Core fails the drop-balance verifier (snapshot kept)\n%s\n' \
      "$f" "$report"
  else
    cp "$tmp" "$dest"
    echo "CHANGED: $f"
  fi
  rm -f "$tmp"
}
export -f verify_refuses check_one snap_one

if [ "$snapshot" -eq 1 ]; then
  results=$(inputs | xargs -n1 -P "$JOBS" bash -c 'snap_one "$1"' _)
  changed=$(grep -c "^CHANGED: " <<< "$results")
  refused=$(grep -c "^REFUSED: " <<< "$results")
  n=$(( $(grep -c "^SAME: " <<< "$results") + changed ))
  grep -v "^SAME: \|^CHANGED: " <<< "$results"
  echo "snapshot stored: $n fixtures in $SNAP ($changed changed, each verified clean)"
  if [ "$refused" -gt 0 ]; then
    echo "FAIL: $refused fixture(s) not recorded — fix the compiler, or check with --emit verify"
    exit 1
  fi
  exit 0
fi

n=$(inputs | wc -l)
diffs=$(inputs | xargs -n1 -P "$JOBS" bash -c 'check_one "$1"' _ | LC_ALL=C sort)
if [ -z "$diffs" ]; then
  echo "OK: $n fixtures byte-identical (lines sorted) vs $SNAP"
else
  echo "$diffs"
  echo "REGRESSION: differences above — --snapshot only if the change is intended"
  exit 1
fi
