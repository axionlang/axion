#!/usr/bin/env bash
# Gate for examples/axrwl (the window manager written in Axion on a Smithay core): builds the core
# with Nix, then runs the window manager HEADLESS on a 1280x720 output with real terminals (foot),
# on cranelift and --release. In test mode it waits for its N terminals, runs AXRWL_SCRIPT (actions
# such as `layout=3`, `view=2`, `zoom`; `report` prints the layout, the viewed tags and each window
# as `id x y w h`, `*` focused, `F` floating, `U` fullscreen, `id -` hidden), closes the focused
# window and prints once more. The expected outputs below were checked by hand against rwl's
# layout arithmetic (src/features/layout) and dwl's tag rules. Then the busiest case once more
# under ASan/LSan. Skips when Nix or foot is missing; stops only the terminals it started.
#
#   AXION_CLANG=clang ./scripts/axrwl-test.sh
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/toolchain.sh"   # cargo on PATH (nix) if missing
cd "$(dirname "$0")/.."
AXIONC="${AXIONC:-axionc/target/release/axionc}"
CLANG="${AXION_CLANG:-clang}"
command -v nix >/dev/null || { echo "SKIP: nix not found (builds the Smithay core)"; exit 0; }
command -v foot >/dev/null || { echo "SKIP: foot not found (the test terminal)"; exit 0; }
[ -x "$AXIONC" ] || (cd axionc && cargo build -q --release) || { echo "build failed"; exit 2; }
W="$(mktemp -d)"
stop_terms() {
  for p in $(pgrep -x foot 2>/dev/null); do
    d=$(tr '\0' '\n' < "/proc/$p/environ" 2>/dev/null | grep '^AXRWL_TEST_RUN=' || true)
    [ "$d" = "AXRWL_TEST_RUN=$$" ] && kill -9 "$p" 2>/dev/null
  done
}
trap 'stop_terms; rm -rf "$W"' EXIT
if ! (cd examples/axrwl/core && nix build -o "$W/core" 2>"$W/nix.err"); then
  echo "FAIL: the core did not build"; tail -5 "$W/nix.err"; exit 1
fi
LIB="$W/core/lib"

