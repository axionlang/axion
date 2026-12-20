#!/usr/bin/env bash
# Behavioral test for axwl, the Wayland server in Axión (examples/axwl/). On every backend (the
# interpreter, --dev, --release, and a --release build under ASan + LSan):
#   1. WireTest (the pure wire format, replies, input and the nested host) prints the same lines,
#      with allocs = frees; SeatTest speaks seatd's protocol with a private seatd (a device's fd
#      received, an evdev node refused, the seat handed to another session and back);
#   2. the server answers ShmClient, an Axión client that lists the globals, binds wl_shm and shares
#      a memfd pool (the server maps it and logs its first word), resizes and destroys it;
#   3. the real wayland-info (wayland-utils; skipped when it is not installed) lists the globals;
#   4. the real foot terminal (skipped when it is not installed) opens a window: the server shows
#      its 700x495 frame, whose centre is the background foot was given, and text drawn on it
#      (counted in the frame the --release server writes out, AXWL_SHOT);
#   5. input: the server types into foot's shell (AXWL_INPUT: the keymap goes as a memfd, then
#      keys with shift for symbols), which writes the line to a file; the shell turns on xterm
#      mouse reports and the server moves the pointer and clicks: foot reports a left press;
#   6. nested: the server opens its window on another axwl (the --release build, headless) and
#      shows foot in it; the outer server's keys reach foot's shell through it.
#   7. windows: two foots nested, focused by clicks, moved and resized with Alt+drag;
#   8. popups and subsurfaces: PopupClient's toplevel, subsurface and grabbing popup composed in
#      place, the pointer entering each, a click outside dismissing the popup; foot drawing its
#      own decorations (AXWL_CSD) as subsurfaces, its title bar whole; layer surfaces: LayerClient's
#      background, panel (its exclusive zone keeping the window below it) and overlay placed and
#      stacked, and swaybg (skipped when not installed) filling the screen; the session lock
#      and idle notifications: LockClient told idled, locking (a second lock refused), its lock
#      surface alone seen and given the input, then unlocking; swaylock (skipped when not
#      installed) covering foot, and the screen staying locked when it is killed;
#   9. evdev: kernel input events (from a FIFO, AXWL_EVDEV) type into foot and click, a touchpad
#      moves the pointer, taps the left and right buttons and scrolls; the seat
#      (AXWL_SEAT, the private seatd) handed to another session with Ctrl+Alt+F2 and back;
#  10. the clipboard and the primary selection (wl-copy, wl-paste; only the focused client's), and
#      drag and drop: DragClient dragging text onto another DragClient with the evdev pointer,
#      dropped there, or cancelled when let go over nothing; nested, with an icon (drawn centred on the
#      pointer on top of the windows while the drag goes on).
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
FOOT=$(command -v foot || true)
SWAYBG=$(command -v swaybg || true)
SWAYLOCK=${SWAYLOCK:-$(command -v swaylock || true)}

