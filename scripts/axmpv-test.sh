#!/usr/bin/env bash
# Gate for the axmpv flagship (examples/axmpv/, an mpv-like player in Axión).
#   1. CoreTest.axi — the pure player logic (Core.axi) on fixed inputs — must print IDENTICAL output
#      on the interpreter, `--backend cranelift` and `--release`: any difference is a compiler bug.
#   2. The same program under ASan + LSan (instrumented IR, linked with the Rust runtime): no
#      corruption, no leak.
#   3. `--emit verify` is clean for every axmpv source.
# Skips cleanly without clang (ASan step only). AXMPV_TEST_REQUIRE=1 turns a skip into a failure.
#
#   AXIONC=axionc/target/release/axionc scripts/axmpv-test.sh
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/toolchain.sh"   # cargo on PATH (nix) if missing
cd "$(dirname "$0")/.."

AXIONC="${AXIONC:-axionc/target/debug/axionc}"
. "$(dirname "${BASH_SOURCE[0]}")/lib/fresh-axionc.sh"
DIR=examples/axmpv
CLANG="${AXION_CLANG:-clang}"
# LeakSanitizer is Linux-only: FreeBSD's ASan has none (asking for it aborts the run with "detect_leaks
# is not supported on this platform"), so elsewhere only the corruption (ASan) checks run.
if [ "$(uname -s)" = Linux ]; then LSAN=1; SANITIZE=address,leak; else LSAN=0; SANITIZE=address; fi
SAN_LABEL=$([ "$LSAN" = 1 ] && echo "ASan + LSan" || echo "ASan")
# glibc's libc soname, linked explicitly on Linux; elsewhere the default `-lc` covers it.
LIBC_FLAG=$([ "$LSAN" = 1 ] && echo "-l:libc.so.6" || echo "-lc")
fail=0

skip_or_fail() { # message
  if [ -n "${AXMPV_TEST_REQUIRE:-}" ]; then
    echo "FATAL (AXMPV_TEST_REQUIRE): $1" >&2
    exit 1
  fi
  echo "$1 — skipping"
}

if [ ! -x "$AXIONC" ]; then
  echo "building axionc…"
  (cd axionc && cargo build -q) || { echo "build failed"; exit 2; }
fi
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# 0. Core.axi declares itself `PURE module`: an importer does not check an imported file's
#    pragmas, so check it on its own (AX0704 if a function of it reaches an effect)
"$AXIONC" --check "$DIR/Core.axi" > "$WORK/core.check" 2>&1 \
  && echo "✓ Core.axi is pure" \
  || { echo "✗ Core.axi:"; head -20 "$WORK/core.check"; fail=1; }

# 1. differential
"$AXIONC" "$DIR/CoreTest.axi" > "$WORK/interp.out" 2>&1 || { echo "✗ CoreTest: interpreter failed"; cat "$WORK/interp.out"; fail=1; }
for b in "--backend cranelift" "--release"; do
  # shellcheck disable=SC2086
  "$AXIONC" $b "$DIR/CoreTest.axi" > "$WORK/native.out" 2>&1
  if diff -u "$WORK/interp.out" "$WORK/native.out" > "$WORK/diff" 2>&1; then
    echo "✓ CoreTest $b == interpreter"
  else
    echo "✗ CoreTest $b differs from the interpreter:"; head -20 "$WORK/diff"; fail=1
  fi
done
[ "$(wc -l < "$WORK/interp.out")" -ge 30 ] || { echo "✗ CoreTest printed too little"; fail=1; }

# 2. ASan + LSan (ASan only where LSan is unsupported)
if command -v "$CLANG" >/dev/null 2>&1; then
  cargo build -q --release --manifest-path axion-rt/Cargo.toml || { echo "axion-rt build failed"; exit 2; }
  if "$AXIONC" --emit llvm "$DIR/CoreTest.axi" > "$WORK/ct.ll" \
     && "$CLANG" -fsanitize="$SANITIZE" -pthread -O1 -w "$WORK/ct.ll" axion-rt/target/release/libaxion_rt.a -ldl -lm -o "$WORK/ct"; then
    if "$WORK/ct" > "$WORK/asan.out" 2> "$WORK/asan.err" && diff -q "$WORK/interp.out" "$WORK/asan.out" >/dev/null; then
      echo "✓ CoreTest $SAN_LABEL clean"
    else
      echo "✗ CoreTest under $SAN_LABEL:"; grep -E "ERROR|SUMMARY" "$WORK/asan.err" | head; fail=1
    fi
  else
    echo "✗ CoreTest: could not build the ASan binary"; fail=1
  fi