# ── the cases: name | terminals | gaps border (- -: unset) | script | config | one more
# environment variable, then the expected output; without a config, AXRWL_CONFIG=none (the
# built-in keys and settings, not the user's ~/.config/axrwl/config.lua) ─────────────────────────
LAYOUTS="report layout=1 report layout=2 report layout=3 report layout=4 report layout=5 report layout=6 report"
cases=(
  "one|1|0 0|report"
  "layouts|3|0 0|$LAYOUTS"
  "tags|3|0 0|layout=0 nmaster=1 report nmaster=-1 mfact=10 report focus=1 zoom report tag=2 report view=2 report viewprev report toggleview=2 report wait=20 float wait=20 report full report"
  "busy|3|0 0|focus=-1 report occ=1 report tag=4 report occ=-1 report occ=1 report toggletag=1 report view=-1 report cycle report"
  "gaps|3|10 2|report layout=6 report"
  "mouse|3|0 2|report hover=1 grab=1 drag=40 release report grab=3 drag=-100 release report hover=2 report"
  "cols|3|0 2|layout=2 report hover=3 grab=3 drag=128 release report hover=2 grab=3 drag=-1000 release report"
  "five|5|0 0|report"
  "config|3|- -|report key=1 report key=3 report key=4 report key=2 report key=5 report view=4 report|examples/axrwl/test-config.lua"
  "monitors|3|0 0|report tagmon=1 report focusmon=1 report view=2 report focusmon=-1 report layout=1 tagmon=-1 report||AXRWL_HEADLESS_OUTPUTS=2"
  "scratch|2|- -|wait=10 report press=6400115 wait=10 report press=6400115 wait=10 report press=6400121 wait=10 report press=6400104 wait=10 report press=6400121 wait=10 report press=6400116 wait=10 report press=6400114 wait=10 report press=6400120 press=6400121 wait=10 report press=6400120 press=6400121 wait=10 report|examples/axrwl/test-config2.lua|AXRWL_TEST_EXTRA=foot -a scratchterm"
  "overview|3|0 0|tag=2 report overviewall ovkey=100 events report overviewall ovkey=65307 events report||"
  "warp|2|0 0|report pointer||"
  "nowarp|2|0 0|report pointer locks|examples/axrwl/test-config7.lua|"
  "ovkeys|3|0 0|report overviewall ovkey=97 ovkey=65288 ovkey=120 ovkey=98 ovkey=97 events report overviewall ovkey=65363 ovkey=65363 ovkey=65363 ovkey=65363 ovkey=65293 events report overviewall ovkey=97 ovkey=65293 ovkey=65307 events report overviewall ovkey=98 ovkey=65293 events report|examples/axrwl/test-config6.lua|"
  "modtap|3|0 0|tag=2 report tap=64 events ovkey=100 events report view=1 tap=65 events ovkey=115 events report|examples/axrwl/test-config3.lua|"
  "rules|3|0 0|report tagmon=1 report focusmon=1 report|examples/axrwl/test-config4.lua|AXRWL_HEADLESS_OUTPUTS=2"
  "hooks|3|0 0|wait=20 report key=1 events report|examples/axrwl/test-config5.lua|"
  "lock|3|0 0|report lock locked report lockkey=120 lockkey=65293 wait=30 locked lockkey=112 lockkey=119 lockkey=65293 wait=30 locked report||AXRWL_LOCK_TEST=pw"
)
expect_one='[]= tags 1
1 0 0 1280 720 *
--
[]= tags 1
--'
expect_layouts='[]= tags 1
3 0 0 704 720 *
2 704 0 576 360
1 704 360 576 360
--
[M] tags 1
3 0 0 1278 718 *
2 0 0 1278 718
1 0 0 1278 718
--
|| tags 1
3 0 0 427 720 *
2 427 0 427 720
1 854 0 426 720
--
>>> tags 1
3 0 0 704 720 *
2 704 0 704 720
1 1408 0 704 720
--
[@] tags 1
3 0 0 704 720 *
2 704 0 576 360
1 704 360 576 360
--
(B) tags 1
3 0 0 1280 396 *
2 0 396 640 324
1 640 396 640 324
--
|-| tags 1
3 288 0 704 720 *
2 992 0 288 720
1 0 0 288 720
--
|-| tags 1
2 0 0 704 720 *
1 704 0 576 720
--'
# (a tiled window floated keeps the size it had, centred, as rwl: sent no size, foot keeps its own —
# so the terminals are left to settle before the float)
expect_tags='[]= tags 1
3 0 0 704 360 *
2 0 360 704 360
1 704 0 576 720
--
[]= tags 1
3 0 0 832 720 *
2 832 0 448 360
1 832 360 448 360
--
[]= tags 1
2 0 0 832 720 *
3 832 0 448 360
1 832 360 448 360
--
[]= tags 1
2 -
3 0 0 832 720 *
1 832 0 448 720
--
[]= tags 2
2 0 0 1280 720 *
3 -
1 -
--
[]= tags 1
2 -
3 0 0 832 720 *
1 832 0 448 720
--
[]= tags 3
2 0 0 832 720
3 832 0 448 360 *
1 832 360 448 360
--
[]= tags 3
2 0 0 832 720
3 416 180 448 360 * F
1 832 0 448 720
--
[]= tags 3
2 0 0 832 720
3 0 0 1280 720 * F U
1 832 0 448 720
--
[]= tags 3
2 0 0 832 720 *
1 832 0 448 720
--'
expect_busy='[]= tags 1
3 0 0 704 720
2 704 0 576 360
1 704 360 576 360 *
--
[]= tags 1
3 0 0 704 720
2 704 0 576 360
1 704 360 576 360 *
--
[]= tags 1
3 0 0 704 720 *
2 704 0 576 720
1 -
--
[]= tags 4
3 -
2 -
1 0 0 1280 720 *
--
[]= tags 1
3 0 0 704 720 *
2 704 0 576 720
1 -
--
[]= tags 1
3 0 0 704 720 *
2 704 0 576 720
1 -
--
[]= tags 511
3 0 0 704 720 *
2 704 0 576 360
1 704 360 576 360
--
[M] tags 511
3 0 0 1278 718 *
2 0 0 1278 718
1 0 0 1278 718
--
[M] tags 511
2 0 0 1278 718
1 0 0 1278 718 *
--'
expect_gaps='[]= tags 1
3 12 12 684 696 * b2
2 710 12 558 341 b2
1 710 367 558 341 b2
--
|-| tags 1
3 301 12 678 696 * b2
2 993 12 275 696 b2
1 12 12 275 696 b2
--
|-| tags 1
2 12 12 684 696 * b2
1 710 12 558 696 b2
--'
# the mouse (2px borders), as rwl's grabs: window 1 hovered (focused), moved by 40,40 with Mod +
# left button (it floats while the button is held, and goes back to the layout when let go),
# Mod + right button dragged 100 pixels left on it (tiled: the master area narrows, 55% → 48%),
# window 2 hovered; after it closes the focus goes back to window 1 (dwl's focus stack)
expect_mouse='[]= tags 1
3 2 2 700 716 * b2
2 706 2 572 356 b2
1 706 362 572 356 b2
--
[]= tags 1
3 2 2 700 716 b2
2 706 2 572 356 b2
1 706 362 572 356 * b2
--
[]= tags 1
3 2 2 610 716 b2
2 616 2 662 356 b2
1 616 362 662 356 * b2
--
[]= tags 1
3 2 2 610 716 b2
2 616 2 662 356 * b2
1 616 362 662 356 b2
--
[]= tags 1
3 2 2 610 716 b2
1 616 2 662 716 * b2
--'
# col resize (rwl's col_facts): Mod + right button on column 1 dragged 128 px right moves its right
# boundary 10% (333 → 433 thousandths, column 2 333 → 233); on column 2 dragged far left it stops
# at 5% of the width (50 thousandths); when one closes, the columns are even again
expect_cols='|| tags 1
3 2 2 423 716 * b2
2 429 2 423 716 b2
1 856 2 422 716 b2
--
|| tags 1
3 2 2 550 716 * b2
2 556 2 294 716 b2
1 854 2 424 716 b2
--
|| tags 1
3 2 2 550 716 b2
2 556 2 60 716 * b2
1 620 2 658 716 b2
--
|| tags 1
3 2 2 636 716 * b2
1 642 2 636 716 b2
--'
# examples/axrwl/test-config.lua: 4 tags, the foot rule (tag 3, switched to), bstack first,
# mfact 60, gaps 6, borders 3; key=1 set_layout 1 (tile), key=3 mfact +5, key=4 toggle_gaps,
# key=2 cycle_layout (monocle), key=5 view_tag_spawn on the empty tag 1 (runs its auto_spawn)
expect_config='(B) tags 4
3 9 9 1262 415 * b3
2 9 436 625 275 b3
1 646 436 625 275 b3
--
[]= tags 4
3 9 9 751 702 * b3
2 772 9 499 345 b3
1 772 366 499 345 b3
--
[]= tags 4
3 9 9 814 702 * b3
2 835 9 436 345 b3
1 835 366 436 345 b3
--
[]= tags 4
3 3 3 826 714 * b3
2 835 3 442 354 b3
1 835 363 442 354 b3
--
[M] tags 4
3 0 0 1278 718 *
2 0 0 1278 718
1 0 0 1278 718
--
[M] tags 1
3 -
2 -
1 -
--
[M] tags 4
3 0 0 1278 718 *
2 0 0 1278 718
1 0 0 1278 718
--
[M] tags 4
2 0 0 1278 718 *
1 0 0 1278 718
--'
# two screens side by side (AXRWL_HEADLESS_OUTPUTS=2): window 3 sent to monitor 2 (tagmon), the
# focus staying on monitor 1; monitor 2 selected (focusmon) and its view changed alone; back to
# monitor 1, monocle there, window 2 sent to monitor 2 onto its view (tag 2)
expect_monitors='[]= tags 1 mon 1
3 0 0 704 720 * m1
2 704 0 576 360 m1
1 704 360 576 360 m1
--
[]= tags 1 mon 1
3 1280 0 1280 720 m2
2 0 0 704 720 * m1
1 704 0 576 720 m1
--
[]= tags 1 mon 2
3 1280 0 1280 720 * m2
2 0 0 704 720 m1
1 704 0 576 720 m1
--
[]= tags 2 mon 2
3 - m2
2 0 0 704 720 m1
1 704 0 576 720 m1
--
[]= tags 1 mon 1
3 - m2
2 0 0 704 720 * m1
1 704 0 576 720 m1
--
[M] tags 1 mon 1
3 - m2
2 1280 0 1280 720 m2
1 0 0 1278 718 * m1
--
[M] tags 1 mon 1
3 - m2
2 1280 0 1280 720 m2
--'
# examples/axrwl/test-config2.lua, two terminals and the scratchpad (3, floating at the size foot
# chooses — 700 x 496, its default 700 x 500 in whole cells — centred, as rwl): tag 2 tiles its two
# windows (pertag by count); Mod+s hides / shows the scratchpad; Mod+y with it focused is its
# per-app binding (monocle, pinned on tag 2); Mod+h hides the focused scratchpad; Mod+y on a
# terminal is the generic binding (bstack); Mod+t tile; Mod+r reset_layout (back to the count
# rule: tile); in passthrough (Mod+x) Mod+y reaches the window (no change); after it, bstack
expect_scratch='[]= tags 2
3 290 112 700 496 * F
2 0 0 704 720
1 704 0 576 720
--
[]= tags 2
3 - F
2 0 0 704 720 *
1 704 0 576 720
--
[]= tags 2
3 290 112 700 496 * F
2 0 0 704 720
1 704 0 576 720
--
[M] tags 2
3 290 112 700 496 * F
2 0 0 1278 718
1 0 0 1278 718
--
[M] tags 2
3 - F
2 0 0 1278 718 *
1 0 0 1278 718
--
(B) tags 2
3 - F
2 0 0 704 720 *
1 704 0 576 720
--
[]= tags 2
3 - F
2 0 0 704 720 *
1 704 0 576 720
--
[]= tags 2
3 - F
2 0 0 704 720 *
1 704 0 576 720
--
[]= tags 2
3 - F
2 0 0 704 720 *
1 704 0 576 720
--
(B) tags 2
3 - F
2 0 0 704 720 *
1 704 0 576 720
--
(B) tags 2
3 - F
1 0 0 1280 720 *
--'
# the overview of every window (hints a, s, d by lowest tag: 2, 1 on tag 1, then 3 moved to tag
# 2): typing d picks 3 — its tag viewed, it focused; opened again, Escape changes nothing; then 3,
# alone on tag 2, closes: auto_back_empty_tag takes the view back to tag 1 (the history)
expect_overview='[]= tags 1
3 -
2 0 0 704 720 *
1 704 0 576 720
--
[]= tags 2
3 0 0 1280 720 *
2 -
1 -
--
[]= tags 2
3 0 0 1280 720 *
2 -
1 -
--
[]= tags 1
2 0 0 704 720 *
1 704 0 576 720
--'
# rwl's warp_cursor: the pointer to the middle of the window that took the focus (here the second
# terminal, in the master area); with warp_cursor = false (test-config7.lua) it stays where it was;
# that config's numlock = true is locked at load, and its light is on (what the keyboards are told)
expect_warp='[]= tags 1
2 0 0 704 720 *
1 704 0 576 720
--
pointer 352 360
[]= tags 1
1 0 0 1280 720 *
--'
expect_nowarp='[]= tags 1
2 0 0 704 720 *
1 704 0 576 720
--
pointer 0 0
locks caps 0 num 1 lights caps 0 num 1
[]= tags 1
1 0 0 1280 720 *
--'
# the overview's keys, now the window manager's (examples/axrwl/test-config6.lua: hint keys "ab",
# so the hints of 3, 2, 1 are aa, ab, ba): a, BackSpace, x (no hint goes on with it: ignored), b,
# a picks 1; four right arrows go round to the first cell (3), Return picks it; a matches two
# hints, so Return does nothing and Escape closes; b matches one, Return picks it (1)
expect_ovkeys='[]= tags 1
3 0 0 704 720 *
2 704 0 576 360
1 704 360 576 360
--
[]= tags 1
3 0 0 704 720
2 704 0 576 360
1 704 360 576 360 *
--
[]= tags 1
3 0 0 704 720 *
2 704 0 576 360
1 704 360 576 360
--
[]= tags 1
3 0 0 704 720 *
2 704 0 576 360
1 704 360 576 360
--
[]= tags 1
3 0 0 704 720
2 704 0 576 360
1 704 360 576 360 *
--
[]= tags 1
3 0 0 704 720 *
2 704 0 576 720
--'
# rwl's mod-tap (examples/axrwl/test-config3.lua: `key = ""`): Mod tapped alone opens the overview
# of every window (d picks 3, on tag 2); Mod held while Shift is tapped opens the current view's
# (tag 1: a for 2, s for 1 — s picks 1)
expect_modtap='[]= tags 1
3 -
2 0 0 704 720 *
1 704 0 576 720
--
[]= tags 2
3 0 0 1280 720 *
2 -
1 -
--
[]= tags 1
3 -
2 0 0 704 720
1 704 0 576 720 *
--
[]= tags 1
3 -
2 0 0 1280 720 *
--'
# examples/axrwl/test-config4.lua: rwl's monitor_rules — headless-2 placed at 0 with scale 2
# (640x360), monocle; headless-1 right of it at 640, master 60%
expect_rules='[]= tags 1 mon 1
3 640 0 768 720 * m1
2 1408 0 512 360 m1
1 1408 360 512 360 m1
--
[]= tags 1 mon 1
3 0 0 638 358 m2
2 640 0 768 720 * m1
1 1408 0 512 720 m1
--
[M] tags 1 mon 2
3 0 0 638 358 * m2
2 640 0 768 720 m1
1 1408 0 512 720 m1
--
[M] tags 1 mon 2
2 640 0 768 720 m1
1 1408 0 512 720 m1
--'
# examples/axrwl/test-config5.lua: rwl's Lua hooks — on_window_open sends the second window to
# tag 2, on_window_rule floats the third, on_arrange gives the tiled one half the width; Mod+g
# (`call` go): tile, the focused window to tag 3; the last closed, the view goes where one is left
expect_hooks='[L] tags 1
3 290 112 700 496 * F
2 -
1 0 0 640 720
--
[]= tags 1
3 - F
2 -
1 0 0 1280 720 *
--
[]= tags 4
3 290 112 700 496 * F
2 -
--'
# rwl's lock: the keyboard taken from the focused window (kb!), a wrong password keeps it, the
# right one (AXRWL_LOCK_TEST, headless only) lifts it, the keyboard back
expect_lock='[]= tags 1
3 0 0 704 720 *
2 704 0 576 360
1 704 360 576 360
--
locked 1
[]= tags 1
3 0 0 704 720 * kb!
2 704 0 576 360
1 704 360 576 360
--
locked 1
locked 0
[]= tags 1
3 0 0 704 720 *
2 704 0 576 360
1 704 360 576 360
--
[]= tags 1
2 0 0 704 720 *
1 704 0 576 720
--'
expect_five='[]= tags 1
5 0 0 704 720 *
4 704 0 576 180
3 704 180 576 180
2 704 360 576 180
1 704 540 576 180
--
[]= tags 1
4 0 0 704 720 *
3 704 0 576 240
2 704 240 576 240
1 704 480 576 240
--'

