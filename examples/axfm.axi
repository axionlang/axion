-- axfm.axi — a rewrite of `fff` (dylanaraps/fff, "fucking fast file-manager") in Axión.
-- The third flagship: a scrolling, colored, marked-files file manager with a full command line.
-- GC-free + memory-safe by construction; runs identically on interp / --dev / --release.
--
-- Keys (fff defaults): j/k or ↓/↑ move · g/G top/bottom · l/→/Enter open · h/← parent
--   . toggle hidden · e refresh · - previous dir · ~ home · 1-9 favourites (FFF_FAV<n>) · : go dir
--   b set bookmark · B jump to bookmark · i size (du) · <N>j/<N>k/<N>G count-prefixed motion
--   t new tab · T close tab · ] / [ next / prev tab (tabs persist only within a session)
--   / search (incremental — jumps as you type; Enter confirm, Esc cancel) · ; / , next / prev match
--   o cycle sort (name/size/mtime) · F filter
--   J/K scroll the preview (text/dir/archive)
--   ! shell · n mkdir · f mkfile · r rename (edits the current name; with a selection: its names
--   in $EDITOR) · x attributes(stat) · X chmod±x
--   prompts: ←/→ Home/End Backspace/Delete, Ctrl-A/E/B/F, Ctrl-U/K (delete before/after the
--   cursor), Ctrl-W (the word before it), Tab completes, Esc cancels
--   space select (and move down) · y/m/s mark (cp/mv/ln; with a selection: for the selection)
--   a marked entry shows a coloured bar (cyan selected · green copy · orange move · purple link;
--   red on the entries a trash prompt is about)
--   Y/M/S mark all · c clear marks · p paste · d send to trash (the selection, else the entry under
--   the cursor) · D send all to trash (both ask Y/n: Enter trashes)
--   u undo-trash (restore last trashed) · R bulk-rename (the marked entries in $EDITOR) · P copy path to clipboard · ? help · q quit
--
-- Preview rules (config.lua `previews`): `{ match = "audio/*", action = "&mpg123 -q %s" }` — a plain
-- action's output fills the pane, an `&` action plays in the background while the cursor rests on
-- the file (stopped when it moves). See examples/axfm-config.lua.
--
-- Live preview: a split pane (right half) previews the SELECTED entry as the cursor moves —
--   directories as an `ls`, text as `head`, binaries as a `file` description. IMAGES render as real
--   pixels via the terminal graphics protocol (`kitten icat`, else `img2sixel`); VIDEOS render an
--   extracted frame (ffmpegthumbnailer, else ffmpeg) the same way. Rendered sixels + video thumbnails
--   are cached under ~/.cache/axfm so a revisit is instant; a decode runs in the background and the
--   picture appears when it is ready, so keys never wait for one. With no graphics tool a textual header +
--   hint is shown instead. The pane drops to a full-width list on a narrow terminal.
-- Usage: source scripts/axfm-wrapper.sh from your shell rc (nushell: axfm-wrapper.nu) and run `axfm
--   [DIR]`. The wrapper gives
--   cd-on-quit (axfm writes its last dir to ~/.cache/axfm/axfm.d; a child can't cd its parent shell)
--   AND a `trap` that always restores the terminal — Axión has no signal handlers, so without it a
--   SIGINT/SIGTERM/kill or crash would leave the alt-screen up with echo off (a clean q/EOF resets).
-- Honest scope vs fff: list colors honour $LS_COLORS — dirs (`di`), symlinks (`ln`), broken links
-- (`or`), executables (`ex`), and extensions (`*.ext`) — with a built-in palette fallback; per-entry
-- types for the visible window are classified in one bounded shell fork per frame (visTypes), and
-- the SELECTED symlink's target (+ broken state) is shown in the status line. Axión has no SIGWINCH,
-- so a resize is caught by POLLING `stty size` every 500 ms while idle (on a
-- tty) and redrawing when it changes — not instant, but automatic (`e` still forces a refresh). A
-- plain Esc resolves at once — follow-on arrow bytes are read with readKeyTimeout (25 ms). The
-- command line reads keys directly (chr/readKey), so tab-completion and live-search need no readLine.

------------------------------------------------------------------- shell-safety + path helpers

-- POSIX single-quote for safe `sh -c` interpolation (byte 39 = `'`); injection-proof for any input.
shQuote :: String -> String
shQuote s = strAppend "'" (strAppend (shEsc s 0 (strLen s)) "'")
shEsc :: String -> Int -> Int -> String
shEsc s i n = strConcat (shEscParts s i n)
-- the pieces, joined once by `shEsc` (growing a String with `++` copies it at every step)
shEscParts :: String -> Int -> Int -> List String
shEscParts s i n =
  if i >= n then Nil
  else (if charAt i s == '\'' then Cons "'\\''" (shEscParts s (i + 1) n)
        else Cons (substr i 1 s) (shEscParts s (i + 1) n))

-- Path join: avoid a double slash after a trailing "/".
(</>) :: String -> String -> String
(</>) a b
  | hasSuffix "/" a = strAppend a b
  | otherwise       = strAppend a (strAppend "/" b)

-- A FRESH copy (substr allocates) — the safe way to pull a value out of an owned list (no alias).
dup :: String -> String
dup s = substr 0 (strLen s) s

-- Drop the trailing "/" that `ls -p` puts on directories (fresh copy either way).
stripSlash :: String -> String
stripSlash s = if hasSuffix "/" s then substr 0 (strLen s - 1) s else dup s

------------------------------------------------------------------- ANSI (the `\e` escape is ESC)

esc :: String
esc = "\x1b"

-- CSI sequence: ESC [ <body>.
csi :: String -> String
csi s = esc ++ "[" ++ s

-- Wrap s in the SGR color `c`, then reset.
paint :: String -> String -> String
paint c s = csi (c ++ "m") ++ s ++ csi "m"

-- Alt screen + hide cursor + clear (setup); undo it all (reset). Line-wrap left on (harmless).
setupSeq :: String
setupSeq = strAppend (csi "?1049h") (strAppend (csi "?25l") (csi "2J"))
resetSeq :: String
resetSeq = strAppend (csi "?25h") (strAppend (csi "2J") (csi "?1049l"))
-- Home the cursor + clear the whole screen (each frame).
homeClear :: String
homeClear = strAppend (csi "2J") (csi "H")

------------------------------------------------------------------- terminal size + directory listing

-- Terminal rows via `stty size` ("LINES COLS"); default 24 on a pipe (non-tty) where stty fails.
firstWord :: String -> String
firstWord s = pick 0 (words s)
termRows :: Int -> Int
termRows dummy = fromMaybe 24 (readInt (firstWord (runCapture "stty size")))
-- Terminal columns: the SECOND word of `stty size`; default 80 on a pipe (non-tty) where stty fails.
termCols :: Int -> Int
termCols dummy = colsOf (runCapture "stty size")
-- Parse COLS from an already-captured `stty size` string ("LINES COLS") — pure, no subprocess, so a
-- frame can `stty` once and reuse the result. 80 if absent.
colsOf :: String -> Int
colsOf sz = fromMaybe 80 (readInt (pick 1 (words sz)))

-- Max list rows in the viewport (leave 2 rows: a header and the status line).
maxItems :: Int -> Int
maxItems rows = if rows - 3 < 1 then 1 else rows - 3

------------------------------------------------------------------- split-pane geometry

-- Below this width there is no room for a preview pane — the list stays full-width (as classic fff).
splitMin :: Int
splitMin = 60
-- Left list column width: half the screen when wide enough, else the whole width (preview off).
listWidth :: Int -> Int
listWidth cols = if cols >= splitMin then cols / 2 else cols
-- 1-based start column of the preview pane (just right of the "│" separator at listWidth + 1).
paneX :: Int -> Int
paneX cols = listWidth cols + 2
-- Preview content width (columns paneX..cols); non-positive when the list is full-width.
paneW :: Int -> Int
paneW cols = cols - paneX cols + 1
-- Is the pane wide enough to be worth drawing?
previewOn :: Int -> Bool
previewOn cols = paneW cols > 4

-- One `ls` listing the dir DIRECTORIES-FIRST with a trailing "/" on dirs (no per-entry `test -d`).
-- `hidden`=1 shows dotfiles (-A). One subprocess per frame, not one per entry. The sort flag and
-- the active filter are read from ~/.cache/axfm/{sort,filter} IN THE SAME subshell (no extra fork):
-- $o appends an ls sort flag (""=name, -S=size, -t=mtime), and a non-empty $fq pipes the listing
-- through `grep -iF` so the whole view (and every op derived from it) filters consistently.
lsCmd :: String -> Int -> String
lsCmd cwd hidden =
  strAppend "o=''; [ -r \"$HOME/.cache/axfm/sort\" ] && read o < \"$HOME/.cache/axfm/sort\" 2>/dev/null; fq=''; [ -r \"$HOME/.cache/axfm/filter\" ] && read fq < \"$HOME/.cache/axfm/filter\" 2>/dev/null; "
    (strAppend (if hidden == 1 then "ls -Ap --group-directories-first $o -- " else "ls -p --group-directories-first $o -- ")
      (strAppend (shQuote cwd)
        " 2>/dev/null | { if [ -n \"$fq\" ]; then grep -iF -- \"$fq\"; else cat; fi; }"))
entriesRaw :: String -> Int -> List String
entriesRaw cwd hidden = lines (runCapture (lsCmd cwd hidden))
nEntries :: String -> Int -> Int
nEntries cwd hidden = length (entriesRaw cwd hidden)

-- The sel-th raw entry (still with any trailing "/") as a FRESH copy; "" if out of range.
pick :: Int -> List String -> String
pick i xs = case xs of
  Nil -> ""
  Cons y ys -> if i == 0 then dup y else pick (i - 1) ys

-- WINDOWED line access over the cached `ls` string, so a frame touches only the ~screenful it shows
-- instead of re-parsing all N lines into a fresh list every keystroke (the 5000-file freeze: `lines`
-- allocates one String per entry, and `countLines raw` walked them all — O(N) ALLOCS per key).
-- `countLines` counts newlines with NO allocation; `windowLines`/`lineAt` scan to the wanted line
-- offset (no alloc) and materialise only the lines asked for. All O(offset)-scan + O(count)-alloc.
countLines :: String -> Int
countLines s = clGo s 0 (strLen s)
clGo :: String -> Int -> Int -> Int
clGo s i n = if i >= n then 0 else let j = findChar 10 s i n in 1 + (if j + 1 >= n then 0 else clGo s (j + 1) n)
-- Byte offset where line `idx` begins (strLen when past the end).
lineOffset :: String -> Int -> Int
lineOffset s idx = loGo s idx 0 (strLen s)
loGo :: String -> Int -> Int -> Int -> Int
loGo s idx i n = if idx <= 0 || i >= n then i else loGo s (idx - 1) (findChar 10 s i n + 1) n
-- Up to `count` lines starting at line `start`, as a fresh List (aligned so head = entry `start`).
windowLines :: String -> Int -> Int -> List String
windowLines s start count = wlGo s (lineOffset s start) (strLen s) count
wlGo :: String -> Int -> Int -> Int -> List String
wlGo s i n left =
  if left <= 0 || i >= n then Nil
  else let j = findChar 10 s i n in Cons (substr i (j - i) s) (wlGo s (j + 1) n (left - 1))
-- The single line at index `idx` (fresh copy), "" if past the end — the windowed twin of `pick`.
lineAt :: String -> Int -> String
lineAt s idx = let i = lineOffset s idx in if i >= strLen s then "" else substr i (findChar 10 s i (strLen s) - i) s

-- The selected entry's NAME (slash stripped) and full PATH.
selName :: String -> Int -> Int -> String
selName cwd hidden sel = stripSlash (pick sel (entriesRaw cwd hidden))
selPath :: String -> Int -> Int -> String
selPath cwd hidden sel = cwd </> selName cwd hidden sel

------------------------------------------------------------------- marked files (newline-joined paths)

-- Is `p` one of the newline-joined lines of `m`?
markedHas :: String -> String -> Bool
markedHas m p = elemBy p (lines m)

-- Toggle `p` in the marked set: drop it if present, else append a line.
markToggle :: String -> String -> String
markToggle m p =
  if markedHas m p
  then unlines (filter (neStr p) (lines m))
  else strAppend m (strAppend p "\n")

neStr :: String -> String -> Bool
neStr a b = not (a == b)

-- y/m/s: with entries selected by space and no operation chosen yet, choose it for them; otherwise
-- toggle the entry under the cursor for that operation (fff's marking).
markFor :: String -> String -> String -> String
markFor marked prog path =
  if strLen prog == 0 && markCount marked > 0 then dup marked else markToggle marked path

-- Count of marked paths.
markCount :: String -> Int
markCount m = length (filter nonEmpty (lines m))
nonEmpty :: String -> Bool
nonEmpty s = strLen s > 0

------------------------------------------------------------------- scroll viewport

-- First visible index. EDGE scrolling (not centered): the top stays anchored through the whole first
-- screenful (so the top entry doesn't scroll off at the midpoint), then once the cursor would leave the
-- bottom it scrolls one row at a time, pinning the cursor to the last visible row.
viewStart :: Int -> Int -> Int -> Int
viewStart sel total mx =
  if total <= mx then 0
  else if sel < mx then 0
  else sel - mx + 1

-- Render the visible window [start, start+mx) of the list, each row clipped/padded to `listW` cells
-- and followed by the "│" separator when `prev` (a preview pane sits to the right). homeClear wipes
-- the whole screen each frame, so no per-row clear-to-EOL is needed (it would eat the preview).
-- Draws the visible rows [start,endIdx). `tys` carries the type chars for JUST that window (from
-- visTypes, aligned so its head = the entry at index `start`): consumed only inside the window, left
-- untouched while skipping rows before it. If `tys` runs short (e.g. a stale/empty types cache) the row
-- is still drawn with a default file type — the ENTRY is never dropped, only its colour defaults.
-- `win` is ALREADY the visible window (lines [start, start+mx) from `windowLines`), aligned with `tys`;
-- `row` is the entry index of win's head (= start), used only for the cursor-highlight (`row == sel`).
-- No skip-walk over the whole list — O(window). `lsc` = $LS_COLORS, read once per frame and threaded in.
drawRows :: String -> String -> List String -> List String -> Int -> Int -> String -> String -> String -> Int -> Bool -> String
drawRows lsc icfg win tys row sel marked prog cwd listW prev = strConcat (drawRowsParts lsc icfg win tys row sel marked prog cwd listW prev)
-- the pieces, joined once by `drawRows` (growing a String with `++` copies it at every step)
drawRowsParts :: String -> String -> List String -> List String -> Int -> Int -> String -> String -> String -> Int -> Bool -> List String
drawRowsParts lsc icfg win tys row sel marked prog cwd listW prev = case win of
  Nil -> Nil
  Cons y ys -> case tys of
    Nil -> Cons (rowFor lsc icfg y (fallbackTy y) row sel marked prog cwd listW prev)
                      (drawRowsParts lsc icfg ys Nil (row + 1) sel marked prog cwd listW prev)
    Cons ty tyss -> Cons (rowFor lsc icfg y ty row sel marked prog cwd listW prev)
                      (drawRowsParts lsc icfg ys tyss (row + 1) sel marked prog cwd listW prev)
-- When the background type classifier hasn't landed yet (no cached types), colour by what the listing
-- already tells us for free: a trailing `/` (from `ls -p`) ⇒ a directory, everything else a plain file.
fallbackTy :: String -> String
fallbackTy y = if hasSuffix "/" y then "d" else "f"

-- The first column of a row (yazi's marker): a coloured bar when `full` is marked — by what it is
-- marked for — else a space. Literals and fresh strings only (never a let-bound conditional heap value).
markBar :: String -> String -> String -> String
markBar marked prog full = if markedHas marked full then paint (barSgr prog) "▌" else " "
-- cyan selected (space) · green copy · orange move · purple link · red trash (shown while its
-- [Y/n] prompt is up)
barSgr :: String -> String
barSgr prog =
  if prog == "cp -R" then "38;2;158;206;106"
  else if prog == "mv" then "38;2;255;158;100"
  else if prog == "ln -s" then "38;2;187;154;247"
  else if prog == "trash" then "38;2;247;118;142"
  else "38;2;125;207;255"

-- Clip to at most w cells (ASCII), right-pad with spaces to exactly w — a fixed-width cell. Sizing
-- the PLAIN text before coloring keeps ANSI escapes out of the width count.
clip :: String -> Int -> String
clip s w = if strLen s > w then substr 0 w s else dup s
-- Clip to at most `w` VISIBLE columns, passing ANSI escape sequences through UNCOUNTED — so a
-- syntax-highlighted line is cut by its visible width, not its color bytes, and a cut never lands
-- mid-escape. Trailing escapes (a line-end reset) still pass even past `w`. For code previews.
clipAnsi :: String -> Int -> String
clipAnsi s w = clipGo s 0 (strLen s) 0 w
clipGo :: String -> Int -> Int -> Int -> Int -> String
clipGo s i n vis w = strConcat (clipGoParts s i n vis w)
clipGoParts :: String -> Int -> Int -> Int -> Int -> List String
clipGoParts s i n vis w =
  if i >= n then Nil
  else if charAt i s == '\e'
  then let j = escEnd s (i + 1) n in Cons (substr i (j - i) s) (clipGoParts s j n vis w)
  else if vis >= w then clipGoParts s (i + 1) n vis w
  else Cons (substr i 1 s) (clipGoParts s (i + 1) n (vis + 1) w)
-- Index just past an ANSI escape that starts at ESC: a CSI (ESC[) runs to a final byte @..~ (64..126);
-- any other escape consumes one following byte.
escEnd :: String -> Int -> Int -> Int
escEnd s i n =
  if i >= n then n
  else if charAt i s == '[' then escFinal s (i + 1) n
  else i + 1
escFinal :: String -> Int -> Int -> Int
escFinal s i n =
  if i >= n then n
  else if (charAt i s >= 64) && (charAt i s <= 126) then i + 1
  else escFinal s (i + 1) n
-- `n` spaces in O(n): double a seed string up to length (O(n) total copies), then clip — NOT the old
-- `" " ++ spaces (n-1)` which re-copied the tail each step (O(n²), and this runs per cell per frame).
spaces :: Int -> String
spaces n = if n <= 0 then "" else substr 0 n (grow " " n)
grow :: String -> Int -> String
grow s need = if strLen s >= need then s else grow (strAppend s s) need
fit :: String -> Int -> String
fit s w = let c = clip s w in strAppend c (spaces (w - strLen c))
-- In split mode pad to the column so the "│" separator lines up; full-width just clips (original look).
sizedCell :: String -> Int -> Bool -> String
sizedCell plain listW prev = if prev then fit plain listW else clip plain listW

-- Color a fixed-width cell: reverse-video for the cursor row, else the SGR `col` (a dir/extension
-- color, "" = default). Both arms consume `cell` via `paint` (empty SGR = reset) → no mixed return.
colorCell :: String -> Int -> Int -> String -> String
colorCell cell i sel col =
  if i == sel then paint (cursorSgr col) cell
  else paint col cell

------------------------------------------------------------------- type / extension colors

-- The extension (after the LAST '.'), lowercased via the prelude's `toLower`/`lastIndex`;
-- "" if the name has no dot. (.JPG and .jpg land in the same bucket.)
extOf :: String -> String
extOf s =
  let k = lastIndex '.' s 0 (-1) in
  if k < 0 then "" else toLower (substr (k + 1) (strLen s - k - 1) s)

-- The user's $LS_COLORS (a `key=val:key=val:…` string; "" if unset). Read per lookup — getEnv is a
-- cheap env read (no subprocess), not the per-frame `ls` fork.
-- Config colours (from config.lua's `colors` table, cached by `buildColors`) PREPENDED to the shell's
-- $LS_COLORS. Config wins: `lscScan` matches a `key=` only at index 0 or just after a `:`, so the
-- config fragment (which comes first) is found before any same-named env entry; the env still supplies
-- anything the config omits. Leading/double/trailing `:` are harmless empty segments.
lsColors :: Int -> String
lsColors d = strAppend (readFile (colorsFile 0)) (strAppend ":" (getEnv "LS_COLORS"))
-- The SGR value for `key` (e.g. "di" or "*.png") in an LS_COLORS string, or "" if absent. A key
-- matches only at a boundary (index 0 or right after ':'), so "di" never matches inside "*.di=…".
lscVal :: String -> String -> String
lscVal lsc key = let pat = strAppend key "=" in lscScan lsc pat 0 (strLen lsc) (strLen pat)
lscScan :: String -> String -> Int -> Int -> Int -> String
lscScan s pat i n plen =
  if i + plen > n then ""
  else if ((i == 0) || (charAt (i - 1) s == ':')) && (substr i plen s == pat)
       then lscTake s (i + plen) n
       else lscScan s pat (i + 1) n plen
-- The value from index j up to the next ':' (or end).
lscTake :: String -> Int -> Int -> String
lscTake s j n = substr j (lscEnd s j n - j) s
lscEnd :: String -> Int -> Int -> Int
lscEnd s j n = if j >= n then n else if charAt j s == ':' then j else lscEnd s (j + 1) n

-- SGR color for an entry, from its TYPE CHAR (typesCmd) + name: honour $LS_COLORS (`di`/`ln`/`or`/
-- `ex`, and `*.<ext>` for plain files), else a built-in fallback. `dup`/literal keep each owned temp
-- borrow-only (the rootIfEmpty idiom; written before conditionally-moved Strings were reclaimed,
-- and still the simplest form).
entryColor :: String -> String -> String -> String
entryColor lsc ty raw =
  if ty == "d" then dirColor lsc
  else if ty == "l" then lnColor lsc
  else if ty == "b" then orColor lsc
  else if ty == "x" then exColor lsc
  else fileColor lsc (extOf raw)
dirColor :: String -> String
dirColor lsc = let c = lscVal lsc "di" in if strLen c > 0 then dup c else starOr lsc "1;34"
lnColor :: String -> String
lnColor lsc = let c = lscVal lsc "ln" in if strLen c > 0 then dup c else starOr lsc "1;36"
orColor :: String -> String
orColor lsc = let c = lscVal lsc "or" in if strLen c > 0 then dup c else starOr lsc "1;31"
exColor :: String -> String
exColor lsc = let c = lscVal lsc "ex" in if strLen c > 0 then dup c else starOr lsc "1;32"
-- The config's catch-all `{ match = "*", color = … }` (yazi's `mime = "*"`), else the built-in `d`:
-- whatever no more specific rule colours takes it.
starOr :: String -> String -> String
starOr lsc d = let c = lscVal lsc "*" in if strLen c > 0 then dup c else d
-- Colour for a plain file by extension, most-specific first: an exact `*.ext` config/LS_COLORS rule →
-- a CATEGORY rule `image/*`/`video/*`/`audio/*`/`archive/*`/`doc/*`/`code/*` (colours every extension in
-- that built-in bucket at once) → the catch-all `*` rule → the built-in palette. The dup/literal keeps each owned temp borrow-only.
fileColor :: String -> String -> String
fileColor lsc ext =
  let c = lscVal lsc (strAppend "*." ext) in
  if strLen c > 0 then dup c else catOrBuiltin lsc ext
catOrBuiltin :: String -> String -> String
catOrBuiltin lsc ext =
  let cc = catColor lsc ext in
  if strLen cc > 0 then dup cc else starOr lsc (colorForExt ext)
-- The config/LS_COLORS value for this extension's CATEGORY key (`<cat>/*`), or "" — a non-categorised
-- extension yields `/*`, which is never a configured key, so the lookup is empty and we fall through.
catColor :: String -> String -> String
catColor lsc ext = lscVal lsc (strAppend (catOf ext) "/*")
-- The category of an extension (via the same buckets `colorForExt` uses), "" if none.
catOf :: String -> String
catOf e =
  if elemBy e imageExts then "image"
  else if elemBy e videoExts then "video"
  else if elemBy e audioExts then "audio"
  else if elemBy e archiveExts then "archive"
  else if elemBy e docExts then "doc"
  else if elemBy e codeExts then "code"
  else ""
colorForExt :: String -> String
colorForExt e =
  if elemBy e imageExts then "1;35"
  else if elemBy e videoExts then "1;35"
  else if elemBy e audioExts then "0;36"
  else if elemBy e archiveExts then "1;31"
  else if elemBy e docExts then "0;33"
  else if elemBy e codeExts then "1;32"
  else ""
imageExts :: List String
imageExts = ["jpg", "jpeg", "png", "gif", "bmp", "webp", "svg", "tiff", "ico", "heic"]
videoExts :: List String
videoExts = ["mp4", "mkv", "webm", "mov", "avi", "flv", "wmv", "m4v", "mpg", "mpeg"]
audioExts :: List String
audioExts = ["mp3", "flac", "wav", "ogg", "opus", "m4a", "aac"]
archiveExts :: List String
archiveExts = ["zip", "tar", "gz", "xz", "bz2", "7z", "rar", "zst", "tgz"]
docExts :: List String
docExts = ["pdf", "epub", "djvu", "doc", "docx", "odt", "md"]
-- Extensions routed to the syntax highlighter. Whether a given one actually COLORS depends on the
-- highlighter's syntax set (bat's `--list-languages`); unknowns render plain. `nu` is listed so a
-- nushell file reaches bat — add a nushell `.sublime-syntax` to ~/.config/bat/syntaxes + `bat cache
-- --build` to make it color (bat ships no nushell syntax by default).
codeExts :: List String
codeExts = ["c", "h", "cpp", "hpp", "cc", "rs", "py", "js", "ts", "jsx", "tsx", "go", "hs", "sh",
            "bash", "zsh", "fish", "nu", "java", "rb", "lua", "pl", "php", "kt", "swift", "scala",
            "clj", "ex", "exs", "jl", "r", "dart", "zig", "ml", "vim", "el", "sql", "toml", "yaml",
            "yml", "json", "html", "css", "scss", "xml", "tf", "hcl", "ini", "cfg", "conf", "diff",
            "patch", "nix", "axi"]

------------------------------------------------------------------- type / extension icons
-- Nerd-font GLYPH for an entry (a folder on dirs, a photo on images, …), the icon twin of `entryColor`
-- (same inputs: the type char + the extension). Resolution mirrors the colour pipeline: a config
-- override from config.lua's `icons` table — keyed `di`/`ln`/`or`/`ex`, `*.<ext>`, or a category `image/*`
-- — wins over the built-in set (`iconForExt`). `icfg` is the icons-config string (`buildIcons` cache);
-- `rowCell` only calls this when icons are ON (`icfg` non-empty), so — like `entryColor` — there is no
-- emptiness branch here. Each glyph is ONE display column but a multi-byte UTF-8 literal (like the `│`
-- separator); `rowCell` keeps it OUT of the byte-based width math. `dup`/literal keep each lookup borrow-only.
-- Glyphs are Nerd Font codepoints written as explicit UTF-8 BYTE escapes (`\xNN\xNN\xNN`) — robust and
-- self-documenting, no reliance on source-file glyph encoding. Each is 3 bytes / 1 display column (private-
-- use area); `rowCell` reserves exactly 1 column for it, keeping it out of the byte-based width math.
entryIcon :: String -> String -> String -> String
entryIcon icfg ty raw =
  if ty == "d" then dirIcon icfg
  else if ty == "l" then lnIcon icfg
  else if ty == "b" then orIcon icfg
  else if ty == "x" then exIcon icfg
  else fileIcon icfg (extOf raw)
dirIcon :: String -> String                                  -- U+F07B folder
dirIcon icfg = let c = lscVal icfg "di" in if strLen c > 0 then dup c else ""
lnIcon :: String -> String                                   -- U+F0C1 link
lnIcon icfg = let c = lscVal icfg "ln" in if strLen c > 0 then dup c else ""
orIcon :: String -> String                                   -- U+F127 broken chain
orIcon icfg = let c = lscVal icfg "or" in if strLen c > 0 then dup c else ""
exIcon :: String -> String                                   -- U+F489 terminal
exIcon icfg = let c = lscVal icfg "ex" in if strLen c > 0 then dup c else ""
-- Glyph for a plain file by extension, most-specific first (mirrors `fileColor`): exact `*.ext` override
-- → category override `<cat>/*` → the built-in per-bucket glyph.
fileIcon :: String -> String -> String
fileIcon icfg ext =
  let c = lscVal icfg (strAppend "*." ext) in
  if strLen c > 0 then dup c else catOrBuiltinIcon icfg ext
catOrBuiltinIcon :: String -> String -> String
catOrBuiltinIcon icfg ext =
  let cc = lscVal icfg (strAppend (catOf ext) "/*") in
  if strLen cc > 0 then dup cc else iconForExt ext
-- The built-in default glyphs, keyed by the SAME buckets as `colorForExt`/`catOf`. Edit here to change the
-- defaults (or override per-entry in config.lua). Nerd Font codepoints (require a Nerd Font, as yazi does).
iconForExt :: String -> String
iconForExt e =
  if elemBy e imageExts then ""          -- U+F1C5 image
  else if elemBy e videoExts then ""     -- U+F1C8 video
  else if elemBy e audioExts then ""     -- U+F1C7 audio
  else if elemBy e archiveExts then ""   -- U+F1C6 archive
  else if elemBy e docExts then ""       -- U+F0F6 file-text
  else if elemBy e codeExts then ""      -- U+F1C9 file-code
  else ""                                -- U+F15B file

-- The sized cell for a row after its mark column (`markBar`, drawn by `rowFor` outside the cell's
-- colour so the cursor's reverse video never hides it), with an optional leading file-type ICON:
-- either a space (icons OFF) or `glyph + space` (icons ON) right before the name, so the glyph sits
-- snug against it. Icons OFF (`icfg` empty) → `sizedCell (" " name) (listW - 1)`. Icons ON →
-- `glyph ++ " " ++ name` with the name sized to `listW - 3` (mark + glyph + space = the 3 reserved
-- columns), so mark + cell is still exactly `listW` VISIBLE columns and the absolutely-positioned `│`
-- separator stays aligned. The glyph (1 display column but a
-- multi-byte literal) NEVER enters `sizedCell`/`clip` (byte-based), so it can't be sliced mid-codepoint.
-- The conditional is in tail position (a helper); a `let x = if … heap` would now be reclaimed as
-- well (that early reclamation gotcha is long fixed).
rowCell :: String -> String -> String -> String -> Int -> Bool -> Bool -> String -> String
rowCell icfg ty raw name listW prev cur col =
  if strLen icfg == 0 then sizedCell (" " ++ name) (listW - 1) prev
  else iconPart icfg ty raw cur col ++ " " ++ sizedCell name (listW - 3) prev

-- The glyph in its own colour when the config gives one (`icon_color`), then back to the row's text
-- colour `col` (the whole cell is painted with it by `colorCell`); the cursor row (`cur`, reverse
-- video) and an entry with no icon colour keep the glyph in the text colour, as before.
iconPart :: String -> String -> String -> Bool -> String -> String
iconPart icfg ty raw cur col =
  let ic = iconColor icfg ty raw in
  if cur || strLen ic == 0 then entryIcon icfg ty raw
  else csi (ic ++ "m") ++ entryIcon icfg ty raw ++ csi ("0;" ++ col ++ "m")

-- config.lua's `icon_color` for an entry (cached in the icons string as `ic.<match>=<sgr>`), same keys
-- and precedence as `color`: a type `di`/`ln`/`or`/`ex`, an exact `*.ext`, then its category `cat/*`;
-- "" when none (the glyph then follows the text colour — no built-in icon palette)
iconColor :: String -> String -> String -> String
iconColor icfg ty raw =
  if ty == "d" then lscVal icfg "ic.di"
  else if ty == "l" then lscVal icfg "ic.ln"
  else if ty == "b" then lscVal icfg "ic.or"
  else if ty == "x" then lscVal icfg "ic.ex"
  else fileIconColor icfg (extOf raw)
fileIconColor :: String -> String -> String
fileIconColor icfg ext =
  let c = lscVal icfg ("ic.*." ++ ext) in
  if strLen c > 0 then dup c else lscVal icfg ("ic." ++ catOf ext ++ "/*")

-- A list row is just its colored fixed-width cell + newline. The pane separator is NOT appended per
-- row (that left gaps on rows with no entry) — it is drawn as one continuous line by `drawSep`.
rowFor :: String -> String -> String -> String -> Int -> Int -> String -> String -> String -> Int -> Bool -> String
rowFor lsc icfg raw ty i sel marked prog cwd listW prev =
  if i == sel && roundCursor 0 then roundRow lsc icfg raw ty marked prog cwd listW prev
  else markBar marked prog (cwd </> stripSlash raw)
  ++ colorCell (rowCell icfg ty raw (stripSlash raw) listW prev (i == sel) (entryColor lsc ty raw))
            i sel (entryColor lsc ty raw)
  ++ "\n"

-- The cursor row with rounded ends (`cursor = "round"`, yazi's): a left half circle in the mark column
-- (a marked entry keeps its marker there, that end square), the reverse-video cell one column
-- narrower, and a right half circle in its last column — the row exactly as wide as a square one.
-- The caps are in the bar's colour (`cursorColor`; the default foreground, which reverse video makes
-- the bar, when none is set).
roundRow :: String -> String -> String -> String -> String -> String -> String -> Int -> Bool -> String
roundRow lsc icfg raw ty marked prog cwd listW prev =
  roundLeft marked prog (cwd </> stripSlash raw) (cursorColor (entryColor lsc ty raw))
  ++ paint (cursorSgr (entryColor lsc ty raw)) (rowCell icfg ty raw (stripSlash raw) (listW - 1) prev True (entryColor lsc ty raw))
  ++ paint (cursorColor (entryColor lsc ty raw)) ""   -- U+E0B4 right half circle
  ++ "\n"
roundLeft :: String -> String -> String -> String -> String
roundLeft marked prog full cap = if markedHas marked full then markBar marked prog full else paint cap ""   -- U+E0B6 left half circle

-- A CONTINUOUS thin gray (SGR 90) vertical divider down column `col`, rows 1..mx — no gaps even where
-- the list has no entry. A separate pass (absolute cursor positioning) so it's independent of the
-- rows; drawn only when a preview pane follows.
drawSep :: Int -> Int -> String
drawSep col mx = let t = topRow 0 in sepGo col t (mx + t - 1)
sepGo :: Int -> Int -> Int -> String
sepGo col r mx = strConcat (sepGoParts col r mx)
sepGoParts :: Int -> Int -> Int -> List String
sepGoParts col r mx =
  if r > mx then Nil
  else Cons (csi (showInt r ++ ";" ++ showInt col ++ "H") ++ paint "90" "│") (sepGoParts col (r + 1) mx)

-- Bottom status bar: (pos/total), permissions, size+mtime, [n] selected, symlink, tabs, cwd — pinned to
-- the row above the prompt. Coloured with a Tokyo Night palette matching the user's yazi [status] theme
-- (truecolor SGR: fg `38;2;R;G;B`, bg `48;2;R;G;B`, leading `1;` = bold; a non-truecolor terminal ignores
-- them gracefully). Each segment is its own borrow-only helper so no let-bound heap is conditionally dropped.
posStr :: Int -> Int -> String
posStr sel total = strAppend "(" (strAppend (showInt (sel + 1)) (strAppend "/" (strAppend (showInt total) ")")))
markInfo :: String -> String -> String
markInfo marked prog =
  strAppend " [" (strAppend (showInt (markCount marked)) (strAppend "] (" (strAppend (if strLen prog == 0 then "selected" else dup prog) ")")))
metaShow :: String -> String
metaShow info = strAppend "  " (strAppend (infoSize info) (strAppend "  " (infoMtime info)))

-- Palette (yazi [status]): progress_normal #7aa2f7 on #292e42, progress_error #f7768e, separator #414868,
-- perm_type #9ece6a, perm_read #e0af68, perm_write #f7768e, perm_exec #bb9af7, perm_sep #7aa2f7.
stPosSgr :: String                                 -- position chip: blue on dark panel, bold (progress)
stPosSgr = "1;38;2;122;162;247;48;2;41;46;66"
stMarkSgr :: String                                -- marked-count: red (progress_error)
stMarkSgr = "1;38;2;247;118;142"
stMetaSgr :: String                                -- size / mtime: muted comment grey
stMetaSgr = "38;2;86;95;137"
stLinkSgr :: String                                -- symlink target: cyan
stLinkSgr = "38;2;125;207;255"
stTabSgr :: String                                 -- tab bar: blue
stTabSgr = "38;2;122;162;247"
stCwdSgr :: String                                 -- cwd: blue, bold
stCwdSgr = "1;38;2;122;162;247"
stPermType :: String                               -- type char (d/-/l): green
stPermType = "38;2;158;206;106"
stPermRead :: String                               -- r: yellow
stPermRead = "38;2;224;175;104"
stPermWrite :: String                              -- w: red
stPermWrite = "38;2;247;118;142"
stPermExec :: String                               -- x/s/t: purple
stPermExec = "38;2;187;154;247"
stPermSep :: String                                -- '-' and others: blue
stPermSep = "38;2;122;162;247"

-- The position "(sel/total)" as a coloured progress chip (a space each side so the panel bg shows).
stPos :: Int -> Int -> String
stPos sel total = paint stPosSgr (strAppend " " (strAppend (posStr sel total) " "))
-- Marked-count segment, or "" — red when any files are marked.
stMarksC :: String -> String -> String
stMarksC marked prog = if markCount marked > 0 then paint stMarkSgr (markInfo marked prog) else ""
-- Size + mtime, or "" when unknown — muted grey.
stMetaC :: String -> String
stMetaC info = if strLen (infoSize info) > 0 then paint stMetaSgr (metaShow info) else ""
-- Symlink "-> target [(broken)]" segment, or "" — cyan.
stLinkC :: String -> String
stLinkC info = let l = infoLink info in if strLen l == 0 then "" else paint stLinkSgr (strAppend "  " l)
-- Tab-bar segment, or "" at a single tab — blue.
stTabsC :: String -> String
stTabsC info = let tb = infoTabs info in if strLen tb == 0 then "" else paint stTabSgr (strAppend "  " tb)
-- The cwd segment — blue, bold.
stCwdC :: String -> String
stCwdC cwd = paint stCwdSgr (strAppend " " cwd)
-- The permission string, each field coloured (yazi perm_*), or "" when unknown.
stPermsC :: String -> String
stPermsC info = let p = infoPerms info in if strLen p == 0 then "" else strAppend " " (permGo p 0)
-- Colour each char of `p`: index 0 = type (green), r = read (yellow), w = write (red), x/s/t = exec
-- (purple), everything else ('-', SELinux '.'/'+') = sep (blue). `p` is borrowed, then moved into the tail.
permGo :: String -> Int -> String
permGo p i = strConcat (permGoParts p i)
permGoParts :: String -> Int -> List String
permGoParts p i =
  if i >= strLen p then Nil
  else Cons (paint (permSgr i (charAt i p)) (substr i 1 p)) (permGoParts p (i + 1))
permSgr :: Int -> Int -> String
permSgr i c =
  if i == 0 then stPermType
  else if c == 'r' then stPermRead
  else if c == 'w' then stPermWrite
  else if (c == 'x') || (c == 's') || (c == 't') || (c == 'S') || (c == 'T') then stPermExec
  else stPermSep

statusLine :: String -> Int -> Int -> String -> String -> Int -> String -> String
statusLine cwd total sel marked prog rows info =
  strAppend (csi (strAppend (showInt (if topRow 0 > 1 then 1 else rows - 1)) ";1H"))
    (strAppend (stPos sel total)
      (strAppend (stPermsC info)
        (strAppend (stMetaC info)
          (strAppend (stMarksC marked prog)
            (strAppend (stLinkC info)
              (strAppend (stTabsC info)
                (stCwdC cwd)))))))

------------------------------------------------------------------- preview pane (pure content)

-- Is a graphics renderer USABLE in this terminal? (Defined below; "" means none → text + hint.)
hasImgTool :: Int -> Bool
hasImgTool d = strLen (pickRenderer 0) > 0

-- The selected entry's PATH derived from an ALREADY-captured `ls` output (pure `lines`, no new fork)
-- — the hot-path twin of selPath, so a frame lists the directory once and reuses it.
selPathOf :: String -> String -> Int -> String
selPathOf cwd raw sel = cwd </> stripSlash (lineAt raw sel)
-- The mime type of a path (trimmed) — one `file` fork; drives the preview branch.
selMimeOf :: String -> String
selMimeOf path =
  trim (runCapture (strAppend "file -bL --mime-type -- "
          (strAppend (shQuote path) " 2>/dev/null")))
selMime :: String -> Int -> Int -> String
selMime cwd hidden sel = selMimeOf (selPath cwd hidden sel)
-- ONE fork per frame for the whole selected-entry probe: mime (drives the preview branch) + human
-- size + mtime, newline-separated. Size/mtime come from a SINGLE `stat` — crucially NOT `du`, which
-- RECURSES a directory's whole tree (seconds on a big dir → laggy previews on every cursor move);
-- `stat -c %s` is the entry's own size, instant. The byte count is humanised with `numfmt` when
-- present (raw bytes otherwise). Folding size/mtime into the mime fork keeps it at one spawn/frame.
-- Now ONLY the entry's mime (one `file` fork) — it drives the preview branch + image overlay. The bar's
-- perms/size/mtime/link/tabs no longer come from here: they are read fork-free from the per-dir metadata
-- cache (`frameInfo`), so the bar renders identically on the fast and settled frames (no pop/jump).
selInfo :: String -> String
selInfo path = selMimeOf path
-- The `info`-format field pickers. `frameInfo` lays the bar's fields out in this same order (pick 0..5 =
-- mime,size,mtime,link,perms,tabs); `selInfo` supplies only pick 0 (the mime) for the preview.
infoTabs :: String -> String
infoTabs info = trim (pick 5 (lines info))
-- The selected entry's permission string (`drwxr-xr-x`, from `stat %A`) — pick 4.
infoPerms :: String -> String
infoPerms info = trim (pick 4 (lines info))
infoMime :: String -> String
infoMime info = trim (pick 0 (lines info))
infoSize :: String -> String
infoSize info = trim (pick 1 (lines info))
infoMtime :: String -> String
infoMtime info = trim (pick 2 (lines info))
-- The selected entry's symlink target as "-> target" (or "-> target (broken)"), "" if not a symlink.
infoLink :: String -> String
infoLink info = trim (pick 3 (lines info))

-- ─── per-directory metadata cache (smooth status bar) ─────────────────────────────────────────────
-- The bar's perms/size/mtime/link used to come from a per-SETTLE `stat` fork (`selInfo`), so on the
-- fast fork-free frame they were ABSENT — they popped in (and the cwd jumped) on every cursor move.
-- Instead, stat the WHOLE directory ONCE on entry into `metaFile` (exactly like colours/types cache in
-- `typesFile`), then read the hovered entry's metadata FORK-FREE on every frame, so the full bar is
-- byte-identical fast↔settled → smooth. Written by `captureMeta` at each dir change; read by `frameInfo`.
metaFile :: Int -> String
metaFile d = strAppend (envOr "HOME" ".") "/.cache/axfm/meta"
-- Stat ONLY the visible window `winNames` (its order, slash-stripped) into `metaFile`: line 0 = a `cwd`
-- stamp, line 1 = the window `start` index, then FOUR lines per entry — perms (`%A`), human size
-- (`numfmt`), mtime (`%y`, fractional stripped), symlink target — the SAME formatting `selInfo` produced.
-- A frame reads entry `sel`'s block at line `2 + (sel - start)*4`. Bounding this to one screen (not the
-- whole directory) is what keeps a 100k-entry dir like /nix/store from freezing (no `shQuote` of a
-- multi-MB listing, no per-entry `stat` storm). Atomic temp → `mv`.
captureMetaCmd :: String -> Int -> String -> String
captureMetaCmd cwd start winNames =
  "d=" ++ shQuote cwd ++ "; m=" ++ shQuote (metaFile 0) ++ "; tmp=\"$m.$$\"; { printf '%s\\n%s\\n' "
  ++ shQuote cwd ++ " " ++ shQuote (showInt start) ++ "; printf '%s' " ++ shQuote winNames
  ++ " | while IFS= read -r n; do [ -z \"$n\" ] && continue; f=\"$d/${n%/}\"; o=$(stat -c '%s|%y|%A' -- \"$f\" 2>/dev/null); "
  ++ "s=${o%%|*}; t=${o#*|}; t=${t%%.*}; p=${o##*|}; h=$(printf %s \"$s\" | numfmt --to=iec 2>/dev/null); "
  ++ "if [ -L \"$f\" ]; then r=$(readlink \"$f\"); if [ -e \"$f\" ]; then l=\"-> $r\"; else l=\"-> $r (broken)\"; fi; else l=\"\"; fi; "
  ++ "printf '%s\\n%s\\n%s\\n%s\\n' \"$p\" \"${h:-$s}\" \"$t\" \"$l\"; done; } > \"$tmp\" 2>/dev/null; mv \"$tmp\" \"$m\""
-- True when `metaFile` already caches THIS window (`cwd` + `start`), so moving within a page re-stats
-- nothing — only a page-shift (or dir change) restats.
metaStampOk :: String -> Int -> Bool
metaStampOk cwd start =
  let mc = readFile (metaFile 0) in
  (strCmp (firstLine mc) cwd == 0) && (fromMaybe (-1) (readInt (trim (pick 1 (lines mc)))) == start)
-- Refresh the window cache if stale, SYNCHRONOUSLY (the window is ~one screen, so it is cheap and the
-- cache is ready for the very next `render`). Skipped entirely when the page is already cached. Int.
captureMeta :: String -> Int -> String -> Int
captureMeta cwd start winNames =
  if metaStampOk cwd start then 0 else runStatus (captureMetaCmd cwd start winNames)
-- Stat the VISIBLE window around `sel` (the entries the frame draws) — called on settle, before `render`.
settleMeta :: String -> Int -> Int -> String -> Int
settleMeta cwd sel rows raw =
  let mx = maxItems rows in
  let start = viewStart sel (countLines raw) mx in
  captureMeta cwd start (unlines (windowLines raw start mx))

-- The hovered entry's metadata as an `info`-format string (same line layout `infoSize`/`infoMtime`/
-- `infoLink`/`infoPerms`/`infoTabs` expect: pick 0..5 = mime,size,mtime,link,perms,tabs) assembled
-- FORK-FREE from `metaFile` + the live tab bar — so `statusLine` renders it unchanged on BOTH frames.
-- The cache holds only the current window `[start, start+mx)`: if `sel` is outside it (a fresh page jump
-- before settle), the metadata is blank (just the tab bar + fork-free pos/marks/cwd) and fills in a beat
-- later on settle, exactly how colours/types already do.
frameInfo :: String -> Int -> String
frameInfo cwd sel =
  let mc = readFile (metaFile 0) in
  if strCmp (firstLine mc) cwd == 0
  then frameInfoWin (lines mc) (sel - fromMaybe 0 (readInt (trim (pick 1 (lines mc))))) (tabBarNow 0)
  else buildInfo "" "" "" "" (tabBarNow 0)
-- `rel` = sel's offset within the cached window; blank when below it. Entry blocks start at line 2
-- (after the cwd + start stamp): perms (b), size (b+1), mtime (b+2), link (b+3). A `rel` past the end
-- reads empty `pick`s → blank, which is the desired "not cached yet" fallback.
frameInfoWin :: List String -> Int -> String -> String
frameInfoWin ls rel tabs =
  if rel < 0 then buildInfo "" "" "" "" tabs else frameInfoAt ls (2 + rel * 4) tabs
frameInfoAt :: List String -> Int -> String -> String
frameInfoAt ls b tabs =
  buildInfo (trim (pick (b + 1) ls)) (trim (pick (b + 2) ls)) (trim (pick (b + 3) ls)) (trim (pick b ls)) tabs
-- Lay the fields out as `<mime=""> \n size \n mtime \n link \n perms \n tabs` so the `infoX` pickers read them.
buildInfo :: String -> String -> String -> String -> String -> String
buildInfo size mtime link perms tabs =
  strAppend "\n" (strAppend size (strAppend "\n" (strAppend mtime
    (strAppend "\n" (strAppend link (strAppend "\n" (strAppend perms (strAppend "\n" tabs))))))))

-- The tab bar built FORK-FREE from the tab files (the shell `tabBarCmd` that lived in `selInfo` is retired):
-- "" at a single tab, else " 1:foo [2:bar] 3:baz" with the active tab bracketed, its LABEL green (brackets
-- keep the bar's blue, as before). Reading two tiny files per frame is far cheaper than a subprocess.
tabBarNow :: Int -> String
tabBarNow d = tabBarPick (keepNonEmpty (lines (readFile (tabsFile 0)))) (tabActive 0)
tabActive :: Int -> Int
tabActive d = fromMaybe 0 (readInt (trim (readFile (tabiFile 0))))
keepNonEmpty :: List String -> List String
keepNonEmpty xs = case xs of
  Nil -> Nil
  Cons y ys -> if strLen y == 0 then keepNonEmpty ys else Cons y (keepNonEmpty ys)
-- 0 or 1 tab → no bar (the lone entry is dropped); ≥2 → render all.
tabBarPick :: List String -> Int -> String
tabBarPick ps ai = case ps of
  Nil -> ""
  Cons p rest -> case rest of
    Nil -> ""
    Cons _ _ -> tabBarGo ps ai 0
tabBarGo :: List String -> Int -> Int -> String
tabBarGo xs ai k = strConcat (tabBarGoParts xs ai k)
tabBarGoParts :: List String -> Int -> Int -> List String
tabBarGoParts xs ai k = case xs of
  Nil -> Nil
  Cons p ps -> Cons (tabSegOne (k == ai) (k + 1) (pathBase p)) (tabBarGoParts ps ai (k + 1))
tabSegOne :: Bool -> Int -> String -> String
tabSegOne active num base =
  let label = strAppend (showInt num) (strAppend ":" base) in
  if active
  then strAppend " [" (strAppend (csi (strAppend stPermType "m"))
         (strAppend label (strAppend (csi (strAppend stTabSgr "m")) "]")))
  else strAppend " " label
-- The last path component (basename), or "/" for a root/empty path — the `${d##*/}` of the shell tab bar.
pathBase :: String -> String
pathBase p =
  let i = lastSlash p (strLen p - 1) in
  if i < 0 then onEmpty (dup p) "/" else onEmpty (substr (i + 1) (strLen p - i - 1) p) "/"
lastSlash :: String -> Int -> Int
lastSlash p i = if i < 0 then -1 else if charAt i p == '/' then i else lastSlash p (i - 1)
onEmpty :: String -> String -> String
onEmpty s dflt = if strLen s == 0 then dup dflt else s

-- Image/video pane text: NOTHING when a graphics tool will paint pixels over it (the header would
-- just peek around the image) — only a `<label> name  mime` header + install hint when pixels can't
-- be drawn, so the pane isn't blank. A tail `if` in its own helper (not a consumed heap/"" branch).
pixHeader :: String -> String -> String -> Int -> Int -> Int -> String
pixHeader label path mime px pw ph =
  if hasImgTool 0 then ""
  else drawLines (Cons (strAppend label (strAppend (baseName path) (strAppend "  " (dup mime))))
                   (Cons "(install kitty or img2sixel for a pixel preview)" Nil)) 1 px pw ph

-- Position each line at (r, px) and clip it to pw cells, up to row maxRow; rows beyond it are
-- consumed but not drawn (so the whole list is reclaimed — cf. drawRows' skip branch).
drawLines :: List String -> Int -> Int -> Int -> Int -> String
drawLines xs r px pw maxRow = strConcat (drawLinesParts xs r px pw maxRow (topRow 0 - 1))
-- (`off`: the screen rows above the list — 2 with the status line on top, and its blank row)
drawLinesParts :: List String -> Int -> Int -> Int -> Int -> Int -> List String
drawLinesParts xs r px pw maxRow off = case xs of
  Nil -> Nil
  Cons y ys ->
    if r > maxRow then drawLinesParts ys (r + 1) px pw maxRow off
    else Cons
           (strAppend (csi (strAppend (showInt (r + off)) (strAppend ";" (strAppend (showInt px) "H")))) (clip y pw))
           (drawLinesParts ys (r + 1) px pw maxRow off)
-- Like drawLines but ANSI-aware (clipAnsi) + a trailing reset per line so a cut highlighted line
-- can't bleed color into the separator / list. For the syntax-highlighted code preview only.
drawLinesAnsi :: List String -> Int -> Int -> Int -> Int -> String
drawLinesAnsi xs r px pw maxRow = strConcat (drawLinesAnsiParts xs r px pw maxRow (topRow 0 - 1))
drawLinesAnsiParts :: List String -> Int -> Int -> Int -> Int -> Int -> List String
drawLinesAnsiParts xs r px pw maxRow off = case xs of
  Nil -> Nil
  Cons y ys ->
    if r > maxRow then drawLinesAnsiParts ys (r + 1) px pw maxRow off
    else Cons
           (strAppend (csi (strAppend (showInt (r + off)) (strAppend ";" (strAppend (showInt px) "H"))))
             (strAppend (clipAnsi y pw) (csi "0m")))
           (drawLinesAnsiParts ys (r + 1) px pw maxRow off)

-- Does the mime name an archive libarchive/tar/unzip can list? (substring match — "zip" also
-- catches gzip/bzip2, all of which the listing command handles.)
isArchiveMime :: String -> Bool
isArchiveMime m =
  hasInfix "zip" m || hasInfix "tar" m || hasInfix "x-7z" m || hasInfix "rar" m
    || hasInfix "gzip" m || hasInfix "bzip" m || hasInfix "xz" m || hasInfix "compress" m
-- List an archive's members (bsdtar/libarchive handles every format; tar / unzip -l are fallbacks).
-- Emits the FULL listing; drawPreview appends the scroll window (scrollPipe).
archiveList :: String -> String
archiveList path =
  strAppend "{ bsdtar -tf " (strAppend (shQuote path)
   (strAppend " || tar -tf " (strAppend (shQuote path)
   (strAppend " || unzip -l " (strAppend (shQuote path)
   "; } 2>/dev/null")))))
-- The scroll window as a shell pipe: skip the first `poff` lines, then take `ph` — appended to a
-- preview generator's output so J/K page through dir/archive/file-desc listings. At poff 0 it's just
-- `| tail -n +1 | head -n ph` (= head -n ph), so scrolling adds NO cost until you actually scroll.
scrollPipe :: Int -> Int -> String
scrollPipe poff ph =
  strAppend " | tail -n +" (strAppend (showInt (poff + 1)) (strAppend " | head -n " (showInt ph)))
-- Directory preview: the folder's entries rendered like the MAIN list — coloured per type/extension and
-- (when icons are on) glyphed — via the same `readDirTyped`/`rdtEntries` pipeline, positioned absolutely
-- down the pane at column `px`, rows [1..ph]. `poff` scrolls (skips leading entries). The config is read
-- once here (not per cell), mirroring the main render's `lsColors`/`iconsOf`.
dirPreview :: String -> Int -> Int -> Int -> Int -> Int -> String
dirPreview path px pw ph poff hidden =
  dirPrevGo (lsColors 0) (iconsOf 0) (rdtEntries (readDirTyped path) hidden "") 1 px pw poff ph
-- `xs` = `<code><name>` entries (dirs-first, name-sorted). `skip` consumes `poff` leading rows; then up to
-- `maxRow` rows are drawn. `lsc`/`icfg` are borrowed each step; a `csi "m"` reset follows every row.
dirPrevGo :: String -> String -> List String -> Int -> Int -> Int -> Int -> Int -> String
dirPrevGo lsc icfg xs r px pw skip maxRow = strConcat (dirPrevGoParts lsc icfg xs r px pw skip maxRow (topRow 0 - 1))
dirPrevGoParts :: String -> String -> List String -> Int -> Int -> Int -> Int -> Int -> Int -> List String
dirPrevGoParts lsc icfg xs r px pw skip maxRow off = case xs of
  Nil -> Nil
  Cons ln lns ->
    if skip > 0 then dirPrevGoParts lsc icfg lns r px pw (skip - 1) maxRow off
    else if r > maxRow then Nil
    else Cons (csi (strAppend (showInt (r + off)) (strAppend ";" (strAppend (showInt px) "H"))))
           (Cons (dirPrevRow lsc icfg pw ln)
             (Cons (csi "m") (dirPrevGoParts lsc icfg lns (r + 1) px pw 0 maxRow off)))
-- One preview row: the name coloured by type/extension (`entryColor`), prefixed with the type glyph when
-- icons are on (`entryIcon`) — the glyph kept OUT of the byte-based `clip` (1 display column, like
-- `rowCell`), so the name is sized to `pw - 2` to leave room for `[glyph][space]`.
dirPrevRow :: String -> String -> Int -> String -> String
dirPrevRow lsc icfg pw ln =
  let ty = rdtCode ln in
  let nm = rdtName ln in
  if strLen icfg == 0
  then paint (entryColor lsc ty nm) (clip nm pw)
  else prevIconRow icfg ty nm (entryColor lsc ty nm) (clip nm (pw - 2))
-- glyph + name in the name's colour, the glyph in its `icon_color` when the config gives one — as a
-- main-list row draws it (`iconPart`), so a directory's preview and its list look the same (the
-- preview's glyph was left uncoloured, the list's took the name's colour)
prevIconRow :: String -> String -> String -> String -> String -> String
prevIconRow icfg ty nm col name = paint col (iconPart icfg ty nm False col ++ " " ++ name)
-- Draw the preview for `path` into columns [px..], rows [1..ph]: directory → ls, text → head,
-- image/video/pdf → a header (pixels are an IO overlay in previewImage/previewPix), archive →
-- member listing, else a `file` description. `poff` scrolls the TEXTUAL previews (J/K): text reads
-- from line poff+1 via `tail`, the others append scrollPipe. Image/video/pdf headers ignore poff.
drawPreview :: String -> Int -> Int -> Int -> String -> Int -> Int -> String
drawPreview path px pw ph mime poff hidden =
  paneOr path px pw ph mime poff hidden (previewRule (previewRules 0) path mime)
-- A config preview rule's output when one matches (and is not a background `&` rule), else the
-- built-in preview.
paneOr :: String -> Int -> Int -> Int -> String -> Int -> Int -> String -> String
paneOr path px pw ph mime poff hidden act =
  if strLen act > 0 && not (hasPrefix "&" act)
  then drawLinesAnsi (lines (runCapture (paneCmd path act poff ph))) 1 px pw ph
  else builtinPreview path px pw ph mime poff hidden
-- The rule's command on `path` (quoted into every `%s`), its output cut off after 3 s, no terminal
-- input, errors dropped, the J/K window of it.
paneCmd :: String -> String -> Int -> Int -> String
paneCmd path act poff ph =
  strAppend "timeout 3 sh -c " (strAppend (shQuote (substPct act (shQuote path)))
    (strAppend " </dev/null 2>/dev/null" (scrollPipe poff ph)))
builtinPreview :: String -> Int -> Int -> Int -> String -> Int -> Int -> String
builtinPreview path px pw ph mime poff hidden =
  if hasPrefix "inode/directory" mime
  then dirPreview path px pw ph poff hidden
  else if hasPrefix "image/" mime
  then pixHeader "[image] " path mime px pw ph
  else if hasPrefix "video/" mime
  then pixHeader "[video] " path mime px pw ph
  else if hasPrefix "application/pdf" mime
  then pixHeader "[pdf] " path mime px pw ph
  else if isArchiveMime mime
  then drawLines (lines (runCapture (strAppend (archiveList path) (scrollPipe poff ph)))) 1 px pw ph
  else if (hasPrefix "text/" mime) || (hasPrefix "inode/x-empty" mime)
  then textPreview path px pw ph poff
  else drawLines (lines (runCapture (strAppend "file -bL -- "
         (strAppend (shQuote path) (strAppend " 2>/dev/null" (scrollPipe poff ph)))))) 1 px pw ph

-- A code extension OR NO extension → syntax-highlighted window via bat (drawn ANSI-aware); other
-- text (named .txt/.log/.md/… — an extension not in codeExts) → plain `tail | head`. Extensionless
-- files (a shell script named `build`, `Makefile`, `Dockerfile`, a dotfile's config) are routed to
-- bat too, which detects the language from the shebang / filename / content — the common case the
-- extension gate alone missed. `extOf (baseName …)` so a dot in a PARENT dir can't fake an extension.
-- A tail `if` whose branches are both drawLines* applications (no consumed heap conditional).
textPreview :: String -> Int -> Int -> Int -> Int -> String
textPreview path px pw ph poff =
  let e = extOf (baseName path) in
  if (strLen e == 0) || elemBy e codeExts
  then drawLinesAnsi (lines (runCapture (codePreviewCmd path poff ph))) 1 px pw ph
  else drawLines (lines (runCapture (strAppend "tail -n +" (strAppend (showInt (poff + 1))
         (strAppend " -- " (strAppend (shQuote path) (strAppend " 2>/dev/null | head -n " (showInt ph)))))))) 1 px pw ph
-- Syntax-highlighted window [poff+1 .. poff+ph] via `bat` (ANSI), falling back to a plain `sed`
-- range when bat is absent/fails — ALL in ONE shell (the `||` runs inside the single runCapture, so
-- no extra fork vs plain text). bat gets the real filename for language detection; --style=plain and
-- --paging=never strip its chrome and `--line-range` bounds how much it reads.
codePreviewCmd :: String -> Int -> Int -> String
codePreviewCmd path poff ph =
  let rng = strAppend (showInt (poff + 1)) (strAppend ":" (showInt (poff + ph))) in
  let sed = strAppend (showInt (poff + 1)) (strAppend "," (strAppend (showInt (poff + ph)) "p")) in
  strAppend "bat --color=always --style=plain --paging=never --line-range " (strAppend rng
    (strAppend " -- " (strAppend (shQuote path)
      (strAppend " 2>/dev/null || sed -n " (strAppend (shQuote sed)
        (strAppend " -- " (strAppend (shQuote path) " 2>/dev/null")))))))

-- The preview segment, or "" when the pane is off — a tail `if` in its own helper (not a consumed
-- inline heap/"" conditional).
previewSeg :: String -> Int -> String -> Int -> Int -> Bool -> String -> Int -> Int -> String
previewSeg cwd sel raw cols mx prev mime poff hidden =
  if prev
  then drawPreview (selPathOf cwd raw sel) (paneX cols) (paneW cols) mx mime poff hidden
  else ""

------------------------------------------------------------------- preview rules (config.lua)

-- The parsed rules (`buildPreviewsCmd`), `match<TAB>action` lines; "" without any.
previewsFile :: Int -> String
previewsFile d = strAppend (envOr "HOME" ".") "/.cache/axfm/previews"
previewRules :: Int -> String
previewRules d = readFile (previewsFile 0)
-- The action of the first rule matching `path` (of type `mime`), "" when none does.
previewRule :: String -> String -> String -> String
previewRule rules path mime =
  if strLen rules == 0 then "" else firstRule (lines rules) (extOf (baseName path)) mime
firstRule :: List String -> String -> String -> String
firstRule rs ext mime = case rs of
  Nil -> ""
  Cons r rest ->
    if ruleMatches (ruleField r 0) ext mime then ruleField r 1 else firstRule rest ext mime
-- Field 0 (the match) or 1 (the action) of a `match<TAB>action` line.
ruleField :: String -> Int -> String
ruleField r k =
  let t = findChar 9 r 0 (strLen r) in
  if k == 0 then substr 0 t r
  else if t >= strLen r then "" else substr (t + 1) (strLen r - t - 1) r
-- `*` anything · `*.ext` the extension (any case) · `type/*` a mime type under it or axfm's group of
-- extensions of that name (so an empty .mp3 is still audio) · anything else an exact mime type.
ruleMatches :: String -> String -> String -> Bool
ruleMatches m ext mime =
  if m == "*" then True
  else if hasPrefix "*." m then toLower (substr 2 (strLen m - 2) m) == ext
  else if hasSuffix "/*" m then
    hasPrefix (substr 0 (strLen m - 1) m) mime || strAppend (catOf ext) "/*" == m
  else m == mime
paneRule :: String -> Bool
paneRule act = strLen act > 0 && not (hasPrefix "&" act)

-- Background (`&`) rules: the command runs in its own session while the cursor rests on the file.
-- ~/.cache/axfm/hover holds `pgid` and `path` (two lines) of the one running; read without a fork.
hoverFile :: Int -> String
hoverFile d = strAppend (envOr "HOME" ".") "/.cache/axfm/hover"
-- After a full frame: keep the command for the same file, else stop it and start the new file's.
hoverSync :: String -> String -> Int
hoverSync path mime = hoverFor path (previewRule (previewRules 0) path mime) (readFile (hoverFile 0))
hoverFor :: String -> String -> String -> Int
hoverFor path act cur =
  if hasPrefix "&" act then
    (if strLen cur > 0 && lineAt cur 1 == path then 0 else hoverStart path act cur)
  else if strLen cur > 0 then hoverKill cur
  else 0
hoverStart :: String -> String -> String -> Int
hoverStart path act cur = do
  _ <- (if strLen cur > 0 then hoverKill cur else 0)
  runStatus (strAppend "setsid sh -c "
    (strAppend (shQuote (strAppend "exec " (substPct (substr 1 (strLen act - 1) act) (shQuote path))))
      (strAppend " </dev/null >/dev/null 2>&1 & printf '%s\\n%s\\n' \"$!\" "
        (strAppend (shQuote path) (strAppend " > " (shQuote (hoverFile 0)))))))
-- Stop a running command (its whole process group) and forget it.
hoverKill :: String -> Int
hoverKill cur =
  runStatus (strAppend "kill -TERM -- -" (strAppend (lineAt cur 0)
    (strAppend " 2>/dev/null; rm -f " (shQuote (hoverFile 0)))))
-- Moving the cursor (the fast list frame): stop the command when it belongs to another file.
hoverLeave :: String -> Int
hoverLeave path = let cur = readFile (hoverFile 0) in
  if strLen cur > 0 && lineAt cur 1 /= path then hoverKill cur else 0
-- Before quitting or handing the terminal to another program.
hoverStop :: Int -> Int
hoverStop d = let cur = readFile (hoverFile 0) in if strLen cur > 0 then hoverKill cur else 0

------------------------------------------------------------------- image overlay (terminal graphics)

-- Session CAPABILITIES — stdout-is-a-tty + the pixel renderer — are CONSTANT for a run, but each probe
-- (`test -t 1`, `command -v …`) forks. `writeCaps` computes them ONCE at startup into ~/.cache/axfm/caps
-- (line 1 = onTty 0/1, line 2 = renderer: kitten inside kitty, else img2sixel, else ""); `onTty` and
-- `pickRenderer` then just READ that file (a builtin — no fork). Crucial: `onTty` is consulted on EVERY
-- keystroke (the frame-path decision), so this removes a per-keystroke fork.
capsFile :: Int -> String
capsFile d = strAppend (envOr "HOME" ".") "/.cache/axfm/caps"
writeCapsCmd :: String
writeCapsCmd =
  "t=0; test -t 1 && t=1; r=''; k=0; case \"$TERM\" in *kitty*) k=1 ;; esac; [ -n \"$KITTY_WINDOW_ID\" ] && k=1; "
  ++ "if [ \"$k\" = 1 ] && command -v kitten >/dev/null 2>&1; then r=kitten; elif command -v img2sixel >/dev/null 2>&1; then r=img2sixel; fi; "
  ++ "printf '%s\\n%s\\n' \"$t\" \"$r\" > " ++ shQuote (capsFile 0)
writeCaps :: Int -> Int
writeCaps d = runStatus writeCapsCmd
capLine :: Int -> String
capLine n = trim (pick n (lines (readFile (capsFile 0))))
-- Is our stdout a real terminal? (Cached; images/the poll are skipped on a pipe — e.g. the test harness.)
onTty :: Int -> Bool
onTty d = capLine 0 == "1"
-- The pixel renderer chosen at startup ("kitten"/"img2sixel"/""), read fork-free from the caps file.
pickRenderer :: Int -> String
pickRenderer d = capLine 1

-- libsixel: home to the pane origin, then emit sixels for $src FIT to the pane box in REAL pixels —
-- pwc x phc CELLS times the terminal's actual cell size read from ~/.cache/axfm/cell (written once at
-- startup by `\e[14t`; falls back to 7x14 if absent). CACHED under ~/.cache/axfm/sixel by (src md5,
-- box px) + mtime, so decoding happens once and every revisit `cat`s the blob (~3ms).
-- The pieces, all on the shell var $src, are shared VERBATIM by the foreground and the background
-- prefetch, so the key / box px / mtime logic can never drift between warming a neighbour and later
-- reading it:
--   sixelKey   sets W/H (box px) and k=~/.cache/axfm/sixel/<md5(src)>_${W}x${H}.six;
--   sixelFresh is true when $k exists and is not older than $src;
--   sixelMake  decodes into a PID-unique temp then an atomic `mv`.
-- sixelMake first shrinks a picture over 1 MB to the box with ImageMagick (`-define jpeg:size` lets
-- the JPEG decoder skip most of a 4K photo: 0.39 s → 0.13 s; on a small file ImageMagick's own ~0.1 s
-- start costs more than it saves), so img2sixel encodes only the box and needs no size probe; `-thumbnail WxH` keeps the aspect inside the box, so a portrait photo cannot overflow
-- downward and scroll the list. Without ImageMagick (or if it fails on the file), the old path: pick
-- the BINDING dimension from the image's own WxH (`identify -ping`, else `file`'s LARGEST NxN) and
-- let img2sixel scale. `-S` renders an animated GIF as ONE frame (every frame pinned the CPU);
-- `-d none` disables dithering (like yazi): longer RLE runs → a smaller `.six` for the terminal.
sixelKey :: Int -> Int -> String
sixelKey pwc phc =
  "cw=7; ch=14; [ -r \"$HOME/.cache/axfm/cell\" ] && read cw ch < \"$HOME/.cache/axfm/cell\"; W=$(( "
  ++ showInt pwc ++ " * ${cw:-7} )); H=$(( " ++ showInt phc
  ++ " * ${ch:-14} )); k=\"$HOME/.cache/axfm/sixel/$(printf %s \"$src\"|md5sum|cut -c1-32)_${W}x${H}.six\"; mkdir -p \"${k%/*}\"; "
sixelFresh :: String
sixelFresh = "{ [ -f \"$k\" ] && ! [ \"$src\" -nt \"$k\" ]; }"
sixelMake :: String
sixelMake =
  "{ [ \"$(stat -Lc %s -- \"$src\" 2>/dev/null || echo 0)\" -gt 1000000 ] && command -v magick >/dev/null 2>&1 && magick -define jpeg:size=$((W*2))x$((H*2)) \"$src[0]\" -auto-orient -thumbnail \"${W}x${H}\" -define png:compression-level=1 \"png:$k.$$.png\" 2>/dev/null && img2sixel -S -d none \"$k.$$.png\" >\"$k.$$.t\" 2>/dev/null && mv \"$k.$$.t\" \"$k\"; } || { "
  ++ "dim=$(identify -ping -format '%wx%h' \"$src\"[0] 2>/dev/null); [ -n \"$dim\" ] || dim=$(file -bL -- \"$src\" 2>/dev/null|grep -oE '[0-9]+ ?x ?[0-9]+'|tr -d ' '|sort -t x -k1,1n|tail -1); iw=${dim%x*}; ih=${dim#*x}; if [ -n \"$dim\" ] && [ \"$((iw*H))\" -ge \"$((ih*W))\" ]; then f=\"-w $W\"; else f=\"-h $H\"; fi; [ -n \"$dim\" ] || f=\"-w $W\"; img2sixel -S -d none $f -- \"$src\" >\"$k.$$.t\" 2>/dev/null && mv \"$k.$$.t\" \"$k\"; }; rm -f \"$k.$$.png\" \"$k.$$.t\""
-- Decode $src into the cache unless it is already there (the prefetch's whole job for an image).
sixelDecode :: Int -> Int -> String
sixelDecode pwc phc = sixelKey pwc phc ++ sixelFresh ++ " || { " ++ sixelMake ++ "; }"
sixelShow :: Int -> String
sixelShow px = "printf '\\033[" ++ showInt (topRow 0) ++ ";" ++ showInt px ++ "H'; cat \"$k\" 2>/dev/null; printf '\\033[?25l'"

-- The renderers operate on a shell var $src (already set to the file to display), so IMAGE and VIDEO
-- (whose $src is an extracted thumbnail) share one render path. `kitten icat --place` keeps kitty from
-- scrolling / moving the cursor (pw x ph cells at 0-based @col x row), then re-hide the cursor.
kittenRenderSrc :: Int -> Int -> Int -> Int -> String
kittenRenderSrc pw ph px py =
  "kitten icat --clear --stdin=no --scale-up --place=" ++ showInt pw ++ "x" ++ showInt ph ++ "@"
  ++ showInt px ++ "x" ++ showInt py ++ " -- \"$src\"; printf '\\033[?25l'"
kittenShow :: Int -> Int -> String
kittenShow cols rows = kittenRenderSrc (paneW cols) (maxItems rows) (paneX cols - 1) (topRow 0 - 1)

-- VIDEO and PDF thumbnails, keyed by md5($src) + mtime-invalidated, path in $th (thumbPath), made
-- into a PID-unique temp then an ATOMIC `mv` so a concurrent foreground + prefetch extract of the
-- same file can't corrupt it. No extractor → $th stays missing and the overlay draws nothing.
-- A video frame is taken 10 s in (at 1 s many videos are still black; a clip shorter than that gives
-- no frame there, so then at 0 s — a fixed time, as an `ffprobe` for the length costs another
-- ~0.17 s of library loading), from the keyframe there (`-skip_frame nokey`: nothing is decoded but
-- that one frame — 4K AV1 1.15 s → 0.4 s), shrunk to fit 960x960. ffmpegthumbnailer, when
-- installed, is used first (10% in).
-- `-nostdin`: ffmpeg otherwise reads the terminal and would eat the keys typed meanwhile.
thumbPath :: String -> String
thumbPath ext =
  "th=\"$HOME/.cache/axfm/thumb/$(printf %s \"$src\"|md5sum|cut -c1-32)." ++ ext ++ "\"; mkdir -p \"${th%/*}\"; "
thumbFresh :: String
thumbFresh = "{ [ -f \"$th\" ] && [ \"$th\" -nt \"$src\" ]; }"
videoThumbMake :: String
videoThumbMake =
  "{ ffmpegthumbnailer -i \"$src\" -o \"$th.$$.jpg\" -s 960 -t 10% 2>/dev/null || { " ++ ffFrame "10"
  ++ "; [ -s \"$th.$$.jpg\" ] || " ++ ffFrame "0" ++ "; }; mv \"$th.$$.jpg\" \"$th\" 2>/dev/null; }"
ffFrame :: String -> String
ffFrame ss =
  "ffmpeg -nostdin -v quiet -y -skip_frame nokey -ss " ++ ss ++ " -an -sn -dn -i \"$src\" -frames:v 1 -vf 'scale=960:960:force_original_aspect_ratio=decrease' -q:v 3 \"$th.$$.jpg\""
pdfThumbMake :: String
pdfThumbMake =
  "{ pdftoppm -png -f 1 -l 1 -r 96 -singlefile \"$src\" \"${th%.png}.$$\" 2>/dev/null; mv \"${th%.png}.$$.png\" \"$th\" 2>/dev/null; }"
-- Extract unless fresh, leaving the thumb path in $th (the prefetch's first half for a video/pdf).
videoThumbVar :: String
videoThumbVar = thumbPath "jpg" ++ thumbFresh ++ " || " ++ videoThumbMake ++ "; "
pdfThumbVar :: String
pdfThumbVar = thumbPath "png" ++ thumbFresh ++ " || " ++ pdfThumbMake ++ "; "

-- The foreground pixel command for `path`, the selection, of kind `mime`. It never waits for a
-- decode: when everything is cached it draws the pixels and exits 0; otherwise it exits 3
-- ("pending"), and with `spawn` = 1 it first starts the decode in a DETACHED job (`&`, stdin/out/err
-- on /dev/null, so it can neither eat keys nor write into the screen). Only this foreground command
-- ever writes pixels, so a decode that finishes after the cursor moved draws nothing; the loop
-- re-runs this with spawn = 0 until it draws (`pixWait`). 4 for a file with no pixel preview.
pixCmd :: Int -> String -> Int -> Int -> String -> String
pixCmd spawn path cols rows mime =
  if hasPrefix "image/" mime then imageCmd spawn path cols rows
  else if hasPrefix "video/" mime then thumbCmd spawn path cols rows (thumbPath "jpg") videoThumbVar
  else if hasPrefix "application/pdf" mime then thumbCmd spawn path cols rows (thumbPath "png") pdfThumbVar
  else "exit 4"
-- Start `job` detached when spawning, then report pending.
pending :: Int -> String -> String
pending spawn job =
  if spawn == 1 then "( " ++ job ++ " ) </dev/null >/dev/null 2>&1 & exit 3" else "exit 3"
-- IMAGE: kitty decodes by itself (its icat is the display); sixel needs the cached blob.
imageCmd :: Int -> String -> Int -> Int -> String
imageCmd spawn path cols rows =
  if pickRenderer 0 == "kitten"
  then "src=" ++ shQuote path ++ "; " ++ kittenShow cols rows
  else "src=" ++ shQuote path ++ "; " ++ sixelKey (paneW cols) (maxItems rows)
    ++ "if " ++ sixelFresh ++ "; then " ++ sixelShow (paneX cols) ++ "; else "
    ++ pending spawn sixelMake ++ "; fi"
-- VIDEO / PDF: the thumbnail in $th (made by `make`, which skips a fresh one), then for sixel the
-- blob of that thumbnail. `v` keeps the file itself for the freshness test of the thumbnail.
thumbCmd :: Int -> String -> Int -> Int -> String -> String -> String
thumbCmd spawn path cols rows tpath make =
  if pickRenderer 0 == "kitten"
  then "src=" ++ shQuote path ++ "; " ++ tpath ++ "if " ++ thumbFresh ++ "; then src=\"$th\"; "
    ++ kittenShow cols rows ++ "; else " ++ pending spawn make ++ "; fi"
  else "v=" ++ shQuote path ++ "; src=\"$v\"; " ++ tpath ++ "ok=0; " ++ thumbFresh ++ " && ok=1; src=\"$th\"; "
    ++ sixelKey (paneW cols) (maxItems rows) ++ "if [ \"$ok\" = 1 ] && " ++ sixelFresh ++ "; then "
    ++ sixelShow (paneX cols) ++ "; else "
    ++ pending spawn ("src=\"$v\"; " ++ make ++ "src=\"$th\"; " ++ sixelDecode (paneW cols) (maxItems rows))
    ++ "; fi"

-- Draw the selection's pixels into the pane — the only IO the preview adds (pixels can't be part of
-- the pure `render` string). 0 when drawn or nothing to draw, 3 while a decode is pending (see
-- pixCmd). Nothing on a pipe, with the pane off, no selection or no graphics tool.
previewImage :: Int -> String -> Int -> Int -> String -> Int -> String -> Int
previewImage spawn cwd sel rows raw cols mime =
  if (onTty 0) && (previewOn cols) && (countLines raw > 0) && (hasImgTool 0)
     && not (paneRule (previewRule (previewRules 0) (selPathOf cwd raw sel) mime))
  then runStatus (pixCmd spawn (selPathOf cwd raw sel) cols rows mime)
  else 0

------------------------------------------------------------------- preview prefetch (Yazi-like)

-- Space-separated, shell-quoted paths of the entries [lo..hi] (inclusive), for the background
-- prefetch's `for src in …`. Tail-recurses with an accumulator and reuses selPathOf, so a warmed
-- md5(src) is byte-identical to what the foreground render later reads (→ cache hit, not a decode).
windowPaths :: String -> String -> Int -> Int -> String
windowPaths cwd raw lo hi = strConcat (windowGo cwd raw lo hi)
windowGo :: String -> String -> Int -> Int -> List String
windowGo cwd raw i hi =
  if i > hi then Nil
  else Cons (shQuote (selPathOf cwd raw i)) (Cons " " (windowGo cwd raw (i + 1) hi))
-- The window around the cursor clamped to the listing: the 4 entries below it first (moving down is
-- the common case), then the 2 above. Not the selection itself: the foreground decodes that one
-- (previewImage), and decoding it here too would only make both slower. May be empty.
winPaths :: String -> Int -> String -> String
winPaths cwd sel raw =
  let n = countLines raw in
  windowPaths cwd raw (sel + 1) (clampSel (sel + 4) n) ++ windowPaths cwd raw (clampSel (sel - 2) n) (sel - 1)

-- ONE detached background job for the whole window: a trailing `&` so runStatus returns at once
-- and the loop never blocks. A non-interactive shell does not SIGHUP its background jobs, so it
-- outlives the frame that spawned it.
warmLoop :: String -> String -> String
warmLoop paths body =
  strAppend "for src in " (strAppend paths (strAppend "; do " (strAppend body "; done >/dev/null 2>&1 &")))
-- Renderer-aware prefetch body, now TYPE-AWARE (mirrors previewPix in the background): per window
-- entry it `file`-probes the mime and, for a video/pdf, extracts the thumbnail FIRST (videoThumbVar/
-- pdfThumbVar — same $th key the foreground reads) before warming — so landing on a video is a hit,
-- not a synchronous ffmpeg extract. Images skip straight to the warm as before. kitty warms the OS
-- page cache of whatever $src ends up pointing at (the thumb for video/pdf); sixel does the full
-- decode-to-cache. The per-entry `file` fork is in the detached background job, off the hot path.
prefetchBodySixel :: Int -> Int -> String
prefetchBodySixel pwc phc =
  "m=$(file -bL --mime-type \"$src\" 2>/dev/null); case \"$m\" in video/*) "
  ++ videoThumbVar ++ "src=\"$th\"; " ++ sixelDecode pwc phc
  ++ " ;; application/pdf) " ++ pdfThumbVar ++ "src=\"$th\"; " ++ sixelDecode pwc phc
  ++ " ;; *) " ++ sixelDecode pwc phc ++ " ;; esac"
prefetchBodyKitten :: String
prefetchBodyKitten =
  "m=$(file -bL --mime-type \"$src\" 2>/dev/null); case \"$m\" in video/*) "
  ++ videoThumbVar ++ "cat \"$th\" >/dev/null 2>&1 ;; application/pdf) " ++ pdfThumbVar
  ++ "cat \"$th\" >/dev/null 2>&1 ;; *) cat \"$src\" >/dev/null 2>&1 ;; esac"
prefetchCmd :: String -> Int -> Int -> String -> Int -> String
prefetchCmd cwd sel rows raw cols =
  if pickRenderer 0 == "kitten"
  then warmLoop (winPaths cwd sel raw) prefetchBodyKitten
  else warmLoop (winPaths cwd sel raw) (prefetchBodySixel (paneW cols) (maxItems rows))
-- Warm the preview cache for a window around the cursor in a detached job so the NEXT j/k is a
-- hit, not a ~200ms decode. Gated CHARACTER-FOR-CHARACTER like previewImage — a strict no-op off
-- a tty (the headless test harness), with the pane off, an empty listing, or no graphics tool.
prefetch :: String -> Int -> Int -> String -> Int -> Int
prefetch cwd sel rows raw cols =
  if (onTty 0) && (previewOn cols) && (countLines raw > 0) && (hasImgTool 0)
  then runStatus (prefetchCmd cwd sel rows raw cols)
  else 0

------------------------------------------------------------------- full-frame render

-- Kitty graphics delete-all (ESC _ G a=d,d=A ESC \): wipes any prior image so moving off one clears
-- it. Other terminals ignore the APC sequence. Emitted at the top of every frame.
imgClearSeq :: String
imgClearSeq = strAppend esc (strAppend "_Ga=d,d=A" (strAppend esc "\\"))

-- `raw` = the frame's ONE captured `ls` output, `cols` = the frame's ONE `stty` width. Everything
-- derives from them with pure `lines`/parsing — no per-helper subprocess re-spawn (the old hot path
-- re-ran `ls` ~70× and `stty` ~36× per frame; cf. the per-frame dedup in `loop`).
render :: String -> Int -> String -> String -> Int -> String -> Int -> String -> Int -> Int -> String
render cwd sel marked prog rows raw cols info poff hidden =
  let total = countLines raw in
  let mx = maxItems rows in
  let start = viewStart sel total mx in
  let tys = frameTys cwd start mx in
  let lw = listWidth cols in
  let prev = previewOn cols && total > 0 in
  imgClearSeq ++ homeClear ++ listHome
    ++ drawRows (lsColors 0) (iconsOf 0) (windowLines raw start mx) tys start sel marked prog cwd lw prev
    ++ sepSeg lw mx prev
    ++ previewSeg cwd sel raw cols mx prev (infoMime info) poff hidden
    ++ statusLine cwd total sel marked prog rows (frameInfo cwd sel)

-- The FORK-FREE fast frame for cursor movement: list + cursor + separator + a MINIMAL status line
-- (position, marks, cwd), all from the cached `raw` with no subprocess. Per-entry colours (incl.
-- executables, symlinks) come from the cached `frameTys` — SAME types the settled render uses, so the
-- colour never flips while scrolling. The preview pane is blank and the size/mtime/link status + the
-- pixel image fill in on the settled full render. `homeClear` wipes any prior sixel image.
listFrame :: String -> Int -> String -> String -> Int -> String -> Int -> Int -> String
listFrame cwd sel marked prog rows raw cols poff =
  let total = countLines raw in
  let mx = maxItems rows in
  let start = viewStart sel total mx in
  let tys = frameTys cwd start mx in
  let lw = listWidth cols in
  let prev = previewOn cols && total > 0 in
  imgClearSeq ++ homeClear ++ listHome
    ++ drawRows (lsColors 0) (iconsOf 0) (windowLines raw start mx) tys start sel marked prog cwd lw prev
    ++ sepSeg lw mx prev
    ++ statusLine cwd total sel marked prog rows (frameInfo cwd sel)

-- Type chars (d/l/b/x/f) for JUST the VISIBLE window [start, start+mx), classified in ONE shell
-- Per-entry type chars (d/l/b/x/f) for the WHOLE directory, computed ONCE per directory change (in
-- `reloop`) into ~/.cache/axfm/types, aligned line-for-line with the `ls` listing. Classification is a
-- single shell loop of `[` BUILTINS (no per-entry fork), atomic temp→mv so a frame never reads a torn
-- file. Both the fast list frame and the full render then read these fork-free (`frameTys`), so an
-- executable is green whether the cursor is moving or settled — no more colour flip, and no per-frame
-- classification fork at all (the old per-frame `visTypes` is gone).
typesFile :: Int -> String
typesFile d = strAppend (envOr "HOME" ".") "/.cache/axfm/types"
-- Per-entry type classification (d/l/b/x/f), run in a DETACHED BACKGROUND job (trailing `&`) so entering
-- a big directory does NOT block: the names listing (`raw`) is captured instantly, drawn with dir/file
-- colours derived for free from the `ls -p` trailing `/`, and the richer exec/symlink/broken colours
-- fill in a moment later when this job finishes (yazi-style). It classifies the SAME `lsCmd` listing
-- (same dirs-first + sort + filter order → aligned with `raw`) with a `[`-builtin loop (the `[ -L ] && [
-- -e ]` split is what tells a LIVE symlink `l` from a BROKEN one `b`/`or` — a batched `stat` can't), and
-- writes the types to an atomic temp → `mv`. LINE 1 is a STAMP = the directory this file describes; a
-- frame uses the cached types only when the stamp matches the current `cwd` (`frameTys`), so a stale
-- file from the previous directory never mis-colours — it just falls back to dir/file until this lands.
classifyBody :: String -> Int -> String
classifyBody cwd hidden =
  "d=" ++ shQuote cwd ++ "; t=" ++ shQuote (typesFile 0) ++ "; tmp=\"$t.$$\"; { printf '%s\\n' "
  ++ shQuote cwd ++ "; ("
  ++ lsCmd cwd hidden
  ++ ") | while IFS= read -r n; do p=\"$d/${n%/}\"; if [ -L \"$p\" ]; then { [ -e \"$p\" ] && printf 'l\\n' || printf 'b\\n'; }; elif [ -d \"$p\" ]; then printf 'd\\n'; elif [ -x \"$p\" ]; then printf 'x\\n'; else printf 'f\\n'; fi; done; } > \"$tmp\" 2>/dev/null; mv \"$tmp\" \"$t\""
-- Run the type classifier: DETACHED (`&`) on a real terminal, so entering a big directory never blocks
-- (colours fill in a beat later); SYNCHRONOUS off a tty (the headless gates — no interactivity to block,
-- and a deterministic types file the colour assertions can read on the first frame). Int (a do-stmt).
classifyNow :: String -> Int -> Int
classifyNow cwd hidden =
  if onTty 0
  then runStatus (strAppend "( " (strAppend (classifyBody cwd hidden) " ) &"))
  else runStatus (classifyBody cwd hidden)
-- The window slice [start, start+mx) of the cached per-entry types — fork-free, aligned so its head is
-- the type of the entry at `start` (what drawRows consumes).
-- The window slice of the cached types — but ONLY if the file's line-1 stamp matches `cwd` (i.e. the
-- background classifier for THIS directory has landed); otherwise Nil, and `drawRows` falls back to
-- dir/file colours derived from each name's trailing `/`.
frameTys :: String -> Int -> Int -> List String
frameTys cwd start mx =
  let c = readFile (typesFile 0) in
  if strCmp (firstLine c) cwd == 0 then windowLines (dropFirstLine c) start mx else Nil

-- ─── native directory listing (readDirTyped, no `ls`/`stat` fork) ────────────────────────────────
-- Used for the DEFAULT name sort. `readDirTyped` returns name-sorted `<code><name>` lines; we filter
-- (hidden + the active substring filter), partition dirs-first, and build BOTH `raw` (names, dirs with
-- a trailing `/` — the `ls -p` format every consumer expects) AND the stamped `types` from the SAME
-- entries, re-derived per pass so their order can never diverge. Size/mtime sort keeps the shell path.
rdtIsDir :: String -> Bool
rdtIsDir ln = charAt 0 ln == 'd'
rdtName :: String -> String
rdtName ln = substr 1 (strLen ln - 1) ln                     -- strip the leading type code
-- keep an entry? hidden shows dotfiles; a non-empty filter keeps names containing it (case-insensitive)
rdtVisible :: Int -> String -> String -> Bool
rdtVisible hidden fq ln =
  let nm = rdtName ln in
  (if hidden == 1 then True else (if hasPrefix "." nm then False else True))
    && (if strLen fq == 0 then True else hasInfix (toLower fq) (toLower nm))
rdtKeep :: Int -> String -> List String -> List String
rdtKeep hidden fq xs = filter (\y -> rdtVisible hidden fq y) xs
rdtApp :: List String -> List String -> List String
rdtApp xs ys = case xs of
  Nil -> ys
  Cons z zs -> Cons z (rdtApp zs ys)
rdtRev :: List String -> List String -> List String
rdtRev xs acc = foldl (\a z -> Cons z a) acc xs
-- single pass → dirs (in name order) ++ non-dirs (in name order); avoids consuming the list twice
rdtPartGo :: List String -> List String -> List String -> List String
rdtPartGo xs ds fs = case xs of
  Nil -> rdtApp (rdtRev ds Nil) (rdtRev fs Nil)
  Cons y ys -> if rdtIsDir y then rdtPartGo ys (Cons y ds) fs else rdtPartGo ys ds (Cons y fs)
-- the ordered (filtered + dirs-first) `<code><name>` lines of `cwd`
rdtEntries :: String -> Int -> String -> List String
rdtEntries rdt hidden fq = rdtPartGo (rdtKeep hidden fq (lines rdt)) Nil Nil
rdtCode :: String -> String
rdtCode ln = substr 0 1 ln
-- The frame listing + types are now built NATIVELY in O(n) by `readDirListing` (NOT an in-language
-- `unlines` rebuild, which is O(n²) and froze /nix/store). It returns "<raw>\n\n<codes>" — the dirs-first,
-- filtered `raw` names (trailing `/` on dirs) and the matching type codes — which these split in O(n) with
-- two substrings (the blank line is the only "\n\n", as no entry is empty). Leak-free by construction.
listSep :: String -> Int
listSep s = dblNl s 0 (strLen s)
dblNl :: String -> Int -> Int -> Int
dblNl s i n =
  if i + 1 >= n then n
  else if (charAt i s == '\n') && (charAt (i + 1) s == '\n') then i
  else dblNl s (i + 1) n
listRaw :: String -> String
listRaw s = substr 0 (listSep s) s
listCodes :: String -> String
listCodes s = let i = listSep s in if i >= strLen s then "" else substr (i + 2) (strLen s - i - 2) s

-- The divider, or "" when the pane is off — a tail `if` in its own helper (not a consumed heap/"").
sepSeg :: Int -> Int -> Bool -> String
sepSeg lw mx prev = if prev then drawSep (lw + 1) mx else ""

------------------------------------------------------------------- command line (readKey accumulator)

dropLast :: String -> String
dropLast s = if strLen s > 0 then substr 0 (strLen s - 1) s else ""

-- The first entry of `cwd` having `q` as a prefix (for Tab-completion); "" if none.
firstPrefix :: List String -> String -> String
firstPrefix xs q = case xs of
  Nil -> ""
  Cons y ys -> if hasPrefix q (stripSlash y) then stripSlash y else firstPrefix ys q

-- Read a command-line entry: draw "prompt<acc>" at the bottom row, read keys until Enter (→acc) or
-- Esc (→""). `cur` is the cursor's byte offset in `acc`; it moves over whole UTF-8 characters.
-- Keys: ←/→ (Ctrl-B/F), Home/End (Ctrl-A/E), Backspace and Delete, Ctrl-U (delete to the start),
-- Ctrl-K (to the end), Ctrl-W (the word before the cursor), Tab (complete against cwd). Typed text
-- goes in at the cursor. Returns the line.
cmdLine :: String -> Int -> String -> String
cmdLine prompt rows cwd = cmdGo prompt rows cwd "" 0
-- The same, starting from `init` with the cursor at its end (rename starts from the current name).
cmdLineInit :: String -> Int -> String -> String -> String
cmdLineInit prompt rows cwd init = cmdGo prompt rows cwd (dup init) (strLen init)
cmdGo :: String -> Int -> String -> String -> Int -> String
cmdGo prompt rows cwd acc cur = do
  putStr (strAppend (csi (strAppend (showInt rows) ";1H"))
            (strAppend (csi "?25h") (strAppend (csi "K") (strAppend prompt
              (strAppend acc (cursorBack (charsFrom acc cur (strLen acc))))))))
  cmdKey prompt rows cwd acc cur (readKey 0)
cmdKey :: String -> Int -> String -> String -> Int -> String -> String
cmdKey prompt rows cwd acc cur k =
  if k == "" then acc
  else if (charAt 0 k == '\r') || (charAt 0 k == '\n') then acc
  else if charAt 0 k == '\e' then cmdEsc prompt rows cwd acc cur (readKeyTimeout 25)
  else if (charAt 0 k == '\x7f') || (charAt 0 k == '\x08') then             -- Backspace
    cmdGo prompt rows cwd (cutRange acc (prevChar acc cur) cur) (prevChar acc cur)
  else if charAt 0 k == '\x01' then cmdGo prompt rows cwd (dup acc) 0                   -- Ctrl-A
  else if charAt 0 k == '\x05' then cmdGo prompt rows cwd (dup acc) (strLen acc)       -- Ctrl-E
  else if charAt 0 k == '\x02' then cmdGo prompt rows cwd (dup acc) (prevChar acc cur) -- Ctrl-B
  else if charAt 0 k == '\x06' then cmdGo prompt rows cwd (dup acc) (nextChar acc cur) -- Ctrl-F
  else if charAt 0 k == '\x15' then cmdGo prompt rows cwd (cutRange acc 0 cur) 0       -- Ctrl-U
  else if charAt 0 k == '\x0b' then cmdGo prompt rows cwd (substr 0 cur acc) cur       -- Ctrl-K
  else if charAt 0 k == '\x17' then                                                    -- Ctrl-W
    cmdGo prompt rows cwd (cutRange acc (wordStart acc cur) cur) (wordStart acc cur)
  else if charAt 0 k == '\t' then cmdTab prompt rows cwd (dupOrAcc (firstPrefix (entriesRaw cwd 1) acc) acc)
  else if charAt 0 k < 32 then cmdGo prompt rows cwd (dup acc) cur                      -- other controls
  else cmdGo prompt rows cwd (strAppend (substr 0 cur acc) (strAppend k (substr cur (strLen acc - cur) acc)))
             (cur + strLen k)
cmdTab :: String -> Int -> String -> String -> String
cmdTab prompt rows cwd acc = cmdGo prompt rows cwd (dup acc) (strLen acc)
-- After ESC: `[`/`O` starts a cursor-key sequence; anything else (nothing within 25 ms, or a key
-- typed right after Esc) cancels.
cmdEsc :: String -> Int -> String -> String -> Int -> String -> String
cmdEsc prompt rows cwd acc cur b1 =
  if b1 == "[" || b1 == "O" then cmdCsi prompt rows cwd acc cur (readKeyTimeout 25)
  else ""
cmdCsi :: String -> Int -> String -> String -> Int -> String -> String
cmdCsi prompt rows cwd acc cur b2 =
  if b2 == "D" then cmdGo prompt rows cwd (dup acc) (prevChar acc cur)
  else if b2 == "C" then cmdGo prompt rows cwd (dup acc) (nextChar acc cur)
  else if b2 == "H" then cmdGo prompt rows cwd (dup acc) 0
  else if b2 == "F" then cmdGo prompt rows cwd (dup acc) (strLen acc)
  else if strLen b2 == 1 && charAt 0 b2 >= '0' && charAt 0 b2 <= '9' then
    cmdTilde prompt rows cwd acc cur b2 (readKeyTimeout 25)
  else cmdGo prompt rows cwd (dup acc) cur
-- ESC [ n ~ : 1/7 Home, 4/8 End, 3 Delete; others ignored.
cmdTilde :: String -> Int -> String -> String -> Int -> String -> String -> String
cmdTilde prompt rows cwd acc cur n t =
  if t /= "~" then cmdGo prompt rows cwd (dup acc) cur
  else if n == "1" || n == "7" then cmdGo prompt rows cwd (dup acc) 0
  else if n == "4" || n == "8" then cmdGo prompt rows cwd (dup acc) (strLen acc)
  else if n == "3" then cmdGo prompt rows cwd (cutRange acc cur (nextChar acc cur)) cur
  else cmdGo prompt rows cwd (dup acc) cur

-- `s` without the bytes [a, b).
cutRange :: String -> Int -> Int -> String
cutRange s a b = strAppend (substr 0 a s) (substr b (strLen s - b) s)
-- A UTF-8 continuation byte (10xxxxxx).
contByte :: String -> Int -> Bool
contByte s i = charAt i s >= 128 && charAt i s < 192
-- The offset of the character before / after the one at `i`.
prevChar :: String -> Int -> Int
prevChar s i = if i <= 0 then 0 else backOverCont s (i - 1)
backOverCont :: String -> Int -> Int
backOverCont s i = if i > 0 && contByte s i then backOverCont s (i - 1) else i
nextChar :: String -> Int -> Int
nextChar s i = if i >= strLen s then strLen s else fwdOverCont s (i + 1)
fwdOverCont :: String -> Int -> Int
fwdOverCont s i = if i < strLen s && contByte s i then fwdOverCont s (i + 1) else i
-- Where Ctrl-W stops: back over spaces, then over the word before them.
wordStart :: String -> Int -> Int
wordStart s i = wordBack s (spaceBack s i)
spaceBack :: String -> Int -> Int
spaceBack s i = if i > 0 && charAt (i - 1) s == ' ' then spaceBack s (i - 1) else i
wordBack :: String -> Int -> Int
wordBack s i = if i > 0 && charAt (i - 1) s /= ' ' then wordBack s (i - 1) else i
-- Characters (not continuation bytes) in s[i, n): how far the cursor sits from the line's end.
charsFrom :: String -> Int -> Int -> Int
charsFrom s i n = if i >= n then 0 else (if contByte s i then 0 else 1) + charsFrom s (i + 1) n
cursorBack :: Int -> String
cursorBack n = if n > 0 then csi (strAppend (showInt n) "D") else ""

-- Tab result: use the completion if non-empty, else keep what was typed.
dupOrAcc :: String -> String -> String
dupOrAcc comp acc = if strLen comp > 0 then comp else dup acc

-- A y/N confirmation at the bottom row (same draw path as cmdLine): show `prompt`, read ONE key,
-- True iff it's y/Y. Any other key — including Enter and Esc — is a safe No (default-deny). A
-- pure-typed effect (reads a key, returns Bool), so it binds directly in a do-block or as an arg.
confirm :: String -> Int -> Bool
confirm prompt rows = confirmYes (confirmKey prompt rows)
confirmYes :: String -> Bool
confirmYes k = (k == "y") || (k == "Y")
-- A [Y/n] confirmation (sending to trash, which `u` undoes): Enter or y/Y is a Yes; n, Esc, any
-- other key and the end of input are a No.
confirmDefYes :: String -> Int -> Bool
confirmDefYes prompt rows = enterOrYes (confirmKey prompt rows)
enterOrYes :: String -> Bool
enterOrYes k = confirmYes k || k == "\r" || k == "\n"
confirmKey :: String -> Int -> String
confirmKey prompt rows = do
  putStr (strAppend (csi (strAppend (showInt rows) ";1H"))
            (strAppend (csi "?25h") (strAppend (csi "K") prompt)))
  readKey 0

------------------------------------------------------------------- operation feedback (failures)

-- A mutating op that SILENTLY failed is a trust problem. On a non-zero exit we flash a red message on
-- the bottom row and wait for a key (the same modal pattern `x`/attributes uses), so a failed
-- copy/move/trash/mkdir is impossible to miss; a clean op stays silent. `okOr` is for builtins that
-- expose only an exit code; `okOrErr` also shows the first stderr line captured via `errRedir`.
errFile :: Int -> String
errFile d = strAppend (envOr "HOME" ".") "/.cache/axfm/err"
-- Shell redirect appended to a command so its stderr lands in errFile (for okOrErr to surface).
errRedir :: String
errRedir = " 2>\"$HOME/.cache/axfm/err\""
-- First line of the last captured stderr (trimmed), or "".
errDetail :: Int -> String
errDetail d = trim (pick 0 (lines (readFileTrim (errFile 0))))
-- Draw `msg` in red on the bottom row, wait for any key, return 0 (chains as a bare do-statement).
flashFail :: String -> Int -> Int
flashFail msg rows = do
  putStr (strAppend (csi (strAppend (showInt rows) ";1H"))
            (strAppend (csi "?25h") (strAppend (csi "K") (strAppend (paint "1;31" msg) "  —  any key"))))
  readKey 0
  0
okOr :: Int -> String -> Int -> Int
okOr code label rows = if code == 0 then 0 else flashFail label rows
okOrErr :: Int -> String -> Int -> Int
okOrErr code label rows =
  if code == 0 then 0 else flashFail (strAppend label (strAppend ": " (errDetail 0))) rows

-- A NEUTRAL (non-error) flash on the bottom row — same modal pattern as flashFail, cyan not red —
-- for on-demand info (the `i` disk-usage readout). Waits for a key, returns 0 (chains as a stmt).
flashInfo :: String -> Int -> Int
flashInfo msg rows = do
  putStr (strAppend (csi (strAppend (showInt rows) ";1H"))
            (strAppend (csi "?25h") (strAppend (csi "K") (strAppend (paint "1;36" msg) "  —  any key"))))
  readKey 0
  0

-- `i` on-demand recursive size: ONE `du -sh` fork (only when asked — never per frame, which is why
-- the live preview uses the instant `stat` size instead). The basename + size are formatted in the
-- SAME shell so `path` is interpolated once (no owned-String duplication). Dirs recurse; files report
-- their own size. "—" when du fails (e.g. a broken symlink).
duOf :: String -> String
duOf path =
  trim (runCapture (strAppend "f=" (strAppend (shQuote path)
    "; printf '%s: ' \"$(basename -- \"$f\")\"; du -sh -- \"$f\" 2>/dev/null | cut -f1 | grep . || printf '%s' '—'")))

-- A verb for the paste "working…" flash, by pending program.
progVerb :: String -> String
progVerb prog =
  if prog == "trash" then "trashing"
  else if prog == "mv" then "moving"
  else if prog == "ln -s" then "linking"
  else if prog == "cp -R" then "copying"
  else "working"
-- The "working…" banner shown BEFORE a (blocking) paste so a large cp -R/mv isn't a silent freeze;
-- "" (a harmless empty putStr) when there is nothing to paste. `putStr` flushes, so it paints first.
workMsg :: String -> Int -> Int -> String
workMsg prog n rows = if n > 0 then workShow prog n rows else ""
workShow :: String -> Int -> Int -> String
workShow prog n rows =
  strAppend (csi (strAppend (showInt rows) ";1H"))
    (strAppend (csi "K")
      (paint "1;33" (strAppend (progVerb prog) (strAppend " " (strAppend (showInt n) " item(s)…")))))

------------------------------------------------------------------- key reading (single byte + arrows)

-- Read one command key; expand an arrow ESC-sequence (ESC [ A/B/C/D) to k/j/l/h. A lone Esc no
-- longer blocks: after ESC the two follow-on bytes are read with `readKeyTimeout 25` (ms), so a
-- bare Esc (no byte within the window) returns "\x1b" — which `step` treats as quit — immediately.
readMainKey :: Int -> String
readMainKey dummy =
  let k = readKey 0 in
  -- short-circuit: `charAt 0 k` runs only on a non-empty key (ESC starts an arrow sequence).
  if strLen k > 0 && charAt 0 k == '\e'
  then let b1 = readKeyTimeout 25 in
       if strLen b1 == 0 then "\x1b"                     -- lone Esc: no follow-on byte in the window
       else let b2 = readKeyTimeout 25 in arrowKey b2  -- ESC [ <final> → arrow
  else k
-- Like readMainKey but the first byte is read with a timeout: "" = NO key within `ms` (a poll tick
-- for the resize watcher). A lone Esc still returns "\x1b". Only used on a tty (interactive).
readMainKeyTO :: Int -> String
readMainKeyTO ms =
  let k = readKeyTimeout ms in
  if strLen k == 0 then ""
  else if charAt 0 k == '\e'
  then let b1 = readKeyTimeout 25 in
       if strLen b1 == 0 then "\x1b"
       else let b2 = readKeyTimeout 25 in arrowKey b2
  else k
arrowKey :: String -> String
arrowKey b =
  if b == "A" then "k"
  else if b == "B" then "j"
  else if b == "C" then "l"
  else if b == "D" then "h"
  else ""

------------------------------------------------------------------- key remapping (Lua config)

-- Keybindings are remappable via ~/.config/axfm/config.lua, a Lua TABLE of {key, action} rows:
--   local keys = {
--     { key = "z", action = "doDiskUsage" },   -- z now does what i does
--     { key = "w", action = "doTabClose"  },
--   }
-- axfm does NOT embed a Lua interpreter (it has no C FFI) — at startup it parses that specific table
-- shape with `sed` into ~/.cache/axfm/keymap as `<physical-key>\t<action-name>` lines, and the main
-- dispatcher translates each pressed key through it (physical → the action's CANONICAL key) before
-- the `case`. A remap is ADDITIVE: the default key still works unless it too is remapped. Only the
-- top-level single-key dispatch is remapped — digits (counts), the command line, and search read
-- their keys literally, so a remapped letter is still typeable in a filename / query.
configFile :: Int -> String
configFile d = strAppend (envOr "HOME" ".") "/.config/axfm/config.lua"
keymapFile :: Int -> String
keymapFile d = strAppend (envOr "HOME" ".") "/.cache/axfm/keymap"
-- Parse config.lua → keymap (one fork, at startup), as `key<TAB>item1<TAB>item2…` lines. A scalar
-- `action = "X"` is one item; an inline list `action = { "a", "b" }` is several; a `local NAME = {…}`
-- definition referenced by `action = "NAME"` expands to its items. Single line per definition/binding.
-- Always (re)creates the keymap (empty when no config) so the resolver's readFile never misses.
-- Pass 1 collects `local NAME = {…}` defs; pass 2 writes each binding, expanding a name to its items.
buildKeymapCmd :: String
buildKeymapCmd =
  "cfg=" ++ shQuote (configFile 0) ++ "; km=" ++ shQuote (keymapFile 0)
  ++ "; defs=\"$km.defs\"; src=\"$km.src\"; T=$(printf '\\t'); mkdir -p \"${km%/*}\"; : > \"$km\"; : > \"$defs\"; [ -r \"$cfg\" ] || { rm -f \"$defs\"; exit 0; }; sed '/^[[:space:]]*--/d' \"$cfg\" > \"$src\"; "
  ++ "while IFS= read -r line; do case \"$line\" in *local*=*{*}*) name=$(printf '%s\\n' \"$line\" | sed -n 's/.*local[[:space:]]\\{1,\\}\\([A-Za-z_][A-Za-z0-9_]*\\)[[:space:]]*=.*/\\1/p'); [ -n \"$name\" ] || continue; body=$(printf '%s\\n' \"$line\" | sed -n 's/.*{\\(.*\\)}.*/\\1/p'); items=$(printf '%s\\n' \"$body\" | grep -o '\"[^\"]*\"' | sed 's/^\"//; s/\"$//' | paste -sd \"$T\" -); [ -n \"$items\" ] && printf '%s\\t%s\\n' \"$name\" \"$items\" >> \"$defs\" ;; esac; done < \"$src\"; "
  ++ "while IFS= read -r line; do case \"$line\" in *key*action*) k=$(printf '%s\\n' \"$line\" | sed -n 's/.*key[[:space:]]*=[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p'); [ -n \"$k\" ] || continue; ap=${line#*action}; case \"$ap\" in *{*) body=$(printf '%s\\n' \"$ap\" | sed -n 's/.*{\\(.*\\)}.*/\\1/p'); items=$(printf '%s\\n' \"$body\" | grep -o '\"[^\"]*\"' | sed 's/^\"//; s/\"$//' | paste -sd \"$T\" -) ;; *) x=$(printf '%s\\n' \"$ap\" | sed -n 's/[^\"]*\"\\([^\"]*\\)\".*/\\1/p'); d=$(grep \"^$x$T\" \"$defs\" 2>/dev/null | head -n1); if [ -n \"$d\" ]; then items=${d#*$T}; else items=\"$x\"; fi ;; esac; [ -n \"$items\" ] && printf '%s\\t%s\\n' \"$k\" \"$items\" >> \"$km\" ;; esac; done < \"$src\"; rm -f \"$src\" \"$defs\"; true"

colorsFile :: Int -> String
colorsFile d = strAppend (envOr "HOME" ".") "/.cache/axfm/colors"
iconsFile :: Int -> String
iconsFile d = strAppend (envOr "HOME" ".") "/.cache/axfm/icons"
-- config.lua's display settings, cached at startup (`buildSettingsCmd`) as `:statusbar=V:cursor=V:` and
-- read fork-free per frame: `statusbar = "top"` (else the status line stays at the bottom) and
-- `cursor = "round"` (the cursor bar with rounded ends, yazi's; else square).
settingsFile :: Int -> String
settingsFile d = strAppend (envOr "HOME" ".") "/.cache/axfm/settings"
setting :: String -> String
setting k = lscVal (readFile (settingsFile 0)) k
-- The screen row the list starts on: 3 with the status line on top (it takes row 1, row 2 is left blank
-- between it and the files), else 1. The list keeps its height either way (`maxItems`): on top it
-- reaches the row above the prompt, whose blank row only set off a status line at the bottom.
topRow :: Int -> Int
topRow d = if setting "statusbar" == "top" then 3 else 1
-- The cursor bar with rounded ends (yazi's): Powerline half circles, a Nerd Font's like the icons.
roundCursor :: Int -> Bool
roundCursor d = setting "cursor" == "round"
-- The cursor bar's colour: config.lua's `cursor_color` (`#RRGGBB` or SGR, as a `color`), or "file" for
-- each entry's own colour (yazi's `hovered = { reversed = true }`); "" the terminal's foreground.
-- `col` is the entry's colour.
cursorColor :: String -> String
cursorColor col =
  let c = setting "cursorcolor" in
  if c == "file" then dup col else dup c
-- The SGR of the cursor row: reverse video, of that colour when one is set — the bar takes it and the
-- name the terminal's background, readable on any colour.
cursorSgr :: String -> String
cursorSgr col = let c = cursorColor col in if strLen c == 0 then "7" else "7;" ++ c
-- The cursor to the list's first row.
listHome :: String
listHome = csi (showInt (topRow 0) ++ ";1H")
buildSettingsCmd :: String
buildSettingsCmd =
  "cfg=" ++ shQuote (configFile 0) ++ "; sf=" ++ shQuote (settingsFile 0)
  ++ "; sb=bottom; cu=square; cc=; if [ -r \"$cfg\" ]; then c=$(sed '/^[[:space:]]*--/d' \"$cfg\"); printf '%s\\n' \"$c\" | grep -qE '^[[:space:]]*statusbar[[:space:]]*=[[:space:]]*\"top\"' && sb=top; printf '%s\\n' \"$c\" | grep -qE '^[[:space:]]*cursor[[:space:]]*=[[:space:]]*\"round\"' && cu=round; cc=$(printf '%s\\n' \"$c\" | sed -n 's/^[[:space:]]*cursor_color[[:space:]]*=[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p' | tail -n 1); case \"$cc\" in \\#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]) r=$((0x$(printf %s \"$cc\"|cut -c2-3))); g=$((0x$(printf %s \"$cc\"|cut -c4-5))); b=$((0x$(printf %s \"$cc\"|cut -c6-7))); cc=\"38;2;$r;$g;$b\" ;; esac; fi; mkdir -p \"${sf%/*}\"; printf ':statusbar=%s:cursor=%s:cursorcolor=%s:' \"$sb\" \"$cu\" \"$cc\" > \"$sf.$$\" && mv \"$sf.$$\" \"$sf\"; true"
-- The icons-config string (`buildIcons` cache), read fork-free per frame and threaded as `icfg`. Unlike
-- `lsColors` there is no env to merge (LS_COLORS has no icons). EMPTY ⇒ icons OFF; a non-empty cache (a
-- leading ":" marker + any `{match,icon}` overrides) ⇒ icons ON, with built-in glyphs for the rest.
iconsOf :: Int -> String
iconsOf d = readFile (iconsFile 0)
-- Parse config.lua's `colors` table → ~/.cache/axfm/colors as an LS_COLORS fragment (`key=sgr:…`), at
-- startup. A `{ match = "K", color = "V" }` row: K is an LS_COLORS key (a type `di`/`ex`/`ln`/`or` or an
-- extension glob `*.ext`); V is a `#RRGGBB` hex colour (→ the truecolor SGR `38;2;R;G;B`, which foot and
-- any 24-bit terminal render as that exact colour) or a raw SGR string (passed through — 256-colour/
-- bold/etc.). Extraction is by FIELD NAME (`match`/`color`), so a keybinding row that merely CONTAINS
-- "color" in a value (e.g. action="!color-foo") yields no `match=` → is skipped. Always (re)creates the
-- file (empty when no config/no colours) so `lsColors`' read never misses. Atomic temp→mv.
buildColorsCmd :: String
buildColorsCmd =
  "cfg=" ++ shQuote (configFile 0) ++ "; cf=" ++ shQuote (colorsFile 0)
  ++ "; tmp=\"$cf.$$\"; mkdir -p \"${cf%/*}\"; : > \"$tmp\"; [ -r \"$cfg\" ] && sed '/^[[:space:]]*--/d' \"$cfg\" | while IFS= read -r line; do case \"$line\" in *color*=*) m=$(printf '%s\\n' \"$line\" | sed -n 's/.*match[[:space:]]*=[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p'); v=$(printf ' %s\\n' \"$line\" | sed -n 's/.*[^_[:alnum:]]color[[:space:]]*=[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p'); [ -n \"$m\" ] && [ -n \"$v\" ] || continue; case \"$v\" in \\#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]) r=$((0x$(printf %s \"$v\"|cut -c2-3))); g=$((0x$(printf %s \"$v\"|cut -c4-5))); b=$((0x$(printf %s \"$v\"|cut -c6-7))); v=\"38;2;$r;$g;$b\" ;; esac; printf '%s=%s:' \"$m\" \"$v\" >> \"$tmp\" ;; esac; done; mv \"$tmp\" \"$cf\"; true"
-- Parse config.lua ONCE at startup in a SINGLE fork: run the colours pass then the keymap pass in one
-- `sh -c` (colours FIRST — it never `exit`s; the keymap pass's no-config `exit 0` is harmless as the last
-- statement). Same two cache files as before, one fork instead of two. CACHED: a leading freshness guard
-- `exit 0`s when the caches exist and config.lua is byte-for-byte the copy the last parse read (or there
-- is neither) — so an unchanged config is NOT re-parsed on every launch, and any change (an edit, a
-- home-manager switch, removing the file) is.
-- Parse config.lua's `icons` table → ~/.cache/axfm/icons (`match=glyph:…`), the icon twin of
-- `buildColorsCmd`. A `{ match = "K", icon = "V" }` row: K is a `di`/`ln`/`or`/`ex` type key, an `*.ext`
-- glob, or a category `image/*`; V is the glyph (passed through raw — no hex conversion). Icons are ON by
-- DEFAULT: the cache is seeded with a single ":" (non-empty ⇒ `iconsOf` enables icons; the ":" also makes
-- the first real entry sit at a `:`-boundary for `lscVal`), and built-in glyphs fill anything unconfigured.
-- A top-level `icons = false` line DISABLES: the cache is left EMPTY ⇒ `rowCell` emits no glyph. Atomic.
buildIconsCmd :: String
buildIconsCmd =
  "cfg=" ++ shQuote (configFile 0) ++ "; icf=" ++ shQuote (iconsFile 0)
  ++ "; tmp=\"$icf.$$\"; mkdir -p \"${icf%/*}\"; : > \"$tmp\"; if [ -r \"$cfg\" ] && sed '/^[[:space:]]*--/d' \"$cfg\" | grep -qE 'icons[[:space:]]*=[[:space:]]*false'; then :; else printf ':' > \"$tmp\"; [ -r \"$cfg\" ] && sed '/^[[:space:]]*--/d' \"$cfg\" | while IFS= read -r line; do case \"$line\" in *icon*=*) m=$(printf '%s\\n' \"$line\" | sed -n 's/.*match[[:space:]]*=[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p'); v=$(printf '%s\\n' \"$line\" | sed -n 's/.*icon[[:space:]]*=[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p'); [ -n \"$m\" ] || continue; printf '%s=%s:' \"$m\" \"$v\" >> \"$tmp\" ;; esac; done; sed '/^[[:space:]]*--/d' \"$cfg\" | while IFS= read -r line; do case \"$line\" in *icon_color*=*) m=$(printf '%s\\n' \"$line\" | sed -n 's/.*match[[:space:]]*=[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p'); v=$(printf '%s\\n' \"$line\" | sed -n 's/.*icon_color[[:space:]]*=[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p'); [ -n \"$m\" ] && [ -n \"$v\" ] || continue; case \"$v\" in \\#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]) r=$((0x$(printf %s \"$v\"|cut -c2-3))); g=$((0x$(printf %s \"$v\"|cut -c4-5))); b=$((0x$(printf %s \"$v\"|cut -c6-7))); v=\"38;2;$r;$g;$b\" ;; esac; printf 'ic.%s=%s:' \"$m\" \"$v\" >> \"$tmp\" ;; esac; done; fi; mv \"$tmp\" \"$icf\"; true"
buildConfig :: Int -> Int
buildConfig d = runStatus (strAppend buildConfigGuard (strAppend buildColorsCmd (strAppend "; " (strAppend buildIconsCmd (strAppend "; " (strAppend buildSettingsCmd (strAppend "; " (strAppend buildPreviewsCmd (strAppend "; " (strAppend buildSnapshotCmd (strAppend "; " buildKeymapCmd)))))))))))
-- After a parse, keep a copy of the config it read (none without a config): the guard compares the
-- config's CONTENTS with it, not dates. Written with `cat` (not `cp`, which keeps a store file's
-- read-only mode: the next `mv` onto it then asked on the terminal) and replaced with `mv -f` — a home-manager config is a link into /nix/store, whose
-- files are all dated 1970, so "newer than the cache" never fired and edits were never read.
buildSnapshotCmd :: String
buildSnapshotCmd =
  "if [ -r \"$cg\" ]; then cat \"$cg\" > \"$cs.$$\" && mv -f \"$cs.$$\" \"$cs\"; else rm -f \"$cs\"; fi"
-- Parse config.lua's preview rules → ~/.cache/axfm/previews, one `match<TAB>action` line per rule, in
-- the config's order. A rule is a line with `match = "…"` and `action = "…"` and no `key =` field
-- (a key binding), so `local previews = { … }` rows and a bare `preview = { … }` line both count.
buildPreviewsCmd :: String
buildPreviewsCmd =
  "cfg=" ++ shQuote (configFile 0) ++ "; pf=" ++ shQuote (previewsFile 0)
  ++ "; tmp=\"$pf.$$\"; mkdir -p \"${pf%/*}\"; : > \"$tmp\"; [ -r \"$cfg\" ] && sed '/^[[:space:]]*--/d' \"$cfg\" | while IFS= read -r line; do case \"$line\" in *match*=*action*=*|*action*=*match*=*) printf '%s\\n' \"$line\" | grep -qE '[{,][[:space:]]*key[[:space:]]*=' && continue; m=$(printf '%s\\n' \"$line\" | sed -n 's/.*match[[:space:]]*=[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p'); a=$(printf '%s\\n' \"$line\" | sed -n 's/.*action[[:space:]]*=[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p'); [ -n \"$m\" ] && [ -n \"$a\" ] && printf '%s\\t%s\\n' \"$m\" \"$a\" >> \"$tmp\" ;; esac; done; mv \"$tmp\" \"$pf\"; true"
buildConfigGuard :: String
buildConfigGuard =
  "km=" ++ shQuote (keymapFile 0) ++ "; cf=" ++ shQuote (colorsFile 0) ++ "; ic=" ++ shQuote (iconsFile 0) ++ "; sb=" ++ shQuote (settingsFile 0) ++ "; pv=" ++ shQuote (previewsFile 0) ++ "; cg=" ++ shQuote (configFile 0)
  ++ "; cs=" ++ shQuote (strAppend (envOr "HOME" ".") "/.cache/axfm/config.lua.read")
  ++ "; [ -f \"$km\" ] && [ -f \"$cf\" ] && [ -f \"$ic\" ] && [ -f \"$sb\" ] && [ -f \"$pv\" ] && { if [ -e \"$cg\" ]; then cmp -s \"$cg\" \"$cs\"; else [ ! -e \"$cs\" ]; fi; } && exit 0; "

-- The CANONICAL (default) key for an action name — the single source of truth for action→key, used
-- both to resolve a remap and (implicitly) documenting every bindable action. "" = unknown action.
actionKey :: String -> String
actionKey a =
  if a == "down" then "j" else if a == "up" then "k"
  else if a == "top" then "g" else if a == "bottom" then "G"
  else if a == "open" then "l" else if a == "parent" then "h"
  else if a == "toggleHidden" then "." else if a == "refresh" then "e"
  else if a == "home" then "~" else if a == "prev" then "-"
  else if a == "doGoDir" then ":" else if a == "doSearch" then "/"
  else if a == "searchNext" then ";" else if a == "searchPrev" then ","
  else if a == "doMkdir" then "n" else if a == "doMkfile" then "f"
  else if a == "doRename" then "r" else if a == "doAttr" then "x"
  else if a == "doChmod" then "X" else if a == "doBulk" then "R"
  else if a == "markCopy" then "y" else if a == "markMove" then "m"
  else if a == "markLink" then "s" else if a == "sendToTrash" then "d"
  else if a == "markAllCopy" then "Y" else if a == "markAllMove" then "M"
  else if a == "markAllLink" then "S" else if a == "sendAllToTrash" then "D"
  else if a == "toggleSelect" then " "
  -- the names these had before d and D trashed at once (a config written for them still works)
  else if a == "markTrash" then "d" else if a == "markAllTrash" then "D"
  else if a == "clearMarks" then "c" else if a == "doPaste" then "p"
  else if a == "doShell" then "!" else if a == "doSort" then "o"
  else if a == "doFilter" then "F" else if a == "doRestore" then "u"
  else if a == "doCopyPath" then "P" else if a == "doDiskUsage" then "i"
  else if a == "doSetMark" then "b" else if a == "doJumpMark" then "B"
  else if a == "doTabNew" then "t" else if a == "doTabClose" then "T"
  else if a == "doTabNext" then "]" else if a == "doTabPrev" then "["
  else if a == "doHelp" then "?" else if a == "quit" then "q"
  else if a == "scrollDown" then "J" else if a == "scrollUp" then "K"
  else ""

-- Split a `key<TAB>action` keymap line on the tab (byte 9).
tabIdx :: String -> Int
tabIdx s = tabScan s 0
tabScan :: String -> Int -> Int
tabScan s i = if i >= strLen s then (-1) else if charAt i s == '\t' then i else tabScan s (i + 1)
kmKey :: String -> String
kmKey line = let i = tabIdx line in if i < 0 then dup line else substr 0 i line
kmVal :: String -> String
kmVal line = let i = tabIdx line in if i < 0 then "" else substr (i + 1) (strLen line - i - 1) line
-- The action bound to physical key `k` in the keymap text, or "" if unbound.
lookupAction :: String -> String -> String
lookupAction content k = laGo (lines content) k
laGo :: List String -> String -> String
laGo xs k = case xs of
  Nil -> ""
  Cons y ys -> if kmKey y == k then kmVal y else laGo ys k
-- MULTI-KEY SEQUENCES: a binding key may be more than one character (`{ key = "gh", action = "home" }`
-- makes `g` a LEADER — press g then h → home, ranger-style). Does `acc` PROPERLY begin some binding
-- (a longer key starts with it)? Then more keys are needed to complete a sequence.
isProperPrefix :: String -> String -> Bool
isProperPrefix km acc = ippGo (lines km) acc
ippGo :: List String -> String -> Bool
ippGo xs acc = any (\y -> seqStarts (kmKey y) acc) xs
-- `b` is a binding longer than `acc` that begins with `acc` (so `acc` can still grow into `b`).
seqStarts :: String -> String -> Bool
seqStarts b acc = (strLen b > strLen acc) && hasPrefix acc b

-- Grow the pressed key by reading follow-on keys while it is a proper prefix of some binding; stop at
-- the first complete-or-dead-end (or at EOF / no key). Returns the full typed sequence.
resolveSeq :: String -> String -> String
resolveSeq km acc = if isProperPrefix km acc then seqNext km acc (readKey 0) else acc
seqNext :: String -> String -> String -> String
seqNext km acc k = if strLen k == 0 then acc else resolveSeq km (strAppend acc k)

-- The CANONICAL dispatch key for a pressed key: read any follow-on keys, look the whole sequence up,
-- and map a bound action to its default key. "" means "no-op" (an unknown multi-key chord); an
-- unconfigured single key passes through unchanged (default behaviour); a remap to an unknown action
-- name also passes through. readFile of the keymap is a builtin (no fork) — once per keypress.
seqKey :: String -> String
seqKey key =
  let km = readFile (keymapFile 0) in
  if strLen km == 0 then dup key          -- no config → skip all resolve work (the common case)
  else seqResolve km (resolveSeq km key)
seqResolve :: String -> String -> String
seqResolve km s =
  let a = lookupAction km s in
  if strLen a == 0 then (if strLen s == 1 then dup s else "")
  else if hasInfix "\t" a then dup a                 -- a multi-action list (tab-joined items): carry through
  else if hasPrefix "!" a then dup a                 -- a shell-command action (`!cmd`/`!!cmd`): carry through
  else if hasPrefix "cd " a then dup a               -- a `cd <path>` navigate action: carry it through
  else actionPick s (actionKey a)
-- A bound action → its canonical key `kc` (actionKey), or the raw sequence back for an unknown action
-- name. `kc` is a PARAM (not an inline `let`) so this is the `dupOrAcc`-shaped mixed return the drop
-- verifier accepts — an inline `let kc = actionKey a in …` trips AX0910 (literal-vs-dup imbalance).
actionPick :: String -> String -> String
actionPick s kc = if strLen kc == 0 then dup s else kc

-- Replace every `%s` in a shell-command action with `rep` (the quoted selected-file reference). `rep`
-- is passed as the literal `"$f"`, so it is drop-trivial even when the command has several `%s`.
substPct :: String -> String -> String
substPct cmd rep = spGo cmd rep 0
isPctS :: String -> Int -> Bool
isPctS cmd i = (i + 1 < strLen cmd) && (charAt i cmd == '%') && (charAt (i + 1) cmd == 's')
spGo :: String -> String -> Int -> String
spGo cmd rep i = strConcat (spGoParts cmd rep i)
spGoParts :: String -> String -> Int -> List String
spGoParts cmd rep i =
  if i >= strLen cmd then Nil
  else if isPctS cmd i then Cons (dup rep) (spGoParts cmd rep (i + 2))
  else Cons (substr i 1 cmd) (spGoParts cmd rep (i + 1))

------------------------------------------------------------------- the event loop + dispatch

-- State: cwd, cursor index, marked (newline-joined paths), pending program, hidden flag, rows,
-- plus a CACHED frame context — `cols` (terminal width) and `raw` (the `ls` output). Navigation
-- (j/k/g/G/mark/search) reuses the cache so a move spawns NO `ls`/`stty` (Yazi-like); only a
-- transition that changes the directory CONTENTS goes through `reloop`, which re-captures both.
-- `main` and every such transition enter via `reloop` (6 args); the worker `loop` has 8.
-- The DEFAULT (name) sort takes the native path: one `readDirTyped` syscall builds both `raw` and the
-- stamped `types` in pure Axión — no `ls` fork, no per-entry `stat` classify loop (the old startup cost).
-- Size/mtime sort (a non-empty `sort` file) still needs `ls -S`/`-t`, so it keeps the shell path.
reloop :: String -> Int -> String -> String -> Int -> Int -> IO ()
reloop cwd sel marked prog hidden rows = do
  syncTab cwd
  reloopDispatch cwd sel marked prog hidden rows (trim (readFile (sortFile 0)))
reloopDispatch :: String -> Int -> String -> String -> Int -> Int -> String -> IO ()
reloopDispatch cwd sel marked prog hidden rows sortf =
  if strLen sortf == 0 then reloopNative cwd sel marked prog hidden rows
                       else reloopShell cwd sel marked prog hidden rows
reloopNative :: String -> Int -> String -> String -> Int -> Int -> IO ()
reloopNative cwd sel marked prog hidden rows = do
  lst <- readDirListing cwd hidden (trim (readFile (filterFile 0)))
  writeFile (typesFile 0) (strAppend cwd (strAppend "\n" (listCodes lst)))
  loop cwd sel marked prog hidden rows (termCols 0) (listRaw lst)
reloopShell :: String -> Int -> String -> String -> Int -> Int -> IO ()
reloopShell cwd sel marked prog hidden rows = do
  classifyNow cwd hidden
  loop cwd sel marked prog hidden rows (termCols 0) (runCapture (lsCmd cwd hidden))
-- Entry metadata (perms/size/mtime for the status bar) is NOT stat'd here — that would scan the whole
-- directory (fatal in /nix/store). It is captured per-SETTLE for just the visible window (`settleMeta`).
-- Like `reloop`, but after listing `cwd` it places the cursor on the entry named `child`
-- (slash-stripped exact match) instead of the top — so going UP to a parent re-selects the
-- directory you just came out of (`ranger`/`yazi`-style), not entry 0. Falls back to 0 if the
-- child is absent (e.g. came out of a hidden dir with hidden display off).
reloopInto :: String -> String -> String -> String -> Int -> Int -> IO ()
reloopInto cwd child marked prog hidden rows = do
  syncTab cwd
  reloopIntoDispatch cwd child marked prog hidden rows (trim (readFile (sortFile 0)))
reloopIntoDispatch :: String -> String -> String -> String -> Int -> Int -> String -> IO ()
reloopIntoDispatch cwd child marked prog hidden rows sortf =
  if strLen sortf == 0 then reloopIntoNative cwd child marked prog hidden rows
                       else reloopIntoShell cwd child marked prog hidden rows
reloopIntoNative :: String -> String -> String -> String -> Int -> Int -> IO ()
reloopIntoNative cwd child marked prog hidden rows = do
  lst <- readDirListing cwd hidden (trim (readFile (filterFile 0)))
  writeFile (typesFile 0) (strAppend cwd (strAppend "\n" (listCodes lst)))
  loopSel cwd child marked prog hidden rows (listRaw lst)
reloopIntoShell :: String -> String -> String -> String -> Int -> Int -> IO ()
reloopIntoShell cwd child marked prog hidden rows = do
  classifyNow cwd hidden
  loopSel cwd child marked prog hidden rows (runCapture (lsCmd cwd hidden))
-- Resolve `child` to its index in the freshly-captured `raw` and enter `loop` there. `raw` is
-- reused for both the index lookup and the frame cache (one `ls`, no re-list).
loopSel :: String -> String -> String -> String -> Int -> Int -> String -> IO ()
loopSel cwd child marked prog hidden rows raw =
  loop cwd (indexOfName (lines raw) child 0 0) marked prog hidden rows (termCols 0) raw
-- First index whose entry name (slash-stripped) EXACTLY equals `target`, else `dflt`. Exact
-- (not infix like search's `matchIndex`) so "Downloads" can't land on "Downloads (old)".
indexOfName :: List String -> String -> Int -> Int -> Int
indexOfName xs target i dflt = case xs of
  Nil -> dflt
  Cons y ys -> if strCmp (stripSlash y) target == 0 then i else indexOfName ys target (i + 1) dflt
-- One `ls` fork per refresh now also classifies types (freshLsAndTypes); pure `lines` re-derives entries.
-- `loop` renders at preview-scroll offset 0; `loopAt` carries a non-zero offset for J/K. Any key
-- other than J/K resets the scroll (it goes through `step`, whose branches re-enter via `loop` = 0).
loop :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> IO ()
loop cwd sel marked prog hidden rows cols raw =
  loopAt cwd sel marked prog hidden rows cols raw 0
loopAt :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> Int -> IO ()
-- FAST PATH: draw a FORK-FREE list frame (entries + cursor + minimal status, all from the cached `raw`
-- — no `selInfo`, no `visTypes`, no text `previewSeg`, no image), so moving the cursor costs zero
-- subprocesses (yazi-fast scrolling). The full frame (preview pane, LS_COLORS types, size/mtime/link
-- status, pixel overlay, prefetch) is deferred to `settledFull`, run only once the cursor SETTLES.
-- A multi-action binding (an action LIST / named function) queues items in `pendingFile`; drain the
-- next one FIRST (its own handler re-enters the loop) in BOTH tty/headless modes. Otherwise pick the
-- frame path: a tty gets the fork-free fast list + settle debounce; headless gets ONE full render
-- (so the gates see the preview/colours/status, and occurrence counts aren't doubled) + a blocking read.
loopAt cwd sel marked prog hidden rows cols raw poff =
  if strLen (readFile (pendingFile 0)) > 0
  then runItem cwd sel marked prog hidden rows cols raw (popItem 0)
  else frameWait cwd sel marked prog hidden rows cols raw poff
frameWait :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> Int -> IO ()
frameWait cwd sel marked prog hidden rows cols raw poff =
  if onTty 0
  then settleStart cwd sel marked prog hidden rows cols raw poff
  else fullWait cwd sel marked prog hidden rows cols raw poff

-- Settle debounce (~yazi's image_delay): draw the fast list, then wait up to `imageDelayMs` for the next
-- key. A key within the window (still moving — `readMainKeyTO` returns buffered keys instantly, so held
-- scroll never waits) → dispatch it, staying on the cheap list; a settle (no key) → the FULL frame
-- (preview/colours/info/image) + prefetch, then poll.
imageDelayMs :: Int
imageDelayMs = 40
settleStart :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> Int -> IO ()
settleStart cwd sel marked prog hidden rows cols raw poff = do
  _ <- hoverLeave (selPathOf cwd raw sel)
  putStr (listFrame cwd sel marked prog rows raw cols poff)
  settleKey cwd sel marked prog hidden rows cols raw poff (readMainKeyTO imageDelayMs)
settleKey :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> Int -> String -> IO ()
settleKey cwd sel marked prog hidden rows cols raw poff key =
  if strLen key == 0
  then settledFull cwd sel marked prog hidden rows cols raw poff
  else stepAt cwd sel marked prog hidden rows cols raw poff key
-- Settled (on a tty): the full frame + pixel overlay + background prefetch, then the resize poll.
settledFull :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> Int -> IO ()
settledFull cwd sel marked prog hidden rows cols raw poff = do
  settleMeta cwd sel rows raw
  info <- selInfo (selPathOf cwd raw sel)
  putStr (render cwd sel marked prog rows raw cols info poff hidden)
  _ <- hoverSync (selPathOf cwd raw sel) (infoMime info)
  pixThen cwd sel marked prog hidden rows cols raw poff (infoMime info)
    (previewImage 1 cwd sel rows raw cols (infoMime info))
-- After the full frame: `st` is previewImage's answer (its decode, if any, already started), then the
-- background prefetch of the neighbours, then the key wait — `pixWait` while the pixels are pending.
pixThen :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> Int -> String -> Int -> IO ()
pixThen cwd sel marked prog hidden rows cols raw poff mime st = do
  prefetch cwd sel rows raw cols
  pixWaitOr cwd sel marked prog hidden rows cols raw poff mime st 0
-- Pending pixels (3): wait for a key in 30 ms slices, looking for the decoded picture after each, and
-- draw it as soon as it is there (yazi-like: the list never waits for a decode). A key dispatches at
-- once, as usual — the decode goes on in the background and warms the cache for a later visit.
-- Gives up drawing after 300 slices (~9 s, a stuck decoder) and falls back to the plain wait.
pixWaitOr :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> Int -> String -> Int -> Int -> IO ()
pixWaitOr cwd sel marked prog hidden rows cols raw poff mime st n =
  if st == 3 && n < 300
  then pixWaitKey cwd sel marked prog hidden rows cols raw poff mime n (readMainKeyTO 30)
  else pollKey cwd sel marked prog hidden rows cols raw poff
-- No key: a closed terminal quits and a resize redraws, as in resizeCheck (`resized` clears its flag,
-- so it is acted on here); otherwise look again.
pixWaitKey :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> Int -> String -> Int -> String -> IO ()
pixWaitKey cwd sel marked prog hidden rows cols raw poff mime n key =
  if strLen key > 0 then stepAt cwd sel marked prog hidden rows cols raw poff key
  else if stdinClosed 0 == 1 then quit cwd
  else if resized 0 == 1 then reloop cwd (clampSel sel (countLines raw)) marked prog hidden (termRows 0)
  else pixWaitOr cwd sel marked prog hidden rows cols raw poff mime
    (previewImage 0 cwd sel rows raw cols mime) (n + 1)
-- Off a tty (headless gates): the full frame (no image — gated off), then the blocking read so EOF quits.
fullWait :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> Int -> IO ()
fullWait cwd sel marked prog hidden rows cols raw poff = do
  settleMeta cwd sel rows raw
  info <- selInfo (selPathOf cwd raw sel)
  putStr (render cwd sel marked prog rows raw cols info poff hidden)
  _ <- hoverSync (selPathOf cwd raw sel) (infoMime info)
  prefetch cwd sel rows raw cols
  stepAt cwd sel marked prog hidden rows cols raw poff (readMainKey 0)
-- TTY poll: a real key dispatches at once; a timeout tick ("") falls to the resize check. Recurses
-- here on no-resize so `onTty` is forked once per frame, not once per tick.
pollKey :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> Int -> IO ()
pollKey cwd sel marked prog hidden rows cols raw poff =
  dispatchWait cwd sel marked prog hidden rows cols raw poff (readMainKeyTO 500)
dispatchWait :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> Int -> String -> IO ()
dispatchWait cwd sel marked prog hidden rows cols raw poff key =
  if strLen key == 0
  then resizeCheck cwd sel marked prog hidden rows cols raw poff
  else stepAt cwd sel marked prog hidden rows cols raw poff key
-- Woken with no key: a SIGWINCH (terminal resize) sets the `resized` flag — then re-list + redraw at the
-- new size (same as `e`); otherwise it was a plain poll timeout, so keep waiting. Because the resize
-- RAISES SIGWINCH (which interrupts the key-wait immediately, see axion-rt `install_winch`), the redraw is
-- INSTANT — and idle ticks cost nothing (just the cheap flag read, no `stty` probe unless actually resized).
-- If the terminal is GONE (closed window whose SIGHUP did not reach us, stdin ended), no key will ever
-- come: quit as `q` does instead of idling on as an orphan.
resizeCheck :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> Int -> IO ()
resizeCheck cwd sel marked prog hidden rows cols raw poff =
  if stdinClosed 0 == 1 then quit cwd
  else if resized 0 == 0
  then pollKey cwd sel marked prog hidden rows cols raw poff
  else reloop cwd (clampSel sel (countLines raw)) marked prog hidden (termRows 0)

-- Intercept the preview-scroll keys J/K (re-render the SAME selection at a new offset, no re-list);
-- every other key resets scroll and falls through to the full dispatcher `step` unchanged.
stepAt :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> Int -> String -> IO ()
stepAt cwd sel marked prog hidden rows cols raw poff key =
  if key == ""
  then step cwd sel marked prog hidden rows cols raw key           -- EOF (empty read) → step quits
  else stepCanon cwd sel marked prog hidden rows cols raw poff (seqKey key)
-- Dispatch the CANONICAL key (after the config remap + any multi-key sequence): "" here = an unknown
-- chord (seqKey gave up) → just redraw; J/K scroll the preview; else fall through to the full `step`.
stepCanon :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> Int -> String -> IO ()
stepCanon cwd sel marked prog hidden rows cols raw poff key =
  if key == "" then loop cwd sel marked prog hidden rows cols raw
  else if hasInfix "\t" key                              -- a multi-action binding (tab-joined items)
    then doRunList cwd sel marked prog hidden rows cols raw key
  else if (strLen key > 2) && (charAt 0 key == '!') && (charAt 1 key == '!')  -- `!!cmd` = INTERACTIVE
    then doUserCmdTty cwd sel marked prog hidden rows raw (substr 2 (strLen key - 2) key)
  else if (strLen key > 1) && (charAt 0 key == '!')      -- a config `!cmd` binding (bare `!` = shell key)
    then doUserCmd cwd sel marked prog hidden rows cols raw (substr 1 (strLen key - 1) key)
  else if hasPrefix "cd " key                            -- a config `cd <path>` binding → navigate there
    then gotoDir cwd (substr 3 (strLen key - 3) key) sel marked prog hidden rows
  else if key == "J" then loopAt cwd sel marked prog hidden rows cols raw (scrollDown poff rows)
  else if key == "K" then loopAt cwd sel marked prog hidden rows cols raw (scrollUp poff rows)
  else step cwd sel marked prog hidden rows cols raw key

-- Navigation branches thread `cols raw` forward (no re-listing); directory-changing branches drop
-- the cache and re-enter via `reloop`. Counts/paths come from the cached `raw`, not a fresh `ls`.
step :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> String -> IO ()
step cwd sel marked prog hidden rows cols raw key = case key of
  "j" -> loop cwd (wrapSel (sel + 1) (countLines raw)) marked prog hidden rows cols raw
  "k" -> loop cwd (wrapSel (sel - 1) (countLines raw)) marked prog hidden rows cols raw
  "g" -> loop cwd 0 marked prog hidden rows cols raw
  "G" -> loop cwd (clampSel (countLines raw - 1) (countLines raw)) marked prog hidden rows cols raw
  "l" -> open cwd sel marked prog hidden rows raw
  "h" -> reloopInto (parentDir cwd) (baseName cwd) marked prog hidden rows
  "." -> reloopInto cwd (stripSlash (lineAt raw sel)) marked prog (if hidden == 1 then 0 else 1) rows
  "e" -> reloop cwd (clampSel sel (countLines raw)) marked prog hidden (termRows 0)
  "~" -> goHome marked prog hidden rows
  "-" -> goPrev marked prog hidden rows
  ":" -> doGoDir cwd sel marked prog hidden rows
  "/" -> doSearch cwd sel marked prog hidden rows cols raw
  "n" -> doMkdir cwd sel marked prog hidden rows
  "f" -> doMkfile cwd sel marked prog hidden rows
  "r" -> doRename cwd sel marked prog hidden rows raw
  "x" -> doAttr cwd sel marked prog hidden rows raw
  "X" -> doChmod cwd sel marked prog hidden rows raw
  " " -> if countLines raw == 0 then loop cwd sel marked prog hidden rows cols raw
         else loop cwd (clampSel (sel + 1) (countLines raw)) (markToggle marked (selPathOf cwd raw sel)) prog hidden rows cols raw
  "y" -> loop cwd sel (markFor marked prog (selPathOf cwd raw sel)) "cp -R" hidden rows cols raw
  "m" -> loop cwd sel (markFor marked prog (selPathOf cwd raw sel)) "mv" hidden rows cols raw
  "s" -> loop cwd sel (markFor marked prog (selPathOf cwd raw sel)) "ln -s" hidden rows cols raw
  "d" -> if countLines raw == 0 then loop cwd sel marked prog hidden rows cols raw
         else if markCount marked > 0
           then doTrash cwd sel marked prog hidden rows cols raw (dup marked) (trashPrompt (markCount marked))
           else doTrash cwd sel marked prog hidden rows cols raw (strAppend (selPathOf cwd raw sel) "\n")
                  (strAppend "trash " (strAppend (stripSlash (lineAt raw sel)) "? [Y/n] "))
  "Y" -> loop cwd sel (allPathsOf cwd raw) "cp -R" hidden rows cols raw
  "M" -> loop cwd sel (allPathsOf cwd raw) "mv" hidden rows cols raw
  "S" -> loop cwd sel (allPathsOf cwd raw) "ln -s" hidden rows cols raw
  "D" -> doTrash cwd sel marked prog hidden rows cols raw (allPathsOf cwd raw)
           (strAppend "trash ALL " (strAppend (showInt (countLines raw)) " item(s) in this directory? [Y/n] "))
  "c" -> loop cwd sel "" "" hidden rows cols raw
  "p" -> doPaste cwd sel marked prog hidden rows
  "R" -> doBulk cwd sel marked prog hidden rows
  "!" -> doShell cwd sel marked prog hidden rows
  "o" -> doSort cwd sel marked prog hidden rows
  "F" -> doFilter cwd sel marked prog hidden rows
  "u" -> doRestore cwd sel marked prog hidden rows
  "P" -> doCopyPath cwd sel marked prog hidden rows cols raw
  "i" -> doDiskUsage cwd sel marked prog hidden rows cols raw
  "b" -> doSetMark cwd sel marked prog hidden rows
  "B" -> doJumpMark cwd sel marked prog hidden rows
  "t" -> doTabNew cwd sel marked prog hidden rows
  "T" -> doTabClose cwd sel marked prog hidden rows
  "]" -> doTabNext cwd sel marked prog hidden rows
  "[" -> doTabPrev cwd sel marked prog hidden rows
  "?" -> doHelp cwd sel marked prog hidden rows
  ";" -> loop cwd (searchNext raw (readLastQ 0) sel) marked prog hidden rows cols raw
  "," -> loop cwd (searchPrev raw (readLastQ 0) sel) marked prog hidden rows cols raw
  "q" -> quit cwd
  "\x1b" -> quit cwd
  ""  -> quit cwd
  other -> if digitStart key
           then doTabGo cwd sel marked prog hidden rows key
           else favOrIgnore cwd sel marked prog hidden rows key

-- `i` disk usage: flash the recursive size of the SELECTED entry (one du fork), then redraw. On the
-- cached `raw`/`cols` (no re-list), so it returns to the exact same frame.
doDiskUsage :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> IO ()
doDiskUsage cwd sel marked prog hidden rows cols raw = do
  flashInfo (duOf (selPathOf cwd raw sel)) rows
  loop cwd sel marked prog hidden rows cols raw

-- A bare digit 1-9 selects a tab (yazi-style): `digitStart` gates the top-level dispatch onto `doTabGo`,
-- which jumps straight to that tab when it is open (and is a harmless no-op otherwise).
digitStart :: String -> Bool
digitStart k = (strLen k > 0) && (charAt 0 k >= '1') && (charAt 0 k <= '9')

-- Preview scroll (J/K): half a pane per press. Clamped at the top (0); NO bottom clamp — scrolling
-- past EOF shows blank rows and K scrolls back, which avoids a per-scroll `wc -l` fork on huge files.
scrollStep :: Int -> Int
scrollStep rows = let h = maxItems rows in if h > 2 then h / 2 else 1
scrollDown :: Int -> Int -> Int
scrollDown poff rows = poff + scrollStep rows
scrollUp :: Int -> Int -> Int
scrollUp poff rows = let p = poff - scrollStep rows in if p < 0 then 0 else p

clampSel :: Int -> Int -> Int
clampSel i n = if n == 0 then 0 else if i < 0 then 0 else if i >= n then n - 1 else i
-- Like clampSel but WRAPS: past the bottom → first, before the top → last (for j/k cursor movement).
wrapSel :: Int -> Int -> Int
wrapSel i n = if n == 0 then 0 else if i < 0 then n - 1 else if i >= n then 0 else i

-- `l`/Enter: descend into a directory, or open a file (text → $EDITOR, else xdg-open backgrounded).
open :: String -> Int -> String -> String -> Int -> Int -> String -> IO ()
open cwd sel marked prog hidden rows raw =
  if isDirPath (selPathOf cwd raw sel)
  then reloop (selPathOf cwd raw sel) 0 marked prog hidden rows
  else openFile cwd sel marked prog hidden rows raw

isDirPath :: String -> Bool
isDirPath p = runStatus (strAppend "test -d " (shQuote p)) == 0
-- Does `p` NOT exist (any type, symlinks followed)? `test -e` exits non-zero when absent.
pathMissing :: String -> Bool
pathMissing p = runStatus (strAppend "test -e " (shQuote p)) > 0
-- OK to write to `dest` (renaming from `src`)? Yes if it is the same path, or does not exist, or the
-- user confirms the overwrite. `||` short-circuits so the confirm is asked ONLY on a real collision.
okToClobber :: String -> String -> Int -> Bool
okToClobber dest src rows =
  (dest == src)
    || pathMissing dest
    || confirm (strAppend "overwrite " (strAppend (baseName dest) "? [y/N] ")) rows

isTextPath :: String -> Bool
isTextPath p = runStatus (strAppend "file -bL --mime-type " (strAppend (shQuote p)
                 " 2>/dev/null | grep -q '^text/\\|^inode/x-empty'")) == 0

-- The selected path/type come from the DISPLAYED `raw` (`selPathOf`), NOT a fresh `ls` — the display
-- (readDirTyped: dirs-first, case-insensitive) and `ls` can order differently, so re-listing here would
-- open the WRONG entry (the row under the cursor ≠ the same index in an `ls` listing).
openFile :: String -> Int -> String -> String -> Int -> Int -> String -> IO ()
openFile cwd sel marked prog hidden rows raw =
  if isTextPath (selPathOf cwd raw sel)
  then openText cwd sel marked prog hidden rows raw
  else openOther cwd sel marked prog hidden rows raw

openText :: String -> Int -> String -> String -> Int -> Int -> String -> IO ()
openText cwd sel marked prog hidden rows raw = do
  _ <- hoverStop 0
  putStr resetSeq
  runStatus (strAppend (editorCmd 0) (strAppend " " (shQuote (selPathOf cwd raw sel))))
  putStr setupSeq
  reloop cwd sel marked prog hidden rows

openOther :: String -> Int -> String -> String -> Int -> Int -> String -> IO ()
openOther cwd sel marked prog hidden rows raw = do
  runStatus (strAppend "nohup xdg-open " (strAppend (shQuote (selPathOf cwd raw sel)) " >/dev/null 2>&1 &"))
  reloop cwd sel marked prog hidden rows

-- $VISUAL or $EDITOR or vi.
editorCmd :: Int -> String
editorCmd d =
  let v = getEnv "VISUAL" in
  if strLen v > 0 then v
  else let e = getEnv "EDITOR" in if strLen e > 0 then e else "vi"

goHome :: String -> String -> Int -> Int -> IO ()
goHome marked prog hidden rows =
  reloop (envOr "HOME" ".") 0 marked prog hidden rows
goPrev :: String -> String -> Int -> Int -> IO ()
goPrev marked prog hidden rows =
  reloop (envOr "OLDPWD" ".") 0 marked prog hidden rows

-- getEnv, or a fresh default if unset/empty (never conditionally escapes the argument).
envOr :: String -> String -> String
envOr name dflt = let v = getEnv name in if strLen v > 0 then v else dup dflt

-- Favourites 1-9 → $FFF_FAV<n>; anything else ignored.
favOrIgnore :: String -> Int -> String -> String -> Int -> Int -> String -> IO ()
favOrIgnore cwd sel marked prog hidden rows key =
  let fav = getEnv (strAppend "FFF_FAV" key) in
  if (strLen key > 0) && (charAt 0 key >= '1') && (charAt 0 key <= '9') && (strLen fav > 0)
  then reloop fav 0 marked prog hidden rows
  else reloop cwd sel marked prog hidden rows

-- All entries of cwd as newline-joined full paths (for mark-all).
allPaths :: String -> Int -> String
allPaths cwd hidden = joinPaths cwd (entriesRaw cwd hidden)
-- Mark-all over an ALREADY-captured listing (no fresh `ls`) — the cached twin of allPaths.
allPathsOf :: String -> String -> String
allPathsOf cwd raw = joinPaths cwd (lines raw)
joinPaths :: String -> List String -> String
joinPaths cwd xs = strConcat (joinPathsParts cwd xs)
joinPathsParts :: String -> List String -> List String
joinPathsParts cwd xs = map (\y -> strAppend (cwd </> stripSlash y) "\n") xs

------------------------------------------------------------------- operations

-- `n` mkdir, `f` mkfile, `r` rename, `:` go-dir — each prompts via cmdLine, then acts + refreshes.
doMkdir :: String -> Int -> String -> String -> Int -> Int -> IO ()
doMkdir cwd sel marked prog hidden rows = do
  nm <- cmdLine "mkdir: " rows cwd
  code <- (if strLen nm > 0 then makeDir (cwd </> nm) else 0)
  okOr code "mkdir failed" rows
  reloop cwd (clampSel sel (nEntries cwd hidden + 1)) marked prog hidden rows

doMkfile :: String -> Int -> String -> String -> Int -> Int -> IO ()
doMkfile cwd sel marked prog hidden rows = do
  nm <- cmdLine "mkfile: " rows cwd
  code <- (if strLen nm > 0 then writeFile (cwd </> nm) "" else 0)
  okOr code "mkfile failed" rows
  reloop cwd (clampSel sel (nEntries cwd hidden + 1)) marked prog hidden rows

-- `r` renames the entry under the cursor: the line starts with its current name to edit. With
-- entries selected (space) and no operation chosen, it renames them in $EDITOR instead (doBulk).
doRename :: String -> Int -> String -> String -> Int -> Int -> String -> IO ()
doRename cwd sel marked prog hidden rows raw =
  if markCount marked > 0 && strLen prog == 0 then doBulk cwd sel marked prog hidden rows
  else doRenameOne cwd sel marked prog hidden rows raw
doRenameOne :: String -> Int -> String -> String -> Int -> Int -> String -> IO ()
doRenameOne cwd sel marked prog hidden rows raw = do
  nm <- cmdLineInit "rename: " rows cwd (stripSlash (lineAt raw sel))
  code <- renameMaybe cwd raw sel nm rows
  okOr code "rename failed" rows
  reloop cwd sel marked prog hidden rows
-- Rename unless the name is empty or the target exists and the user declines to overwrite it.
-- Returns the renameFile exit (0 when skipped/declined) for doRename's failure flash.
renameMaybe :: String -> String -> Int -> String -> Int -> Int
renameMaybe cwd raw sel nm rows =
  if strLen nm == 0 then 0
  else if okToClobber (cwd </> nm) (selPathOf cwd raw sel) rows
       then renameFile (selPathOf cwd raw sel) (cwd </> nm)
       else 0

doGoDir :: String -> Int -> String -> String -> Int -> Int -> IO ()
doGoDir cwd sel marked prog hidden rows = do
  nm <- cmdLine "go to dir: " rows cwd
  gotoDir cwd nm sel marked prog hidden rows
-- `:` go-to-dir, path-aware like `h`: expand a leading ~ (or ~/…) to $HOME, resolve a RELATIVE name
-- against the dir being browsed (not fff's process cwd), leave an absolute path as-is, then
-- canonicalise with `absPath` (so `..`/symlinks collapse and the new cwd can itself be ascended).
gotoDir :: String -> String -> Int -> String -> String -> Int -> Int -> IO ()
gotoDir cwd nm sel marked prog hidden rows =
  if strLen nm == 0
  then reloop cwd sel marked prog hidden rows
  else gotoTo cwd sel marked prog hidden rows (absPath (expandDir cwd nm))
-- cd to `dest` if it's a directory, else stay. `dup dest` in the then-arm keeps `dest` borrow-only
-- (no conditional move — the idiom the old gotoDir used with `nm`).
gotoTo :: String -> Int -> String -> String -> Int -> Int -> String -> IO ()
gotoTo cwd sel marked prog hidden rows dest =
  if isDirPath dest
  then reloop (dup dest) 0 marked prog hidden rows
  else reloop cwd sel marked prog hidden rows
-- The raw path to resolve: ~ / ~/… → $HOME[…]; /… → absolute as typed; anything else → relative to
-- the browse dir `cwd`. All three arms return a fresh owned String in tail position.
expandDir :: String -> String -> String
expandDir cwd nm =
  if (nm == "~") || hasPrefix "~/" nm then tildeExpand nm
  else if hasPrefix "/" nm then dup nm
  else cwd </> nm
tildeExpand :: String -> String
tildeExpand nm = strAppend (envOr "HOME" ".") (substr 1 (strLen nm - 1) nm)

-- `/` search: prompt for a substring, jump the cursor to the first matching entry (live redraw of
-- the prompt happens in cmdLine; the match is applied on submit). The query is remembered in
-- ~/.cache/axfm/lastq so `;`/`,` can cycle through the other matches.
-- `/` INCREMENTAL search: as each key is typed, jump the cursor to the first entry containing the
-- query so far and redraw the WHOLE frame live (cursor + text preview), with `/query` on the bottom
-- row. Enter confirms at the match (remembered in lastq for `;`/`,`); Esc cancels to the original
-- selection. Operates on the cached `raw` — no re-listing per keystroke. The image overlay is NOT
-- drawn while typing (render's clear wipes any prior image); it returns when the normal loop resumes.
doSearch :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> IO ()
doSearch cwd sel marked prog hidden rows cols raw =
  searchLoop cwd sel marked prog hidden rows cols raw sel ""
searchLoop :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> Int -> String -> IO ()
searchLoop cwd sel marked prog hidden rows cols raw osel acc =
  let msel = searchSel (lines raw) acc osel in do
    info <- selInfo (selPathOf cwd raw msel)
    putStr (render cwd msel marked prog rows raw cols info 0 hidden)
    putStr (searchPrompt rows acc)
    searchKey cwd sel marked prog hidden rows cols raw osel acc (readKey 0)
-- First entry containing `acc`, or `dflt` when the query is empty / nothing matches.
searchSel :: List String -> String -> Int -> Int
searchSel xs acc dflt = if strLen acc == 0 then dflt else matchIndex xs acc 0 dflt
-- The "/query" line at the bottom row, cursor shown (mirrors cmdGo's prompt draw).
searchPrompt :: Int -> String -> String
searchPrompt rows acc =
  strAppend (csi (strAppend (showInt rows) ";1H"))
    (strAppend (csi "?25h") (strAppend (csi "K") (strAppend "/" acc)))
searchKey :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> Int -> String -> String -> IO ()
searchKey cwd sel marked prog hidden rows cols raw osel acc k =
  if k == "" then endSearch cwd marked prog hidden rows cols raw acc (searchSel (lines raw) acc osel)
  else if (charAt 0 k == '\r') || (charAt 0 k == '\n') then endSearch cwd marked prog hidden rows cols raw acc (searchSel (lines raw) acc osel)
  else if charAt 0 k == '\e' then loop cwd osel marked prog hidden rows cols raw            -- Esc: cancel to original
  else if (charAt 0 k == '\x7f') || (charAt 0 k == '\x08') then searchLoop cwd sel marked prog hidden rows cols raw osel (dropLast acc)
  else searchLoop cwd sel marked prog hidden rows cols raw osel (strAppend acc k)
-- Confirm: remember the query for `;`/`,`, resume the normal loop at the matched entry (cached raw).
endSearch :: String -> String -> String -> Int -> Int -> Int -> String -> String -> Int -> IO ()
endSearch cwd marked prog hidden rows cols raw acc msel = do
  writeFile (lastqFile 0) (strAppend acc "\n")
  loop cwd msel marked prog hidden rows cols raw
-- index of the first entry containing `q` (fallback to `dflt`).
matchIndex :: List String -> String -> Int -> Int -> Int
matchIndex xs q i dflt = case xs of
  Nil -> dflt
  Cons y ys -> if hasInfix q y then i else matchIndex ys q (i + 1) dflt

------------------------------------------------------------------- sort / filter / search-cycle state

-- Small persisted-state files under ~/.cache/axfm (same idiom as the cell-size cache — avoids
-- threading sort/filter/last-query through every loop/reloop/do* signature).
sortFile :: Int -> String
sortFile d = strAppend (envOr "HOME" ".") "/.cache/axfm/sort"
filterFile :: Int -> String
filterFile d = strAppend (envOr "HOME" ".") "/.cache/axfm/filter"
lastqFile :: Int -> String
lastqFile d = strAppend (envOr "HOME" ".") "/.cache/axfm/lastq"
readFileTrim :: String -> String
readFileTrim path = trim (runCapture (strAppend "cat " (strAppend (shQuote path) " 2>/dev/null")))
readLastQ :: Int -> String
readLastQ d = readFileTrim (lastqFile 0)

------------------------------------------------------------------- runtime bookmarks (`\`` set, `'` jump)

-- Named directory bookmarks persisted to ~/.cache/axfm/bookmarks as `<letter>\t<path>` lines — the
-- runtime complement to the static env favourites (FFF_FAV1-9). All parsing stays in the shell (a
-- while-read over the file) so Axión never juggles the owned key/path split (no leak surface).
bookmarkFile :: Int -> String
bookmarkFile d = strAppend (envOr "HOME" ".") "/.cache/axfm/bookmarks"
-- Set bookmark `letter` → `cwd`: rewrite the file without any prior line for `letter`, then append
-- the new mapping (atomic via a temp + mv). `letter`/`cwd` are shQuoted; the key compare is literal.
markSetCmd :: String -> String -> String
markSetCmd letter cwd =
  strAppend "L=" (strAppend (shQuote letter) (strAppend "; P=" (strAppend (shQuote cwd)
    (strAppend "; f=" (strAppend (shQuote (bookmarkFile 0))
      "; mkdir -p \"${f%/*}\"; t=$(printf '\\t'); tmp=\"$f.$$\"; : > \"$tmp\"; [ -f \"$f\" ] && while IFS=\"$t\" read -r k v; do [ \"$k\" = \"$L\" ] || printf '%s\\t%s\\n' \"$k\" \"$v\"; done < \"$f\" >> \"$tmp\"; printf '%s\\t%s\\n' \"$L\" \"$P\" >> \"$tmp\" && mv \"$tmp\" \"$f\"")))))
markSet :: String -> String -> Int
markSet letter cwd = if strLen letter == 0 then 0 else runStatus (markSetCmd letter cwd)
-- The path bookmarked under `letter`, or "" (empty letter, or no such mark) — the whole lookup is one
-- shell while-read, so the result is a single fresh String (no conditional owned-value move).
markPath :: String -> String
markPath letter =
  if strLen letter == 0 then ""
  else trim (runCapture (strAppend "L=" (strAppend (shQuote letter)
    (strAppend "; f=" (strAppend (shQuote (bookmarkFile 0))
      "; t=$(printf '\\t'); [ -f \"$f\" ] && while IFS=\"$t\" read -r k v; do [ \"$k\" = \"$L\" ] && { printf '%s' \"$v\"; break; }; done < \"$f\"")))))

-- `b` set: prompt, then read ONE key (no Enter) as the mark letter and store cwd under it. An empty
-- key (Esc / EOF) cancels (markSet is a no-op on "").
doSetMark :: String -> Int -> String -> String -> Int -> Int -> IO ()
doSetMark cwd sel marked prog hidden rows = do
  k <- confirmKey "set mark (letter): " rows
  code <- markSet k cwd
  okOr code "set mark failed" rows
  reloop cwd sel marked prog hidden rows
-- `B` jump: prompt, then read ONE key (no Enter) and cd straight to that bookmark — `confirmKey`
-- draws the prompt and returns a single keypress. gotoTo no-ops safely on "" / a non-dir (stale mark
-- or Esc), so a wrong key just stays put.
doJumpMark :: String -> Int -> String -> String -> Int -> Int -> IO ()
doJumpMark cwd sel marked prog hidden rows = do
  k <- confirmKey "jump to mark: " rows
  gotoTo cwd sel marked prog hidden rows (absPath (markPath k))

------------------------------------------------------------------- tabs (`t` new · `T` close · `]`/`[` switch)

-- Multiple working directories, one active at a time — stored OUTSIDE the linear event-loop state (so
-- no extra param threads through every dispatch arm): ~/.cache/axfm/tabs holds the tab cwds one-per-
-- line, ~/.cache/axfm/tabi the 0-based active index. `reloop` (the one choke point for a directory
-- change) rewrites the active tab's line to the new cwd, so a tab always remembers where it was; the
-- tab BAR is folded into the per-frame `selInfo` fork (no new per-frame subprocess). All list surgery
-- stays in POSIX shell — Axión only triggers it and reads back the cwd to cd into.
tabsFile :: Int -> String
tabsFile d = strAppend (envOr "HOME" ".") "/.cache/axfm/tabs"
tabiFile :: Int -> String
tabiFile d = strAppend (envOr "HOME" ".") "/.cache/axfm/tabi"

-- Rewrite the ACTIVE tab's line to `cwd` (creating the file with a single tab when absent). Called
-- by reloop on every directory change — idempotent on a same-dir refresh (resize / post-op redraw).
syncTabCmd :: String -> String
syncTabCmd cwd =
  "P=" ++ shQuote cwd ++ "; f=" ++ shQuote (tabsFile 0) ++ "; i=" ++ shQuote (tabiFile 0)
  ++ "; mkdir -p \"${f%/*}\"; ai=0; [ -r \"$i\" ] && read ai < \"$i\" 2>/dev/null; [ -z \"$ai\" ] && ai=0; "
  ++ "if [ ! -s \"$f\" ]; then printf '%s\\n' \"$P\" > \"$f\"; printf 0 > \"$i\"; else "
  ++ "tmp=\"$f.$$\"; n=0; while IFS= read -r d; do if [ \"$n\" = \"$ai\" ]; then printf '%s\\n' \"$P\"; else printf '%s\\n' \"$d\"; fi; n=$((n+1)); done < \"$f\" > \"$tmp\"; "
  ++ "mv \"$tmp\" \"$f\"; fi"
syncTab :: String -> Int
syncTab cwd = runStatus (syncTabCmd cwd)

-- `t` new tab: duplicate the current dir as a fresh tab and make it active (reloop stays in cwd).
tabNewCmd :: String -> String
tabNewCmd cwd =
  "P=" ++ shQuote cwd ++ "; f=" ++ shQuote (tabsFile 0) ++ "; i=" ++ shQuote (tabiFile 0)
  ++ "; mkdir -p \"${f%/*}\"; [ -s \"$f\" ] || printf '%s\\n' \"$P\" > \"$f\"; "
  ++ "printf '%s\\n' \"$P\" >> \"$f\"; n=$(grep -c '' \"$f\"); printf '%s' \"$((n-1))\" > \"$i\""
doTabNew :: String -> Int -> String -> String -> Int -> Int -> IO ()
doTabNew cwd sel marked prog hidden rows = do
  runStatus (tabNewCmd cwd)
  reloop cwd sel marked prog hidden rows

-- `T` close: drop the active tab (a no-op at one tab), make the previous one active, PRINT its cwd.
tabCloseCmd :: Int -> String
tabCloseCmd d =
  "f=" ++ shQuote (tabsFile 0) ++ "; i=" ++ shQuote (tabiFile 0)
  ++ "; [ -s \"$f\" ] || exit 0; n=$(grep -c '' \"$f\"); [ \"$n\" -le 1 ] && exit 0; "
  ++ "ai=0; [ -r \"$i\" ] && read ai < \"$i\"; [ -z \"$ai\" ] && ai=0; "
  ++ "tmp=\"$f.$$\"; k=0; while IFS= read -r dd; do [ \"$k\" = \"$ai\" ] || printf '%s\\n' \"$dd\"; k=$((k+1)); done < \"$f\" > \"$tmp\"; mv \"$tmp\" \"$f\"; "
  ++ "ni=$ai; [ \"$ni\" -ge \"$((n-1))\" ] && ni=$((n-2)); printf '%s' \"$ni\" > \"$i\"; sed -n \"$((ni+1))p\" \"$f\""
doTabClose :: String -> Int -> String -> String -> Int -> Int -> IO ()
doTabClose cwd sel marked prog hidden rows = do
  dest <- runCapture (tabCloseCmd 0)
  gotoTo cwd sel marked prog hidden rows (absPath (trim dest))

-- `]`/`[` switch: rotate the active index by `delta` (wrapping), PRINT the newly-active tab's cwd.
tabGoCmd :: String -> String
tabGoCmd delta =
  "f=" ++ shQuote (tabsFile 0) ++ "; i=" ++ shQuote (tabiFile 0)
  ++ "; [ -s \"$f\" ] || exit 0; n=$(grep -c '' \"$f\"); ai=0; [ -r \"$i\" ] && read ai < \"$i\"; [ -z \"$ai\" ] && ai=0; "
  ++ "ni=$(( (ai + " ++ delta ++ " + n) % n )); printf '%s' \"$ni\" > \"$i\"; sed -n \"$((ni+1))p\" \"$f\""
tabSwitch :: String -> Int -> String -> String -> Int -> Int -> String -> IO ()
tabSwitch cwd sel marked prog hidden rows delta = do
  dest <- runCapture (tabGoCmd delta)
  gotoTo cwd sel marked prog hidden rows (absPath (trim dest))
doTabNext :: String -> Int -> String -> String -> Int -> Int -> IO ()
doTabNext cwd sel marked prog hidden rows = tabSwitch cwd sel marked prog hidden rows "1"
doTabPrev :: String -> Int -> String -> String -> Int -> Int -> IO ()
doTabPrev cwd sel marked prog hidden rows = tabSwitch cwd sel marked prog hidden rows "-1"

-- A bare digit `N` jumps straight to tab N (1-based, yazi-style) when that tab is open. tabGoAbsCmd sets
-- the active index to N-1 and PRINTS that tab's cwd; it prints NOTHING when the tab doesn't exist (or the
-- index is out of range), so doTabGo treats an empty result as a no-op redraw.
tabGoAbsCmd :: Int -> String
tabGoAbsCmd idx =
  "f=" ++ shQuote (tabsFile 0) ++ "; i=" ++ shQuote (tabiFile 0)
  ++ "; [ -s \"$f\" ] || exit 0; n=$(grep -c '' \"$f\"); ni=" ++ showInt idx
  ++ "; [ \"$ni\" -lt 0 ] && exit 0; [ \"$ni\" -ge \"$n\" ] && exit 0; "
  ++ "printf '%s' \"$ni\" > \"$i\"; sed -n \"$((ni+1))p\" \"$f\""
doTabGo :: String -> Int -> String -> String -> Int -> Int -> String -> IO ()
doTabGo cwd sel marked prog hidden rows key = do
  dest <- runCapture (tabGoAbsCmd (fromMaybe 1 (readInt key) - 1))
  tabGoResult cwd sel marked prog hidden rows (trim dest)
-- A non-empty dest = the target tab's cwd (switch to it); empty = no such tab (redraw unchanged).
tabGoResult :: String -> Int -> String -> String -> Int -> Int -> String -> IO ()
tabGoResult cwd sel marked prog hidden rows dest =
  if strLen dest == 0
  then reloop cwd sel marked prog hidden rows
  else gotoTo cwd sel marked prog hidden rows (absPath dest)

-- `o` cycles the ls sort flag name → size → mtime → name, re-lists via reloop.
nextSort :: String -> String
nextSort s = if s == "-S" then "-t" else if s == "-t" then "" else "-S"
doSort :: String -> Int -> String -> String -> Int -> Int -> IO ()
doSort cwd sel marked prog hidden rows = do
  writeFile (sortFile 0) (strAppend (nextSort (readFileTrim (sortFile 0))) "\n")
  reloop cwd sel marked prog hidden rows
-- `F` prompts for a filter substring (empty clears it), re-lists so only matches show.
doFilter :: String -> Int -> String -> String -> Int -> Int -> IO ()
doFilter cwd sel marked prog hidden rows = do
  q <- cmdLine "filter> " rows cwd
  writeFile (filterFile 0) (strAppend q "\n")
  reloop cwd 0 marked prog hidden rows

-- First index >= lo whose entry matches `q`, else -1 (linear, matchIndex-style). stripSlash so a
-- dir "foo/" matches "foo". `lines raw` is re-split fresh per pass → each list is owned+consumed.
matchFrom :: List String -> String -> Int -> Int -> Int
matchFrom xs q i lo = case xs of
  Nil -> -1
  Cons y ys -> if i >= lo && hasInfix q (stripSlash y) then i else matchFrom ys q (i + 1) lo
-- Highest matching index < hi, else -1 (tracks the best match in one forward pass).
matchBefore :: List String -> String -> Int -> Int -> Int -> Int
matchBefore xs q i hi best = case xs of
  Nil -> best
  Cons y ys -> matchBefore ys q (i + 1) hi (if i < hi && hasInfix q (stripSlash y) then i else best)
-- `;` next match (after sel, wrapping to the top); `,` previous (before sel, wrapping to the
-- bottom). Operate on the cached `raw` — no re-list. Empty query (no prior `/`) → stay put.
searchNext :: String -> String -> Int -> Int
searchNext raw q from =
  if strLen q == 0 then from
  else nextOrTop raw q from (matchFrom (lines raw) q 0 (from + 1))
nextOrTop :: String -> String -> Int -> Int -> Int
nextOrTop raw q from a = if a >= 0 then a else topMatch raw q from
topMatch :: String -> String -> Int -> Int
topMatch raw q from = clampNeg (matchFrom (lines raw) q 0 0) from
searchPrev :: String -> String -> Int -> Int
searchPrev raw q from =
  if strLen q == 0 then from
  else prevOrBottom raw q from (matchBefore (lines raw) q 0 from (-1))
prevOrBottom :: String -> String -> Int -> Int -> Int
prevOrBottom raw q from a = if a >= 0 then a else bottomMatch raw q from
bottomMatch :: String -> String -> Int -> Int
bottomMatch raw q from = clampNeg (matchBefore (lines raw) q 0 (countLines raw) (-1)) from
-- a match index, or `from` when there was none (-1).
clampNeg :: Int -> Int -> Int
clampNeg a from = if a >= 0 then a else from
-- does `s` contain `q` as a substring?
hasInfix :: String -> String -> Bool
hasInfix q s = infixGo q s 0 (strLen s - strLen q)
infixGo :: String -> String -> Int -> Int -> Bool
infixGo q s i lim =
  if i > lim then False
  else if q == substr i (strLen q) s then True
  else infixGo q s (i + 1) lim

-- `x` attributes: run stat, show it, wait for a key, redraw.
doAttr :: String -> Int -> String -> String -> Int -> Int -> String -> IO ()
doAttr cwd sel marked prog hidden rows raw = do
  _ <- hoverStop 0
  putStr resetSeq
  putStr (runCapture (strAppend "stat -- " (shQuote (selPathOf cwd raw sel))))
  putStr "\n[any key]"
  readKey 0
  putStr setupSeq
  reloop cwd sel marked prog hidden rows

-- `X` toggle the executable bit.
doChmod :: String -> Int -> String -> String -> Int -> Int -> String -> IO ()
doChmod cwd sel marked prog hidden rows raw = do
  code <- runStatus (strAppend (if isExecPath (selPathOf cwd raw sel) then "chmod -x -- " else "chmod +x -- ")
              (strAppend (shQuote (selPathOf cwd raw sel)) errRedir))
  okOrErr code "chmod failed" rows
  reloop cwd sel marked prog hidden rows
isExecPath :: String -> Bool
isExecPath p = runStatus (strAppend "test -x " (shQuote p)) == 0

-- `p` paste: run the pending program (cp/mv/ln) over every marked path into cwd. Entries selected
-- with space and no operation chosen have nothing to paste: a hint says how to choose one. Nothing
-- is ever overwritten and nothing is asked: a name already taken in cwd is pasted under the next
-- free `name_N` (`runPaste`).
doPaste :: String -> Int -> String -> String -> Int -> Int -> IO ()
doPaste cwd sel marked prog hidden rows =
  if markCount marked == 0
  then doPasteRun cwd sel marked prog hidden rows
  else if strLen prog == 0 then do
    flashInfo "choose an operation for the selection: y copy · m move · s link" rows
    reloop cwd sel marked prog hidden rows
  else doPasteRun cwd sel marked prog hidden rows
doPasteRun :: String -> Int -> String -> String -> Int -> Int -> IO ()
doPasteRun cwd sel marked prog hidden rows = do
  putStr (workMsg prog (markCount marked) rows)
  code <- (if markCount marked > 0 then runPaste cwd marked prog else 0)
  okOrErr code "paste failed" rows
  reloop cwd (clampSel sel (nEntries cwd hidden + markCount marked)) "" "" hidden rows
trashPrompt :: Int -> String
trashPrompt n = strAppend "trash " (strAppend (showInt n) " selected item(s)? [Y/n] ")

-- `d` send to trash (the entries selected with space, else the one under the cursor) and `D` send
-- all to trash (every entry of the directory): `paths` (newline-joined) after a [Y/n] `prompt`
-- (Enter is a Yes). A Yes
-- trashes them and clears the selection; a No keeps everything as it was. `u` restores the last one.
doTrash :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> String -> String -> IO ()
doTrash cwd sel marked prog hidden rows cols raw paths prompt =
  if markCount paths == 0 then reloop cwd sel marked prog hidden rows
  else do
    putStr (trashRows cwd sel paths rows raw cols)
    trashIfYes cwd sel marked prog hidden rows paths (confirmDefYes prompt rows)
-- The list rows redrawn in place (no screen clear, so the preview pane stays) with red bars on the
-- entries about to be trashed, for the [Y/n] prompt below them.
trashRows :: String -> Int -> String -> Int -> String -> Int -> String
trashRows cwd sel paths rows raw cols =
  let total = countLines raw in
  let mx = maxItems rows in
  let start = viewStart sel total mx in
  listHome ++ drawRows (lsColors 0) (iconsOf 0) (windowLines raw start mx) (frameTys cwd start mx) start sel
                      paths "trash" cwd (listWidth cols) (previewOn cols && total > 0)
trashIfYes :: String -> Int -> String -> String -> Int -> Int -> String -> Bool -> IO ()
trashIfYes cwd sel marked prog hidden rows paths yes =
  if yes then do
    putStr (workMsg "trash" (markCount paths) rows)
    code <- runPaste cwd paths "trash"
    okOrErr code "trash failed" rows
    reloop cwd (clampSel sel (nEntries cwd hidden)) "" "" hidden rows
  else reloop cwd sel marked prog hidden rows
-- trash = move each marked path into the trash dir with a COLLISION-SAFE name: if `$d/<base>`
-- exists, try `<base>.1`, `.2`, … so trashing two files of the same name never silently overwrites
-- (the old `mv -f` did). No `-f`; each source keeps a distinct, recoverable name.
runPaste :: String -> String -> String -> Int
runPaste cwd marked prog =
  if prog == "trash"
  then runStatus (strAppend "d=" (strAppend (shQuote (trashDir 0))
         (strAppend "; L=\"$HOME/.cache/axfm/trashlog\"; mkdir -p \"$d\" \"${L%/*}\" && for src in " (strAppend (quoteLines marked)
           (strAppend "; do b=${src##*/}; dest=\"$d/$b\"; n=1; while [ -e \"$dest\" ]; do dest=\"$d/$b.$n\"; n=$((n+1)); done; mv -- \"$src\" \"$dest\" && printf '%s\\t%s\\n' \"$dest\" \"$src\" >> \"$L\"; done" errRedir)))))
  else runStatus (strAppend "d=" (strAppend (shQuote cwd) (strAppend "; rc=0; for src in "
         (strAppend (quoteLines marked) (strAppend (pasteLoop prog) errRedir)))))
-- The paste loop over `$src` into `$d`, one `prog` (cp -R / mv / ln -s) per path: a name already
-- in `$d` takes the next free `_N` before its extension (`notes.txt` → `notes_1.txt`, then
-- `notes_2.txt`; a directory or a name without one: `photos_1`), so nothing is overwritten. Moving
-- a path into the directory it is already in is left alone (it is there).
pasteLoop :: String -> String
pasteLoop prog =
  strAppend "; do b=${src##*/}; dest=\"$d/$b\"; if [ -e \"$dest\" ] || [ -L \"$dest\" ]; then "
    (strAppend (if prog == "mv" then "[ \"$(cd -- \"${src%/*}/\" && pwd -P)\" = \"$(cd -- \"$d\" && pwd -P)\" ] && continue; " else "")
      (strAppend "stem=$b; ext=; if [ ! -d \"$src\" ]; then case $b in ?*.*) stem=${b%.*}; ext=.${b##*.};; esac; fi; n=1; while [ -e \"$d/${stem}_$n$ext\" ] || [ -L \"$d/${stem}_$n$ext\" ]; do n=$((n+1)); done; dest=\"$d/${stem}_$n$ext\"; fi; "
        (strAppend prog " -- \"$src\" \"$dest\" || rc=1; done; exit $rc")))
trashDir :: Int -> String
trashDir d = strAppend (envOr "HOME" ".") "/.local/share/axfm/trash"

-- `u` undo-trash: restore the most-recently-trashed file to its ORIGINAL location. Trashing appends
-- a `<trash-dest>\t<orig-path>` line to ~/.cache/axfm/trashlog; restore reads the LAST line, moves
-- the file back (recreating the parent dir if needed), and pops that line. Nothing to restore (empty
-- log) or an already-gone trash file is a silent no-op (exit 0); only a real `mv` failure flashes.
doRestore :: String -> Int -> String -> String -> Int -> Int -> IO ()
doRestore cwd sel marked prog hidden rows = do
  code <- runStatus (restoreCmd 0)
  okOrErr code "restore failed" rows
  reloop cwd sel marked prog hidden rows
restoreCmd :: Int -> String
restoreCmd d =
  strAppend "l=\"$HOME/.cache/axfm/trashlog\"; [ -s \"$l\" ] || exit 0; last=$(tail -n1 \"$l\"); t=$(printf '\\t'); dest=${last%%$t*}; orig=${last#*$t}; rc=0; if [ -e \"$dest\" ]; then mkdir -p \"${orig%/*}\" && mv -- \"$dest\" \"$orig\" || rc=1; fi; sed -i '$ d' \"$l\"; exit $rc" errRedir
-- Shell-quote each newline-joined path and space-join them.
quoteLines :: String -> String
quoteLines m = qlGo (filter nonEmpty (lines m))
qlGo :: List String -> String
qlGo xs = strConcat (qlGoParts xs)
qlGoParts :: List String -> List String
qlGoParts xs = case xs of
  Nil -> Nil
  Cons y ys -> Cons (shQuote y) (Cons " " (qlGoParts ys))

-- `R` (and `r` with a selection) bulk-rename: the marked names go to a temp file, one a line (a name
-- in cwd as it is, any other as its full path), $EDITOR opens it, and once the editor exits each
-- changed line renames its file (a relative name is under cwd, ~ and /… as for `:`). Nothing is
-- renamed when the file no longer has one non-empty line per file, two files would get one name,
-- or a new name is already taken by a file outside the selection; the selection is then kept so
-- `r` can try again. Files move to a temporary name first, then to the new one, so names can be
-- swapped or rotated; a file whose new name cannot be taken goes back to its old one.
doBulk :: String -> Int -> String -> String -> Int -> Int -> IO ()
doBulk cwd sel marked prog hidden rows = do
  msg <- (if markCount marked > 0 then bulkRun cwd marked (bulkTmp 0) else "")
  okOr (if strLen msg == 0 then 0 else 1) msg rows
  if strLen msg == 0 then reloop cwd (clampSel sel (nEntries cwd hidden)) "" "" hidden rows
  else reloop cwd sel marked prog hidden rows
bulkTmp :: Int -> String
bulkTmp d = strAppend "/tmp/axfm-bulk-" (randHex 8)
-- "" when every rename went through, else what to tell the user.
bulkRun :: String -> String -> String -> String
bulkRun cwd marked tmp = do
  writeFile tmp (relNames cwd marked)
  _ <- hoverStop 0
  putStr resetSeq
  runStatus (strAppend (editorCmd 0) (strAppend " " (shQuote tmp)))
  putStr setupSeq
  let olds = filter nonEmpty (lines marked)
  let edited = dropTrailingEmpty (lines (readFile tmp))
  removeFile tmp
  bulkCheckEdited cwd olds edited
-- An emptied line is refused before the names are made paths (where "" would become cwd itself).
bulkCheckEdited :: String -> List String -> List String -> String
bulkCheckEdited cwd olds edited =
  if length olds == length edited && any (\y -> strLen y == 0) edited
  then "bulk-rename: an empty name, nothing renamed"
  else bulkCheckNews olds (map (expandDir cwd) edited)
bulkCheckNews :: List String -> List String -> String
bulkCheckNews olds news = bulkCheckRun olds news (bulkProblem olds news)
bulkCheckRun :: List String -> List String -> String -> String
bulkCheckRun olds news problem =
  if strLen problem > 0 then dup problem
  else bulkGo olds news (randHex 8)
-- Both steps under one random tag for the temporary names.
bulkGo :: List String -> List String -> String -> String
bulkGo olds news tag = bulkReport (bulkPlace olds news (bulkStash olds news tag 0) tag 0)
bulkReport :: Int -> String
bulkReport fails =
  if fails == 0 then ""
  else strConcat ["bulk-rename: some renames failed (", showInt fails, " kept their old name)"]
-- Why the edited list cannot be applied, "" when it can.
bulkProblem :: List String -> List String -> String
bulkProblem olds news =
  if length olds /= length news then
    strConcat ["bulk-rename: ", showInt (length news), " names for ", showInt (length olds),
               " files, nothing renamed"]
  else bulkClash olds news (firstDup news)
bulkClash :: List String -> List String -> String -> String
bulkClash olds news d =
  if strLen d > 0 then strConcat ["bulk-rename: two files would be named ", baseName d, ", nothing renamed"]
  else bulkTakenMsg (firstTaken olds news olds)
bulkTakenMsg :: String -> String
bulkTakenMsg t =
  if strLen t == 0 then "" else strConcat ["bulk-rename: ", baseName t, " already exists, nothing renamed"]
-- The first name that appears twice, "" when none does.
firstDup :: List String -> String
firstDup xs = case xs of
  Nil -> ""
  Cons y ys -> if elemBy y ys then dup y else firstDup ys
-- The first new name (of a changed line) that exists and is not one of the files being renamed.
firstTaken :: List String -> List String -> List String -> String
firstTaken olds news all = case olds of
  Nil -> ""
  Cons o os -> case news of
    Nil -> ""
    Cons n ns ->
      if o /= n && not (elemBy n all) && not (pathMissing n) then dup n
      else firstTaken os ns all
-- The temporary name of the i-th file, next to it.
bulkTmpName :: String -> String -> Int -> String
bulkTmpName o tag i = dirName o </> strAppend ".axfm-rename-" (strAppend tag (strAppend "-" (showInt i)))
-- Step 1: each changed file to its temporary name. One result per file: 0 moved, else not.
bulkStash :: List String -> List String -> String -> Int -> List Int
bulkStash olds news tag i = case olds of
  Nil -> Nil
  Cons o os -> case news of
    Nil -> Nil
    Cons n ns -> do
      rc <- (if o == n then 1
             else if pathMissing (bulkTmpName o tag i) then renameFile o (bulkTmpName o tag i)
             else 1)
      Cons rc (bulkStashNext os ns tag (i + 1))
bulkStashNext :: List String -> List String -> String -> Int -> List Int
bulkStashNext os ns tag i = bulkStash os ns tag i
-- Step 2: each moved file to its new name, or back to its old one when that is taken or fails.
-- Returns how many did not get their new name (a changed file that never moved counts too).
bulkPlace :: List String -> List String -> List Int -> String -> Int -> Int
bulkPlace olds news rcs tag i = case olds of
  Nil -> 0
  Cons o os -> case news of
    Nil -> 0
    Cons n ns -> case rcs of
      Nil -> 0
      Cons rc rs -> do
        f <- (if o == n then 0
              else if rc /= 0 then 1
              else bulkPlaceOne o n (bulkTmpName o tag i))
        f + bulkPlace os ns rs tag (i + 1)
bulkPlaceOne :: String -> String -> String -> Int
bulkPlaceOne o n t =
  if pathMissing n && renameFile t n == 0 then 0
  else bulkRestore o t
bulkRestore :: String -> String -> Int
bulkRestore o t = do
  _ <- renameFile t o
  1
-- The marked paths for the editor: a name in cwd as it is, any other path whole.
relNames :: String -> String -> String
relNames cwd m = strConcat (relNamesParts cwd (filter nonEmpty (lines m)))
relNamesParts :: String -> List String -> List String
relNamesParts cwd xs = case xs of
  Nil -> Nil
  Cons y ys -> Cons (relName cwd y) (Cons "\n" (relNamesParts cwd ys))
relName :: String -> String -> String
relName cwd p =
  if dirName p == cwd || dirName p == stripSlash cwd then baseName p else dup p
-- The list without the empty lines an editor leaves at the end.
dropTrailingEmpty :: List String -> List String
dropTrailingEmpty xs = reverse (dropWhile (\y -> strLen y == 0) (reverse xs))

-- `!` spawn $SHELL in cwd.
doShell :: String -> Int -> String -> String -> Int -> Int -> IO ()
doShell cwd sel marked prog hidden rows = do
  _ <- hoverStop 0
  putStr resetSeq
  runStatus (strAppend "cd " (strAppend (shQuote cwd) (strAppend " && " (envOr "SHELL" "sh"))))
  putStr setupSeq
  reloop cwd sel marked prog hidden rows

-- A config `!cmd` binding: run `cmd` SILENTLY in cwd (output suppressed so it can't corrupt the TUI),
-- then re-list (the command may have changed the directory). `%s` → the selected entry's path. The
-- path is bound once to shell var `f` (shQuoted); `%s` is rewritten to `"$f"` so spaces are safe and
-- the config value needs no quotes. The `{ …; }` group lets a redirect inside the command still work.
doUserCmd :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> String -> IO ()
doUserCmd cwd sel marked prog hidden rows cols raw cmd = do
  runStatus (userCmd cwd raw sel cmd)
  reloop cwd sel marked prog hidden rows
userCmd :: String -> String -> Int -> String -> String
userCmd cwd raw sel cmd =
  strAppend "cd " (strAppend (shQuote cwd)
    (strAppend " && f=" (strAppend (shQuote (selPathOf cwd raw sel))
      (strAppend "; { " (strAppend (substPct cmd "\"$f\"") " ; } >/dev/null 2>&1")))))

-- A config `!!cmd` binding: run `cmd` INTERACTIVELY, on the real terminal, for commands that PROMPT
-- (e.g. `sudo`, a `zfs`/`zpool` passphrase, `ssh`). Unlike the silent `!cmd`, this leaves the alt-screen
-- (`resetSeq`) so the command's stdin/stdout/stderr are the terminal — the password/passphrase prompt
-- shows and you can type it — then redraws (`setupSeq` + reloop). `%s` → the selected path as before.
doUserCmdTty :: String -> Int -> String -> String -> Int -> Int -> String -> String -> IO ()
doUserCmdTty cwd sel marked prog hidden rows raw cmd = do
  _ <- hoverStop 0
  putStr resetSeq
  runStatus (userCmdTty cwd raw sel cmd)
  putStr setupSeq
  reloop cwd sel marked prog hidden rows
-- Like `userCmd` but NO `>/dev/null 2>&1` redirect — the child inherits the tty. axfm keeps the
-- terminal `-echo -icanon` for its whole session, so the tty is put back to `stty sane` for the command
-- (else a script's `read -p` takes input it never echoes, and Enter does not end the line) and axfm's
-- mode is restored after; the command runs in a subshell so an `exit` in it cannot skip the restore.
userCmdTty :: String -> String -> Int -> String -> String
userCmdTty cwd raw sel cmd =
  strAppend "cd " (strAppend (shQuote cwd)
    (strAppend " && f=" (strAppend (shQuote (selPathOf cwd raw sel))
      (strAppend "; m=$(stty -g 2>/dev/null); stty sane 2>/dev/null; ( " (strAppend (substPct cmd "\"$f\"")
        " ); [ -n \"$m\" ] && stty \"$m\" 2>/dev/null")))))

------------------------------------------------------------------- multi-action bindings (lists / named functions)

-- The pending-actions queue: a newline-separated list of action items (built-in NAMES or `!cmd`). A
-- multi-action binding queues its items here; `drainOrWait` pops one per event-loop frame. Lives
-- OUTSIDE the tail-recursive loop state (same file-backed pattern as the keymap / tabs).
pendingFile :: Int -> String
pendingFile d = strAppend (envOr "HOME" ".") "/.cache/axfm/pending"

-- Text up to (not incl.) the first newline, and the remainder after it.
firstLine :: String -> String
firstLine s = let i = nlIdx s in if i < 0 then dup s else substr 0 i s
dropFirstLine :: String -> String
dropFirstLine s = let i = nlIdx s in if i < 0 then "" else substr (i + 1) (strLen s - i - 1) s
nlIdx :: String -> Int
nlIdx s = nlScan s 0
nlScan :: String -> Int -> Int
nlScan s i = if i >= strLen s then (-1) else if charAt i s == '\n' then i else nlScan s (i + 1)

-- Pop the first queued item: rewrite the file without it (the write runs — strict arg — before the
-- popped item is returned), and return that item.
popItem :: Int -> String
popItem d =
  let q = readFile (pendingFile 0) in
  forceWrite (writeFile (pendingFile 0) (dropFirstLine q)) (firstLine q)
forceWrite :: Int -> String -> String
forceWrite d s = s

-- Run one queued item: a `!cmd` shell command, or a built-in action by NAME (resolved to its canonical
-- key and dispatched). An unknown name is skipped (just redraw so the drain continues).
runItem :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> String -> IO ()
runItem cwd sel marked prog hidden rows cols raw item =
  if hasPrefix "!!" item                                          -- `!!cmd` = interactive shell command
  then doUserCmdTty cwd sel marked prog hidden rows raw (substr 2 (strLen item - 2) item)
  else if hasPrefix "!" item                                      -- `!cmd` = silent shell command
  then doUserCmd cwd sel marked prog hidden rows cols raw (substr 1 (strLen item - 1) item)
  else if hasPrefix "cd " item                                    -- `cd <path>` = navigate to that dir
  then gotoDir cwd (substr 3 (strLen item - 3) item) sel marked prog hidden rows
  else runBuiltin cwd sel marked prog hidden rows cols raw (actionKey item)
runBuiltin :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> String -> IO ()
runBuiltin cwd sel marked prog hidden rows cols raw k =
  if strLen k == 0 then loop cwd sel marked prog hidden rows cols raw
  else step cwd sel marked prog hidden rows cols raw k

-- A multi-action binding fired: PREPEND its items (the tab-joined keymap value, converted to one item
-- per line) to the queue, then re-enter the loop so `drainOrWait` runs them in order. The length cap
-- stops a self/cyclic-referential function from growing the queue without bound.
doRunList :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> String -> IO ()
doRunList cwd sel marked prog hidden rows cols raw items = do
  writeFile (pendingFile 0) (enqueueItems (tabToNl items) (readFile (pendingFile 0)))
  loop cwd sel marked prog hidden rows cols raw
enqueueItems :: String -> String -> String
enqueueItems new old = if strLen old > 4096 then dup old else strAppend new (strAppend "\n" old)
-- Replace every tab (the keymap's item separator) with a newline (the queue's).
tabToNl :: String -> String
tabToNl s = t2n s 0
t2n :: String -> Int -> String
t2n s i = strConcat (t2nParts s i)
t2nParts :: String -> Int -> List String
t2nParts s i =
  if i >= strLen s then Nil
  else if charAt i s == '\t' then Cons "\n" (t2nParts s (i + 1))
  else Cons (substr i 1 s) (t2nParts s (i + 1))

-- `?` help: clear the screen, list the key bindings, wait for any key, redraw. Kept in-app (no
-- $EDITOR/pager) so it works everywhere; imgClearSeq wipes any kitty image under it first.
helpText :: String
helpText =
  "  axfm — key bindings\n\n"
  ++ "  j k  (or arrows)  move cursor        g / G   top / bottom\n"
  ++ "  l  Enter  (or ->) open               h  (or <-)  parent dir\n"
  ++ "  J / K             scroll preview      .       toggle hidden\n"
  ++ "  /  search (live)   ; / ,  next / prev match    o  cycle sort\n"
  ++ "  F  filter          :  go to dir       ~ home    -  previous dir\n"
  ++ "  n  mkdir           f  mkfile          r  rename   e  refresh\n"
  ++ "  x  attributes      X  toggle +x       i  size (du)\n"
  ++ "  b  set bookmark      B  jump to bookmark        1-9  favourites\n"
  ++ "  t  new tab           T  close tab      ] / [  next / prev tab\n"
  ++ "  <N> j/k/G  repeat / go to line N (count prefix)\n"
  ++ "  space  select (then y m s, d, or r: rename in $EDITOR)   c  clear marks / selection\n"
  ++ "  y m s  mark for cp / mv / ln         Y M S  mark ALL for the same     p  paste\n"
  ++ "  d  trash selection / entry   D  trash ALL (both ask Y/n)   u  undo trash\n"
  ++ "  P  copy path        R  bulk-rename     !  shell    q  quit\n\n"
  ++ "  keys are remappable in ~/.config/axfm/config.lua\n\n"
  ++ "  press any key to close"
doHelp :: String -> Int -> String -> String -> Int -> Int -> IO ()
doHelp cwd sel marked prog hidden rows = do
  putStr (strAppend imgClearSeq (strAppend homeClear helpText))
  readKey 0
  reloop cwd sel marked prog hidden rows

-- `P` copy the selected entry's FULL PATH to the clipboard (wl-copy, else xclip, else xsel). The
-- path is not a secret → shQuoted into the command and fed on stdin via `printf %s` (no trailing
-- newline). Returns non-zero only if NO clipboard tool exists (→ a flash); success is silent.
copyToClip :: String -> Int
copyToClip path =
  runStatus (strAppend "p=" (strAppend (shQuote path)
    "; printf %s \"$p\" | { wl-copy 2>/dev/null || xclip -selection clipboard 2>/dev/null || xsel -b 2>/dev/null; }"))
doCopyPath :: String -> Int -> String -> String -> Int -> Int -> Int -> String -> IO ()
doCopyPath cwd sel marked prog hidden rows cols raw = do
  code <- copyToClip (selPathOf cwd raw sel)
  okOr code "no clipboard tool (install wl-clipboard, xclip, or xsel)" rows
  loop cwd sel marked prog hidden rows cols raw

-- `q`: restore the terminal and write cwd to the cd-file (for a shell wrapper's `cd` on exit).
quit :: String -> IO ()
quit cwd = do
  writeFile (cdFile 0) (strAppend cwd "\n")
  runStatus "test -t 0 && stty sane 2>/dev/null"
  _ <- hoverStop 0
  putStr resetSeq
cdFile :: Int -> String
cdFile d = strAppend (envOr "HOME" ".") "/.cache/axfm/axfm.d"

------------------------------------------------------------------- entry point

-- Start dir, resolved to an ABSOLUTE path. Without this, launching with no arg leaves cwd = "."
-- (relative) and `h` computes `dirName "." = "."` forever — you can never ascend to the parent /
-- home. `cd -- "$d" && pwd` canonicalises "." or any relative arg to absolute (falling back in-shell
-- to the original if `cd` fails), so `dirName` can walk all the way up.
-- Parent directory, root-aware: the prelude `dirName` returns "" at depth 1 ("/home" → ""), which
-- would list the empty path; keep you at "/" instead. "/" → "/" (can't go above root). `rootIfEmpty`
-- returns a FRESH copy in the else arm (dup, not the bare param) so nothing is conditionally moved.
parentDir :: String -> String
parentDir s = rootIfEmpty (dirName s)
rootIfEmpty :: String -> String
rootIfEmpty d = if strLen d == 0 then "/" else dup d
startDir :: String -> String
startDir a = absPath (startDirRaw a)
startDirRaw :: String -> String
startDirRaw a = if strLen a == 0 then "." else dup a
absPath :: String -> String
absPath d =
  trim (runCapture (strAppend "cd -- " (strAppend (shQuote d)
    (strAppend " 2>/dev/null && pwd || printf %s " (shQuote d)))))

-- Ask the terminal its text-area pixel size (`\e[14t` → `\e[4;H;Wt`), divide by `stty size` to get
-- the real CELL pixel size, and cache "cw ch" in ~/.cache/axfm/cell for sixelRenderSrc to size images
-- exactly (no font guessing → tall photos can't overflow the pane). Run ONCE at startup, before the
-- key loop, so the reply is the only pending input (never eats a keystroke); a 0.1s stty timeout and
-- a non-tty/pipe both no-op, leaving the 7x14 fallback. Reads from a fresh /dev/tty fd, not stdin.
queryCell :: Int -> String
queryCell d =
  -- CACHED: the cell size is constant for a terminal, so probe only when ~/.cache/axfm/cell is missing/
  -- empty. Every later launch skips the `\e[14t` round-trip + the two `stty` toggles + the `dd` read.
  strAppend "[ -s \"$HOME/.cache/axfm/cell\" ] && exit 0; "
   (strAppend "command -v stty >/dev/null 2>&1 || exit 0; { exec 3</dev/tty; } 2>/dev/null || exit 0; "
    (strAppend "old=$(stty -g <&3) || exit 0; stty raw -echo min 0 time 1 <&3; printf '\\033[14t' >/dev/tty; "
      (strAppend "r=$(dd bs=64 count=1 <&3 2>/dev/null); stty \"$old\" <&3; "
        (strAppend "hw=$(printf %s \"$r\"|sed -n 's/.*4;\\([0-9]*\\);\\([0-9]*\\)t.*/\\1 \\2/p'); set -- $hw; "
          (strAppend "[ -n \"${1:-}\" ] && [ -n \"${2:-}\" ] || exit 0; sz=$(stty size <&3 2>/dev/null); rr=${sz%% *}; cc=${sz##* }; "
            "[ \"${rr:-0}\" -gt 0 ] && [ \"${cc:-0}\" -gt 0 ] || exit 0; cw=$(( $2 / cc )); ch=$(( $1 / rr )); [ \"$cw\" -gt 0 ] && [ \"$ch\" -gt 0 ] || exit 0; printf '%s %s' \"$cw\" \"$ch\" > \"$HOME/.cache/axfm/cell\"")))))

main :: IO ()
main = do
  makeDir (strAppend (envOr "HOME" ".") "/.cache/axfm")
  -- Probe stdout-tty + the pixel renderer ONCE (constant for the run); onTty/pickRenderer then read
  -- the cached result fork-free (onTty is on the per-keystroke frame-path).
  writeCaps 0
  -- Parse ~/.config/axfm/config.lua into the keymap + colours caches — ONE fork (buildConfig) instead of
  -- two (fewer startup forks → faster launch); empty caches when there is no config.
  buildConfig 0
  -- ONE fork for the independent startup side-effects: clear transient view state (leftover filter/search/
  -- tabs/pending — a new session starts unfiltered, though the sort preference IS kept) AND put the
  -- terminal in -echo -icanon for the session (readKey saves/restores around each read; keeps echo OFF
  -- between reads so keys typed during a render aren't echoed as `^[[A`).
  runStatus (strAppend "rm -f " (strAppend (shQuote (filterFile 0)) (strAppend " " (strAppend (shQuote (lastqFile 0)) (strAppend " " (strAppend (shQuote (tabsFile 0)) (strAppend " " (strAppend (shQuote (tabiFile 0)) (strAppend " " (strAppend (shQuote (pendingFile 0)) "; test -t 0 && stty -echo -icanon 2>/dev/null"))))))))))
  runStatus (queryCell 0)
  putStr setupSeq
  reloop (startDir (getArg 0)) 0 "" "" 0 (termRows 0)