else
  skip_or_fail "no clang (set AXION_CLANG): ASan step"
fi

# 3. verify
for f in "$DIR"/*.axi; do
  if "$AXIONC" --emit verify "$f" 2>&1 | grep -q "no corruption"; then
    echo "✓ verify $(basename "$f")"
  else
    echo "✗ verify $(basename "$f"):"; "$AXIONC" --emit verify "$f" 2>&1 | head -5; fail=1
  fi
done

# 4. the player itself, headless (SDL's dummy video/audio drivers), on generated test media, driven
#    by a `--script`, built with ASan + LSan. Needs ffmpeg (to make the test media) and its
#    libraries (AXMPV_AV_LIBS, else nix), SDL2 (AXMPV_SDL_LIBS, else nix) and clang. The final
#    status line is asserted on.
run_player() {
  if ! command -v ffmpeg >/dev/null 2>&1; then
    skip_or_fail "ffmpeg not available: headless player run"; return
  fi
  if ! command -v "$CLANG" >/dev/null 2>&1; then
    skip_or_fail "no clang: headless player run"; return
  fi
  local libs="${AXMPV_SDL_LIBS:-}"
  if [ -z "$libs" ] && command -v nix >/dev/null 2>&1; then
    local s2 s3
    s2=$(nix build --no-link --print-out-paths nixpkgs#SDL2 2>/dev/null || true)
    s3=$(nix build --no-link --print-out-paths nixpkgs#sdl3.lib 2>/dev/null || true)
    [ -n "$s2" ] && libs="$s2/lib${s3:+:$s3/lib}"
  fi
  if [ -z "$libs" ]; then
    skip_or_fail "SDL2 not found (set AXMPV_SDL_LIBS): headless player run"; return
  fi
  # FFmpeg's libraries (axmpv decodes in-process, examples/axmpv/Av.axi): AXMPV_AV_LIBS, else nix's,
  # else the system's (already on the default search path, as on the CI's Ubuntu)
  local avlibs="${AXMPV_AV_LIBS:-}"
  if [ -z "$avlibs" ] && command -v nix >/dev/null 2>&1; then
    local fl
    fl=$(nix build --no-link --print-out-paths nixpkgs#ffmpeg.lib 2>/dev/null || true)
    [ -n "$fl" ] && avlibs="$fl/lib"
  fi
  [ -n "$avlibs" ] && libs="$libs:$avlibs"
  local ff="env -u LD_LIBRARY_PATH"
  $ff ffmpeg -hide_banner -loglevel error -y -f lavfi -i testsrc=duration=4:size=320x240:rate=25 \
    -f lavfi -i sine=frequency=440:duration=4 -c:v mpeg4 -q:v 5 -c:a aac -shortest "$WORK/a.mkv" \
    && $ff ffmpeg -hide_banner -loglevel error -y -f lavfi -i testsrc2=duration=2:size=160x120:rate=10 \
    -c:v mpeg4 -q:v 5 "$WORK/b.mkv" || { echo "✗ could not generate test media"; fail=1; return; }
  # subtitles beside a.mkv (picked up by name), with markup and UTF-8 to clean
  printf '1\n00:00:00,300 --> 00:00:03,500\n<i>Olá</i>, legenda — longa o bastante para ser quebrada em várias linhas pelo axmpv\n\n2\n00:00:03,600 --> 00:00:04,000\nfim\n' > "$WORK/a.srt"
  if ! "$AXIONC" --emit llvm "$DIR/axmpv.axi" > "$WORK/axmpv.ll"; then
    echo "✗ axmpv.axi does not compile natively"; fail=1; return
  fi
  local ldirs=() d
  IFS=: read -r -a ldirs <<< "$libs"
  local lflags=()
  for d in "${ldirs[@]}"; do lflags+=("-L$d"); done
  if ! "$CLANG" -fsanitize="$SANITIZE" -pthread -O1 -w "$WORK/axmpv.ll" axion-rt/target/release/libaxion_rt.a \
       "${lflags[@]}" -l:libSDL2.so -l:libavformat.so -l:libavcodec.so -l:libavutil.so -l:libswscale.so \
       -l:libavfilter.so "$LIBC_FLAG" -ldl -lm -o "$WORK/axmpv"; then
    echo "✗ could not build the ASan player"; fail=1; return
  fi
  # Every run gets a sandboxed HOME: no user config is read, nothing is written under the real one.
  mkdir -p "$WORK/home"
  # pause/unpause, a seek back, then quit before the end. (Script times are wall time; ffmpeg's start-up
  # after open and seek is not playback time, so the bounds on frames/pos are loose.)
  printf '200 info\n600 pause\n1000 pause\n1400 seek_backward\n1900 quit\n' > "$WORK/s1"
  # play both files through to the end (the playlist ends the program)
  printf '' > "$WORK/s2"
  local out1 out2
  out1=$(cd "$WORK" && env -u LD_LIBRARY_PATH LD_LIBRARY_PATH="$libs" HOME="$WORK/home" SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy \
    timeout 60 ./axmpv --script s1 a.mkv 2> s1.err | tail -1)
  out2=$(cd "$WORK" && env -u LD_LIBRARY_PATH LD_LIBRARY_PATH="$libs" HOME="$WORK/home" SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy \
    timeout 60 ./axmpv --script s2 a.mkv b.mkv 2> s2.err | tail -1)
  check_status() { # name, status line, error file, awk condition on frames/dropped/pos/idx
    if grep -qE "ERROR: (Address|Leak)Sanitizer" "$3"; then
      echo "✗ $1: sanitizer report:"; grep -E "ERROR|SUMMARY" "$3" | head -5; fail=1
    elif echo "$2" | awk -v cond="$4" '
         { for (i = 1; i <= NF; i++) { split($i, kv, "="); v[kv[1]] = kv[2] } }
         END { f = v["frames"]; d = v["dropped"]; p = v["pos"]; x = v["idx"]
               ok = (cond == "s1") ? (f >= 10 && d <= 5 && p >= 50 && p <= 900) \
                                   : (f >= 110 && d <= 10 && x == 1)
               exit ok ? 0 : 1 }'; then
      echo "✓ $1: $2"
    else
      echo "✗ $1: unexpected status '$2'"; head -5 "$3"; fail=1
    fi
  }
  check_status "player: pause + seek + quit" "$out1" "$WORK/s1.err" s1
  check_status "player: two-file playlist to the end" "$out2" "$WORK/s2.err" s2

  # config.lua + keys + audio + subtitles: an option row sets the volume, keys go through the keymap
  # (`9` = volume_down by default, `m` mute, `gg` a `!command` binding, `x x z` = +100 ms subtitle
  # delay, `v v v` = subtitles off), a speed change respawns the audio pipe; the subtitle is on
  # screen for most of the run.
  cat > "$WORK/cfg.lua" <<'LUA'
-- test config
local config = {
  { option = "volume", value = "60" },
  { key = "gg", action = "!echo %t >> marks.txt" },
  { key = "l",  action = "seek_forward" },
}
return config
LUA
  printf '300 key:9\n500 key:m\n700 speed_up\n900 key:gg\n1000 key:x\n1050 key:x\n1100 key:z\n1150 key:v\n1200 key:v\n1250 key:v\n1300 quit\n' > "$WORK/s3"
  local out3
  out3=$(cd "$WORK" && env -u LD_LIBRARY_PATH LD_LIBRARY_PATH="$libs" HOME="$WORK/home" SDL_VIDEODRIVER=dummy \
    SDL_AUDIODRIVER=dummy timeout 60 ./axmpv --config cfg.lua --script s3 a.mkv 2> s3.err | tail -1)
  if grep -qE "ERROR: (Address|Leak)Sanitizer" "$WORK/s3.err"; then
    echo "✗ player: config + keys + audio: sanitizer report:"; grep -E "ERROR|SUMMARY" "$WORK/s3.err" | head -5; fail=1
  elif echo "$out3" | grep -q "vol=58 muted=1 speed=110 idx=0 sub=0 subdelay=100" && [ -s "$WORK/marks.txt" ] \
       && grep -qE '^[0-9]+$' "$WORK/marks.txt"; then
    echo "✓ player: config + keys + audio: $out3 (mark at $(cat "$WORK/marks.txt") s)"
  else
    echo "✗ player: config + keys + audio: unexpected status '$out3' (marks: $(cat "$WORK/marks.txt" 2>/dev/null))"
    head -5 "$WORK/s3.err"; fail=1
  fi

  # screenshot + A-B loop: `s` writes axmpv-shot-0001.ppm (a 320x240 binary PPM of the frame), `l l`
  # sets A and B ~0.4 s apart; at quit (wall 2.2 s) playback must still be inside the loop.
  printf '300 screenshot\n500 ab_loop\n900 ab_loop\n2200 quit\n' > "$WORK/s4"
  local out4 shot="$WORK/axmpv-shot-0001.ppm"
  out4=$(cd "$WORK" && env -u LD_LIBRARY_PATH LD_LIBRARY_PATH="$libs" HOME="$WORK/home" SDL_VIDEODRIVER=dummy \
    SDL_AUDIODRIVER=dummy timeout 60 ./axmpv --script s4 a.mkv 2> s4.err | tail -1)
  local p4 size nonblack
  p4=$(echo "$out4" | sed -n 's/.* pos=\([0-9]*\).*/\1/p')
  size=$(stat -c %s "$shot" 2>/dev/null || echo 0)
  nonblack=$(tail -c +16 "$shot" 2>/dev/null | od -An -tu1 -v | tr -s ' ' '\n' | grep -vc '^0*$')
  if grep -qE "ERROR: (Address|Leak)Sanitizer" "$WORK/s4.err"; then
    echo "✗ player: screenshot + A-B loop: sanitizer report:"; grep -E "ERROR|SUMMARY" "$WORK/s4.err" | head -5; fail=1
  elif echo "$out4" | grep -q "shots=1" && [ "$(head -c 15 "$shot")" = "$(printf 'P6\n320 240\n255\n')" ] \
       && [ "$size" = 230415 ] && [ "$nonblack" -gt 100000 ] && [ -n "$p4" ] && [ "$p4" -le 1100 ]; then
    echo "✓ player: screenshot + A-B loop: $out4 (PPM $size bytes)"
  else
    echo "✗ player: screenshot + A-B loop: '$out4' (PPM size $size, non-zero bytes $nonblack)"; head -5 "$WORK/s4.err"; fail=1
  fi

  # loop-file: `L` early; the 4 s clip must restart at its end instead of ending the run (one file,
  # so without the loop the player would have quit at ~4 s), still on it at wall 6 s.
  printf '200 key:L\n6000 quit\n' > "$WORK/s5"
  local out5 f5
  out5=$(cd "$WORK" && env -u LD_LIBRARY_PATH LD_LIBRARY_PATH="$libs" HOME="$WORK/home" SDL_VIDEODRIVER=dummy \
    SDL_AUDIODRIVER=dummy timeout 60 ./axmpv --script s5 a.mkv 2> s5.err | tail -1)
  f5=$(echo "$out5" | sed -n 's/^frames=\([0-9]*\).*/\1/p')
  if grep -qE "ERROR: (Address|Leak)Sanitizer" "$WORK/s5.err"; then
    echo "✗ player: loop-file: sanitizer report:"; grep -E "ERROR|SUMMARY" "$WORK/s5.err" | head -5; fail=1
  elif echo "$out5" | grep -q "idx=0 .*loop=1" && [ -n "$f5" ] && [ "$f5" -gt 100 ]; then
    echo "✓ player: loop-file: $out5"
  else
    echo "✗ player: loop-file: unexpected status '$out5'"; head -5 "$WORK/s5.err"; fail=1
  fi

  # zoom / pan / rotate: alt++ twice, r, alt+→ (drawn rotated, zoomed and moved for a while), then
  # alt+backspace = fit: zoom and pan reset, the rotation kept; P turns focus_pause on
  printf '200 key:M-+\n250 key:M-+\n300 key:r\n350 key:M-<Right>\n400 key:P\n1200 key:M-<BS>\n1500 quit\n' > "$WORK/s6"
  local out6
  out6=$(cd "$WORK" && env -u LD_LIBRARY_PATH LD_LIBRARY_PATH="$libs" HOME="$WORK/home" SDL_VIDEODRIVER=dummy \
    SDL_AUDIODRIVER=dummy timeout 60 ./axmpv --script s6 a.mkv 2> s6.err | tail -1)
  if grep -qE "ERROR: (Address|Leak)Sanitizer" "$WORK/s6.err"; then
    echo "✗ player: zoom/pan/rotate: sanitizer report:"; grep -E "ERROR|SUMMARY" "$WORK/s6.err" | head -5; fail=1
  elif echo "$out6" | grep -q "zoom=100 pan=0,0 rot=90 focuspause=1"; then
    echo "✓ player: zoom/pan/rotate: $out6"
  else
    echo "✗ player: zoom/pan/rotate: unexpected status '$out6'"; head -5 "$WORK/s6.err"; fail=1
  fi
  # the sound itself, through SDL's disk audio driver (the samples the device played, in a file):
  # it must go on after a seek (it once stopped for good at the first seek, which no status line
  # shows), so the last 0.5 s of output must not be silent
  printf '1500 seek_backward\n2800 quit\n' > "$WORK/s7"
  local out7 tail7
  out7=$(cd "$WORK" && env -u LD_LIBRARY_PATH LD_LIBRARY_PATH="$libs" HOME="$WORK/home" SDL_VIDEODRIVER=dummy \
    SDL_AUDIODRIVER=disk SDL_DISKAUDIOFILE=s7.raw timeout 60 ./axmpv --script s7 a.mkv 2> s7.err | tail -1)
  tail7=$(python3 -c 'import struct,sys
d=open(sys.argv[1],"rb").read(); d=d[len(d)//2*2-96000:len(d)//2*2]
print(max((abs(x) for x in struct.unpack("<%dh" % (len(d)//2), d)), default=0))' "$WORK/s7.raw" 2>/dev/null || echo 0)
  if grep -qE "ERROR: (Address|Leak)Sanitizer" "$WORK/s7.err"; then
    echo "✗ player: audio after a seek: sanitizer report:"; grep -E "ERROR|SUMMARY" "$WORK/s7.err" | head -5; fail=1
  elif [ "${tail7:-0}" -gt 500 ]; then
    echo "✓ player: audio after a seek (peak $tail7 in the last 0.5 s): $out7"
  else
    echo "✗ player: audio after a seek: silent at the end (peak ${tail7:-?}): '$out7'"; head -5 "$WORK/s7.err"; fail=1
  fi

  # exact seeks: a 12 s clip with keyframes only at 0 s and 10 s; paused at ~0.2 s, a seek 5 s
  # forward must land at ~5.2 s (the frame on screen then, decoded forward from the keyframe at 0),
  # not on the keyframe at 10 s; paused, the clock stays where the seek put it
  $ff ffmpeg -hide_banner -loglevel error -y -f lavfi -i testsrc=duration=12:size=160x120:rate=25 \
    -f lavfi -i sine=frequency=440:duration=12 -c:v mpeg4 -q:v 5 -g 250 -c:a aac -shortest "$WORK/c.mkv" \
    || { echo "✗ could not generate test media"; fail=1; return; }
  printf '200 pause\n400 seek_forward\n1400 quit\n' > "$WORK/s8"
  local out8 p8
  out8=$(cd "$WORK" && env -u LD_LIBRARY_PATH LD_LIBRARY_PATH="$libs" HOME="$WORK/home" SDL_VIDEODRIVER=dummy \
    SDL_AUDIODRIVER=dummy timeout 60 ./axmpv --script s8 c.mkv 2> s8.err | tail -1)
  p8=$(echo "$out8" | sed -n 's/.* pos=\([0-9]*\).*/\1/p')
  if grep -qE "ERROR: (Address|Leak)Sanitizer" "$WORK/s8.err"; then
    echo "✗ player: exact seek: sanitizer report:"; grep -E "ERROR|SUMMARY" "$WORK/s8.err" | head -5; fail=1
  elif [ -n "$p8" ] && [ "$p8" -ge 5000 ] && [ "$p8" -le 6000 ]; then
    echo "✓ player: exact seek: $out8"
  else
    echo "✗ player: exact seek: unexpected status '$out8' (a keyframe seek lands at 10000)"
    head -5 "$WORK/s8.err"; fail=1
  fi

  # audio only: a wav (no video stream: a black picture) and an mp3 whose cover is its only "video"
  # frame — both used to be refused ("cannot play") or to end after the cover. The wav is sought
  # 5 s forward and must play to its end (pos near 8 s) by itself, sound coming out of the device
  # (SDL's disk driver); the mp3 must play its whole 3 s on the held cover (one frame shown), and a
  # playlist must go on from the wav to the next file.
  $ff ffmpeg -hide_banner -loglevel error -y -f lavfi -i sine=frequency=440:duration=8 -c:a pcm_s16le "$WORK/d.wav" \
    && $ff ffmpeg -hide_banner -loglevel error -y -f lavfi -i color=c=red:size=64x64 -frames:v 1 "$WORK/cover.png" \
    && $ff ffmpeg -hide_banner -loglevel error -y -f lavfi -i sine=frequency=330:duration=3 -i "$WORK/cover.png" \
         -map 0:a -map 1:v -c:a libmp3lame -c:v mjpeg -disposition:v attached_pic "$WORK/e.mp3" \
    || { echo "✗ could not generate audio test media"; fail=1; return; }
  printf '300 seek_forward\n' > "$WORK/s9"
  printf '' > "$WORK/s10"
  local out9 out10 out11 peak9 t9
  t9=$(date +%s%N)
  out9=$(cd "$WORK" && env -u LD_LIBRARY_PATH LD_LIBRARY_PATH="$libs" HOME="$WORK/home" SDL_VIDEODRIVER=dummy \
    SDL_AUDIODRIVER=disk SDL_DISKAUDIOFILE=s9.raw timeout 60 ./axmpv --script s9 d.wav 2> s9.err | tail -1)
  t9=$(( ($(date +%s%N) - t9) / 1000000 ))
  peak9=$(python3 -c 'import struct,sys
d=open(sys.argv[1],"rb").read(); d=d[:len(d)//2*2]
print(max((abs(x) for x in struct.unpack("<%dh" % (len(d)//2), d)), default=0))' "$WORK/s9.raw" 2>/dev/null || echo 0)
  out10=$(cd "$WORK" && env -u LD_LIBRARY_PATH LD_LIBRARY_PATH="$libs" HOME="$WORK/home" SDL_VIDEODRIVER=dummy \
    SDL_AUDIODRIVER=dummy timeout 60 ./axmpv --script s10 e.mp3 2> s10.err | tail -1)
  out11=$(cd "$WORK" && env -u LD_LIBRARY_PATH LD_LIBRARY_PATH="$libs" HOME="$WORK/home" SDL_VIDEODRIVER=dummy \
    SDL_AUDIODRIVER=dummy timeout 60 ./axmpv --script s10 d.wav b.mkv 2> s11.err | tail -1)
  local p9 p10 f10 f11
  p9=$(echo "$out9" | sed -n 's/.* pos=\([0-9]*\).*/\1/p')
  p10=$(echo "$out10" | sed -n 's/.* pos=\([0-9]*\).*/\1/p')
  f10=$(echo "$out10" | sed -n 's/^frames=\([0-9]*\).*/\1/p')
  f11=$(echo "$out11" | sed -n 's/^frames=\([0-9]*\).*/\1/p')
  if grep -qE "ERROR: (Address|Leak)Sanitizer" "$WORK/s9.err" "$WORK/s10.err" "$WORK/s11.err"; then
    echo "✗ player: audio only: sanitizer report:"; grep -hE "ERROR|SUMMARY" "$WORK"/s9.err "$WORK"/s10.err "$WORK"/s11.err | head -5; fail=1
  elif grep -q "cannot play" "$WORK/s9.err" "$WORK/s10.err" "$WORK/s11.err"; then
    echo "✗ player: audio only: refused:"; cat "$WORK"/s9.err "$WORK"/s10.err "$WORK"/s11.err | head -5; fail=1
  elif [ -n "$p9" ] && [ "$p9" -ge 7000 ] && [ "$t9" -ge 2000 ] && [ "$t9" -le 15000 ] && [ "${peak9:-0}" -gt 500 ] \
       && [ -n "$p10" ] && [ "$p10" -ge 2500 ] && [ "$f10" = 1 ] \
       && echo "$out11" | grep -q " idx=1 " && [ -n "$f11" ] && [ "$f11" -ge 15 ]; then
    echo "✓ player: audio only: wav $out9 (${t9} ms, peak $peak9); mp3+cover $out10; playlist $out11"
  else
    echo "✗ player: audio only: wav '$out9' (${t9} ms, peak ${peak9:-?}); mp3 '$out10'; playlist '$out11'"
    head -3 "$WORK/s9.err" "$WORK/s10.err" "$WORK/s11.err"; fail=1
  fi
}
run_player

[ "$fail" = 0 ] && echo "OK: axmpv gate passed" || echo "FAIL: axmpv gate"
exit "$fail"