# run_wm N GAPS BORDER SCRIPT CONFIG ENV COMMAND… → stdout of the run
run_wm() {
  local n="$1" gp="$2" bw="$3" script="$4" cfg="${5:-none}" more="$6"; shift 6
  local extra=()
  [ -z "$more" ] || extra+=("$more")
  [ "$gp" = "-" ] || extra+=("AXRWL_GAPS=$gp")
  [ "$bw" = "-" ] || extra+=("AXRWL_BORDER=$bw")
  env AXRWL_TEST_RUN=$$ LD_LIBRARY_PATH="$LIB" LIBRARY_PATH="$LIB" AXRWL_HEADLESS=1 \
    AXRWL_TEST="$n" AXRWL_SCRIPT="$script" AXRWL_CONFIG="$cfg" "${extra[@]}" \
    timeout -s KILL 90 "$@" 2>>"$W/err"
}
fail=0
for be in "--backend cranelift" "--release"; do
  for c in "${cases[@]}"; do
    IFS='|' read -r name n gb script cfg more <<< "$c"
    read -r gp bw <<< "$gb"
    want_var="expect_$name"
    out=$(run_wm "$n" "$gp" "$bw" "$script" "$cfg" "$more" "$AXIONC" $be examples/axrwl/axrwl.axi)
    rc=$?
    stop_terms
    # AXRWL_TEST_SAVE=DIR: each case's output written there (to update an expected output)
    [ -z "${AXRWL_TEST_SAVE:-}" ] || echo "$out" > "$AXRWL_TEST_SAVE/$name"
    if [ $rc -eq 0 ] && [ "$out" = "${!want_var}" ]; then
      echo "✓ $be: $name ($n terminal(s))"
    else
      echo "✗ $be: $name ($n terminal(s)): exit $rc"
      diff <(echo "${!want_var}") <(echo "$out") | head -20
      fail=1
    fi
  done