# libxkbcommon (axwl's Xkb.axi, imported through Evdev.axi by everything that reads input: the
# keymap and the modifiers of evdev's keys): on LIBRARY_PATH, else from nixpkgs. The --release
# build bakes its path in; the interpreter and the JIT load it, so they get LD_LIBRARY_PATH.
XKBLIB=""
for d in ${LIBRARY_PATH:+${LIBRARY_PATH//:/ }}; do [ -e "$d/libxkbcommon.so.0" ] && { XKBLIB=$d; break; }; done
if [ -z "$XKBLIB" ] && command -v nix >/dev/null; then
  XKBLIB="$(nix build --no-link --print-out-paths nixpkgs#libxkbcommon.out 2>/dev/null)/lib"
fi
[ -e "$XKBLIB/libxkbcommon.so.0" ] || { echo "FAIL: libxkbcommon not found (LIBRARY_PATH, nixpkgs#libxkbcommon)"; exit 1; }
export LIBRARY_PATH="$XKBLIB${LIBRARY_PATH:+:${LIBRARY_PATH}}"
# (the keymap the tests type with is the US one, whatever the user's XKB_DEFAULT_* say)
unset XKB_DEFAULT_RULES XKB_DEFAULT_MODEL XKB_DEFAULT_LAYOUT XKB_DEFAULT_VARIANT XKB_DEFAULT_OPTIONS

# ─── 1. the pure layer ──────────────────────────────────────────────────────────────────────────
want_wire='7 1935633527 28008
4 6513249
xdg_wm_base 1
1 786433 2
1.1[2] 1.0[3]
left: 2 1835008 2
objects: 2, 175 words of globals
wl_registry@2.0
wl_shm is object 5: wl_shm; events: 5 786432 0 5 786432 1
sync: 6 786432 1 1 786433 6; objects 3
first commit: 9 1310720 0 0 0 8 786432 1; shown 0
second commit: 10 524288 12 786432 2 1 786433 12; shown 10
callback gone: unknown
keyboard: 13 1048576 1 100 13 1048581 25 600 13 1310721 4 7 0 13 1835012 4 0 0 0 0; focus 7
typed A: 13 1572867 5 50 42 1 13 1835012 6 1 0 0 0 13 1572867 7 70 30 1 13 1572867 8 80 30 0 13 1572867 9 90 42 0 13 1835012 10 0 0 0 0
pointer: 14 1572864 11 7 768 1024 14 524293 14 1310722 120 1280 1024 14 524293 14 1572867 12 120 272 1 14 524293
decoration: 24 786432 2
damage: 1 2 3 4 -1 0 2 2
damage past 16: 0 0 2147483647 2147483647
script steps: 6, 6 events
host set up: 57 words, started yes
host configure: 7 786433 11 7 786432 12 9 786436 77 6 786435 5; buffer 640x480
host input: 9 786436 78; key 30 1 move 10 5 close
pointer first: 7 786432 11 7 786433 12; next 13
no seat: 2 2621440 1 14 1667198071 1869639023 1869900147 114 4 4 2 2097152 2 7 1935633527 28008 1 5 2 2359296 3 12 1600611448 1650421111 6648673 1 6 1 786432 7 4 786432 8 6 1048578 9 8 9 786433 10 10 1310722 5 1819768929 0 10 1310723 5 1819768929 0 8 524294; 0 acts
no wm_base: fail: the host has no wl_compositor, wl_shm or xdg_wm_base
screens: 183 words of globals, 2 2097152 20 10 1868524663 1970304117 116 4
second screen: 9 3932160 1920 0 600 340 0 5 1819768929 0 9 1229800520 825049389 0 0 9 1572865 3 2560 1440 144000 9 786435 1 9 524290
on screens: 10 786432 9; 10 786433 9; ; 
resized: 9 1572865 3 1280 720 144000 11 1048577 1280 720 9 524290
-1 5'
for b in "" "--backend cranelift" "--release"; do
  # shellcheck disable=SC2086
  out=$(AXION_HEAP_STATS=1 LD_LIBRARY_PATH="$XKBLIB" "$AXIONC" $b "$D/WireTest.axi" 2>&1)
  [ "$(echo "$out" | grep -v '^heap:')" = "$want_wire" ] || { echo "$out" | head -20; bad "WireTest (${b:-interp})"; }
  h=$(echo "$out" | sed -n 's/^heap: \([0-9]*\) allocs, \([0-9]*\) frees/\1 \2/p')
  [ -z "$h" ] || [ "${h% *}" = "${h#* }" ] || bad "WireTest (${b:-interp}) heap: $h"
done

# ─── 1b. the seat ───────────────────────────────────────────────────────────────────────────────
# Seat.axi against a private seatd: one built with a relative socket path, started in its own
# directory and not bound to a VT, so the system's /run/seatd.sock is never touched. It opens a
# render node (a GPU's unprivileged node: seatd's drm-master step fails there, harmlessly) and
# gets its fd, is refused an evdev node, and hands the seat to a second session and gets it back.
SEATD="${SEATD:-}"
if [ -z "$SEATD" ] && command -v nix >/dev/null; then
  SEATD="$(nix build --no-link --print-out-paths --impure --expr 'let p = (builtins.getFlake "nixpkgs").legacyPackages.${builtins.currentSystem}; in p.seatd.overrideAttrs (o: { mesonFlags = (o.mesonFlags or []) ++ [ "-Ddefaultpath=seatd.sock" ]; })' 2>/dev/null | grep -- '-bin$')/bin/seatd"
fi
RENDER=$(ls /dev/dri/renderD* 2>/dev/null | head -1)
EVDEV=$(ls /dev/input/event* 2>/dev/null | head -1)
SEAT_SKIP=""
want_seat_open="seat seat0
enabled
device 1 with its fd
device closed
error 13
seat closed"
want_seat_first='seat seat0
first enabled
disable
session switched
seat disabled
enable
seat closed'
want_seat_second='seat seat0
second enabled
seat closed'
seat() {
  local name=$1; shift
  local sd; sd=$(mktemp -d "$W/seatd.XXXX")
  (cd "$sd" && SEATD_VTBOUND=0 exec "$SEATD" -l info >"$sd/log" 2>&1) &
  local pid=$! i=0
  while [ ! -S "$sd/seatd.sock" ] && [ $i -lt 50 ]; do sleep 0.1; i=$((i + 1)); done
  local out
  out=$(SEATD_SOCK="$sd/seatd.sock" timeout 20 "$@" open "$RENDER" "$EVDEV" 2>&1)
  [ "$out" = "$want_seat_open" ] || { echo "$out" | head; bad "$name open"; }
  SEATD_SOCK="$sd/seatd.sock" timeout 30 "$@" first 1500 >"$sd/first" 2>&1 &
  local f=$!
  sleep 0.4
  out=$(SEATD_SOCK="$sd/seatd.sock" timeout 30 "$@" second 2>&1)
  wait $f
  [ "$out" = "$want_seat_second" ] || { echo "$out" | head; bad "$name second session"; }
  [ "$(cat "$sd/first")" = "$want_seat_first" ] || { head "$sd/first"; bad "$name first session"; }
  kill $pid 2>/dev/null; wait $pid 2>/dev/null
}
if [ ! -x "$SEATD" ]; then SEAT_SKIP="no seatd built with a relative socket (nix)"
elif [ -z "$RENDER" ] || [ -z "$EVDEV" ]; then SEAT_SKIP="no render node or no evdev node"
elif [ -r "$EVDEV" ]; then SEAT_SKIP="$EVDEV is readable here (the refusal check needs it not to be)"
else
  seat "SeatTest (interp)" "$AXIONC" "$D/SeatTest.axi" --
  seat "SeatTest (cranelift)" "$AXIONC" --backend cranelift "$D/SeatTest.axi" --
  "$AXIONC" --release -o "$W/seattest" "$D/SeatTest.axi" >/dev/null 2>&1 || bad "SeatTest does not build"
  seat "SeatTest (release)" "$W/seattest"
  if command -v clang >/dev/null 2>&1 && "$AXIONC" --emit llvm "$D/SeatTest.axi" >"$W/seattest.ll" 2>/dev/null \
    && clang -fsanitize=address,leak -g -O1 -w "$W/seattest.ll" axion-rt/target/release/libaxion_rt.a \
         -ldl -lm -lpthread -o "$W/seattest-asan" 2>/dev/null; then
    seat "SeatTest (asan)" "$W/seattest-asan"
  fi
fi

# ─── 2 and 3. the server ────────────────────────────────────────────────────────────────────────
"$AXIONC" --release -o "$W/client" "$D/ShmClient.axi" >/dev/null 2>&1 || bad "ShmClient does not build"
"$AXIONC" --release -o "$W/popupclient" "$D/PopupClient.axi" >/dev/null 2>&1 || bad "PopupClient does not build"
"$AXIONC" --release -o "$W/layerclient" "$D/LayerClient.axi" >/dev/null 2>&1 || bad "LayerClient does not build"
"$AXIONC" --release -o "$W/lockclient" "$D/LockClient.axi" >/dev/null 2>&1 || bad "LockClient does not build"
"$AXIONC" --release -o "$W/actclient" "$D/ActClient.axi" >/dev/null 2>&1 || bad "ActClient does not build"
"$AXIONC" --release -o "$W/viewclient" "$D/ViewClient.axi" >/dev/null 2>&1 || bad "ViewClient does not build"
"$AXIONC" --release -o "$W/clipclient" "$D/ClipClient.axi" >/dev/null 2>&1 || bad "ClipClient does not build"
"$AXIONC" --release -o "$W/dragclient" "$D/DragClient.axi" >/dev/null 2>&1 || bad "DragClient does not build"
# libdrm (axwl's Drm.axi imports it; only AXWL_DRM calls it): on LIBRARY_PATH, else from nixpkgs.
# The --release build bakes its path in; the JIT loads it at start, so it gets LD_LIBRARY_PATH.
DRMLIB=""
for d in ${LIBRARY_PATH:+${LIBRARY_PATH//:/ }}; do [ -e "$d/libdrm.so.2" ] && { DRMLIB=$d; break; }; done
if [ -z "$DRMLIB" ] && command -v nix >/dev/null; then
  DRMLIB="$(nix build --no-link --print-out-paths nixpkgs#libdrm.out 2>/dev/null)/lib"
fi
[ -e "$DRMLIB/libdrm.so.2" ] || { echo "FAIL: libdrm not found (LIBRARY_PATH, nixpkgs#libdrm)"; exit 1; }
export LIBRARY_PATH="$DRMLIB${LIBRARY_PATH:+:${LIBRARY_PATH}}"
"$AXIONC" --release -o "$W/axwl" "$D/axwl.axi" >/dev/null 2>&1 || bad "axwl does not build (--release)"
asan=0
if command -v clang >/dev/null 2>&1 && "$AXIONC" --emit llvm "$D/axwl.axi" >"$W/axwl.ll" 2>/dev/null \
  && clang -fsanitize=address,leak -g -O1 -w "$W/axwl.ll" axion-rt/target/release/libaxion_rt.a \
       -L"$DRMLIB" -l:libdrm.so.2 -Wl,-rpath,"$DRMLIB" -L"$XKBLIB" -l:libxkbcommon.so.0 -Wl,-rpath,"$XKBLIB" \
       -ldl -lm -lpthread -o "$W/axwl-asan" 2>/dev/null; then
  asan=1
fi

want_client='global 1 wl_compositor v4
global 2 wl_shm v1
global 3 xdg_wm_base v1
global 4 wl_seat v5
global 5 wl_subcompositor v1
global 6 wl_data_device_manager v3
global 7 wl_output v4
global 8 zxdg_decoration_manager_v1 v1
global 9 zwp_primary_selection_device_manager_v1 v1
global 10 zwlr_layer_shell_v1 v4
global 11 zxdg_output_manager_v1 v3
global 12 ext_session_lock_manager_v1 v1
global 13 ext_idle_notifier_v1 v1
global 14 xdg_activation_v1 v1
global 15 wp_viewporter v1
global 16 wp_fractional_scale_manager_v1 v1
global 17 wp_cursor_shape_manager_v1 v1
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
interface: 'wl_seat',                                    version:  5, name:  4
	name: seat0
	capabilities: pointer keyboard
	keyboard repeat rate: 25
	keyboard repeat delay: 600
interface: 'wl_subcompositor',                           version:  1, name:  5
interface: 'wl_data_device_manager',                     version:  3, name:  6
interface: 'wl_output',                                  version:  4, name:  7
	name: headless
	description: axwl headless
	x: 0, y: 0, scale: 1,
	physical_width: 520 mm, physical_height: 290 mm,
	make: 'axwl', model: 'headless',
	subpixel_orientation: unknown, output_transform: normal,
	mode:
		width: 1920 px, height: 1080 px, refresh: 60.000 Hz,
		flags: current preferred
interface: 'zxdg_decoration_manager_v1',                 version:  1, name:  8
interface: 'zwp_primary_selection_device_manager_v1',    version:  1, name:  9
interface: 'zwlr_layer_shell_v1',                        version:  4, name: 10
interface: 'zxdg_output_manager_v1',                     version:  3, name: 11
	xdg_output_v1
		output: 7
		name: 'headless'
		description: 'axwl headless'
		logical_x: 0, logical_y: 0
		logical_width: 1920, logical_height: 1080
interface: 'ext_session_lock_manager_v1',                version:  1, name: 12
interface: 'ext_idle_notifier_v1',                       version:  1, name: 13
interface: 'xdg_activation_v1',                          version:  1, name: 14
interface: 'wp_viewporter',                              version:  1, name: 15
interface: 'wp_fractional_scale_manager_v1',             version:  1, name: 16
interface: 'wp_cursor_shape_manager_v1',                 version:  1, name: 17"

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
    foot) WAYLAND_DISPLAY="$W/sock" XDG_RUNTIME_DIR="$W" timeout -s KILL 60 "$FOOT" -c /dev/null \
            -o colors-dark.background=123456 sh -c 'echo hello from axwl; sleep 2' >"$W/cli.out" 2>&1 ;;
    input) WAYLAND_DISPLAY="$W/sock" XDG_RUNTIME_DIR="$W" timeout -s KILL 60 "$FOOT" -c /dev/null \
             sh >"$W/cli.out" 2>&1 ;;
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
    foot)
      grep -q "frame 700x495: .*centre ff123456" "$W/srv.err" \
        || { grep -E "frame|err" "$W/srv.err" "$W/cli.out" | head; bad "$name: foot's window"; }
      if [ -f "$W/shot.ppm" ]; then
        # pixels other than the background (18 52 86) in the first text rows
        n=$(sed -n '4,30p' "$W/shot.ppm" | tr ' ' '\n' | paste - - - | grep -vc '^18	52	86$')
        [ "${n:-0}" -gt 50 ] || bad "$name: no text in foot's frame ($n pixels)"
        rm -f "$W/shot.ppm"
      fi ;;
    input)
      [ "$(cat "$W/typed" 2>/dev/null)" = "Hello, World! ~|{}" ] \
        || bad "$name: the typed line ($(cat "$W/typed" 2>&1))"
      # ESC [ M, then 32: the left button pressed
      [ "$(awk '{print $1, $2, $3, $4}' "$W/mouse" 2>/dev/null)" = "27 91 77 32" ] \
        || bad "$name: the mouse report ($(cat "$W/mouse" 2>&1))"
      rm -f "$W/typed" "$W/mouse" ;;
  esac
}

# what the server types into foot's shell, one step a line: a line to a file, then xterm mouse
# reports on, one report read, a click
mouse_cmd="printf '\\033[?1000h'; stty raw -echo; dd bs=6 count=1 2>/dev/null | od -An -tu1 > $W/mouse; stty sane; exit"
input_script="type echo 'Hello, World! ~|{}' > $W/typed
key enter
type $mouse_cmd
key enter
wait 10
move 100 50
click"

# nested: the server under test ($@) as a client of the --release build, headless, which types
# framed_at INNER OUTER X Y: text PPM image INNER appears in OUTER with its top left at (X, Y)
framed_at() {
  python3 -I - "$@" <<'PY'
import sys
def load(p):
    t = open(p).read().split()
    w, h = int(t[1]), int(t[2])
    v = list(map(int, t[4:]))
    return w, h, [v[i * w * 3:(i + 1) * w * 3] for i in range(h)]
iw, ih, inner = load(sys.argv[1])
ow, oh, outer = load(sys.argv[2])
x, y = int(sys.argv[3]), int(sys.argv[4])
ok = x + iw <= ow and y + ih <= oh and all(
    outer[y + r][x * 3:(x + iw) * 3] == inner[r] for r in range(ih))
sys.exit(0 if ok else 1)
PY
}

