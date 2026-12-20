#!/usr/bin/env bash
# Session M:N scaling benchmark (§11): objective data for the work-stealing
# decision (Layer 2b-3). Two measurements on this machine:
#
#   1. COMPUTE-BOUND (bench/sess_compute.axi): four workers each computing fib 34,
#      one channel exchange each. Wall time vs AXION_SESS_THREADS should fall
#      near-linearly up to the worker count — the thread pool doing its job.
#   3. CHANNEL-BOUND (bench/sess_channels.axi): 64 client/server pairs doing
#      request/response rounds with no compute between — the scheduler itself.
#   2. MUTEX CEILING (bench/sess_mutex.c): the scheduler's single global lock
#      hammered by N threads with a tiny op each — the contended ops/sec above
#      which a channel-bound workload would be capped (and where 1→2 threads
#      already slows down from contention).
#
# Interpretation: work-stealing raises (2); it only matters once a workload can
# SUSTAIN channel-op rates near that ceiling. See docs/session-scaling.md (the
# step functions are now linear in the suspension count: a 320-worker fan-in is
# 18k lines of IR, where 60 workers used to make >1M).
#
# Run:  AXION_CLANG=<clang> ./scripts/session-scaling.sh
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/toolchain.sh"   # cargo on PATH (nix) if missing
export LC_ALL=C # `time` prints 0.355, not 0,355, whatever the locale
cd "$(dirname "$0")/.."

CLANG="${AXION_CLANG:-clang}"
if ! "$CLANG" --version >/dev/null 2>&1; then
  echo "no clang (set AXION_CLANG or put clang on PATH) — skipping"
  exit 0
fi
AXIONC="${AXIONC:-axionc/target/debug/axionc}"
. "$(dirname "${BASH_SOURCE[0]}")/lib/fresh-axionc.sh"
[ -x "$AXIONC" ] || (cd axionc && cargo build -q)
cargo build -q --release --manifest-path axion-rt/Cargo.toml || { echo "axion-rt build failed"; exit 2; }
RT_A="axion-rt/target/release/libaxion_rt.a"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

cores=$(nproc 2>/dev/null || echo '?')
echo "machine: ${cores} cores"
echo

echo "1) compute-bound (bench/sess_compute.axi: 4× fib 34) — wall time vs threads:"
"$AXIONC" --emit llvm bench/sess_compute.axi >"$WORK/c.ll" 2>/dev/null
"$CLANG" -O2 -flto -w -pthread "$WORK/c.ll" "$RT_A" -ldl -lm -o "$WORK/compute"
for t in 1 2 4 8; do
  best=""
  for _ in 1 2 3; do
    s=$( { TIMEFORMAT="%R"; time AXION_SESS_THREADS="$t" "$WORK/compute" >/dev/null; } 2>&1 )
    if [ -z "$best" ] || awk -v s="$s" -v b="$best" 'BEGIN{exit !(s+0<b+0)}'; then best=$s; fi
  done
  echo "   threads=$t  wall=${best}s"
done
echo

echo "2) global-mutex ceiling (bench/sess_mutex.c) — contended channel-op rate:"
"$CLANG" -O2 -pthread bench/sess_mutex.c -o "$WORK/mb"
for t in 1 2 4 8; do "$WORK/mb" "$t" 5000000; done
echo
echo "3) channel-bound (bench/sess_channels.axi: 64 client/server pairs × 20 000 rounds) — rounds/s vs threads:"
"$AXIONC" --emit llvm bench/sess_channels.axi >"$WORK/ch.ll" 2>/dev/null
"$CLANG" -O2 -flto -w -pthread "$WORK/ch.ll" "$RT_A" -ldl -lm -o "$WORK/channels"
for t in 1 2 4 8; do
  best=""
  for _ in 1 2 3; do
    s=$( { TIMEFORMAT="%R"; time AXION_SESS_THREADS="$t" "$WORK/channels" >/dev/null; } 2>&1 )
    if [ -z "$best" ] || awk -v s="$s" -v b="$best" 'BEGIN{exit !(s+0<b+0)}'; then best=$s; fi
  done
  echo "   threads=$t  wall=${best}s  $(awk -v s="$best" 'BEGIN{printf "%.0f", 1280000/s}') rounds/s"
done
echo
echo "→ compute-bound scales with threads; channel-bound does NOT (one global lock, and"
echo "  a client and its server wake each other across threads): see docs/session-scaling.md."
