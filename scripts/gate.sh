#!/usr/bin/env bash
# The local gate, in two tiers. CI (.github/workflows/ci.yml) runs everything on every push.
#
#   ./scripts/gate.sh          pre-commit tier: what a change to the compiler can break
#   ./scripts/gate.sh --full   also: every sanitizer fixture, the flagships, bench, a 300-program fuzz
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
cd "$(dirname "$0")/.."
export AXIONC="${AXIONC:-axionc/target/release/axionc}"

full=0
[ "${1:-}" = "--full" ] && full=1
failed=()
step() { echo; echo "== $1"; }
fail() { failed+=("$1"); echo "FAILED: $1"; }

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