done
# rwl's command socket: a session (not test mode, two screens) driven from outside by `axrwl msg`
# — commands, the queries (status, clients, info) and a `watch` stream — then `msg quit`. In a
# private XDG_RUNTIME_DIR: its Wayland and command sockets are its own.
ipc_check() {  # NAME EXPECTED ACTUAL
  if [ "$2" = "$3" ]; then echo "✓ ipc: $1"; else echo "✗ ipc: $1"; diff <(echo "$2") <(echo "$3") | head; fail=1; fi
}
if env LIBRARY_PATH="$LIB" LD_LIBRARY_PATH="$LIB" "$AXIONC" --release examples/axrwl/axrwl.axi -o "$W/axrwl" >/dev/null 2>>"$W/err"; then
  R="$W/run"; mkdir -m 700 "$R"
  msg() { env XDG_RUNTIME_DIR="$R" AXRWL_SOCK="$(ls "$R"/axrwl-*.sock 2>/dev/null | head -1)" \
            LD_LIBRARY_PATH="$LIB" timeout 5 "$W/axrwl" msg "$@"; }
  env AXRWL_TEST_RUN=$$ XDG_RUNTIME_DIR="$R" LD_LIBRARY_PATH="$LIB" AXRWL_HEADLESS=1 AXRWL_CONFIG=none \
    AXRWL_HEADLESS_OUTPUTS=2 WAYLAND_DISPLAY= timeout -s KILL 60 "$W/axrwl" >/dev/null 2>>"$W/err" &
  wm=$!
  for _ in $(seq 50); do ls "$R"/axrwl-*.sock >/dev/null 2>&1 && break; sleep 0.1; done
  msg spawn foot
  for _ in $(seq 100); do [ "$(msg info class)" = foot ] && break; sleep 0.1; done
  msg view 2; msg view headless-2 4; msg setlayout 1; sleep 0.3
  ipc_check "view, view on another output, setlayout" "headless-1 tags 1 2 0 0
