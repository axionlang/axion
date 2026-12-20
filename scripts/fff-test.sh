#!/usr/bin/env bash
# Behavioral test for the Axión `fff` rewrite (examples/axfm.axi) — the third flagship.
# Drives it HEADLESSLY: pipes a scripted key stream at a throwaway directory tree on every available
# backend and asserts the on-disk effects + that a rendered frame lists the entries. `readKey` reads
# one byte (raw, degrading to a plain read on a pipe) and the command line reads to '\n', so a script
# mixes single keys and typed names precisely, e.g. 'nnewdir\nq' = mkdir → type "newdir" → submit →
# quit. HOME is sandboxed to a temp dir so trash/cache/cd-file writes never touch the real home.
# This gate keeps the flagship (and readKey/chr) from silently rotting (cf. pass-test.sh).
#
#   ./scripts/fff-test.sh
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/toolchain.sh"   # cargo on PATH (nix) if missing
cd "$(dirname "$0")/.."

AXIONC="${AXIONC:-axionc/target/debug/axionc}"
. "$(dirname "${BASH_SOURCE[0]}")/lib/fresh-axionc.sh"
FFF="examples/axfm.axi"
if [ ! -x "$AXIONC" ]; then
  echo "building axionc…"
  (cd axionc && cargo build -q) || { echo "build failed"; exit 2; }
fi

backends=(interp)
"$AXIONC" --emit clif "$FFF" >/dev/null 2>&1 && backends+=(cranelift)
command -v clang >/dev/null 2>&1 && backends+=(llvm)

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
fail=0

# Start axfm on backend `be` with the arguments after it. The LLVM build is compiled ONCE (`-o`),
# not at every start: clang takes about 2 s a compile, and each backend starts axfm ~50 times.
LLVMBIN="$WORK/axfm-llvm"
if [[ " ${backends[*]} " == *" llvm "* ]] && ! "$AXIONC" -o "$LLVMBIN" --release "$FFF" >/dev/null 2>&1; then
  echo "✗ [llvm] axfm.axi does not build"; fail=1
fi
fff_run() {
  local be="$1"; shift
  if [ "$be" = llvm ]; then "$LLVMBIN" "$@"; else "$AXIONC" --backend "$be" "$FFF" -- "$@"; fi
}

seed() { # dir  → a known tree (dirs-first sort: sub/, a.txt, b.txt)
  local d="$1"
  rm -rf "$d"
  mkdir -p "$d/sub"
  : >"$d/a.txt"
  : >"$d/b.txt"
}
run() { # backend dir keyscript  → drive fff rooted at dir with the scripted keys (HOME sandboxed)
  local be="$1" d="$2" keys="$3"
  printf '%b' "$keys" | HOME="$d" fff_run "$be" "$d" >/dev/null 2>&1
}
ok() { # backend got want label
  if [ "$2" = "$3" ]; then echo "✓ [$1] $4"; else echo "✗ [$1] $4 (got '$2' want '$3')"; fail=1; fi
}

# A scripted $EDITOR for bulk-rename: prepend "r_" to every line of the file it's given.
ED="$WORK/ed.sh"
printf '#!/bin/sh\nsed -i "s/^/r_/" "$1"\n' > "$ED"
chmod +x "$ED"

