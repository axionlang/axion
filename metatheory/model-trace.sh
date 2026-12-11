#!/usr/bin/env bash
# M2 whole-fragment faithfulness bridge (metatheory/bridge.md widening).
#
# For EVERY corpus fixture, `axionc --emit model-trace` translates each function that lies in the
# AxionDrop owned-set fragment (alloc/use/drop/moveOut/branch) into an `AxionDrop.Expr` term and
# emits `example : AxionDrop.acceptsL <T> = <verifier-verdict> := by rfl`. We append all of them to
# a copy of AxionDrop.lean and type-check it: every `by rfl` that holds is one function on which the
# executable model's verdict (== `accepts` by `chk_correct`, hence memory-safe + leak-free by
# `sound`) EQUALS the real verifier's verdict. This widens the bridge from the 8 curated shapes
# (bridge.rs) to the whole in-fragment corpus, and reports coverage.
#
# Exit 0 = the model agrees with the verifier on every in-fragment function.
#
# SCOPE (two honesty caveats): this bridge certifies the DROP-BALANCE verifier (`--emit verify`,
# AX0910/AX0911) against the Lean owned-set model. It does NOT cover the ExtractOp TAG-CHECKER
# (AX0913) — that is a separate analysis, regression-guarded by `cargo test --test tag_check`.
# And it certifies the verifier's own verdict; a leak the verifier itself does not model (e.g. the
# Integer-in-data drop_slots residual) is outside both the verifier and this bridge by construction.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
repo="$(cd "$here/.." && pwd)"

# The NEWER of the two builds (an old debug binary next to a fresh release one would trace a
# stale compiler and report a disagreement the current verifier does not have). `AXIONC` overrides.
AX="${AXIONC:-}"
if [ -z "$AX" ]; then
  dbg="$repo/axionc/target/debug/axionc"
  rel="$repo/axionc/target/release/axionc"
  if [ -x "$dbg" ] && { [ ! -x "$rel" ] || [ "$dbg" -nt "$rel" ]; }; then
    AX="$dbg"
  else
    AX="$rel"
  fi
fi
if [ ! -x "$AX" ]; then
  (cd "$repo/axionc" && cargo build)
  AX="$repo/axionc/target/debug/axionc"
fi
LEAN=(nix shell github:NixOS/nixpkgs/b6018f87da91d19d0ab4cf979885689b469cdd41#lean4 --command lean)

work="$(mktemp -d)"
gen="$work/gen.lean"
cp "$here/AxionDrop.lean" "$gen"
# long straight-line functions (a run of allocs/moves thousands of characters deep, as
# cmp_parametric's and ord_containers') exceed `rfl`'s default recursion depth: not a disagreement
echo 'set_option maxRecDepth 8192' >> "$gen"

tot=0
inm=0
# The whole corpus: the fixtures AND the flagship examples (lambda / typecheck / fff / pass …),
# so the bridge covers the real workloads, not only the curated fixtures.
for f in "$repo"/axionc/tests/fixtures/*.axi "$repo"/examples/*.axi "$repo"/examples/pass/*.axi; do
  [ -f "$f" ] || continue
  out="$("$AX" --emit model-trace "$f" 2>/dev/null || true)"
  [ -z "$out" ] && continue
  cov="$(printf '%s\n' "$out" | grep -o 'coverage: [0-9]* in-model of [0-9]*' || true)"
  i="$(printf '%s\n' "$cov" | grep -oE 'coverage: [0-9]+' | grep -oE '[0-9]+' || echo 0)"
  t="$(printf '%s\n' "$cov" | sed 's/.*of //' || echo 0)"
  inm=$((inm + ${i:-0}))
  tot=$((tot + ${t:-0}))
  printf '%s\n' "$out" | grep '^example' >> "$gen" || true
  # the compiler's Rust copy of `acceptsL` (what `--certified` runs) must agree too
  printf '%s\n' "$out" | grep '^-- DISAGREE' | sed "s|^|$f: |" >> "$work/disagree" || true
done
if [ -s "$work/disagree" ]; then
  echo "FAIL: the compiler's copy of the model checker disagrees with the verifier:" >&2
  head "$work/disagree" >&2
  exit 1
fi

n="$(grep -c '^example' "$gen" || true)"
echo "model-trace: $inm in-model of $tot corpus functions; $n machine-checked bridge examples"

errs="$("${LEAN[@]}" "$gen" 2>&1 | grep -iE 'error|sorry' || true)"
if [ -n "$errs" ]; then
  echo "FAIL: the executable model disagrees with the verifier on some in-fragment function:" >&2
  printf '%s\n' "$errs" | head >&2
  exit 1
fi
# Coverage floor: the in-model share may not shrink unnoticed (a translator change that drops
# functions out of fragment fails here instead of passing with less proven).
min_pct="${MODEL_TRACE_MIN_PCT:-88}"
if [ "$tot" -gt 0 ] && [ $((inm * 100)) -lt $((tot * min_pct)) ]; then
  echo "FAIL: model coverage $inm/$tot is below the ${min_pct}% floor" >&2
  exit 1
fi
echo "OK: executable model agrees with the verifier on all $n in-fragment functions"