nested() {
  local name=$1; shift
  rm -f "$W/outer" "$W/sock" "$W/outer.err" "$W/srv.err" "$W/typed" "$W/inner.ppm" "$W/outer.ppm" \
    "$W/inner.snap" "$W/outer.snap"
  # the release build: foot's last frame (inner) and the window that showed it (outer) are written
  # as images, to compare (too slow for the interpreter)
  local shots=""
  [ "$name" = "release nested" ] && shots=1
  AXWL_SHOT=${shots:+$W/outer.ppm} AXWL_ONCE=1 AXWL_IDLE=20 AXWL_DEBUG=1 AXWL_INPUT="wait 40
type echo nested ok > $W/typed
key enter
wait 30
type exit
key enter" timeout 90 "$W/axwl" "$W/outer" >"$W/outer.out" 2>"$W/outer.err" &
  local opid=$! i=0
  while [ ! -S "$W/outer" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  AXWL_SHOT=${shots:+$W/inner.ppm} AXWL_HOST="$W/outer" AXWL_ONCE=1 AXWL_IDLE=20 \
    ASAN_OPTIONS=detect_leaks=1 timeout 80 "$@" >"$W/srv.out" 2>"$W/srv.err" &
  local pid=$!
  i=0
  while [ ! -S "$W/sock" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  # once the line is typed, and the frames have settled, both images as they are: foot exits
  # after it, and its window goes (the host window is background again)
  if [ -n "$shots" ]; then
    ( i=0; while [ ! -s "$W/typed" ] && [ $i -lt 600 ]; do sleep 0.1; i=$((i + 1)); done
      sleep 1.5; cp "$W/inner.ppm" "$W/inner.snap"; cp "$W/outer.ppm" "$W/outer.snap" ) &
  fi
  local snapper=$!
  WAYLAND_DISPLAY="$W/sock" XDG_RUNTIME_DIR="$W" timeout -s KILL 60 "$FOOT" -c /dev/null \
    -o colors-dark.background=123456 sh >"$W/cli.out" 2>&1
  local cst=$?
  [ -n "$shots" ] && wait "$snapper"
  wait "$pid"
  local sst=$?
  wait "$opid"
  [ $cst -eq 0 ] || bad "$name: foot exit $cst"
  [ $sst -eq 0 ] || { head -20 "$W/srv.err"; bad "$name: server exit $sst"; }
  grep -q "served 1 clients" "$W/srv.out" || bad "$name: the nested server did not serve foot"
  grep -q "served 1 clients" "$W/outer.out" || bad "$name: the outer server did not serve it"
  grep -q "ERROR: \(AddressSanitizer\|LeakSanitizer\)" "$W/srv.err" && { grep -A6 ERROR "$W/srv.err" | head -12; bad "$name: sanitizer"; }
  grep -q "frame 800x600: .*centre ff123456" "$W/outer.err" \
    || { grep -E "frame" "$W/outer.err" | head -3; bad "$name: foot not shown in the window"; }
  [ "$(cat "$W/typed" 2>/dev/null)" = "nested ok" ] || bad "$name: the line typed through it"
  # damage: the window is told only what changed — some rectangle smaller than the window
  grep -oE "wl_surface@8\.9 [0-9]+ [0-9]+ [0-9]+ [0-9]+" "$W/outer.err" \
    | awk '$4 < 800 || $5 < 600 { p = 1 } END { exit !p }' \
    || bad "$name: every frame was sent to the window whole (no partial damage)"
  # …and copying only that leaves foot's window (the first placed: at 16,16) in the host window
  # exactly as foot drew its last frame
  if [ -n "$shots" ]; then
    { [ -s "$W/inner.snap" ] && framed_at "$W/inner.snap" "$W/outer.snap" 16 16; } \
      || bad "$name: foot's window differs from its last frame (a damaged part not copied?)"
  fi
}

# two foots in the nested server, each typing its name ($WIN) into a file: the second, on top,
# has the focus; a click on the part of the first it does not cover raises the first and gives it
# the focus; when the first exits, the focus goes back to the second (else it never exits)
windows() {
  local name=$1; shift
  rm -f "$W/outer" "$W/sock" "$W/typedA" "$W/typedB" "$W/sizeB0" "$W/sizeB1"
  # B (on top, at 48,48, 533x400) types, is dragged with Alt+left 200 right and 100 down, and
  # resized with Alt+right 150 narrower and 100 shorter (its terminal then has fewer rows and
  # columns); a plain click at 60,60, which B covered before it moved, then gives A the focus
  AXWL_ONCE=1 AXWL_IDLE=30 AXWL_INPUT="wait 60
type echo \$WIN > $W/typedB
key enter
wait 10
type stty size > $W/sizeB0
key enter
wait 10
move 60 60
press alt
down
move 160 110
move 260 160
up
release alt
wait 10
move 400 300
press alt
down right
move 250 200
up right
release alt
wait 20
type stty size > $W/sizeB1
key enter
wait 10
move 60 60
click
wait 10
type echo \$WIN > $W/typedA
key enter
wait 10
type exit
key enter
wait 20
type exit
key enter" timeout 120 "$W/axwl" "$W/outer" >"$W/outer.out" 2>"$W/outer.err" &
  local opid=$! i=0
  while [ ! -S "$W/outer" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  AXWL_HOST="$W/outer" AXWL_ONCE=1 AXWL_IDLE=30 ASAN_OPTIONS=detect_leaks=1 timeout 110 "$@" \
    >"$W/srv.out" 2>"$W/srv.err" &
  local pid=$!
  i=0
  while [ ! -S "$W/sock" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  WIN=A WAYLAND_DISPLAY="$W/sock" XDG_RUNTIME_DIR="$W" timeout -s KILL 100 "$FOOT" -c /dev/null sh \
    >"$W/cliA.out" 2>&1 &
  local fa=$!
  sleep 2
  WIN=B WAYLAND_DISPLAY="$W/sock" XDG_RUNTIME_DIR="$W" timeout -s KILL 100 "$FOOT" -c /dev/null sh \
    >"$W/cliB.out" 2>&1
  local bst=$?
  wait "$fa"
  local ast=$?
  wait "$pid"
  local sst=$?
  wait "$opid"
  [ $ast -eq 0 ] && [ $bst -eq 0 ] || bad "$name: foot exit $ast, $bst"
  [ $sst -eq 0 ] || { head -20 "$W/srv.err"; bad "$name: server exit $sst"; }
  grep -q "served 2 clients" "$W/srv.out" || bad "$name: the nested server did not serve both foots"
  grep -q "ERROR: \(AddressSanitizer\|LeakSanitizer\)" "$W/srv.err" && { grep -A6 ERROR "$W/srv.err" | head -12; bad "$name: sanitizer"; }
  [ "$(cat "$W/typedB" 2>/dev/null)" = "B" ] || bad "$name: the new window did not have the focus"
  [ "$(cat "$W/typedA" 2>/dev/null)" = "A" ] || bad "$name: the click where B was did not give A the focus (B not moved?)"
  read -r r0 c0 < "$W/sizeB0" 2>/dev/null; read -r r1 c1 < "$W/sizeB1" 2>/dev/null
  { [ -n "$r0" ] && [ -n "$r1" ] && [ "$r1" -lt "$r0" ] && [ "$c1" -lt "$c0" ]; } \
    || bad "$name: the resize did not shrink B's terminal ($(cat "$W/sizeB0" 2>/dev/null) → $(cat "$W/sizeB1" 2>/dev/null))"
}

# pixels FILE X Y RRGGBB …: each pixel of the text PPM image is that colour
pixels() {
  python3 -I - "$@" <<'PY'
import sys
t = open(sys.argv[1]).read().split()
w = int(t[1]); px = t[4:]
bad = []
for k in range(2, len(sys.argv), 3):
    x, y, want = int(sys.argv[k]), int(sys.argv[k + 1]), sys.argv[k + 2]
    i = 3 * (y * w + x)
    got = "%02x%02x%02x" % tuple(int(v) for v in px[i:i + 3])
    if got != want:
        bad.append(f"({x},{y}) {got} not {want}")
print("; ".join(bad))
sys.exit(1 if bad else 0)
PY
}

# the vkms card (a virtual screen: `modprobe vkms`), by its Virtual connector, never a real one
VKMS=""
for c in /sys/class/drm/card[0-9]*-Virtual-*; do
  [ -e "$c" ] || continue
  n=${c##*/}
  VKMS=/dev/dri/${n%%-*}
done
DRM_SKIP=""

# axwl on the vkms card's screen (AXWL_DRM): foot's window shown on it at its place (the screen
# written half-size by AXWL_SHOT, each frame as it is flipped to), the line typed reaching foot's
# shell (foot draws only when its frame callbacks fire, at the card's flips). Skipped without vkms, or
# when something else drives it (a compositor that took it as a monitor).
drm() {
  local name=$1; shift
  [ -n "$VKMS" ] || { DRM_SKIP="no vkms card"; return; }
  rm -f "$W/sock" "$W/screen.ppm" "$W/drm.snap" "$W/typed"
  # DrmShow by itself: a picture drawn into the second framebuffer and flipped to, the card's
  # events for the flip and a vertical blank received
  local show
  show=$(env LD_LIBRARY_PATH="$DRMLIB" timeout 20 "$AXIONC" --backend cranelift "$D/DrmShow.axi" -- "$VKMS" 50 2>&1)
  if grep -q "another program drives the card" <<<"$show"; then
    DRM_SKIP="$VKMS is driven by another program"; return
  fi
  grep -q "(two buffers)" <<<"$show" && grep -qx "flipped" <<<"$show" && grep -qx "vblank" <<<"$show" \
    || bad "$name: DrmShow did not flip on $VKMS: $(tr '\n' ' ' <<<"$show")"
  # the card through the private seatd when there is one, else opened directly: never the
  # system's seatd (/run/seatd.sock)
  local seatenv=(AXWL_SEAT=0) spid=""
  if [ -x "$SEATD" ]; then
    local sd; sd=$(mktemp -d "$W/seatd.XXXX")
    (cd "$sd" && SEATD_VTBOUND=0 exec "$SEATD" -l info >"$sd/log" 2>&1) &
    spid=$!
    i=0; while [ ! -S "$sd/seatd.sock" ] && [ $i -lt 50 ]; do sleep 0.1; i=$((i + 1)); done
    seatenv=(SEATD_SOCK="$sd/seatd.sock")
  fi
  env "${seatenv[@]}" AXWL_DRM="$VKMS" AXWL_SHOT="$W/screen.ppm" AXWL_ONCE=1 AXWL_IDLE=30 AXWL_DEBUG=1 ASAN_OPTIONS=detect_leaks=1 \
    AXWL_INPUT="wait 40
move 600 400
type echo drm ok > $W/typed
key enter
wait 20
type exit
key enter" timeout 120 "$@" >"$W/srv.out" 2>"$W/srv.err" &
  local pid=$! i=0
  while [ ! -S "$W/sock" ] && [ $i -lt 100 ] && kill -0 "$pid" 2>/dev/null; do sleep 0.1; i=$((i + 1)); done
  # (the socket comes before the card: under ASan it takes a while longer to show)
  i=0
  while ! grep -q "showing on\|another program drives the card" "$W/srv.err" && [ $i -lt 100 ] \
        && kill -0 "$pid" 2>/dev/null; do sleep 0.1; i=$((i + 1)); done
  if ! grep -q "showing on" "$W/srv.err"; then
    wait "$pid"
    if grep -q "another program drives the card" "$W/srv.err"; then
      DRM_SKIP="$VKMS is driven by another program"
    else
      cat "$W/srv.err" | head -5; bad "$name: axwl did not show on $VKMS"
    fi
    [ -n "$spid" ] && { kill "$spid" 2>/dev/null; wait "$spid" 2>/dev/null; }
    return
  fi
  ( i=0; while [ ! -s "$W/typed" ] && [ $i -lt 600 ]; do sleep 0.1; i=$((i + 1)); done
    sleep 1.5; cp "$W/screen.ppm" "$W/drm.snap" 2>/dev/null ) &
  local snapper=$!
  WAYLAND_DISPLAY="$W/sock" XDG_RUNTIME_DIR="$W" timeout -s KILL 100 "$FOOT" -c /dev/null \
    -o colors-dark.background=123456 sh >"$W/cli.out" 2>&1
  local cst=$?
  wait "$snapper"
  wait "$pid"
  local sst=$?
  [ $cst -eq 0 ] || bad "$name: foot exit $cst"
  [ $sst -eq 0 ] || { head -20 "$W/srv.err"; bad "$name: server exit $sst"; }
  grep -q "ERROR: \(AddressSanitizer\|LeakSanitizer\)" "$W/srv.err" && { grep -A6 ERROR "$W/srv.err" | head -12; bad "$name: sanitizer"; }
  [ "$(cat "$W/typed" 2>/dev/null)" = "drm ok" ] || bad "$name: the line typed into foot"
  grep -q "one framebuffer" "$W/srv.err" && bad "$name: no page flips on $VKMS"
  # (the pointer moved over foot's terminal, which asks for the text shape: drawn by the card)
  grep -qx "axwl: cursor 9 (text)" "$W/srv.err" || bad "$name: foot's text cursor not shown"
  grep -q "the cursor plane refused" "$W/srv.err" && bad "$name: $(grep -m1 'the cursor plane refused' "$W/srv.err")"
  # (half size: foot's window from (16,16), two thirds of 1024x768; the background around it)
  local px
  px=$(pixels "$W/drm.snap" 150 150 123456 2 2 202020 500 370 202020 2>&1) \
    || bad "$name: the screen does not show foot's window in place: $px"
  [ -n "$spid" ] && { kill "$spid" 2>/dev/null; wait "$spid" 2>/dev/null; }
  return 0
}

# the keymap from libxkbcommon (Xkb.axi): with XKB_DEFAULT_LAYOUT=pt, AltGr+2 is `@` (AltGr is
# Mod5 there, not Alt) and Caps Lock locks the capitals — "a", AltGr+2, "b", Caps Lock, "a" read by
# foot's shell as `a@bA`. (The US table took AltGr for Alt and left Caps Lock alone.)
keymap() {
  local name=$1; shift
  rm -f "$W/sock" "$W/ev" "$W/typed"; mkfifo "$W/ev"
  XKB_DEFAULT_LAYOUT=pt AXWL_EVDEV="$W/ev" AXWL_ONCE=1 AXWL_IDLE=30 ASAN_OPTIONS=detect_leaks=1 \
    timeout 60 "$@" >"$W/srv.out" 2>"$W/srv.err" &
  local pid=$! i=0
  while [ ! -S "$W/sock" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  WAYLAND_DISPLAY="$W/sock" XDG_RUNTIME_DIR="$W" timeout -s KILL 60 "$FOOT" -c /dev/null \
    sh -c "read l; printf '%s' \"\$l\" > $W/typed" >"$W/cli.out" 2>&1 &
  local f=$!
  sleep 2
  timeout 20 python3 -I scripts/lib/evgen.py "$W/ev" key:30 chord:100,3 key:48 key:58 key:30 key:58 key:28
  wait $f
  wait $pid || { head -20 "$W/srv.err"; bad "$name: server exit"; }
  grep -q "ERROR: \(AddressSanitizer\|LeakSanitizer\)" "$W/srv.err" && { grep -A6 ERROR "$W/srv.err" | head -12; bad "$name: sanitizer"; }
  [ "$(cat "$W/typed" 2>/dev/null)" = "a@bA" ] || bad "$name: the line typed in the pt layout ($(od -c "$W/typed" 2>&1 | head -2 | tr '\n' ' '))"
}

# input devices plugged in (Hotplug.axi): uevents written to a FIFO in the kernel's format (the
# netlink socket is the kernel's alone to write) — an input event node added is asked of the
# seat (the private seatd, run as us, refuses it: its error answers the request), a USB device
# added and an input node removed are not; Ctrl+Alt+Backspace then stops axwl. Native builds:
# the interpreter's FFI cannot bind the socket, and leaves hotplug off.
hotplug() {
  local name=$1; shift
  local sd; sd=$(mktemp -d "$W/seatd.XXXX")
  (cd "$sd" && SEATD_VTBOUND=0 exec "$SEATD" -l info >"$sd/log" 2>&1) &
  local spid=$! i=0
  while [ ! -S "$sd/seatd.sock" ] && [ $i -lt 50 ]; do sleep 0.1; i=$((i + 1)); done
  rm -f "$W/sock" "$W/ev" "$W/uev"; mkfifo "$W/ev" "$W/uev"
  SEATD_SOCK="$sd/seatd.sock" AXWL_SEAT=1 AXWL_EVDEV="$W/ev" AXWL_UEVENTS="$W/uev" AXWL_DEBUG=1 \
    AXWL_IDLE=40 ASAN_OPTIONS=detect_leaks=1 timeout 60 "$@" >"$W/srv.out" 2>"$W/srv.err" &
  local pid=$!
  i=0; while ! grep -q "on seat0" "$W/srv.err" 2>/dev/null && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  sleep 0.5
  local before; before=$(grep -c "seatd: error" "$W/srv.err")
  # (one write, so axwl reads the three messages together; held open until axwl has read them)
  { printf '%s\0' add@/devices/virtual/input/input99/event0 ACTION=add DEVPATH=/devices/virtual/input/input99/event0 \
      SUBSYSTEM=input DEVNAME=input/event0 MAJOR=13 MINOR=64 SEQNUM=1 \
      add@/devices/pci0000:00/usb1/1-1 ACTION=add SUBSYSTEM=usb DEVNAME=bus/usb/001/009 SEQNUM=2 \
      remove@/devices/virtual/input/input98/event1 ACTION=remove SUBSYSTEM=input DEVNAME=input/event1 SEQNUM=3
    sleep 1; } >"$W/uev"
  i=0; while [ "$(grep -c "seatd: error" "$W/srv.err")" -le "$before" ] && [ $i -lt 50 ]; do sleep 0.1; i=$((i + 1)); done
  timeout 10 python3 -I scripts/lib/evgen.py "$W/ev" chord:29,56,14
  wait $pid || { head -20 "$W/srv.err"; bad "$name: server exit"; }
  [ "$(grep -c "plugged in" "$W/srv.err")" = 1 ] && grep -qF "axwl: /dev/input/event0 plugged in" "$W/srv.err" \
    || { grep "plugged in" "$W/srv.err"; bad "$name: the devices plugged in"; }
  [ "$(grep -c "seatd: error" "$W/srv.err")" -gt "$before" ] || bad "$name: seatd was not asked for the device"
  grep -qF "stopped (Ctrl+Alt+Backspace)" "$W/srv.err" || bad "$name: no stop"
  grep -q "ERROR: \(AddressSanitizer\|LeakSanitizer\)" "$W/srv.err" && { grep -A6 ERROR "$W/srv.err" | head -12; bad "$name: sanitizer"; }
  kill $spid 2>/dev/null; wait $spid 2>/dev/null
}

# PopupClient in the nested server: a red toplevel (placed at 16,16), a blue subsurface at
# (150,100) of it, a green popup with the grab its positioner puts at (35,35). The window shows
# all three in place; the pointer enters the popup and then the toplevel at their own
# coordinates; a click outside the popup dismisses it (popup_done) and reaches the client
# neither as a press nor as a release.
popups() {
  local name=$1; shift
  rm -f "$W/outer" "$W/sock" "$W/outer.ppm" "$W/popup.snap" "$W/pop.out"
  AXWL_SHOT=$W/outer.ppm AXWL_ONCE=1 AXWL_IDLE=30 AXWL_INPUT="wait 50
move 80 80
wait 5
move 30 140
wait 5
click
wait 30" timeout 120 "$W/axwl" "$W/outer" >"$W/outer.out" 2>"$W/outer.err" &
  local opid=$! i=0
  while [ ! -S "$W/outer" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  AXWL_HOST="$W/outer" AXWL_ONCE=1 AXWL_IDLE=30 ASAN_OPTIONS=detect_leaks=1 timeout 110 "$@" \
    >"$W/srv.out" 2>"$W/srv.err" &
  local pid=$!
  i=0
  while [ ! -S "$W/sock" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  ( i=0; while ! grep -q mapped "$W/pop.out" 2>/dev/null && [ $i -lt 600 ]; do sleep 0.1; i=$((i + 1)); done
    sleep 2; cp "$W/outer.ppm" "$W/popup.snap" 2>/dev/null ) &
  local snapper=$!
  timeout 100 "$W/popupclient" "$W/sock" >"$W/pop.out" 2>&1
  local cst=$?
  wait "$snapper"
  wait "$pid"
  local sst=$?
  wait "$opid"
  [ $cst -eq 0 ] || bad "$name: PopupClient exit $cst"
  [ $sst -eq 0 ] || { head -20 "$W/srv.err"; bad "$name: server exit $sst"; }
  grep -q "ERROR: \(AddressSanitizer\|LeakSanitizer\)" "$W/srv.err" && { grep -A6 ERROR "$W/srv.err" | head -12; bad "$name: sanitizer"; }
  local want_pop='popup at 35 35 80 60
mapped
enter 17 29 29
enter 12 14 124
popup done
bye'
  [ "$(cat "$W/pop.out")" = "$want_pop" ] || { cat "$W/pop.out"; bad "$name: PopupClient output"; }
  local px
  px=$(pixels "$W/popup.snap" 20 20 ff0000 60 60 00ff00 130 110 00ff00 132 112 ff0000 \
         170 120 0000ff 205 145 0000ff 210 150 ff0000 300 300 202020 2>&1) \
    || bad "$name: the window does not show the toplevel, popup and subsurface in place: $px"
}

# LayerClient in the nested server (zwlr_layer_shell_v1, an 800x600 screen): a grey background
# layer told 800x600, a green bar in the top layer told 800x30 (anchored top, left and right, a 30
# high exclusive zone), a blue 100x50 overlay at (100, 40), and a red toplevel placed below the
# bar's zone, at (16, 46). A click on the toplevel raises it, and the overlay stays on top of it;
# a click on the bar reaches it without taking the keyboard from the toplevel.
layers() {
  local name=$1; shift
  rm -f "$W/outer" "$W/sock" "$W/outer.ppm" "$W/layer.snap" "$W/lay.out"
  AXWL_SHOT=$W/outer.ppm AXWL_ONCE=1 AXWL_IDLE=30 AXWL_INPUT="wait 50
move 50 150
click
wait 20
move 400 10
click
wait 20" timeout 120 "$W/axwl" "$W/outer" >"$W/outer.out" 2>"$W/outer.err" &
  local opid=$! i=0
  while [ ! -S "$W/outer" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  AXWL_HOST="$W/outer" AXWL_ONCE=1 AXWL_IDLE=30 ASAN_OPTIONS=detect_leaks=1 timeout 110 "$@" \
    >"$W/srv.out" 2>"$W/srv.err" &
  local pid=$!
  i=0
  while [ ! -S "$W/sock" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  # the window as it is after the click on the toplevel
  ( i=0; while ! grep -q '^button 272 0' "$W/lay.out" 2>/dev/null && [ $i -lt 600 ]; do sleep 0.1; i=$((i + 1)); done
    sleep 1; cp "$W/outer.ppm" "$W/layer.snap" 2>/dev/null ) &
  local snapper=$!
  timeout 100 "$W/layerclient" "$W/sock" >"$W/lay.out" 2>&1
  local cst=$?
  wait "$snapper"
  wait "$pid"
  local sst=$?
  wait "$opid"
  [ $cst -eq 0 ] || bad "$name: LayerClient exit $cst"
  [ $sst -eq 0 ] || { head -20 "$W/srv.err"; bad "$name: server exit $sst"; }
  grep -q "ERROR: \(AddressSanitizer\|LeakSanitizer\)" "$W/srv.err" && { grep -A6 ERROR "$W/srv.err" | head -12; bad "$name: sanitizer"; }
  local want_lay='bg 800 600
bar 800 30
over 100 50
keyboard enter top
mapped
enter top 34 104
button 272 1
button 272 0
enter bar 400 10
button 272 1
button 272 0
bye'
  [ "$(cat "$W/lay.out")" = "$want_lay" ] || { cat "$W/lay.out"; bad "$name: LayerClient output"; }
  local px
  px=$(pixels "$W/layer.snap" 400 10 00ff00 400 29 00ff00 400 31 404040 400 400 404040 \
         20 44 404040 20 47 ff0000 50 150 ff0000 150 60 0000ff 150 95 ff0000 210 190 ff0000 2>&1) \
    || bad "$name: the window does not show the layers and the toplevel in place: $px"
}

# swaybg (a real layer shell client: a background layer on each wl_output, found by its name) in
# the nested server fills the window with its colour while it runs
wallpaper() {
  local name=$1; shift
  rm -f "$W/outer" "$W/sock" "$W/outer.ppm" "$W/bg.snap"
  AXWL_SHOT=$W/outer.ppm AXWL_ONCE=1 AXWL_IDLE=20 timeout 60 "$W/axwl" "$W/outer" >"$W/outer.out" 2>"$W/outer.err" &
  local opid=$! i=0
  while [ ! -S "$W/outer" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  AXWL_HOST="$W/outer" AXWL_ONCE=1 AXWL_IDLE=20 ASAN_OPTIONS=detect_leaks=1 timeout 50 "$@" \
    >"$W/srv.out" 2>"$W/srv.err" &
  local pid=$!
  i=0
  while [ ! -S "$W/sock" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  ( sleep 3; cp "$W/outer.ppm" "$W/bg.snap" 2>/dev/null ) &
  local snapper=$!
  WAYLAND_DISPLAY="$W/sock" XDG_RUNTIME_DIR="$W" timeout 5 "$SWAYBG" -c '#ff0000' >"$W/bg.out" 2>&1
  wait "$snapper"
  wait "$pid"
  local sst=$?
  wait "$opid"
  [ $sst -eq 0 ] || { head -20 "$W/srv.err"; bad "$name: server exit $sst"; }
  grep -q "ERROR: \(AddressSanitizer\|LeakSanitizer\)" "$W/srv.err" && { grep -A6 ERROR "$W/srv.err" | head -12; bad "$name: sanitizer"; }
  local px
  px=$(pixels "$W/bg.snap" 0 0 ff0000 400 300 ff0000 799 599 ff0000 2>&1) \
    || { tail -3 "$W/bg.out"; bad "$name: swaybg's colour does not fill the window: $px"; }
}

# LockClient in the nested server (ext_session_lock_v1, ext_idle_notifier_v1; an 800x600 screen):
# its red toplevel at (16, 16) has the keyboard; told idled after 1.5 s without input, it locks
# (a second lock refused) and shows a blue lock surface, which alone is seen and gets the keyboard
# and the first click (over where the toplevel is); it then unlocks, and the toplevel is shown
# again with the keyboard and gets the second click
locks() {
  local name=$1; shift
  rm -f "$W/outer" "$W/sock" "$W/outer.ppm" "$W/locked.snap" "$W/unlocked.snap" "$W/lock.out"
  AXWL_SHOT=$W/outer.ppm AXWL_ONCE=1 AXWL_IDLE=30 AXWL_INPUT="wait 80
move 50 50
click
wait 40
move 60 60
click
wait 20" timeout 120 "$W/axwl" "$W/outer" >"$W/outer.out" 2>"$W/outer.err" &
  local opid=$! i=0
  while [ ! -S "$W/outer" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  AXWL_HOST="$W/outer" AXWL_ONCE=1 AXWL_IDLE=30 ASAN_OPTIONS=detect_leaks=1 timeout 110 "$@" \
    >"$W/srv.out" 2>"$W/srv.err" &
  local pid=$!
  i=0
  while [ ! -S "$W/sock" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  # the window while locked, and once unlocked (the toplevel given the keyboard back)
  ( i=0; while ! grep -q '^lock shown' "$W/lock.out" 2>/dev/null && [ $i -lt 600 ]; do sleep 0.1; i=$((i + 1)); done
    sleep 1; cp "$W/outer.ppm" "$W/locked.snap" 2>/dev/null
    while ! sed -n '/^unlocking/,$p' "$W/lock.out" 2>/dev/null | grep -q '^keyboard enter top' && [ $i -lt 1200 ]; do
      sleep 0.1; i=$((i + 1)); done
    sleep 1; cp "$W/outer.ppm" "$W/unlocked.snap" 2>/dev/null ) &
  local snapper=$!
  timeout 100 "$W/lockclient" "$W/sock" >"$W/lock.out" 2>&1
  local cst=$?
  wait "$snapper"
  wait "$pid"
  local sst=$?
  wait "$opid"
  [ $cst -eq 0 ] || bad "$name: LockClient exit $cst"
  [ $sst -eq 0 ] || { head -20 "$W/srv.err"; bad "$name: server exit $sst"; }
  grep -q "ERROR: \(AddressSanitizer\|LeakSanitizer\)" "$W/srv.err" && { grep -A6 ERROR "$W/srv.err" | head -12; bad "$name: sanitizer"; }
  local want_lock='keyboard enter top
idled
locked
keyboard leave top
second refused
lock 800 600
keyboard enter lock
lock shown
enter lock 50 50
resumed
button 272 1
button 272 0
unlocking
keyboard enter top
idled
enter top 44 44
resumed
button 272 1
button 272 0
bye'
  [ "$(cat "$W/lock.out")" = "$want_lock" ] || { cat "$W/lock.out"; bad "$name: LockClient output"; }
  local px
  px=$(pixels "$W/locked.snap" 50 50 0000ff 20 20 0000ff 400 300 0000ff 799 599 0000ff 2>&1) \
    || bad "$name: the lock surface alone is not what the window shows: $px"
  px=$(pixels "$W/unlocked.snap" 50 50 ff0000 210 160 ff0000 400 300 202020 2>&1) \
    || bad "$name: the toplevel is not shown again once unlocked: $px"
}

# ActClient in the nested server (xdg_activation_v1; an 800x600 screen): red, then blue over it
# (red keeps the keyboard); a token nobody gave changes nothing; with one the server gave blue gets
# the keyboard, with a second red is raised over blue and gets it back; a used token does nothing
activations() {
  local name=$1; shift
  rm -f "$W/outer" "$W/sock" "$W/outer.ppm" "$W/act1.snap" "$W/act2.snap" "$W/act.out"
  AXWL_SHOT=$W/outer.ppm AXWL_ONCE=1 AXWL_IDLE=30 timeout 120 "$W/axwl" "$W/outer" >"$W/outer.out" 2>"$W/outer.err" &
  local opid=$! i=0
  while [ ! -S "$W/outer" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  AXWL_HOST="$W/outer" AXWL_ONCE=1 AXWL_IDLE=30 ASAN_OPTIONS=detect_leaks=1 timeout 110 "$@" \
    >"$W/srv.out" 2>"$W/srv.err" &
  local pid=$!
  i=0
  while [ ! -S "$W/sock" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  # the window before the activation (blue on top) and after it (red on top)
  ( i=0; while ! grep -q '^bogus ignored' "$W/act.out" 2>/dev/null && [ $i -lt 600 ]; do sleep 0.1; i=$((i + 1)); done
    sleep 2; cp "$W/outer.ppm" "$W/act1.snap" 2>/dev/null
    while ! grep -q '^used token ignored' "$W/act.out" 2>/dev/null && [ $i -lt 1200 ]; do sleep 0.1; i=$((i + 1)); done
    sleep 1; cp "$W/outer.ppm" "$W/act2.snap" 2>/dev/null ) &
  local snapper=$!
  timeout 100 "$W/actclient" "$W/sock" >"$W/act.out" 2>&1
  local cst=$?
  wait "$snapper"
  wait "$pid"
  local sst=$?
  wait "$opid"
  [ $cst -eq 0 ] || bad "$name: ActClient exit $cst"
  [ $sst -eq 0 ] || { head -20 "$W/srv.err"; bad "$name: server exit $sst"; }
  grep -q "ERROR: \(AddressSanitizer\|LeakSanitizer\)" "$W/srv.err" && { grep -A6 ERROR "$W/srv.err" | head -12; bad "$name: sanitizer"; }
  local want_act='keyboard enter red
bogus ignored
token axwl-0
keyboard leave red
keyboard enter blue
blue activated
token axwl-1
keyboard leave blue
keyboard enter red
red activated
used token ignored
bye'
  [ "$(cat "$W/act.out")" = "$want_act" ] || { cat "$W/act.out"; bad "$name: ActClient output"; }
  # red (16..215, 16..165) under blue (48..247, 48..197) before, over it after
  local px
  px=$(pixels "$W/act1.snap" 30 30 ff0000 100 100 0000ff 230 190 0000ff 2>&1) \
    || bad "$name: blue is not over red before the activations: $px"
  px=$(pixels "$W/act2.snap" 30 30 ff0000 100 100 ff0000 230 190 0000ff 2>&1) \
    || bad "$name: red is not raised over blue: $px"
}

# ViewClient in the nested server (wp_viewporter, wp_fractional_scale_v1; an 800x600 screen): told
# scale 1 (120ths); its 100x50 buffer (left half red, right half blue) at (16, 16) shown through a
# viewport: the blue half at 200x100, then the whole at 300x150, then (no viewport) at 100x50.
# The pointer moved over it, it asks for the text shape, then hides the pointer (wp_cursor_shape_v1,
# wl_pointer.set_cursor): the server passes both on to its host, the outer axwl, which shows them
views() {
  local name=$1; shift
  rm -f "$W/outer" "$W/sock" "$W/outer.ppm" "$W/v1.snap" "$W/v2.snap" "$W/v3.snap" "$W/view.out"
  AXWL_SHOT=$W/outer.ppm AXWL_ONCE=1 AXWL_IDLE=30 AXWL_DEBUG=1 AXWL_INPUT="wait 60
move 50 50
wait 20
move 60 60
wait 20" timeout 120 "$W/axwl" "$W/outer" >"$W/outer.out" 2>"$W/outer.err" &
  local opid=$! i=0
  while [ ! -S "$W/outer" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  AXWL_HOST="$W/outer" AXWL_ONCE=1 AXWL_IDLE=30 ASAN_OPTIONS=detect_leaks=1 timeout 110 "$@" \
    >"$W/srv.out" 2>"$W/srv.err" &
  local pid=$!
  i=0
  while [ ! -S "$W/sock" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  ( i=0
    for k in 1 2 3; do
      case $k in 1) pat='^blue half' ;; 2) pat='^whole' ;; *) pat='^own size' ;; esac
      while ! grep -q "$pat" "$W/view.out" 2>/dev/null && [ $i -lt 1200 ]; do sleep 0.1; i=$((i + 1)); done
      sleep 1; cp "$W/outer.ppm" "$W/v$k.snap" 2>/dev/null
    done ) &
  local snapper=$!
  timeout 100 "$W/viewclient" "$W/sock" >"$W/view.out" 2>&1
  local cst=$?
  wait "$snapper"
  wait "$pid"
  local sst=$?
  wait "$opid"
  [ $cst -eq 0 ] || bad "$name: ViewClient exit $cst"
  [ $sst -eq 0 ] || { head -20 "$W/srv.err"; bad "$name: server exit $sst"; }
  grep -q "ERROR: \(AddressSanitizer\|LeakSanitizer\)" "$W/srv.err" && { grep -A6 ERROR "$W/srv.err" | head -12; bad "$name: sanitizer"; }
  local want_view='scale 120
blue half at 200x100
text shape
pointer hidden
whole at 300x150
own size
bye'
  [ "$(cat "$W/view.out")" = "$want_view" ] || { cat "$W/view.out"; bad "$name: ViewClient output"; }
  local px
  px=$(pixels "$W/v1.snap" 20 20 0000ff 160 20 0000ff 210 110 0000ff 220 120 202020 2>&1) \
    || bad "$name: the blue half is not shown at 200x100: $px"
  px=$(pixels "$W/v2.snap" 20 20 ff0000 160 20 ff0000 170 20 0000ff 310 160 0000ff 320 170 202020 2>&1) \
    || bad "$name: the buffer is not shown at 300x150: $px"
  px=$(pixels "$W/v3.snap" 20 20 ff0000 70 20 0000ff 120 20 202020 2>&1) \
    || bad "$name: the buffer is not shown at its own size: $px"
  grep -qx "axwl: cursor 9 (text)" "$W/outer.err" && grep -qx "axwl: cursor 0 (hidden)" "$W/outer.err" \
    || { grep cursor "$W/outer.err"; bad "$name: the pointer's shape not passed on to the host"; }
}

# swaylock (a real session lock client) in the nested server over foot: the window shows its
# colour while it runs, foot hidden; killed, the session stays locked — foot not shown again
swaylocked() {
  local name=$1; shift
  rm -f "$W/outer" "$W/sock" "$W/outer.ppm" "$W/sl1.snap" "$W/sl2.snap" "$W/sl3.snap"
  AXWL_SHOT=$W/outer.ppm AXWL_ONCE=1 AXWL_IDLE=30 timeout 60 "$W/axwl" "$W/outer" >"$W/outer.out" 2>"$W/outer.err" &
  local opid=$! i=0
  while [ ! -S "$W/outer" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  AXWL_HOST="$W/outer" AXWL_ONCE=1 AXWL_IDLE=30 ASAN_OPTIONS=detect_leaks=1 timeout 50 "$@" \
    >"$W/srv.out" 2>"$W/srv.err" &
  local pid=$!
  i=0
  while [ ! -S "$W/sock" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  WAYLAND_DISPLAY="$W/sock" XDG_RUNTIME_DIR="$W" timeout 20 "$FOOT" -c /dev/null \
    -o colors-dark.background=123456 sh -c 'sleep 12' >"$W/foot.out" 2>&1 &
  local fpid=$!
  sleep 4; cp "$W/outer.ppm" "$W/sl1.snap" 2>/dev/null
  WAYLAND_DISPLAY="$W/sock" XDG_RUNTIME_DIR="$W" timeout 20 "$SWAYLOCK" -c ff0000 >"$W/sl.out" 2>&1 &
  local lpid=$!
  sleep 3; cp "$W/outer.ppm" "$W/sl2.snap" 2>/dev/null
  kill "$lpid" 2>/dev/null; wait "$lpid" 2>/dev/null
  sleep 2; cp "$W/outer.ppm" "$W/sl3.snap" 2>/dev/null
  wait "$fpid"
  wait "$pid"
  local sst=$?
  wait "$opid"
  [ $sst -eq 0 ] || { head -20 "$W/srv.err"; bad "$name: server exit $sst"; }
  grep -q "ERROR: \(AddressSanitizer\|LeakSanitizer\)" "$W/srv.err" && { grep -A6 ERROR "$W/srv.err" | head -12; bad "$name: sanitizer"; }
  local px
  px=$(pixels "$W/sl1.snap" 100 100 123456 2>&1) || bad "$name: foot is not shown before the lock: $px"
  px=$(pixels "$W/sl2.snap" 100 100 ff0000 700 500 ff0000 2>&1) \
    || { tail -3 "$W/sl.out"; bad "$name: swaylock's colour does not cover the window: $px"; }
  px=$(pixels "$W/sl3.snap" 100 100 202020 700 500 202020 2>&1) \
    || bad "$name: foot is seen again after swaylock was killed: $px"
}

# foot drawing its own decorations (AXWL_CSD: no decoration manager): its title bar and borders
# are subsurfaces of its window, which is placed by its window geometry — the title bar whole
# inside the host window, the terminal below it; foot still gets the keys
decorations() {
  local name=$1; shift
  rm -f "$W/outer" "$W/sock" "$W/outer.ppm" "$W/csd.snap" "$W/typed"
  AXWL_SHOT=$W/outer.ppm AXWL_ONCE=1 AXWL_IDLE=30 AXWL_INPUT="wait 40
type echo csd ok > $W/typed
key enter
wait 20
type exit
key enter" timeout 120 "$W/axwl" "$W/outer" >"$W/outer.out" 2>"$W/outer.err" &
  local opid=$! i=0
  while [ ! -S "$W/outer" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  AXWL_CSD=1 AXWL_HOST="$W/outer" AXWL_ONCE=1 AXWL_IDLE=30 ASAN_OPTIONS=detect_leaks=1 \
    timeout 110 "$@" >"$W/srv.out" 2>"$W/srv.err" &
  local pid=$!
  i=0
  while [ ! -S "$W/sock" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  ( i=0; while [ ! -s "$W/typed" ] && [ $i -lt 600 ]; do sleep 0.1; i=$((i + 1)); done
    sleep 1.5; cp "$W/outer.ppm" "$W/csd.snap" 2>/dev/null ) &
  local snapper=$!
  WAYLAND_DISPLAY="$W/sock" XDG_RUNTIME_DIR="$W" timeout -s KILL 100 "$FOOT" -c /dev/null \
    -o colors-dark.background=123456 sh >"$W/cli.out" 2>&1
  local cst=$?
  wait "$snapper"
  wait "$pid"
  local sst=$?
  wait "$opid"
  [ $cst -eq 0 ] || bad "$name: foot exit $cst"
  [ $sst -eq 0 ] || { head -20 "$W/srv.err"; bad "$name: server exit $sst"; }
  grep -q "ERROR: \(AddressSanitizer\|LeakSanitizer\)" "$W/srv.err" && { grep -A6 ERROR "$W/srv.err" | head -12; bad "$name: sanitizer"; }
  [ "$(cat "$W/typed" 2>/dev/null)" = "csd ok" ] || bad "$name: the line typed into foot"
  # the top left of the window geometry is the title bar's (not the background), the terminal
  # (foot's 123456) starts lower down
  python3 -I - "$W/csd.snap" <<'PY' || bad "$name: foot's title bar is not shown whole above its terminal"
import sys
t = open(sys.argv[1]).read().split()
w = int(t[1]); px = t[4:]
def at(x, y):
    i = 3 * (y * w + x)
    return "%02x%02x%02x" % tuple(int(v) for v in px[i:i + 3])
col = [at(300, y) for y in range(0, 120)]
first = next((y for y, c in enumerate(col) if c == "123456"), None)
bar = {c for c in col[17:first or 17]} - {"202020", "123456"}
sys.exit(0 if first and first > 30 and col[10] == "202020" and bar else 1)
PY
}

# evdev: foot driven by kernel-format input events (scripts/lib/evgen.py writing them into a FIFO
# axwl reads as an input device, AXWL_EVDEV): a line typed, xterm mouse reports turned on, the
# mouse moved by relative motion and clicked
evdev() {
  local name=$1; shift
  rm -f "$W/sock" "$W/ev" "$W/typed" "$W/mouse"; mkfifo "$W/ev"
  AXWL_EVDEV="$W/ev" AXWL_ONCE=1 AXWL_IDLE=30 ASAN_OPTIONS=detect_leaks=1 timeout 60 "$@" \
    >"$W/srv.out" 2>"$W/srv.err" &
  local pid=$! i=0
  while [ ! -S "$W/sock" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  WAYLAND_DISPLAY="$W/sock" XDG_RUNTIME_DIR="$W" timeout -s KILL 60 "$FOOT" -c /dev/null sh \
    >"$W/cli.out" 2>&1 &
  local f=$!
  sleep 2
  timeout 20 python3 -I scripts/lib/evgen.py "$W/ev" "type:echo 'evdev OK ~|' > $W/typed" key:28 \
    "type:$mouse_cmd" key:28 sleep:1 rel:100,50 btn:272
  wait $f
  wait $pid || { head -20 "$W/srv.err"; bad "$name: server exit"; }
  grep -q "ERROR: \(AddressSanitizer\|LeakSanitizer\)" "$W/srv.err" && { grep -A6 ERROR "$W/srv.err" | head -12; bad "$name: sanitizer"; }
  [ "$(cat "$W/typed" 2>/dev/null)" = "evdev OK ~|" ] || bad "$name: the typed line ($(cat "$W/typed" 2>&1))"
  [ "$(awk '{print $1, $2, $3, $4}' "$W/mouse" 2>/dev/null)" = "27 91 77 32" ] \
    || bad "$name: the mouse report ($(cat "$W/mouse" 2>&1))"
}

# touchpad: absolute single-touch events (a FIFO, whose resolution is unknown: 10 units per mm)
# move the pointer into foot's window with one finger; a tap is the left button (press, release),
# a two-finger tap the right one, two fingers moving down scroll down (xterm reports: 32, 35, 34,
# 35, then 97)
touchpad() {
  local name=$1; shift
  rm -f "$W/sock" "$W/ev" "$W/mouse"; mkfifo "$W/ev"
  AXWL_EVDEV="$W/ev" AXWL_ONCE=1 AXWL_IDLE=30 ASAN_OPTIONS=detect_leaks=1 timeout 60 "$@" \
    >"$W/srv.out" 2>"$W/srv.err" &
  local pid=$! i=0
  while [ ! -S "$W/sock" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  local cmd="printf '\\033[?1000h'; stty raw -echo; dd bs=6 count=5 2>/dev/null | od -An -tu1 > $W/mouse; stty sane; exit"
  WAYLAND_DISPLAY="$W/sock" XDG_RUNTIME_DIR="$W" timeout -s KILL 60 "$FOOT" -c /dev/null sh \
    >"$W/cli.out" 2>&1 &
  local f=$!
  sleep 2
  # (the generator may outlive foot's last read: its broken pipe is expected)
  timeout 30 python3 -I scripts/lib/evgen.py "$W/ev" "type:$cmd" key:28 sleep:1 swipe:1,100,100,10,5,20 \
    sleep:0.3 tap:1 sleep:0.3 tap:2 sleep:0.3 swipe:2,500,500,0,30,20 sleep:2 2>/dev/null
  wait $f
  wait $pid || { head -20 "$W/srv.err"; bad "$name: server exit"; }
  grep -q "ERROR: \(AddressSanitizer\|LeakSanitizer\)" "$W/srv.err" && { grep -A6 ERROR "$W/srv.err" | head -12; bad "$name: sanitizer"; }
  [ "$(awk '{for (i = 4; i <= NF; i += 6) printf "%s ", $i}' RS= "$W/mouse" 2>/dev/null)" = "32 35 34 35 97 " ] \
    || bad "$name: the touchpad's reports ($(cat "$W/mouse" 2>&1))"
}

# seat-switch: axwl headless on the private seatd (AXWL_SEAT=1); Ctrl+Alt+F2 (from the FIFO) hands
# the seat to a waiting SeatTest session, which leaves; axwl has the seat back and stops on
# Ctrl+Alt+Backspace
seat_switch() {
  local name=$1; shift
  local sd; sd=$(mktemp -d "$W/seatd.XXXX")
  (cd "$sd" && SEATD_VTBOUND=0 exec "$SEATD" -l info >"$sd/log" 2>&1) &
  local spid=$! i=0
  while [ ! -S "$sd/seatd.sock" ] && [ $i -lt 50 ]; do sleep 0.1; i=$((i + 1)); done
  rm -f "$W/sock" "$W/ev"; mkfifo "$W/ev"
  SEATD_SOCK="$sd/seatd.sock" AXWL_SEAT=1 AXWL_EVDEV="$W/ev" AXWL_IDLE=40 ASAN_OPTIONS=detect_leaks=1 \
    timeout 60 "$@" >"$W/srv.out" 2>"$W/srv.err" &
  local pid=$!
  i=0; while ! grep -q "on seat0" "$W/srv.err" 2>/dev/null && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  SEATD_SOCK="$sd/seatd.sock" timeout 30 "$W/seattest" second >"$sd/second" 2>&1 &
  local t=$!
  sleep 0.5
  timeout 10 python3 -I scripts/lib/evgen.py "$W/ev" chord:29,56,60
  wait $t
  [ "$(cat "$sd/second")" = "$want_seat_second" ] || { head "$sd/second"; bad "$name: the other session"; }
  i=0; while ! grep -q "the seat is back" "$W/srv.err" && [ $i -lt 50 ]; do sleep 0.1; i=$((i + 1)); done
  timeout 10 python3 -I scripts/lib/evgen.py "$W/ev" chord:29,56,14
  wait $pid || { head -20 "$W/srv.err"; bad "$name: server exit"; }
  for l in "the seat went to another session" "the seat is back" "stopped (Ctrl+Alt+Backspace)"; do
    grep -qF "axwl: $l" "$W/srv.err" || { head -20 "$W/srv.err"; bad "$name: no \"$l\""; }
  done
  grep -q "ERROR: \(AddressSanitizer\|LeakSanitizer\)" "$W/srv.err" && { grep -A6 ERROR "$W/srv.err" | head -12; bad "$name: sanitizer"; }
  kill $spid 2>/dev/null; wait $spid 2>/dev/null
}

# the clipboard, with wl-clipboard's wl-copy and wl-paste as the clients: a copy pasted; a second
# copy replaces it (the first wl-copy is told its source is cancelled, and exits); the second
# copier gone, nothing is copied; the primary selection copied and pasted beside it. wl-copy and wl-paste each map a small surface to take the
# keyboard focus; a client without it (ClipClient) may not set the selection and is not offered it
WLCOPY=$(command -v wl-copy || true)
WLPASTE=$(command -v wl-paste || true)
clipboard() {
  local name=$1; shift
  rm -f "$W/sock" "$W/srv.err"
  AXWL_DEBUG=1 AXWL_IDLE=3 ASAN_OPTIONS=detect_leaks=1 timeout 120 "$@" >"$W/srv.out" 2>"$W/srv.err" &
  local pid=$! i=0
  while [ ! -S "$W/sock" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  local wl=(env WAYLAND_DISPLAY="$W/sock" XDG_RUNTIME_DIR="$W")
  # what wl-paste gets, asked until it is $1 (at most 15 s)
  pasted() {
    local out="" k=0
    while [ $k -lt 30 ]; do
      out=$("${wl[@]}" timeout 10 "$WLPASTE" -n ${2:-} 2>&1)
      [ "$out" = "$1" ] && break
      sleep 0.5; k=$((k + 1))
    done
    printf '%s' "$out"
  }
  "${wl[@]}" timeout 60 "$WLCOPY" --foreground "first copy" >/dev/null 2>&1 &
  local c1=$!
  local p1; p1=$(pasted "first copy")
  [ "$p1" = "first copy" ] || bad "$name: pasted \"$p1\", not the first copy"
  # ClipClient has no surface, so never the keyboard focus: its own selection is refused, and it
  # is offered neither the second copy nor the primary one
  "${wl[@]}" timeout 30 "$W/clipclient" "$W/sock" 8 >"$W/cc.out" 2>&1 &
  local cc=$!
  sleep 0.5
  "${wl[@]}" timeout 60 "$WLCOPY" --foreground "second copy" >/dev/null 2>&1 &
  local c2=$!
  local p2; p2=$(pasted "second copy")
  [ "$p2" = "second copy" ] || bad "$name: pasted \"$p2\", not the second copy"
  # the primary selection (zwp_primary_selection) is a second one, apart from the clipboard
  "${wl[@]}" timeout 60 "$WLCOPY" --primary --foreground "primary text" >/dev/null 2>&1 &
  local c3=$!
  local p4; p4=$(pasted "primary text" --primary)
  [ "$p4" = "primary text" ] || bad "$name: pasted \"$p4\" from the primary selection"
  local p5; p5=$(pasted "second copy")
  [ "$p5" = "second copy" ] || bad "$name: the primary copy changed the clipboard to \"$p5\""
  kill $c3 2>/dev/null; wait $c3 2>/dev/null
  wait $cc
  [ "$(cat "$W/cc.out")" = "$(printf 'source refused\noffers 0\nselections 0\nprimary offers 0\nkeyboard enters 0\nbye')" ] \
    || { cat "$W/cc.out"; bad "$name: a client without the keyboard focus (ClipClient)"; }
  i=0
  while kill -0 $c1 2>/dev/null && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  if kill -0 $c1 2>/dev/null; then bad "$name: the first wl-copy was not told it was replaced"; kill $c1; fi
  wait $c1 2>/dev/null
  kill $c2 2>/dev/null; wait $c2 2>/dev/null
  local p3; p3=$(pasted "Nothing is copied")
  [ "$p3" = "Nothing is copied" ] || bad "$name: with its copier gone, pasted \"$p3\""
  wait "$pid"
  local sst=$?
  [ $sst -eq 0 ] || { head -20 "$W/srv.err"; bad "$name: server exit $sst"; }
  grep -q "ERROR: \(AddressSanitizer\|LeakSanitizer\)" "$W/srv.err" && { grep -A6 ERROR "$W/srv.err" | head -12; bad "$name: sanitizer"; }
}

# drag and drop: DragClient's source window at (16, 16), its target's at (48, 48) on top; the evdev
# pointer pressed on the source only (20, 20), carried to the target only (240, 190) and let go
# there ($2 "drop": the text dropped, the drag finished), or carried on over nothing ("cancel":
# the target left, the source told none is taken and cancelled)
dnd() {
  local name=$1 how=$2; shift 2
  rm -f "$W/sock" "$W/ev"; mkfifo "$W/ev"
  AXWL_EVDEV="$W/ev" AXWL_IDLE=8 ASAN_OPTIONS=detect_leaks=1 timeout 120 "$@" >"$W/srv.out" 2>"$W/srv.err" &
  local pid=$! i=0
  while [ ! -S "$W/sock" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  timeout 60 "$W/dragclient" "$W/sock" source "dragged words" >"$W/src.out" 2>&1 &
  local sp=$!
  sleep 1
  timeout 60 "$W/dragclient" "$W/sock" target 6 >"$W/tgt.out" 2>&1 &
  local tp=$!
  sleep 1
  local more=()
  [ "$how" = cancel ] && more=(sleep:0.2 rel:300,300)
  timeout 20 python3 -I scripts/lib/evgen.py "$W/ev" rel:-5000,-5000 rel:20,20 sleep:0.3 down:272 sleep:0.3 \
    rel:100,80 sleep:0.2 rel:120,90 "${more[@]}" sleep:0.3 up:272 sleep:0.5
  wait $sp; wait $tp
  wait "$pid"
  local sst=$?
  [ $sst -eq 0 ] || { head -20 "$W/srv.err"; bad "$name: server exit $sst"; }
  grep -q "ERROR: \(AddressSanitizer\|LeakSanitizer\)" "$W/srv.err" && { grep -A6 ERROR "$W/srv.err" | head -12; bad "$name: sanitizer"; }
  local want_src want_tgt
  if [ "$how" = drop ]; then
    want_src=$(printf 'mapped\npressed\ntarget text/plain;charset=utf-8\naction 1\ndrop performed\nsent text/plain;charset=utf-8\nfinished\nbye')
    want_tgt=$(printf 'mapped\noffer text/plain;charset=utf-8\nenter\naction 1\ndropped: dragged words\nbye')
  else
    want_src=$(printf 'mapped\npressed\ntarget text/plain;charset=utf-8\naction 1\ntarget none\ncancelled\nbye')
    want_tgt=$(printf 'mapped\noffer text/plain;charset=utf-8\nenter\naction 1\nleave\ntimed out\nnothing happened')
  fi
  [ "$(cat "$W/src.out")" = "$want_src" ] || { cat "$W/src.out"; bad "$name: the drag's source"; }
  [ "$(cat "$W/tgt.out")" = "$want_tgt" ] || { cat "$W/tgt.out"; bad "$name: the drag's target"; }
}

# the same drag nested in another axwl (whose script moves the pointer, in the nested window's
# coordinates), the source giving a 16x16 green icon attached at -8, -8 (centred on the pointer,
# as GTK does): while the drag is over the target, the nested window shows the icon centred on the
# pointer (230, 180): from 222, 172, on top of the target. (The source is raised by the press: the
# target's part it does not cover is 217–247 across, 167–197 down.)
dnd_icon() {
  local name=$1; shift
  rm -f "$W/outer" "$W/sock" "$W/outer.ppm" "$W/during.ppm"
  AXWL_ONCE=1 AXWL_IDLE=20 AXWL_SHOT="$W/outer.ppm" AXWL_INPUT="wait 100
move 40 40
wait 5
down
wait 10
move 120 120
wait 5
move 230 180
wait 40
up
wait 20" timeout 120 "$W/axwl" "$W/outer" >"$W/outer.out" 2>"$W/outer.err" &
  local opid=$! i=0
  while [ ! -S "$W/outer" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  AXWL_HOST="$W/outer" AXWL_ONCE=1 AXWL_IDLE=20 ASAN_OPTIONS=detect_leaks=1 timeout 110 "$@" \
    >"$W/srv.out" 2>"$W/srv.err" &
  local pid=$!
  i=0
  while [ ! -S "$W/sock" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done
  timeout 90 "$W/dragclient" "$W/sock" source "dragged words" icon >"$W/src.out" 2>&1 &
  local sp=$!
  sleep 1
  timeout 90 "$W/dragclient" "$W/sock" target 60 >"$W/tgt.out" 2>&1 &
  local tp=$!
  # the window as it is once the target has taken the type (the drag over it)
  i=0
  while ! grep -q '^target text' "$W/src.out" 2>/dev/null && [ $i -lt 600 ]; do sleep 0.1; i=$((i + 1)); done
  sleep 0.7
  cp "$W/outer.ppm" "$W/during.ppm" 2>/dev/null
  wait $sp; wait $tp
  wait "$pid"
  local sst=$?
  wait "$opid"
  [ $sst -eq 0 ] || { head -20 "$W/srv.err"; bad "$name: server exit $sst"; }
  grep -q "ERROR: \(AddressSanitizer\|LeakSanitizer\)" "$W/srv.err" && { grep -A6 ERROR "$W/srv.err" | head -12; bad "$name: sanitizer"; }
  grep -q '^dropped: dragged words$' "$W/tgt.out" || { cat "$W/tgt.out"; bad "$name: not dropped"; }
  { [ -s "$W/during.ppm" ] && python3 -I - "$W/during.ppm"; } <<'PY' || bad "$name: the icon not drawn at the pointer"
import sys
t = open(sys.argv[1]).read().split()
w, h = int(t[1]), int(t[2])
px = list(map(int, t[4:]))
green = [(i % w, i // w) for i in range(w * h) if px[3 * i:3 * i + 3] == [0, 255, 0]]
want = [(x, y) for y in range(172, 188) for x in range(222, 238)]
sys.exit(0 if sorted(green) == sorted(want) else 1)
PY
}

servers=("interp" "cranelift" "release")
if [ $asan -eq 1 ]; then servers+=("asan")
elif command -v clang >/dev/null 2>&1; then bad "the ASan build of axwl failed (axion-rt/target/release/libaxion_rt.a stale?)"
else echo "(no clang: ASan run skipped)"; fi
[ -n "$WI" ] || echo "(no wayland-info: that check is skipped)"
[ -n "$FOOT" ] || echo "(no foot: that check is skipped)"
[ -n "$SWAYBG" ] || echo "(no swaybg: that check is skipped)"
[ -n "$SWAYLOCK" ] && [ -n "$FOOT" ] || echo "(no swaylock or foot: the swaylock check is skipped)"
[ -n "$WLCOPY" ] && [ -n "$WLPASTE" ] || echo "(no wl-copy/wl-paste: the clipboard check is skipped)"
for s in "${servers[@]}"; do
  case $s in
    interp) run=(env LD_LIBRARY_PATH="$DRMLIB:$XKBLIB" "$AXIONC" "$D/axwl.axi" -- "$W/sock") ;;
    cranelift) run=(env LD_LIBRARY_PATH="$DRMLIB:$XKBLIB" "$AXIONC" --backend cranelift "$D/axwl.axi" -- "$W/sock") ;;
    release) run=("$W/axwl" "$W/sock") ;;
    asan) run=("$W/axwl-asan" "$W/sock") ;;
  esac
  serve shm "$s ShmClient" "${run[@]}"
  [ -n "$WI" ] && serve wi "$s wayland-info" "${run[@]}"
  if [ -n "$FOOT" ]; then
    if [ "$s" = release ]; then AXWL_SHOT="$W/shot.ppm" serve foot "$s foot" "${run[@]}"
    else serve foot "$s foot" "${run[@]}"; fi
    AXWL_INPUT="$input_script" serve input "$s input" "${run[@]}"
    nested "$s nested" "${run[@]}"
    case $s in release | asan) windows "$s windows" "${run[@]}"; decorations "$s decorations" "${run[@]}"
                               dnd_icon "$s drag icon" "${run[@]}"
                               drm "$s drm" "${run[@]}" ;; esac
  fi
  [ -n "$FOOT" ] && evdev "$s evdev" "${run[@]}"
  [ -n "$FOOT" ] && touchpad "$s touchpad" "${run[@]}"
  [ -n "$FOOT" ] && keymap "$s keymap" "${run[@]}"
  [ -x "$SEATD" ] && [ -x "$W/seattest" ] && seat_switch "$s seat switch" "${run[@]}"
  [ -x "$SEATD" ] && [ "$s" != interp ] && hotplug "$s hotplug" "${run[@]}"
  popups "$s popups" "${run[@]}"
  layers "$s layers" "${run[@]}"
  [ -n "$SWAYBG" ] && wallpaper "$s swaybg" "${run[@]}"
  locks "$s session lock" "${run[@]}"
  activations "$s activation" "${run[@]}"
  views "$s viewport" "${run[@]}"
  [ -n "$SWAYLOCK" ] && [ -n "$FOOT" ] && swaylocked "$s swaylock" "${run[@]}"
  [ -n "$WLCOPY" ] && [ -n "$WLPASTE" ] && clipboard "$s clipboard" "${run[@]}"
  dnd "$s drag and drop" drop "${run[@]}"
  dnd "$s cancelled drag" cancel "${run[@]}"
done

[ -n "$SEAT_SKIP" ] && echo "(seat skipped: $SEAT_SKIP)"
[ -n "$DRM_SKIP" ] && echo "(DRM skipped: $DRM_SKIP)"
if [ $fail -eq 0 ]; then
  echo "OK: axwl — wire format, the seat (seatd), shm pools, the registry, foot's window, its input, the nested window and several windows in it (moved, resized), popups and subsurfaces (PopupClient, foot's own decorations), layer surfaces (LayerClient, swaybg), the session lock and idle notifications (LockClient, swaylock), evdev input (keys, mouse, touchpad, a pt keymap), devices plugged in, the seat handed over and the clipboard and the primary selection (wl-copy, wl-paste, only with the focus), drag and drop (dropped, cancelled, nested with its icon drawn), activation (ActClient), viewports and fractional scale (ViewClient), the pointer's shape (passed to the host; foot's text cursor on the vkms card) on ${#servers[@]} server builds"
else
  echo "axwl-test FAILED"
  exit 1
fi