for be in "${backends[@]}"; do
  S="$WORK/$be"

  # a rendered frame lists the entries (ANSI interspersed; grep the plain names)
  seed "$S"; out="$(printf 'q' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  if printf '%s' "$out" | grep -qaF "a.txt" && printf '%s' "$out" | grep -qaF "sub"; then
    echo "✓ [$be] frame lists the entries (dirs-first)"
  else
    echo "✗ [$be] frame did not list the entries"; fail=1
  fi

  # n: mkdir (name typed at the command line)
  seed "$S"; run "$be" "$S" 'nnewdir\nq'
  ok "$be" "$([ -d "$S/newdir" ] && echo Y)" "Y" "mkdir (n)"

  # f: mkfile
  seed "$S"; run "$be" "$S" 'fnewfile\nq'
  ok "$be" "$([ -f "$S/newfile" ] && echo Y)" "Y" "mkfile (f)"

  # r: rename the entry under the cursor (sel 0 = sub/): Ctrl-U clears the current name → renamed
  seed "$S"; run "$be" "$S" 'r\x15renamed\nq'
  ok "$be" "$([ -e "$S/renamed" ] && [ ! -e "$S/sub" ] && echo Y)" "Y" "rename (r)"
  # the line starts with the current name: typing appends to it
  seed "$S"; run "$be" "$S" 'r_old\nq'
  ok "$be" "$([ -d "$S/sub_old" ] && [ ! -e "$S/sub" ] && echo Y)" "Y" "rename starts from the current name"
  # cursor keys: ← ×4 on a.txt puts the cursor after the a (aZ.txt); Home (ESC [ H) then a prefix;
  # Ctrl-W deletes the word before the cursor; Delete (ESC [ 3 ~) the character under it
  seed "$S"; run "$be" "$S" 'jr\e[D\e[D\e[D\e[DZ\nq'
  ok "$be" "$([ -e "$S/aZ.txt" ] && echo Y)" "Y" "rename: left arrow moves the cursor"
  seed "$S"; run "$be" "$S" 'jr\e[Hnew_\nq'
  ok "$be" "$([ -e "$S/new_a.txt" ] && echo Y)" "Y" "rename: Home"
  seed "$S"; run "$be" "$S" 'jr\x17c.md\nq'
  ok "$be" "$([ -e "$S/c.md" ] && [ ! -e "$S/a.txt" ] && echo Y)" "Y" "rename: Ctrl-W"
  seed "$S"; run "$be" "$S" 'jr\x01\e[3~z\nq'
  ok "$be" "$([ -e "$S/z.txt" ] && echo Y)" "Y" "rename: Ctrl-A and Delete"
  # Esc cancels: nothing renamed
  seed "$S"; run "$be" "$S" 'jrxyz\eq'
  ok "$be" "$([ -e "$S/a.txt" ] && [ ! -e "$S/a.txtxyz" ] && echo Y)" "Y" "rename: Esc cancels"

  # REGRESSION (sort/open consistency): a FILE opens the entry shown UNDER the cursor, and the list
  # is sorted case-insensitively (like yazi). Uses mixed-case names where a raw-byte sort (old display:
  # uppercase first → Zebra, apple) differs from the case-insensitive order (new display / `ls` →
  # apple, Zebra). The old `openFile` re-ran `ls` while the display byte-sorted, so it opened a
  # DIFFERENT file than the cursor showed. A recording $EDITOR captures the opened file; assert it ==
  # the frame's FIRST-listed entry, and that that entry is the case-insensitively-first one.
  REC="$WORK/opened.$be"; rm -f "$REC"
  EDR="$WORK/edrec.$be.sh"; printf '#!/bin/sh\nbasename "$1" > "%s"\n' "$REC" > "$EDR"; chmod +x "$EDR"
  D2="$WORK/${be}_ord"; rm -rf "$D2"; mkdir -p "$D2"; : >"$D2/Zebra.txt"; : >"$D2/apple.txt"
  frame="$(printf 'q' | HOME="$D2" VISUAL= EDITOR="$EDR" fff_run "$be" "$D2" 2>/dev/null)"
  first="$(printf '%s' "$frame" | sed 's/\x1b\[[0-9;]*[a-zA-Z]//g; s/\x1b_G[^\\]*\\//g' | grep -aoE 'Zebra\.txt|apple\.txt' | head -1)"
  printf 'l\nq' | HOME="$D2" VISUAL= EDITOR="$EDR" fff_run "$be" "$D2" >/dev/null 2>&1
  ok "$be" "$first" "apple.txt" "list is case-insensitive (apple before Zebra, like yazi)"
  ok "$be" "$(cat "$REC" 2>/dev/null)" "$first" "file open targets the displayed cursor entry"

  # d + y: send the entry under the cursor (sel 0 = sub) to trash, CONFIRM the Y/n prompt → moved
  # to the sandboxed trash
  seed "$S"; run "$be" "$S" 'dyq'
  ok "$be" "$([ ! -e "$S/sub" ] && [ -e "$S/.local/share/axfm/trash/sub" ] && echo Y)" "Y" "send to trash (d, y)"

  # Enter takes the default, Yes
  seed "$S"; run "$be" "$S" 'd\nq'
  ok "$be" "$([ ! -e "$S/sub" ] && [ -e "$S/.local/share/axfm/trash/sub" ] && echo Y)" "Y" "send to trash (d, Enter = default Yes)"

  # trash confirm DECLINED: n (or Esc, or any other key) keeps the file
  seed "$S"; run "$be" "$S" 'dnq'
  ok "$be" "$([ -e "$S/sub" ] && echo Y)" "Y" "send to trash cancelled (d, n)"
  seed "$S"; run "$be" "$S" 'd\x1bq'
  ok "$be" "$([ -e "$S/sub" ] && echo Y)" "Y" "send to trash cancelled (d, Esc)"

  # space selects and moves down: select sub and a.txt, then d trashes the SELECTION (not the
  # entry under the cursor, b.txt)
  seed "$S"; run "$be" "$S" '  dyq'
  ok "$be" "$([ ! -e "$S/sub" ] && [ ! -e "$S/a.txt" ] && [ -e "$S/b.txt" ] && echo Y)" "Y" "space selection sent to trash (space space d y)"

  # mark bars (yazi-style, in place of `*`): a coloured ▌ in the first column of a marked entry —
  # cyan selected (space), green copy (y), orange move (m), red the entries a [Y/n] trash prompt
  # is about (d, then n keeps them)
  for kc in ' |125;207;255|selected' 'y|158;206;106|copy' 'm|255;158;100|move' 'dn|247;118;142|trash prompt'; do
    k=${kc%%|*}; rest=${kc#*|}; rgb=${rest%%|*}; what=${rest#*|}
    seed "$S"; bout="$(printf '%sq' "$k" | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
    ok "$be" "$(printf '%s' "$bout" | grep -qaF "$(printf '\033[38;2;%sm▌' "$rgb")" && echo Y)" "Y" "mark bar: $what"
  done

  # D: send every entry of the directory to trash (y), or keep them all (n)
  seed "$S"; run "$be" "$S" 'Dyq'
  ok "$be" "$([ -z "$(ls -A "$S" | grep -v '^\.')" ] && [ -e "$S/.local/share/axfm/trash/b.txt" ] && echo Y)" "Y" "send all to trash (D, y)"
  seed "$S"; run "$be" "$S" 'Dnq'
  ok "$be" "$([ -e "$S/sub" ] && [ -e "$S/a.txt" ] && [ -e "$S/b.txt" ] && echo Y)" "Y" "send all to trash cancelled (D, n)"

  # space selection + y: select a.txt and b.txt, y chooses copy FOR THE SELECTION (does not toggle the
  # entry under the cursor), then into sub and paste both
  seed "$S"; run "$be" "$S" 'j  yglpq'
  ok "$be" "$([ -e "$S/sub/a.txt" ] && [ -e "$S/sub/b.txt" ] && [ -e "$S/a.txt" ] && echo Y)" "Y" "space selection copied (space space y, p)"


  # y + p: yank a.txt (j to it, y), descend into sub (k to sub, l), paste the copy
  seed "$S"; run "$be" "$S" 'jyklpq'
  ok "$be" "$([ -e "$S/sub/a.txt" ] && [ -e "$S/a.txt" ] && echo Y)" "Y" "copy (y then p)"

  # paste onto names already taken: nothing is overwritten and nothing asked — a.txt lands as the
  # next free a_N.txt (a_1.txt taken too → a_2.txt); a copy into its own directory is a_1.txt; a
  # move into the directory it is already in leaves it alone
  seed "$S"; echo new >"$S/a.txt"; echo old >"$S/sub/a.txt"; echo one >"$S/sub/a_1.txt"
  run "$be" "$S" 'jyklpq'
  ok "$be" "$(cat "$S/sub/a.txt")|$(cat "$S/sub/a_1.txt")|$(cat "$S/sub/a_2.txt" 2>/dev/null)" "old|one|new" "paste onto a taken name (a_2.txt)"
  seed "$S"; run "$be" "$S" 'jypq'
  ok "$be" "$([ -e "$S/a.txt" ] && [ -e "$S/a_1.txt" ] && echo Y)" "Y" "copy into its own directory (a_1.txt)"
  seed "$S"; run "$be" "$S" 'ypq'
  ok "$be" "$([ -d "$S/sub" ] && [ -d "$S/sub_1" ] && echo Y)" "Y" "directory copy onto a taken name (sub_1)"
  seed "$S"; run "$be" "$S" 'jmpq'
  ok "$be" "$([ -e "$S/a.txt" ] && [ ! -e "$S/a_1.txt" ] && echo Y)" "Y" "move into its own directory (left alone)"

  # Y + R: mark all, bulk-rename via the scripted editor (prepends r_)
  seed "$S"; printf 'YRq' | HOME="$S" VISUAL= EDITOR="$ED" fff_run "$be" "$S" >/dev/null 2>&1
  ok "$be" "$([ -e "$S/r_a.txt" ] && [ -e "$S/r_b.txt" ] && [ ! -e "$S/a.txt" ] && echo Y)" "Y" "bulk-rename (Y then R)"

  # Y + b with a FAILING editor (rewrites names into a nonexistent subdir) → renameFile fails →
  # doBulk flashes "bulk-rename: some renames failed"; files stay intact. 'd' dismisses the modal.
  BADED="$WORK/bad-ed.sh"; printf '#!/bin/sh\nsed -i "s#^#no_such_dir/#" "$1"\n' > "$BADED"; chmod +x "$BADED"
  seed "$S"; bout="$(printf 'YRdq' | HOME="$S" VISUAL= EDITOR="$BADED" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$bout" | grep -qaF 'bulk-rename: some renames failed' && [ -e "$S/a.txt" ] && echo Y)" "Y" "bulk-rename failure flashes (files intact)"

  # r with entries selected (space): they open in $EDITOR, and its changes rename them
  seed "$S"; printf 'j  rq' | HOME="$S" VISUAL= EDITOR="$ED" fff_run "$be" "$S" >/dev/null 2>&1
  ok "$be" "$([ -e "$S/r_a.txt" ] && [ -e "$S/r_b.txt" ] && [ -d "$S/sub" ] && echo Y)" "Y" "r on a selection renames in \$EDITOR"
  # swapping two names keeps both files (a two-step rename, nothing overwritten)
  SWAP="$WORK/swap-ed.sh"; printf '#!/bin/sh\nprintf "b.txt\\na.txt\\n" > "$1"\n' > "$SWAP"; chmod +x "$SWAP"
  seed "$S"; echo A > "$S/a.txt"; echo B > "$S/b.txt"
  printf 'j  rq' | HOME="$S" VISUAL= EDITOR="$SWAP" fff_run "$be" "$S" >/dev/null 2>&1
  ok "$be" "$(cat "$S/a.txt" "$S/b.txt" | tr -d '\n'; ls -A "$S" | grep -c axfm-rename)" "BA0" "bulk-rename swaps two names"
  # a deleted line, an emptied line, a name already taken outside the selection: nothing renamed,
  # a message says why, and the selection stays for another try (a second r with the good editor)
  DEL1="$WORK/del-ed.sh"; printf '#!/bin/sh\nsed -i 1d "$1"\n' > "$DEL1"; chmod +x "$DEL1"
  seed "$S"; dout="$(printf 'j  rdq' | HOME="$S" VISUAL= EDITOR="$DEL1" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$dout" | grep -qaF '1 names for 2 files, nothing renamed' && [ -e "$S/a.txt" ] && [ -e "$S/b.txt" ] && echo Y)" "Y" "bulk-rename: a deleted line renames nothing"
  EMP="$WORK/emp-ed.sh"; printf '#!/bin/sh\nsed -i "1s/.*//" "$1"\n' > "$EMP"; chmod +x "$EMP"
  seed "$S"; eout="$(printf 'j  rdq' | HOME="$S" VISUAL= EDITOR="$EMP" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$eout" | grep -qaF 'an empty name, nothing renamed' && [ -e "$S/b.txt" ] && echo Y)" "Y" "bulk-rename: an empty line renames nothing"
  TAKEN="$WORK/taken-ed.sh"; printf '#!/bin/sh\nsed -i "1s/.*/sub/" "$1"\n' > "$TAKEN"; chmod +x "$TAKEN"
  seed "$S"; tout="$(printf 'j  rdq' | HOME="$S" VISUAL= EDITOR="$TAKEN" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$tout" | grep -qaF 'sub already exists, nothing renamed' && [ -e "$S/a.txt" ] && [ -d "$S/sub" ] && echo Y)" "Y" "bulk-rename: a taken name renames nothing"
  # the selection is kept after a refusal: an editor that deletes a line the first time and adds
  # r_ the second; d dismisses the message, r opens the same two files again
  TWICE="$WORK/twice-ed.sh"
  printf '#!/bin/sh\nif [ -e "%s/twice.done" ]; then sed -i "s/^/r_/" "$1"; else sed -i 1d "$1"; touch "%s/twice.done"; fi\n' "$WORK" "$WORK" > "$TWICE"; chmod +x "$TWICE"
  rm -f "$WORK/twice.done"; seed "$S"
  printf 'j  rdrq' | HOME="$S" VISUAL= EDITOR="$TWICE" fff_run "$be" "$S" >/dev/null 2>&1
  ok "$be" "$([ -e "$S/r_a.txt" ] && [ -e "$S/r_b.txt" ] && echo Y)" "Y" "bulk-rename: the selection stays after a refusal"

  # preview rules from config.lua. Pane rules print into the pane: by extension (any case; the first
  # matching row wins), by mime type, and by axfm's extension group (an empty .mp3 is audio)
  pvcfg() { mkdir -p "$S/.config/axfm"; printf '%b' "$1" > "$S/.config/axfm/config.lua"; }
  seed "$S"; pvcfg 'local previews = {\n  { match = "*.TXT", action = "echo PREVIEW-OF %s" },\n  { match = "*.txt", action = "echo SECOND %s" },\n}\n'
  pout="$(printf 'jq' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$pout" | grep -qaF 'PREVIEW-OF' && ! printf '%s' "$pout" | grep -qaF 'SECOND' && echo Y)" "Y" "preview rule by extension (first match wins)"
  seed "$S"; printf 'hello\n' > "$S/notes"; pvcfg 'local previews = { { match = "text/*", action = "echo MIME-RULE" } }\n'
  pout="$(printf 'jjjq' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$pout" | grep -qaF 'MIME-RULE' && echo Y)" "Y" "preview rule by mime type"
  seed "$S"; : > "$S/x.mp3"; pvcfg 'local previews = { { match = "audio/*", action = "echo AUDIO-RULE" } }\n'
  pout="$(printf 'jjjq' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$pout" | grep -qaF 'AUDIO-RULE' && echo Y)" "Y" "preview rule by extension group (audio/*)"
  # a config dated 1970 (home-manager links into /nix/store) is still re-read when its contents change
  seed "$S"; pvcfg 'local previews = { { match = "*.txt", action = "echo RULE-ONE" } }\n'; touch -d @1 "$S/.config/axfm/config.lua"
  printf 'q' | HOME="$S" fff_run "$be" "$S" >/dev/null 2>&1
  pvcfg 'local previews = { { match = "*.txt", action = "echo RULE-TWO" } }\n'; touch -d @1 "$S/.config/axfm/config.lua"
  pout="$(printf 'jq' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$pout" | grep -qaF 'RULE-TWO' && echo Y)" "Y" "config.lua dated 1970 is re-read after a change"
  # a read-only config (store files are 0444): axfm's copy of it stays writable, so the next change
  # replaces it without mv asking on the terminal
  chmod 444 "$S/.config/axfm/config.lua"; rm -f "$S/.cache/axfm/config.lua.read"
  printf 'q' | HOME="$S" fff_run "$be" "$S" >/dev/null 2>&1
  ok "$be" "$([ -w "$S/.cache/axfm/config.lua.read" ] && echo Y)" "Y" "the copy of a read-only config.lua is writable"
  chmod 644 "$S/.config/axfm/config.lua"
  # a background (&) rule runs while the cursor is on the file: started once (a refresh keeps it),
  # stopped when the cursor moves away (axfm still running), nothing left after quitting
  PL="$WORK/play.log"; PLAY="$WORK/play.sh"; rm -f "$PL"
  printf '#!/bin/sh\necho "start $1" >> %s\ntrap "echo stop >> %s; exit" TERM\nsleep 30 &\nwait\n' "$PL" "$PL" > "$PLAY"; chmod +x "$PLAY"
  seed "$S"; : > "$S/x.mp3"; pvcfg "local previews = { { match = \"audio/*\", action = \"&$PLAY %s\" } }\n"
  waitfor() { for _ in $(seq 100); do grep -qx "$1" "$PL" 2>/dev/null && return 0; sleep 0.1; done; return 1; }
  { printf 'jjje'; waitfor "start $S/x.mp3"; printf 'k'; waitfor stop; cp "$PL" "$WORK/play.snap" 2>/dev/null; printf 'q'; } \
    | HOME="$S" fff_run "$be" "$S" >/dev/null 2>&1
  sleep 0.3
  ok "$be" "$(tr '\n' ' ' < "$WORK/play.snap" 2>/dev/null)$(ps -eo args | grep -c "^/bin/sh $PLAY")" "start $S/x.mp3 stop 0" "background preview rule: start, keep, stop on move"
  rm -f "$WORK/play.snap"

  # F: filter to a substring — the filtered frame lists only matches. The cumulative capture also
  # holds the initial (unfiltered) frame, so assert by OCCURRENCE COUNT: a.txt appears once (initial
  # only) while b.txt appears twice (initial + filtered), i.e. the filter really hid a.txt.
  seed "$S"; fout="$(printf 'Fb.txt\nq' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  na="$(printf '%s' "$fout" | grep -oaF 'a.txt' | wc -l | tr -d ' ')"
  nb="$(printf '%s' "$fout" | grep -oaF 'b.txt' | wc -l | tr -d ' ')"
  ok "$be" "$([ "$na" = 1 ] && [ "$nb" -ge 2 ] && echo Y)" "Y" "filter (F hides non-matches)"

  # o: cycle the sort flag → persisted to the sandboxed ~/.cache/axfm/sort (name→size = -S).
  seed "$S"; printf 'oq' | HOME="$S" fff_run "$be" "$S" >/dev/null 2>&1
  ok "$be" "$([ "$(cat "$S/.cache/axfm/sort" 2>/dev/null)" = "-S" ] && echo Y)" "Y" "sort toggle (o)"

  # J/K scroll the TEXT preview: select a tall file (G = last entry = tall.txt), compare the highest
  # LINE<n> visible with no scroll vs after two J presses — scrolling must reveal higher line numbers.
  # (Pane is on headlessly: stty-size fails on the pipe → 80-col fallback ≥ splitMin.)
  seed "$S"; seq 1 300 | sed 's/^/LINE/' > "$S/tall.txt"
  mx() { printf '%s' "$1" | grep -oaE 'LINE[0-9]+' | sed 's/LINE//' | sort -n | tail -1; }
  s1="$(printf 'Gq'   | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  s2="$(printf 'GJJq' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  m1="$(mx "$s1")"; m2="$(mx "$s2")"
  ok "$be" "$([ -n "$m1" ] && [ -n "$m2" ] && [ "$m2" -gt "$m1" ] && echo Y)" "Y" "preview scroll (J reveals lower lines)"

  # code preview: a .rs file (code extension) goes through the highlight path; without `bat` on PATH
  # it falls back to sed in-shell, so the source still renders (drawLinesAnsi/clipAnsi on plain text).
  seed "$S"; printf 'fn uniquetoken() {}\n' > "$S/code.rs"
  cout="$(printf 'Gq' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$cout" | grep -qaF 'uniquetoken' && echo Y)" "Y" "code preview renders (bat→sed fallback)"

  # incremental search: start on a.txt (sel 0), type /zmark then Enter → cursor jumps to zmark.txt,
  # whose preview shows its content. The jump happens while typing (search renders per keystroke).
  seed "$S"; printf 'ZPREVIEW\n' > "$S/zmark.txt"
  iout="$(printf '/zmark\nq' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$iout" | grep -qaF 'ZPREVIEW' && echo Y)" "Y" "incremental search jumps to match"

  # u undo-trash: trash a.txt (g top=sub, j=a.txt, d trash, y confirm), then u restores it to its
  # original path. One session: trash → listing drops a.txt → u → a.txt back, trash emptied.
  seed "$S"; run "$be" "$S" 'gjdyuq'
  ok "$be" "$([ -e "$S/a.txt" ] && [ ! -e "$S/.local/share/axfm/trash/a.txt" ] && echo Y)" "Y" "trash undo (u restores)"

  # $LS_COLORS: dir uses di=, a *.png uses the ext rule. Cursor moved off the dir (j) so sub/ shows
  # its di color (not the reverse cursor). Assert both configured SGR codes appear in the frame.
  seed "$S"; : > "$S/pic.png"
  lcout="$(printf 'jq' | LS_COLORS='di=01;32:*.png=01;31' HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$lcout" | grep -qaF "$(printf '\033[01;32m')" && printf '%s' "$lcout" | grep -qaF "$(printf '\033[01;31m')" && echo Y)" "Y" "LS_COLORS (di + *.png)"

  # config.lua `colors`: HEX #RRGGBB → truecolor SGR (38;2;R;G;B) + config OVERRIDES $LS_COLORS. di=#F54927
  # → 38;2;245;73;39 on the non-cursor dir (j moves off it); a *.png hex rule applies to pic.png. Env sets
  # di=01;32 which the config must beat. Also a raw-SGR value (0;33) passes through on *.txt.
  seed "$S"; mkdir -p "$S/.config/axfm"; : > "$S/pic.png"; : > "$S/note.txt"
  printf 'local colors = {\n  { match = "di", color = "#F54927" },\n  { match = "*.png", color = "#5FA8FF" },\n  { match = "*.txt", color = "0;33" },\n}\n' > "$S/.config/axfm/config.lua"
  hxout="$(printf 'jq' | LS_COLORS='di=01;32' HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$hxout" | grep -qaF "$(printf '\033[38;2;245;73;39m')" && printf '%s' "$hxout" | grep -qaF "$(printf '\033[38;2;95;168;255m')" && printf '%s' "$hxout" | grep -qaF "$(printf '\033[0;33m')" && ! printf '%s' "$hxout" | grep -qaF "$(printf '\033[01;32m')" && echo Y)" "Y" "config colors (hex #RRGGBB + override \$LS_COLORS)"

  # CATEGORY match: "image/*" colours every image extension at once. A .png and a .jpg (no per-ext rule)
  # both get the category colour; cursor parked on a non-image (g=top=sub/) so both images are non-cursor.
  seed "$S"; mkdir -p "$S/.config/axfm"; : > "$S/a.png"; : > "$S/b.jpg"
  printf 'local colors = {\n  { match = "image/*", color = "#F54927" },\n}\n' > "$S/.config/axfm/config.lua"
  ctout="$(printf 'gq' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$([ "$(printf '%s' "$ctout" | grep -oaF "$(printf '\033[38;2;245;73;39m')" | wc -l)" -ge 2 ] && echo Y)" "Y" "config colors (category image/*)"

  # `icon_color`: the glyph in its own colour, the name in `color` (sub/ and b.txt are off the cursor
  # after j); a row with only `icon_color` (*.txt) must not become a TEXT colour — the colours cache
  # gets di's `color` (17;34;51), never its icon colour, and no *.txt entry at all.
  seed "$S"; mkdir -p "$S/.config/axfm"
  printf 'local colors = {\n  { match = "di", color = "#112233", icon_color = "#445566" },\n  { match = "*.txt", icon_color = "#778899" },\n}\n' > "$S/.config/axfm/config.lua"
  icout="$(printf 'jq' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$icout" | grep -qaF "$(printf '\033[38;2;68;85;102m')" && printf '%s' "$icout" | grep -qaF "$(printf '\033[38;2;17;34;51m')" && printf '%s' "$icout" | grep -qaF "$(printf '\033[38;2;119;136;153m')" && grep -qF 'di=38;2;17;34;51:' "$S/.cache/axfm/colors" && ! grep -qF '68;85;102' "$S/.cache/axfm/colors" && ! grep -qF '*.txt' "$S/.cache/axfm/colors" && echo Y)" "Y" "config icon_color (own colour, never a text colour)"

  # the catch-all `match = "*"` (yazi's `mime = "*"`): files no other rule colours take it (a.txt,
  # b.txt — off the cursor after G), while `di` keeps its own colour (sub/)
  seed "$S"; mkdir -p "$S/.config/axfm"
  printf 'local colors = {\n  { match = "di", color = "#040506" },\n  { match = "*", color = "#010203" },\n}\n' > "$S/.config/axfm/config.lua"
  stout="$(printf 'Gq' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$([ "$(printf '%s' "$stout" | grep -oaF "$(printf '\033[38;2;1;2;3m')" | wc -l)" -ge 1 ] && printf '%s' "$stout" | grep -qaF "$(printf '\033[38;2;4;5;6m')" && echo Y)" "Y" "config colors (catch-all *)"

  # the preview of a directory colours each row as its list does: a folder icon without its own
  # `icon_color` takes the directory colour (it was left uncoloured in the preview)
  seed "$S"; mkdir -p "$S/.config/axfm" "$S/sub/inner"
  printf 'local colors = {\n  { match = "di", color = "#040506" },\n}\n' > "$S/.config/axfm/config.lua"
  pvout="$(printf 'q' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$pvout" | grep -qaF "$(printf '\033[38;2;4;5;6m\357\201\273 inner')" && echo Y)" "Y" "directory preview colours its icons as the list"

  # `statusbar = "top"`: the status line on row 1, a blank row, the list from row 3 (the only column-1
  # positions)
  seed "$S"; mkdir -p "$S/.config/axfm"; printf 'statusbar = "top"\n' > "$S/.config/axfm/config.lua"
  sbout="$(printf 'q' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$sbout" | grep -aoE "$(printf '\033')\\[[0-9]+;1H" | sort -u | tr -d '\033' | tr '\n' ' ')" "[1;1H [3;1H " "statusbar = top (status on row 1, a blank row, list from row 3)"

  # `cursor = "round"`: the cursor row has half-circle ends (U+E0B6 … U+E0B4) and is exactly as wide as
  # the rows around it (the caps take the mark column and the cell's last column)
  seed "$S"; mkdir -p "$S/.config/axfm"; printf 'cursor = "round"\n' > "$S/.config/axfm/config.lua"
  rcout="$(printf 'jq' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$rcout" | awk 'BEGIN{RS="\033\\[H"} {last=$0} END{print last}' | python3 -c '
import sys, re
t = re.sub(r"\x1b\[[0-9;?]*[A-Za-z]", "", sys.stdin.buffer.read().decode("utf-8", "replace")).split("\n")
print("Y" if len(t) > 2 and t[1][:1] == "\ue0b6" and t[1][-1:] == "\ue0b4" and len(t[1]) == len(t[0]) == len(t[2]) else "N")')" "Y" "cursor = round (half-circle ends, same width)"

  # `cursor_color`: the bar in that colour (reverse video of it), or each entry's own with "file"
  seed "$S"; mkdir -p "$S/.config/axfm"
  printf 'cursor_color = "#010203"\n' > "$S/.config/axfm/config.lua"
  ccout="$(printf 'jq' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  printf 'local colors = {\n  { match = "*.txt", color = "#040506" },\n}\ncursor_color = "file"\n' > "$S/.config/axfm/config.lua"
  cfout="$(printf 'jq' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$ccout" | grep -qaF "$(printf '\033[7;38;2;1;2;3m')" && printf '%s' "$cfout" | grep -qaF "$(printf '\033[7;38;2;4;5;6m')" && echo Y)" "Y" "cursor_color (a colour, and each entry's own)"

  # symlink target + broken in the status line. Minimal store (ONLY the link) so g/top selects it —
  # not a dir (seed's sub/ sorts first). A broken link shows "-> <target> (broken)".
  rm -rf "$S"; mkdir -p "$S"; ln -s nowhere.xyz "$S/bad.lnk"
  slout="$(printf 'gq' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$slout" | grep -qaF -- '-> nowhere.xyz (broken)' && echo Y)" "Y" "symlink target + broken in status"

  # ? help overlay: lists the key bindings; any key closes it.
  seed "$S"; hout="$(printf '?xq' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$hout" | grep -qaF 'key bindings' && echo Y)" "Y" "help overlay (?)"

  # P copy path: mock wl-copy writes stdin to a file; assert the selected entry's full path lands.
  seed "$S"; mkdir -p "$WORK/cb"; printf '#!/bin/sh\ncat > "%s/clip.out"\n' "$WORK" > "$WORK/cb/wl-copy"; chmod +x "$WORK/cb/wl-copy"
  printf 'Pq' | PATH="$WORK/cb:$PATH" HOME="$S" fff_run "$be" "$S" >/dev/null 2>&1
  ok "$be" "$([ "$(cat "$WORK/clip.out" 2>/dev/null)" = "$S/sub" ] && echo Y)" "Y" "copy path (P)"

  # rename overwrite confirm: a.txt -> b.txt, decline (n) keeps BOTH; no silent clobber.
  seed "$S"; run "$be" "$S" 'jr\x15b.txt\nnq'
  ok "$be" "$([ -e "$S/a.txt" ] && [ -e "$S/b.txt" ] && echo Y)" "Y" "rename overwrite declined (both kept)"

  # per-entry type coloring: a good symlink (ln) and a broken symlink (or) get their LS_COLORS codes.
  # Minimal store so both links are visible non-cursor rows; G puts the cursor on the last (zzz).
  rm -rf "$S"; mkdir -p "$S"; : > "$S/target"; ln -s target "$S/glink"; ln -s nowhere "$S/hbad"; : > "$S/zzz"
  tcout="$(printf 'Gq' | LS_COLORS='ln=01;36:or=01;31' HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$tcout" | grep -qaF "$(printf '\033[01;36m')" && printf '%s' "$tcout" | grep -qaF "$(printf '\033[01;31m')" && echo Y)" "Y" "per-entry coloring (symlink ln + broken or)"

  # b set bookmark + B jump: set mark m at root (b then a SINGLE key m, no Enter), enter sub (l), jump
  # back with B then a SINGLE key m. Final cwd (the cd-file on quit) is root; the bookmark file records it.
  seed "$S"; run "$be" "$S" 'bmlBmq'
  ok "$be" "$([ "$(cat "$S/.cache/axfm/axfm.d" 2>/dev/null)" = "$S" ] && grep -qF "$S" "$S/.cache/axfm/bookmarks" && echo Y)" "Y" "bookmark set + jump (b then B)"

  # i disk usage: flash the recursive size of the selection (sel 0 = sub/) → "sub: <size>" appears.
  seed "$S"; diout="$(printf 'iq' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$diout" | grep -qaF 'sub: ' && echo Y)" "Y" "disk usage flash (i)"

  # digit tab-select (yazi-style): t (2 tabs, active=tab2), l (tab2 → sub), 1 (jump straight to tab1 =
  # root) → final cwd is root, proving a bare digit selects that tab (replaces the old count-prefix motion).
  seed "$S"; run "$be" "$S" 'tl1q'
  ok "$be" "$([ "$(cat "$S/.cache/axfm/axfm.d" 2>/dev/null)" = "$S" ] && echo Y)" "Y" "digit selects tab (1)"

  # paste "working…" flash: copy a.txt into sub (j y k l p) → the yellow banner is emitted, copy lands.
  seed "$S"; wkout="$(printf 'jyklpq' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$wkout" | grep -qaF 'copying 1 item(s)' && [ -e "$S/sub/a.txt" ] && echo Y)" "Y" "paste working flash"

  # t new tab → the tabs file gains a second line; the status bar shows a 2-tab bar.
  seed "$S"; tnout="$(printf 'tq' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$([ "$(wc -l < "$S/.cache/axfm/tabs" 2>/dev/null)" = 2 ] && printf '%s' "$tnout" | grep -qaF '1:' && echo Y)" "Y" "new tab (t)"

  # tab switch: t (2 tabs), l (tab2 → sub), [ (back to tab1 = root) → final cwd is root.
  seed "$S"; run "$be" "$S" 'tl[q'
  ok "$be" "$([ "$(cat "$S/.cache/axfm/axfm.d" 2>/dev/null)" = "$S" ] && echo Y)" "Y" "tab switch (]/[)"

  # tab close: t then T returns to a single tab.
  seed "$S"; printf 'tTq' | HOME="$S" fff_run "$be" "$S" >/dev/null 2>&1
  ok "$be" "$([ "$(wc -l < "$S/.cache/axfm/tabs" 2>/dev/null)" = 1 ] && echo Y)" "Y" "close tab (T)"

  # Lua config remap: ~/.config/axfm/config.lua binds z→doDiskUsage, so z flashes the selection's
  # size (sel 0 = sub) exactly as i would — proving the keymap is parsed and the dispatcher honours it.
  seed "$S"; mkdir -p "$S/.config/axfm"
  printf 'local keys = {\n  { key = "z", action = "doDiskUsage" },\n}\n' > "$S/.config/axfm/config.lua"
  rmout="$(printf 'zq' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$rmout" | grep -qaF 'sub: ' && echo Y)" "Y" "lua config remap (z→doDiskUsage)"

  # Multi-key SEQUENCE: config binds "gh" (g leader → h) to home. From inside sub/, l then g then h
  # lands back at $HOME (= the sandboxed $S); the cd-file written on quit proves the final directory.
  seed "$S"; mkdir -p "$S/.config/axfm"
  printf 'local keys = {\n  { key = "gh", action = "home" },\n}\n' > "$S/.config/axfm/config.lua"
  printf 'lghq' | HOME="$S" fff_run "$be" "$S" >/dev/null 2>&1
  ok "$be" "$([ "$(cat "$S/.cache/axfm/axfm.d" 2>/dev/null)" = "$S" ] && echo Y)" "Y" "multi-key sequence (g h → home)"

  # Shell-command binding: `!`-prefixed action runs a shell command (silent). z → !touch marker.
  seed "$S"; mkdir -p "$S/.config/axfm"
  printf 'local keys = {\n  { key = "z", action = "!touch zzz_ran" },\n}\n' > "$S/.config/axfm/config.lua"
  printf 'zq' | HOME="$S" fff_run "$be" "$S" >/dev/null 2>&1
  ok "$be" "$([ -f "$S/zzz_ran" ] && echo Y)" "Y" "shell-command binding (!touch)"

  # %s placeholder → the selected entry's (safely-quoted) path. Cursor on sub (index 0): z writes its
  # basename to a file; assert the file holds "sub" (proves %s substitution + quoting through sh).
  seed "$S"; mkdir -p "$S/.config/axfm"
  printf 'local keys = {\n  { key = "z", action = "!basename %%s > selname" },\n}\n' > "$S/.config/axfm/config.lua"
  printf 'zq' | HOME="$S" fff_run "$be" "$S" >/dev/null 2>&1
  ok "$be" "$([ "$(cat "$S/selname" 2>/dev/null)" = sub ] && echo Y)" "Y" "shell-command %s (selected path)"

  # `!!`-prefixed action runs INTERACTIVELY (on the real terminal, output NOT suppressed) — for commands
  # that prompt (sudo / zfs passphrase / editor). Assert its stdout reaches the captured frame, whereas a
  # plain `!` command's output is swallowed (the preceding tests rely on that suppression).
  seed "$S"; mkdir -p "$S/.config/axfm"
  printf 'local keys = {\n  { key = "z", action = "!!echo TTYPROOF" },\n}\n' > "$S/.config/axfm/config.lua"
  ttyout="$(printf 'zq' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$ttyout" | grep -qaF 'TTYPROOF' && echo Y)" "Y" "interactive shell-command (!! not suppressed)"

  # `cd <path>` action navigates into that dir (absolute path). Put a marker inside sub/, bind z to cd
  # there, assert the post-z frame lists the marker (proves the cwd changed into sub/).
  seed "$S"; mkdir -p "$S/.config/axfm"; : > "$S/sub/cdmarker.txt"
  printf 'local keys = {\n  { key = "z", action = "cd %s/sub" },\n}\n' "$S" > "$S/.config/axfm/config.lua"
  cdout="$(printf 'zq' | HOME="$S" fff_run "$be" "$S" 2>/dev/null)"
  ok "$be" "$(printf '%s' "$cdout" | grep -qaF 'cdmarker.txt' && echo Y)" "Y" "cd <path> action (jump into dir)"

  # Multi-action combining an interactive `!!` step THEN a `cd` jump (the unlock-pool-and-open idiom):
  # z makes a dir via !!, then cd's into it; assert the marker file inside is listed after.
  seed "$S"; mkdir -p "$S/.config/axfm"
  printf 'local keys = {\n  { key = "z", action = { "!!mkdir -p %s/pool", "cd %s/pool" } },\n}\n' "$S" "$S" > "$S/.config/axfm/config.lua"
  printf 'zfinside\nq' | HOME="$S" fff_run "$be" "$S" >/dev/null 2>&1
  ok "$be" "$([ -f "$S/pool/inside" ] && echo Y)" "Y" "multi-action !! then cd (ran in new cwd)"

  # Multi-action: a named function AND an inline list both run their items in order. z→named Two,
  # x→inline pair; each touches two markers. Asserts all four exist (both surfaces, sequencing).
  seed "$S"; mkdir -p "$S/.config/axfm"
  printf 'local Two = { "!touch F1", "!touch F2" }\nlocal keys = {\n  { key = "z", action = "Two" },\n  { key = "x", action = { "!touch G1", "!touch G2" } },\n}\n' > "$S/.config/axfm/config.lua"
  printf 'zxq' | HOME="$S" fff_run "$be" "$S" >/dev/null 2>&1
  ok "$be" "$([ -f "$S/F1" ] && [ -f "$S/F2" ] && [ -f "$S/G1" ] && [ -f "$S/G2" ] && echo Y)" "Y" "multi-action (named fn + inline list)"

  # Built-in + shell mix, in order: {"down","!basename %s > out"}. Cursor 0=sub; `down` moves to a.txt
  # BEFORE the shell records the selection → out holds "a.txt" (proves order + the built-in ran).
  seed "$S"; mkdir -p "$S/.config/axfm"
  printf 'local keys = {\n  { key = "z", action = { "down", "!basename %%s > out" } },\n}\n' > "$S/.config/axfm/config.lua"
  printf 'zq' | HOME="$S" fff_run "$be" "$S" >/dev/null 2>&1
  ok "$be" "$([ "$(cat "$S/out" 2>/dev/null)" = a.txt ] && echo Y)" "Y" "multi-action built-in+shell order"
done

if [ "$fail" = 0 ]; then
  echo "OK: axfm.axi navigates + operates correctly, identically on ${backends[*]}"
else
  echo "FAIL: file-manager differences above"
  exit 1
fi
