#!/usr/bin/env bash
# Behavioral test for axwl, the headless Wayland server in Axión (examples/axwl/). On every backend
# (the interpreter, --dev, --release, and a --release build under ASan + LSan):
#   1. WireTest (the pure wire format and replies) prints the same lines, with allocs = frees;
#   2. the server answers ShmClient, an Axión client that lists the globals, binds wl_shm and shares
#      a memfd pool (the server maps it and logs its first word), resizes and destroys it;
#   3. the real wayland-info (wayland-utils; skipped when it is not installed) lists the globals.
# The server runs on a socket in a fresh temporary directory and stops when its client leaves.
#
#   ./scripts/axwl-test.sh
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/toolchain.sh"   # cargo on PATH (nix) if missing
cd "$(dirname "$0")/.."

AXIONC="${AXIONC:-axionc/target/release/axionc}"
if [ ! -x "$AXIONC" ]; then
  echo "building axionc…"
  (cd axionc && cargo build -q --release) || { echo "build failed"; exit 2; }
fi
D=examples/axwl
W=$(mktemp -d "${TMPDIR:-/tmp}/axwl-test.XXXXXX")
trap 'rm -rf "${W:?}"' EXIT
fail=0
bad() { echo "FAIL: $*"; fail=1; }

WI=$(command -v wayland-info || true)

# ─── 1. the pure layer ──────────────────────────────────────────────────────────────────────────
want_wire='7 1935633527 28008
4 6513249
xdg_wm_base 1
1 786433 2
1.1[2] 1.0[3]
left: 2 1835008 2
objects: 2, 31 words of globals
wl_registry@2.0
wl_shm is object 5: wl_shm; events: 5 786432 0 5 786432 1
sync: 6 786432 0 1 786433 6; objects 3
-1 5'
for b in "" "--backend cranelift" "--release"; do
  # shellcheck disable=SC2086
  out=$(AXION_HEAP_STATS=1 "$AXIONC" $b "$D/WireTest.axi" 2>&1)
  [ "$(echo "$out" | grep -v '^heap:')" = "$want_wire" ] || { echo "$out" | head -20; bad "WireTest (${b:-interp})"; }
  h=$(echo "$out" | sed -n 's/^heap: \([0-9]*\) allocs, \([0-9]*\) frees/\1 \2/p')
  [ -z "$h" ] || [ "${h% *}" = "${h#* }" ] || bad "WireTest (${b:-interp}) heap: $h"
done

# ─── 2 and 3. the server ────────────────────────────────────────────────────────────────────────
"$AXIONC" --release -o "$W/client" "$D/ShmClient.axi" >/dev/null 2>&1 || bad "ShmClient does not build"
"$AXIONC" --release -o "$W/axwl" "$D/axwl.axi" >/dev/null 2>&1 || bad "axwl does not build (--release)"
asan=0
if command -v clang >/dev/null 2>&1 && "$AXIONC" --emit llvm "$D/axwl.axi" >"$W/axwl.ll" 2>/dev/null \
  && clang -fsanitize=address,leak -g -O1 -w "$W/axwl.ll" axion-rt/target/release/libaxion_rt.a \
       -ldl -lm -lpthread -o "$W/axwl-asan" 2>/dev/null; then
  asan=1
fi

want_client='global 1 wl_compositor v4
global 2 wl_shm v1
global 3 xdg_wm_base v1
global 4 wl_seat v1
wl_shm format 0
wl_shm format 1
delete_id 5
bye'
want_pool='pool 5: 16 bytes, first word 3735928559
pool 5: 16 bytes, first word 3735928559'
want_wi="interface: 'wl_compositor',                              version:  4, name:  1
interface: 'wl_shm',                                     version:  1, name:  2
	formats (fourcc):
	         1 = 'XR24'
	         0 = 'AR24'
interface: 'xdg_wm_base',                                version:  1, name:  3
interface: 'wl_seat',                                    version:  1, name:  4
	name: (null)
	capabilities:"

# serve one client ($1: what runs it) with the server started by the rest of the arguments
serve() {
  local client=$1 name=$2; shift 2
  rm -f "$W/sock" "$W/srv.err"
  AXWL_DEBUG=1 AXWL_ONCE=1 AXWL_IDLE=15 ASAN_OPTIONS=detect_leaks=1 timeout 60 "$@" \
    >"$W/srv.out" 2>"$W/srv.err" &
  local pid=$! i=0
  while [ ! -S "$W/sock" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  case "$client" in
    shm) timeout 15 "$W/client" "$W/sock" >"$W/cli.out" 2>&1 ;;
    wi) WAYLAND_DISPLAY="$W/sock" timeout 15 "$WI" >"$W/cli.out" 2>&1 ;;
  esac
  local cst=$?
  wait "$pid"
  local sst=$?
  [ $cst -eq 0 ] || bad "$name: client exit $cst"
  [ $sst -eq 0 ] || { head -20 "$W/srv.err"; bad "$name: server exit $sst"; }
  grep -q "served 1 clients" "$W/srv.out" || bad "$name: server did not serve its client"
  grep -q "ERROR: \(AddressSanitizer\|LeakSanitizer\)" "$W/srv.err" && { grep -A6 ERROR "$W/srv.err" | head -12; bad "$name: sanitizer"; }
  case "$client" in
    shm)
      [ "$(cat "$W/cli.out")" = "$want_client" ] || { cat "$W/cli.out"; bad "$name: ShmClient output"; }
      [ "$(grep '^pool ' "$W/srv.err")" = "$want_pool" ] || { grep '^pool' "$W/srv.err"; bad "$name: pool mapping"; } ;;
    wi)
      [ "$(cat "$W/cli.out")" = "$want_wi" ] || { cat "$W/cli.out"; bad "$name: wayland-info output"; } ;;
  esac
}

servers=("interp" "cranelift" "release")
[ $asan -eq 1 ] && servers+=("asan") || echo "(no clang: ASan run skipped)"
[ -n "$WI" ] || echo "(no wayland-info: the real-client check is skipped)"
for s in "${servers[@]}"; do
  case $s in
    interp) run=("$AXIONC" "$D/axwl.axi" -- "$W/sock") ;;
    cranelift) run=("$AXIONC" --backend cranelift "$D/axwl.axi" -- "$W/sock") ;;
    release) run=("$W/axwl" "$W/sock") ;;
    asan) run=("$W/axwl-asan" "$W/sock") ;;
  esac
  serve shm "$s ShmClient" "${run[@]}"
  [ -n "$WI" ] && serve wi "$s wayland-info" "${run[@]}"
done

if [ $fail -eq 0 ]; then
  echo "OK: axwl — wire format, shm pools and the registry on ${#servers[@]} server builds"
else
  echo "axwl-test FAILED"
  exit 1
fi
