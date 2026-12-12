#!/usr/bin/env bash
# The local gate, in tiers. CI (.github/workflows/ci.yml) runs everything on every push.
#
#   ./scripts/gate.sh             the examples tier when only examples changed, else the compiler tier
#   ./scripts/gate.sh --compiler  the compiler tier, whatever changed
#   ./scripts/gate.sh --full      the compiler tier, and: every sanitizer fixture, the flagships,
#                                 bench, a 300-program fuzz
#
# Examples tier (a minute or two): chosen when every file changed since HEAD (new files included)
# is an example program (examples/), documentation (docs/, *.md), a Core snapshot or a
# scripts/*-test.sh — nothing that can change what the compiler does. For each changed example
# .axi: it compiles (`--check`), and what the compiler tier's corpus tests check of it: both
# native builds compile or
# say why (an error code), the drop verifier finds no corruption and no leak outside a `$step`
# worker, the tag checker flags nothing; then the Core oracle and ASan/LSan of the changed
# examples only, and the example's own test script (examples/axfm* → fff-test.sh, examples/axmpv/
# → axmpv-test.sh, examples/pass/ → axpass-test.sh, examples/X.axi or examples/X/ → X-test.sh when
# it exists), and any changed test script itself.
#
# Pre-commit tier, in order:
#   1. rustfmt, the release build, clippy (-D warnings, all targets), and clippy over the wasm
#      playground build (front-end + interpreter, web/), skipped when the wasm32 target is absent
#   2. the test suites, under cargo-nextest when it is installed (every test binary at once),
#      else `cargo test`. The corpus sweeps spread their fixtures over all cores themselves
#      (axionc/tests/common/mod.rs)
#   3. the Core oracle (scripts/dump-oracle.sh). It lists the fixtures whose Core changed; record
#      them with `./scripts/dump-oracle.sh --snapshot`, which verifies each one (no re-run needed)
#   4. ASan/LSan over the fixtures whose Core changed or that are new (only those on the
#      sanitize.sh list), or over all of them when the LLVM backend or the runtime changed
#      (llvm.rs, codegen.rs, axion-rt/), since then every binary is different
# Not in this tier: scripts/verify-gate.sh (CI's copy of tests/verify.rs, which step 2 runs).
#
# Exit status: 0 only when every step passed. An oracle difference fails the gate until it is
# recorded. Uses AXIONC (default: the release build); AXION_JOBS caps the parallel scripts.
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/toolchain.sh"   # cargo on PATH (nix) if missing
cd "$(dirname "$0")/.."
export AXIONC="${AXIONC:-axionc/target/release/axionc}"

full=0
force=0
[ "${1:-}" = "--full" ] && full=1
[ "${1:-}" = "--compiler" ] && force=1
failed=()
step() { echo; echo "== $1"; }
fail() { failed+=("$1"); echo "FAILED: $1"; }
finish() {
  echo
  if [ "${#failed[@]}" -eq 0 ]; then echo "GATE OK"; else echo "GATE FAILED: ${failed[*]}"; exit 1; fi
  exit 0
}

# GATE_CHANGED="file ..." stands in for the changed files (to try the tier choice)
changed_files=${GATE_CHANGED:-$( { git diff --name-only HEAD; git ls-files --others --exclude-standard; } | sort -u)}
compiler_files=$(echo "$changed_files" \
  | grep -vE '^(examples/|docs/|axionc/tests/coresnap/|scripts/[A-Za-z0-9_-]+-test\.sh$)|\.md$' | grep .)
if [ "$full" -eq 0 ] && [ "$force" -eq 0 ] && [ -n "$changed_files" ] && [ -z "$compiler_files" ]; then
  echo "examples tier: only examples, docs or test scripts changed (--compiler runs the compiler tier)"
  step "build"
  (cd axionc && cargo build --release 2>&1 | grep -E "^(error|warning)" -A6; exit "${PIPESTATUS[0]}") \
    || { fail "build"; finish; }
  axi=(); tests=()
  for f in $changed_files; do
    [ -f "$f" ] || continue
    case "$f" in examples/*.axi) axi+=("$f") ;; esac
    case "$f" in
      scripts/*-test.sh) tests+=("$f") ;;
      examples/axfm*) tests+=(scripts/fff-test.sh) ;;
      examples/pass/*) tests+=(scripts/axpass-test.sh) ;;
      examples/*)
        n=${f#examples/}; n=${n%%/*}; n=${n%.*}
        [ -f "scripts/$n-test.sh" ] && tests+=("scripts/$n-test.sh") ;;
    esac
  done
  step "examples: native builds, verifier, tag checker"
  for f in "${axi[@]}"; do
    # every example type-checks (a native backend may still refuse it, saying why)
    out=$("$AXIONC" --check "$f" </dev/null 2>&1) || { echo "$out" | head -8; fail "$f does not compile"; continue; }
    for b in "--release" "--backend cranelift"; do
      # shellcheck disable=SC2086
      out=$("$AXIONC" --check $b "$f" </dev/null 2>&1) \
        || echo "$out" | grep -q "error\[AX" || { echo "$out" | head -5; fail "$f does not build ($b)"; }
    done
    case "$f" in examples/axmpv/*) continue ;; esac     # modules of a program: built above only
    v=$("$AXIONC" --emit verify "$f" 2>&1)
    if echo "$v" | grep -q "^FAIL:" || echo "$v" | grep "^Leak:" | grep -qv '\$step`'; then
      echo "$v" | grep -E "^FAIL|^Leak|Free|Alias" | head -5; fail "verifier: $f"
    fi
    t=$("$AXIONC" --emit tag-check "$f" 2>&1 | sed -n 's/^tag-check: *\([0-9]*\).*/\1/p')
    [ "${t:-0}" -gt 0 ] && fail "tag checker: $f ($t)"
  done
  echo "${#axi[@]} example file(s) checked"
  step "oracle"
  snap=()
  for f in "${axi[@]}"; do [[ "$f" =~ ^examples/[^/]+\.axi$ ]] && snap+=("$f"); done
  if [ "${#snap[@]}" -gt 0 ]; then
    ./scripts/dump-oracle.sh "${snap[@]}" 2>&1 | tail -5 \
      || fail "oracle (record intended changes with dump-oracle.sh --snapshot ${snap[*]})"
  else
    echo "no changed example with a Core snapshot"
  fi
  step "sanitize"
  native=()
  for f in "${axi[@]}"; do grep -qF "$f" scripts/sanitize.sh && native+=("$f"); done
  if [ "${#native[@]}" -gt 0 ]; then
    ./scripts/sanitize.sh "${native[@]}" 2>&1 | tail -3 || fail "sanitize"
  else
    echo "no changed example on the sanitizer list"
  fi
  step "example tests"
  for t in $(printf '%s\n' "${tests[@]}" | sort -u); do
    echo "-- $t"
    "./$t" 2>&1 | grep -E "✗|^OK|^FAIL" | tail -15; [ "${PIPESTATUS[0]}" -eq 0 ] || fail "$t"
  done
  [ "${#tests[@]}" -eq 0 ] && echo "no test script for the changed examples"
  finish
