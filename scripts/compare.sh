#!/usr/bin/env bash
# Cross-language comparison: time AND peak memory of the same kernels in Axion (--release),
# C (clang -O2), Rust (rustc -O2) and Haskell (GHC -O2). All native tiers target the host CPU
# (Axion --release is -march=native, so C and Rust get -march=native / target-cpu=native too).
# Kernels live in bench/<k>.{axi,c,rs} and bench/hs/<k>.hs; every variant must print the same
# result or the script fails.
#
# Time is the best of RUNS wall-clock runs; memory is the peak resident set (max RSS, GNU time
# %M) of that run. Needs clang, rustc, GNU time and ghc (GHC or on PATH).
#
#   scripts/compare.sh            table on stdout
#   scripts/compare.sh --csv F    also write kernel,lang,ms,kb rows to F
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/toolchain.sh"   # cargo on PATH (nix) if missing
cd "$(dirname "$0")/.."

AXIONC="${AXIONC:-axionc/target/debug/axionc}"
. "$(dirname "${BASH_SOURCE[0]}")/lib/fresh-axionc.sh"
CLANG="${AXION_CLANG:-clang}"
GHC="${GHC:-ghc}"
RUNS="${RUNS:-3}"
CSV=""
[ "${1:-}" = "--csv" ] && CSV="${2:?--csv needs a file}"
KERNELS="${KERNELS:-fib loop dispatch sumtype simd fdot gauss alloc trees}"
LANGS="ax c rs hs"

TIME=$(command -v time 2>/dev/null; true)
[ -x /usr/bin/time ] && TIME=/usr/bin/time
"$TIME" -f %M true >/dev/null 2>&1 || { echo "GNU time not found"; exit 2; }
command -v "$GHC" >/dev/null 2>&1 || { echo "ghc not found (set GHC)"; exit 2; }

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

build() { # build LANG KERNEL → binary at $tmp/K_L, or nonzero
  local l="$1" k="$2" out="$tmp/${2}_$1"
  case "$l" in
    ax) "$AXIONC" --release -o "$out" "bench/$k.axi" ;;
    c)  "$CLANG" -O2 -march=native "bench/$k.c" -o "$out" -lm ;;
    rs) rustc -C opt-level=2 -C target-cpu=native "bench/$k.rs" -o "$out" ;;
    hs) "$GHC" -O2 -fno-cse -fno-full-laziness -outputdir "$tmp/hs_$k" "bench/hs/$k.hs" -o "$out" ;;
  esac >"$tmp/${k}_$l.log" 2>&1
}

declare -A MS KB RES
measure() { # measure LANG KERNEL → MS/KB/RES
  local l="$1" k="$2" bin="$tmp/${2}_$1" best="" bkb="" out t0 t1 ms
  for _ in $(seq "$RUNS"); do
    t0=$(date +%s%N)
    out=$("$TIME" -f %M -o "$tmp/rss" "$bin") || { MS[$k:$l]=ERR; return; }
    t1=$(date +%s%N)
    ms=$(((t1 - t0) / 1000000))
    if [ -z "$best" ] || [ "$ms" -lt "$best" ]; then best=$ms; bkb=$(tail -1 "$tmp/rss"); fi
  done
  MS[$k:$l]=$best; KB[$k:$l]=$bkb; RES[$k:$l]=$out
}

echo "Building axionc…"
(cd axionc && cargo build -q) || exit 2
fail=0
for k in $KERNELS; do
  for l in $LANGS; do
    if build "$l" "$k"; then measure "$l" "$k"
    else MS[$k:$l]=BUILD; echo "build failed: $k ($l)"; head -5 "$tmp/${k}_$l.log"; fail=1; fi
  done
  printf "  %-9s done\n" "$k" >&2
done

mb() { awk -v kb="$1" 'BEGIN { printf "%.1f", kb / 1024 }'; }
echo
echo "Time (ms, best of $RUNS) and peak memory (MB, max RSS):"
printf "  %-9s | %7s %7s %7s %7s | %6s %6s %6s %6s\n" kernel Axion C Rust Haskell Axion C Rust Haskell
printf "  %-9s | %7s %7s %7s %7s | %6s %6s %6s %6s\n" --------- ------- ------- ------- ------- ------ ------ ------ ------
for k in $KERNELS; do
  row=$(printf "  %-9s |" "$k")
  for l in $LANGS; do row+=$(printf " %7s" "${MS[$k:$l]}"); done
  row+=" |"
  for l in $LANGS; do
    if [ -n "${KB[$k:$l]:-}" ]; then row+=$(printf " %6s" "$(mb "${KB[$k:$l]}")"); else row+=$(printf " %6s" -); fi
  done
  echo "$row"
done

if [ -n "$CSV" ]; then
  echo "kernel,lang,ms,kb" >"$CSV"
  for k in $KERNELS; do for l in $LANGS; do
    echo "$k,$l,${MS[$k:$l]},${KB[$k:$l]:-}" >>"$CSV"
  done; done
fi

echo
for k in $KERNELS; do
  ref=""
  for l in $LANGS; do
    r="${RES[$k:$l]:-}"; [ -n "$r" ] || continue
    if [ -z "$ref" ]; then ref="$r"; elif [ "$r" != "$ref" ]; then
      echo "MISMATCH: $k/$l = '$r', expected '$ref'"; fail=1
    fi
  done
done
[ "$fail" = 0 ] && echo "OK: every language prints the same result for each kernel." || exit 1