headless-1 layout [M]
headless-2 tags 0 4 0 0" "$(msg status | grep -E ' (tags|layout) ' | grep -v 'headless-2 layout')"
  msg view 1; sleep 0.3
  ipc_check "info" "foot
1
0" "$(msg info class; msg info tags; msg info floating)"
  # the window manager reads the command lines: a config action by its name, `view all`, an
  # unknown command (named on stderr, nothing done)
  msg toggle_floating; sleep 0.3
  ipc_check "a config action by name" "1" "$(msg info floating)"
  msg togglefloating; sleep 0.3
  ipc_check "rwl's name for it" "0" "$(msg info floating)"
  msg view all 2; msg nonsense 3; sleep 0.3
  ipc_check "view all, an unknown command" "headless-1 tags 1 2 0 0
headless-2 tags 0 2 0 0" "$(msg status | grep -E ' tags ')"
  msg view all 1; sleep 0.3
  ipc_check "clients" '"app_id":"foot" "tags":1 "monitor":0 "focused":true ' \
    "$(msg clients | grep -o '"app_id":"[^"]*"\|"tags":[0-9]*\|"monitor":[0-9]*\|"focused":[a-z]*' | tr '\n' ' ')"
  msg watch window > "$W/watch" & watch=$!
  sleep 0.3; msg killclient
  for _ in $(seq 50); do [ "$(msg clients)" = "[]" ] && break; sleep 0.1; done
  sleep 0.3; kill "$watch" 2>/dev/null
  ipc_check "killclient, watch" '{"event":"window","action":"close"' "$(grep -o '{"event":"window","action":"close"' "$W/watch")"
  msg quit
  for _ in $(seq 50); do kill -0 "$wm" 2>/dev/null || break; sleep 0.1; done
  ipc_check "quit (socket removed)" "gone" "$(kill -0 "$wm" 2>/dev/null && echo running; ls "$R"/axrwl-*.sock >/dev/null 2>&1 && echo socket || echo gone)"
  kill -9 "$wm" 2>/dev/null; stop_terms
else
  echo "✗ ipc: the window manager did not build"; fail=1
fi
# drag and drop: a file dragged with the pointer (real motion and button, `ptr`/`btn`) from
# ripdrag to a ripdrag drop target (`-t`, which prints what is dropped on it). The target starts
# first, so it is window 2 (top right) and the source window 3 (the master, left); the drag moves
# in small steps (GTK starts it a few motions late). Smithay's default refused every drag.
if command -v ripdrag >/dev/null; then
  echo hello > "$W/dragged.txt"; : > "$W/dropped"
  steps="ptr=10400034 wait=10 ptr=11000040 wait=10 ptr=14000060 wait=10 ptr=20000080 wait=10"
  steps="$steps ptr=40000120 wait=10 ptr=70000160 wait=10 ptr=90000170 wait=10 ptr=95000175 wait=10"
  steps="$steps ptr=99000180 wait=10 ptr=99500182 wait=10 ptr=100000185 wait=20"
  run_wm 1 0 0 "wait=150 ptr=10000030 wait=10 btn=1 wait=10 $steps btn=0 wait=60" none \
    "AXRWL_TEST_EXTRA=ripdrag -x -t > $W/dropped & sleep 1; ripdrag -x $W/dragged.txt" \
    "$AXIONC" --backend cranelift examples/axrwl/axrwl.axi > /dev/null
  stop_terms
  if [ "$(cat "$W/dropped")" = "$W/dragged.txt" ]; then
    echo "✓ drag and drop (ripdrag to ripdrag -t)"
  else
    echo "✗ drag and drop: the target got '$(cat "$W/dropped")'"; fail=1
  fi
else
  echo "- drag and drop: skipped (no ripdrag)"
fi
# memory: the busiest case (every layout and tag operation) under ASan/LSan
# The Smithay core keeps reference cycles alive to the end (Rc-linked Wayland objects, and the xkb
# keymap its keyboard holds, never torn down): at exit LeakSanitizer reports them as INDIRECT leaks
# only — a cycle nothing outside points to — allocated by the core or by a library it called
# (libxkbcommon). Those are expected. Anything else fails: an ASan error, a DIRECT leak anywhere
# (the core's included: memory nothing points to), a leak whose stack never passes through the
# core, or one ALLOCATED BY AXIÓN CODE — its first frame past ASan's malloc and interceptors
# (named with addr2line) in the program binary, whatever called it. (A blanket
# `leak:libaxrwl_core.so` suppression would match the core anywhere in the stack, hiding an Axión
# allocation made from a callback the core called.)
# `unexpected_leaks ERRFILE BINARY` prints the unexpected reports; fails when there is one.
unexpected_leaks() {
  python3 - "$1" "$2" <<'PY'
import re, subprocess, sys
text, binary = open(sys.argv[1], errors="replace").read(), sys.argv[2]
bad = [l for l in text.splitlines() if "ERROR: AddressSanitizer" in l]
reports = [b for b in re.split(r"\n(?=(?:Direct|Indirect) leak of)", text)
           if re.match(r"(Direct|Indirect) leak of", b)]
frames = [re.findall(r"#\d+ 0x[0-9a-f]+ .*?\(?([^ ()]+)\+(0x[0-9a-f]+)\)?$", b, re.M) for b in reports]
offs = sorted({o for fr in frames for m, o in fr if m == binary})
names = dict(zip(offs, subprocess.run(["addr2line", "-f", "-e", binary, *offs], capture_output=True,
                                      text=True).stdout.splitlines()[::2])) if offs else {}
asan = re.compile(r"malloc|calloc|realloc|memalign|aligned_alloc|posix_memalign|interceptor|__asan|"
                  r"__lsan|strdup|strndup")
for rep, fr in zip(reports, frames):
    first = next(((m, o) for m, o in fr if not (m == binary and asan.search(names.get(o, "")))), None)
    ours = first is not None and first[0] == binary
    core = any(m.endswith("libaxrwl_core.so") for m, _ in fr)
    if rep.startswith("Direct") or ours or not core:
        why = "direct" if rep.startswith("Direct") else "allocated by Axión code" if ours else "not the core's"
        bad.append(f"{rep.splitlines()[0]} ({why}: {names.get(first[1], first[0]) if first else '?'})")
print("\n".join(bad))
sys.exit(1 if bad else 0)
PY
}
if command -v "$CLANG" >/dev/null; then
  if "$AXIONC" --emit llvm examples/axrwl/axrwl.axi > "$W/wm.ll" &&
     "$CLANG" -fsanitize=address,leak -pthread -O1 -w "$W/wm.ll" axion-rt/target/release/libaxion_rt.a \
       -L"$LIB" -l:libaxrwl_core.so -Wl,-rpath,"$LIB" -ldl -lm -o "$W/wm-asan"; then
    for name in layouts tags busy mouse cols config monitors scratch overview ovkeys warp modtap rules hooks lock; do
      for c in "${cases[@]}"; do
        IFS='|' read -r cname n gb script cfg more <<< "$c"
        [ "$cname" = "$name" ] || continue
        want_var="expect_$name"
        read -r gp bw <<< "$gb"
        : > "$W/err"   # (each case's own report: one failure no longer marks every later case)
        out=$(run_wm "$n" "$gp" "$bw" "$script" "$cfg" "$more" "$W/wm-asan")
        stop_terms
        if ! bad=$(unexpected_leaks "$W/err" "$W/wm-asan"); then
          echo "✗ ASan/LSan ($name):"; echo "$bad" | head -10; grep -E "SUMMARY" "$W/err" | head -2; fail=1
        elif [ "$out" = "${!want_var}" ]; then
          cyc=$(grep -c "^Indirect leak" "$W/err")
          echo "✓ ASan + LSan clean: $name (only the core's $cyc reference cycles at exit)"
        else
          echo "✗ ASan build ($name): wrong output"; diff <(echo "${!want_var}") <(echo "$out") | head; fail=1
        fi
      done
    done
  else
    echo "✗ ASan build failed"; fail=1
  fi
fi
[ $fail -eq 0 ] && echo "OK: axrwl's config, monitors, scratchpads, layouts, tags, focus, floating, fullscreen, borders, mouse, column resizing, the mod-tap, the command socket, drag and drop, monitor rules, the Lua hooks and the lock agree on every backend" || exit 1
