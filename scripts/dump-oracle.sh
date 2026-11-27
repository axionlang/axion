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
#
# Uses the SAME binary for the snapshot and the check; the snapshot records the
# current behavior, so store it at a known-good state, then every change must
# keep the oracle green BEFORE the sanitize/differential gates.
set -uo pipefail
cd "$(dirname "$0")/.."
# note: `pipefail` off below — rejection fixtures exit non-zero BY DESIGN, and
# the comparison is by content, not by the compiler's exit status.
set +o pipefail

AXIONC_DEFAULT="axionc/target/debug/axionc"
AXIONC="${AXIONC:-$AXIONC_DEFAULT}"
SNAP="axionc/tests/coresnap"
# ALWAYS (re)build the default debug axionc — never reuse whatever happens to be on disk. `cargo build`
# is incremental (a no-op when sources are unchanged), so this is cheap, and it closes a real trap: a
# STALE binary silently ran once and infinite-looped on a source the current compiler handles fine. A
# caller that pins AXIONC to a specific binary (e.g. the release build) is trusted and not rebuilt.
if [ "$AXIONC" = "$AXIONC_DEFAULT" ]; then
  echo "building axionc…"
  (cd axionc && cargo build -q) || { echo "build failed"; exit 2; }
fi
[ -x "$AXIONC" ] || { echo "axionc not found at $AXIONC"; exit 2; }
mkdir -p "$SNAP"

inputs() { ls axionc/tests/fixtures/*.axi examples/*.axi 2>/dev/null; }

# A fixture whose Core changed is only recorded if the drop-balance verifier still accepts it:
# re-snapshotting must never bless a double free (it once did: the oracle stayed green over three
# fixtures the verifier rejected). Same rules as verify-gate.sh: corruption, or a leak outside a
# synthetic `*$step` worker, refuses; the two deliberate negative fixtures are exempt.
verify_refuses() {
  case "$(basename "$1")" in
    recover_partial.axi | user_alias_borrow.axi) return 1 ;;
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

if [ "${1:-}" = "--snapshot" ]; then
  n=0; changed=0; refused=0
  tmp="$(mktemp)"
  for f in $(inputs); do
    dest="$SNAP/$(basename "$f")"
    ./"$AXIONC" --emit core "$f" 2>/dev/null | LC_ALL=C sort > "$tmp"
    if [ -f "$dest" ] && cmp -s "$tmp" "$dest"; then
      n=$((n + 1))
      continue
    fi
    if verify_refuses "$f"; then
      echo "REFUSED: $f — its new Core fails the drop-balance verifier (snapshot kept)"
      refused=$((refused + 1))
      continue
    fi
    cp "$tmp" "$dest"
    n=$((n + 1)); changed=$((changed + 1))
  done
  rm -f "$tmp"
  echo "snapshot stored: $n fixtures in $SNAP ($changed changed, each verified clean)"
  if [ "$refused" -gt 0 ]; then
    echo "FAIL: $refused fixture(s) not recorded — fix the compiler, or check with --emit verify"
    exit 1
  fi
  exit 0
fi

fail=0; n=0
for f in $(inputs); do
  n=$((n + 1))
  if ! ./"$AXIONC" --emit core "$f" 2>/dev/null | LC_ALL=C sort | cmp -s - "$SNAP/$(basename "$f")"; then
    echo "DIFF: $f"
    fail=1
  fi
done
if [ "$fail" -eq 0 ]; then
  echo "OK: $n fixtures byte-identical (lines sorted) vs $SNAP"
else
  echo "REGRESSION: differences above — --snapshot only if the change is intended"
  exit 1
fi
