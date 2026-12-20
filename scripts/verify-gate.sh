#!/usr/bin/env bash
# Δ SOUNDNESS GATE (the blocking linearity judgment, docs/delta-consolidation-plan.md).
#
# The drop-balance verifier (src/verify.rs, default-on AX0910/AX0911) is the AUTHORITATIVE
# linearity judgment: an abstract interpretation over the FINAL drop-inserted Core that
# proves no double-free / use-after-free / bad-free (corruption) and no gate-worthy leak,
# cross-checked against ASan (scripts/sanitize.sh). This is the script form of the in-crate
# `tests/verify.rs::verifier_reports_no_corruption_over_all_fixtures` gate, promoted to a
# BLOCKING CI step in the `delta` job — the sound successor to the retired Δ checker
# (delta.rs::check_all), which it was proven to subsume (the `delta::tests::verify_catches_*`
# tamper tests, formerly the subsumption cross-check) before check_all was removed.
#
# `--emit verify` prints, per fixture:
#   · "ok: …"    — lowered to Core and verified clean (counted)
#   · "FAIL: …"  — a corruption finding (GATE FAILURE)
#   · "Leak: `v` in `f` @span" — a leak; gate-worthy unless `f` is a synthetic `*$step`
#   · (nothing)  — rejection fixture (front-end error): never reaches the verifier, skipped
#
# Keyed on OUTPUT, not exit status: rejection fixtures exit non-zero BY DESIGN.
#
# Run:  ./scripts/verify-gate.sh
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/toolchain.sh"   # cargo on PATH (nix) if missing
cd "$(dirname "$0")/.."
# rejection fixtures exit non-zero by design; compare by content, not exit status.
set +o pipefail

AXIONC="${AXIONC:-axionc/target/debug/axionc}"
. "$(dirname "${BASH_SOURCE[0]}")/lib/fresh-axionc.sh"
if [ ! -x "$AXIONC" ]; then
  echo "building axionc…"
  (cd axionc && cargo build -q) || { echo "build failed"; exit 2; }
fi

inputs() { ls axionc/tests/fixtures/*.axi examples/*.axi 2>/dev/null; }

# Each fixture is independent, so they run JOBS at a time (default: one per core; AXION_JOBS
# overrides). A worker prints `OK`, `SKIP`, `LEAK` (verified, with a gate-worthy leak) or `CORRUPT`
# and the fixture, then its findings, in one single write (so the lines of different workers never
# interleave).
JOBS="${AXION_JOBS:-$(nproc 2>/dev/null || echo 4)}"
export AXIONC

verify_one() {
  local f="$1" out report="" l func
  # Deliberate negative fixtures, skipped to match `tests/verify.rs`:
  #   · recover_partial.axi     — malformed; never lowers to Core.
  #   · user_alias_borrow.axi   — a hand-written element-aliasing borrower; the verifier is
  #     SUPPOSED to report corruption on it (independently agreeing with AX0912's native
  #     rejection — the soundness win, not a false positive). See tests/verify.rs:48.
  #   · closure_lent_and_given.axi — genuinely unsafe, refused natively (a capture freed by the
  #     call its closure is lent to); asserted in tests/verify.rs.
  #   (borrowed_tuple_field_consume.axi / uncons_peel_tuple_reject.axi are gated like any other
  #   fixture now: Auto-Drop copies the borrowed field they consume.)
  case "$(basename "$f")" in
    recover_partial.axi | user_alias_borrow.axi | closure_lent_and_given.axi)
      echo "SKIP $f"; return ;;
  esac

  out=$("$AXIONC" --emit verify "$f" 2>&1)
  if echo "$out" | grep -q "^FAIL:"; then
    printf 'CORRUPT %s\n✗ %s: corruption:\n%s\n' "$f" "$f" \
      "$(echo "$out" | grep -E "Free|Alias|Unbalanced|WrongDropKey|^FAIL:" | head -5)"
  elif echo "$out" | grep -q "^ok:"; then
    # a leak in ordinary code is gate-worthy; only synthetic `*$step` workers are exempt.
    while IFS= read -r l; do
      func=$(echo "$l" | sed -n 's/.* in `\([^`]*\)`.*/\1/p')
      case "$func" in
        *'$step') ;; # whitelisted (hand-rolled session/parmap memory)
        *) report+="✗ $f: gate-worthy leak: $l"$'\n' ;;
      esac
    done < <(echo "$out" | grep "^Leak:")
    if [ -n "$report" ]; then
      printf 'LEAK %s\n%s' "$f" "$report"
    else
      echo "OK $f"
    fi
  else
    # rejection fixture (front-end error) — the verifier never runs on it.
    echo "SKIP $f"
  fi
}
export -f verify_one

results=$(inputs | xargs -n1 -P "$JOBS" bash -c 'verify_one "$1"' _)
grep -v "^OK \|^SKIP \|^LEAK \|^CORRUPT " <<< "$results"
# a fixture with a leak still verified, so it counts with the clean ones
ok=$(grep -c "^OK \|^LEAK " <<< "$results")
skipped=$(grep -c "^SKIP " <<< "$results")
fail=0
grep -q "^LEAK \|^CORRUPT " <<< "$results" && fail=1

echo "---"
if [ "$fail" -eq 0 ]; then
  if [ "$ok" -lt 100 ]; then
    echo "FAILURE: only $ok fixtures verified — expected >100 (build/corpus problem?)."
    exit 1
  fi
  echo "OK: $ok fixtures verify clean (no corruption, no gate-worthy leak); $skipped skipped (rejections/malformed)."
else
  echo "FAILURE: the drop-balance verifier found corruption or a gate-worthy leak."
fi
exit $fail