fi

step "fmt"
(cd axionc && cargo fmt --check) || fail "rustfmt"

step "build"
(cd axionc && cargo build --release 2>&1 | grep -E "^(error|warning)" -A6; exit "${PIPESTATUS[0]}") \
  || { fail "build"; echo "gate stopped: the build failed"; exit 1; }

step "clippy"
(cd axionc && cargo clippy --release --all-targets -- -D warnings 2>&1 \
  | grep -E "^(error|warning)" -A6 | head -40; exit "${PIPESTATUS[0]}") || fail "clippy"

step "wasm"
if [ -d "$(rustc --print target-libdir --target wasm32-unknown-unknown 2>/dev/null)" ]; then
  (cd axionc && cargo clippy --target wasm32-unknown-unknown --no-default-features --features wasm \
    -- -D warnings 2>&1 | grep -E "^(error|warning)" -A6 | head -40; exit "${PIPESTATUS[0]}") \
    || fail "wasm build"
else
  echo "the wasm32-unknown-unknown target is not installed: skipped"
fi

step "tests"
if command -v cargo-nextest > /dev/null; then
  (cd axionc && cargo nextest run --release --no-fail-fast --status-level fail \
    --final-status-level fail 2>&1 | grep -E "FAIL|panicked|Summary|error" | head -60
    exit "${PIPESTATUS[0]}") || fail "tests"
else
  (cd axionc && cargo test --release --no-fail-fast 2>&1 \
    | grep -E "test result|FAILED|panicked|^---- " | head -60; exit "${PIPESTATUS[0]}") || fail "tests"
fi

step "oracle"
oracle=$(./scripts/dump-oracle.sh 2>&1)
echo "$oracle" | tail -20
echo "$oracle" | grep -q "^OK: " || fail "oracle (record intended changes with dump-oracle.sh --snapshot)"

step "sanitize"
backend_changed=$(git diff --name-only HEAD -- axionc/src/llvm.rs axionc/src/codegen.rs axion-rt \
  | head -1)
if [ "$full" -eq 1 ] || [ -n "$backend_changed" ]; then
  [ -n "$backend_changed" ] && echo "(the backend or runtime changed: every fixture)"
  ./scripts/sanitize.sh 2>&1 | tail -3 || fail "sanitize"
else
  # fixtures whose Core differs from the snapshot, plus fixtures new since HEAD
  changed=$( { echo "$oracle" | sed -n 's/^DIFF: //p'
               git ls-files --others --exclude-standard axionc/tests/fixtures
               git diff --name-only HEAD -- axionc/tests/coresnap \
                 | sed 's|tests/coresnap/|tests/fixtures/|'; } | sort -u)
  native=()
  for f in $changed; do
    [ -f "$f" ] && grep -qF "$f" scripts/sanitize.sh && native+=("$f")
  done
  if [ "${#native[@]}" -eq 0 ]; then
    echo "no changed native fixture: nothing to sanitize"
  else
    echo "${#native[@]} changed native fixture(s)"
    ./scripts/sanitize.sh "${native[@]}" 2>&1 | tail -3 || fail "sanitize"
  fi
fi

if [ "$full" -eq 1 ]; then
  step "flagships"
  for t in markdown-test.sh axmpv-test.sh httpd-test.sh lambda-test.sh; do
    ./scripts/"$t" 2>&1 | tail -1 || fail "$t"
  done
  step "bench"
  ./scripts/bench.sh --check 2>&1 | tail -4 || fail "bench"
  step "fuzz"
  timeout 5400 python3 scripts/fuzz.py --count 300 --keep-going 2>&1 | tail -3 || fail "fuzz"
fi

echo
if [ "${#failed[@]}" -eq 0 ]; then
  echo "GATE OK"
else
  echo "GATE FAILED: ${failed[*]}"
  exit 1
fi
