-- axrwl.axi — a tiling Wayland window manager whose policy is written in Axion: the windows, their
-- tags, the layouts, the focus and the key bindings live here; the Wayland protocols, the input and
-- the rendering live in a small Rust core built on Smithay (core/, libaxrwl_core.so), driven
-- through a C interface of integers. Axion owns the loop: one round of the core's event loop, then
-- each event it queued, then the layout.
--
-- A port of rwl (a dwl-like window manager in Rust/Smithay): dwl's tags (a window shows when its
-- tags meet the viewed ones; view, toggle, tag, the previous view), floating and fullscreen
-- windows, zoom, and rwl's seven layouts with its arithmetic, gaps and borders included (tile,
-- monocle, col, scroll, dwindle, bstack, centeredmaster; src/features/layout). Run it with
-- examples/axrwl/run.sh — in a window on the current desktop (winit), or headless for the tests.
--
-- KEYS (Mod is Super, or Alt with AXRWL_MOD=alt — for a desktop that keeps Super to itself):
--   Mod+Return  terminal (foot, or AXRWL_TERM)     Mod+q        close the focused window
--   Mod+j / k   focus the next / previous window    Mod+z        zoom: the focused window to master
--   Mod+l / h   master area wider / narrower        Mod+i / u    one more / one fewer master window
--   Mod+t o c n d  layout tile, monocle, col, scroll, dwindle; Mod+Tab the next layout, Mod+a the
--               previous one                        Mod+space    floating     F11  fullscreen
--   Mod+1…9     view a tag    Mod+Ctrl+1…9 add it to the view    Mod+0  view every tag
--   Mod+Shift+1…9  move the window to a tag    Mod+Ctrl+Shift+1…9  toggle it on the window
--   Mod+\       the previous view    Mod+Escape / Mod+Shift+Escape  the next / previous busy tag
--   Mod+Shift+e quit
--
-- MOUSE: the focus follows the pointer; Mod + left button drags a window, Mod + right button
-- resizes it (it floats from then on, as in dwl).
--
-- ENVIRONMENT: AXRWL_HEADLESS=1 (no window; a 1280x720 virtual output); AXRWL_GAPS, AXRWL_BORDER
-- (pixels; default 0 and 1); AXRWL_TEST=N (start N terminals; once all are placed run AXRWL_SCRIPT —
-- words such as `layout=1 report view=2 report`, `report` printing every window's geometry — then
-- close the focused window, print again and quit), what scripts/axrwl-test.sh checks.

foreign "libaxrwl_core.so" coreInit = "axrwl_init" :: Int -> Int -> Int -> Int
foreign "libaxrwl_core.so" coreDispatch = "axrwl_dispatch" :: Int -> Int
foreign "libaxrwl_core.so" coreNextEvent = "axrwl_next_event" :: Int
foreign "libaxrwl_core.so" coreEv = "axrwl_ev" :: Int -> Int
foreign "libaxrwl_core.so" coreBindKey = "axrwl_bind_key" :: Int -> Int -> Int -> Int
foreign "libaxrwl_core.so" coreSetGeometry = "axrwl_set_geometry" :: Int -> Int -> Int -> Int -> Int -> Int
foreign "libaxrwl_core.so" coreFocus = "axrwl_focus" :: Int -> Int
foreign "libaxrwl_core.so" coreClose = "axrwl_close" :: Int -> Int
foreign "libaxrwl_core.so" coreSpawn = "axrwl_spawn" :: String -> Int
foreign "libaxrwl_core.so" coreGeometry = "axrwl_geometry" :: Int -> Int -> Int
foreign "libaxrwl_core.so" coreQuit = "axrwl_quit" :: Int
foreign "libaxrwl_core.so" coreSetBorder = "axrwl_set_border" :: Int -> Int -> Int -> Int
foreign "libaxrwl_core.so" coreSetMod = "axrwl_set_mod" :: Int -> Int
foreign "libaxrwl_core.so" coreBorder = "axrwl_border" :: Int -> Int

-- ─── the window manager's state ─────────────────────────────────────────────────────────────────
-- A window: its id (from the core), its tags (a bit mask), floating, fullscreen, and where it
-- floats (`fw` 0: centred at half the output's size, until it is moved or resized).
data Client = Client
  { cid :: Int, ctags :: Int, cfloat :: Bool, cfull :: Bool
  , fx :: Int, fy :: Int, fw :: Int, fh :: Int }

-- `clients`: every window in tiling order (the first visible tiled ones are the master area);
-- `focus`: the focused window (0: none); `ow` x `oh`: the output; `tagset` the viewed tags and
-- `prevTags` the view before; `layout` an index into `layoutSymbol` and `prevLayout` the one
-- before; `mfact`: the master area's share, in percent; `test`: windows still to wait for in test
-- mode, `phase` its step (-1 not testing, 0 waiting for the windows, 1 waiting for the close, 2
-- done); `modk`: the modifier bits of Mod; `borderColor` / `focusColor` (0xRRGGBBAA) the
-- borders of the other windows and of the focused one; `sloppy`: the focus follows the pointer.
-- A Mod + button grab: `gmode` (0 none, 1 moving, 2 resizing) of window `gid`, which was at
-- `gwx`,`gwy` `gww` x `gwh` when the pointer was at `gpx`,`gpy`.
data Wm = Wm
  { clients :: List Client, focus :: Int, ow :: Int, oh :: Int
  , tagset :: Int, prevTags :: Int, ntags :: Int
  , layout :: Int, prevLayout :: Int, nmaster :: Int, mfact :: Int
  , gaps :: Int, smartGaps :: Bool, border :: Int, follow :: Bool, modk :: Int
  , borderColor :: Int, focusColor :: Int, sloppy :: Bool
  , gmode :: Int, gid :: Int, gpx :: Int, gpy :: Int, gwx :: Int, gwy :: Int, gww :: Int, gwh :: Int
  , quit :: Bool, test :: Int, phase :: Int, rounds :: Int }

allTags :: Wm -> Int
allTags wm = shiftL 1 (ntags wm) - 1

visibleOn :: Int -> Client -> Bool
visibleOn tags c = (ctags c .&. tags) /= 0

-- the visible windows that are neither floating nor fullscreen, in tiling order
tiledIds :: Int -> List Client -> List Int
tiledIds tags cs = case cs of
  Nil -> Nil
  Cons c rest ->
    if visibleOn tags c && not (cfloat c) && not (cfull c) then Cons (cid c) (tiledIds tags rest)
    else tiledIds tags rest

visibleIds :: Int -> List Client -> List Int
visibleIds tags cs = case cs of
  Nil -> Nil
  Cons c rest -> if visibleOn tags c then Cons (cid c) (visibleIds tags rest) else visibleIds tags rest

-- every tag some window is on
occupied :: List Client -> Int
occupied cs = case cs of
  Nil -> 0
  Cons c rest -> ctags c .|. occupied rest

isFull :: Int -> List Client -> Bool
isFull w cs = case cs of
  Nil -> False
  Cons c rest -> if cid c == w then cfull c else isFull w rest

tagsOf :: Int -> List Client -> Int
tagsOf w cs = case cs of
  Nil -> 0
  Cons c rest -> if cid c == w then ctags c else tagsOf w rest

-- a change to one window (`Float x y w h`: floating there)
data Change = SetTags Int | FlipFloat | FlipFull | Float Int Int Int Int

change :: Int -> Change -> List Client -> List Client
change w ch cs = case cs of
  Nil -> Nil
  Cons c rest -> if cid c == w then Cons (applyChange ch c) rest else Cons c (change w ch rest)

applyChange :: Change -> Client -> Client
applyChange ch c = case ch of
  SetTags t -> c { ctags = t }
  FlipFloat -> c { cfloat = not (cfloat c) }
  FlipFull -> c { cfull = not (cfull c) }
  Float x y w h -> c { cfloat = True, fx = x, fy = y, fw = w, fh = h }

dropClient :: Int -> List Client -> List Client
dropClient w cs = case cs of
  Nil -> Nil
  Cons c rest -> if cid c == w then rest else Cons c (dropClient w rest)

-- window `w` moved to the head of the list
toFront :: Int -> List Client -> List Client
toFront w cs = case pick w cs of
  Nothing -> cs
  Just c -> Cons c (dropClient w cs)

pick :: Int -> List Client -> Maybe Client
pick w cs = case cs of
  Nil -> Nothing
  Cons c rest ->
    if cid c == w then
      Just (Client { cid = cid c, ctags = ctags c, cfloat = cfloat c, cfull = cfull c
                   , fx = fx c, fy = fy c, fw = fw c, fh = fh c })
    else pick w rest

-- ─── layouts (rwl's src/features/layout) ────────────────────────────────────────────────────────
-- Each gives the geometry of `n` tiled windows, in tiling order, inside the work area: the output
-- less a `gp` gap all round (`aw` x `ah` at gp,gp); `bw` is the border, drawn inside each window.
data Rect = Rect { rx :: Int, ry :: Int, rw :: Int, rh :: Int }

layoutSymbol :: Int -> String
layoutSymbol l =
  if l == 0 then "[]=" else if l == 1 then "[M]" else if l == 2 then "||"
  else if l == 3 then ">>>" else if l == 4 then "[@]" else if l == 5 then "(B)" else "|-|"

nlayouts :: Int
nlayouts = 7

layoutRects :: Wm -> Int -> Int -> List Rect
layoutRects wm n sc =
  if n == 0 then Nil
  else
    let gp = if smartGaps wm && n <= 1 then 0 else gaps wm in
    let bw = if n > 1 then border wm else 0 in
    let aw = imax 1 (ow wm - 2 * gp) in
    let ah = imax 1 (oh wm - 2 * gp) in
    let nm = imax 0 (nmaster wm) in
    let mf = imax 5 (imin 95 (mfact wm)) in
    let l = layout wm in
    if l == 1 then monocleL n (ow wm) (oh wm)
    else if l == 2 then colL n gp bw aw ah
    else if l == 3 then scrollL n mf gp bw aw ah sc
    else if l == 4 then dwindleL n mf gp bw aw ah
    else if l == 5 then bstackL n nm mf gp bw aw ah
    else if l == 6 then centeredL n nm mf gp bw aw ah
    else tileL n nm mf gp bw aw ah

-- `a / b` rounded half away from zero (rwl rounds `f64`s)
rdiv :: Int -> Int -> Int
rdiv a b = if a >= 0 then (2 * a + b) / (2 * b) else 0 - (2 * (0 - a) + b) / (2 * b)

-- `[]=` the first `nm` windows in a master column `mf` percent wide, the rest stacked beside it
tileL :: Int -> Int -> Int -> Int -> Int -> Int -> Int -> List Rect
tileL n nm mf gp bw aw ah =
  let inM = imin n nm in
  let inS = n - inM in
  if inS > 0 then
    let mw = rdiv ((aw - gp) * mf) 100 in
    let sw = imax 1 (aw - mw - gp) in
    vcol inM 0 0 gp mw gp ah bw ++ vcol inS 0 0 (gp + mw + gp) sw gp ah bw
  else vcol inM 0 0 gp aw gp ah bw

-- `k` windows from index `i` in a column at `x`, `w` wide: they share its height less the gaps
-- between them, each the rounded share of what is left (`used` so far)
vcol :: Int -> Int -> Int -> Int -> Int -> Int -> Int -> Int -> List Rect
vcol k i used x w gp ah bw =
  if i >= k then Nil
  else
    let span = rdiv (ah - (k - 1) * gp - used) (k - i) in
    Cons (Rect { rx = x + bw, ry = gp + used + i * gp + bw, rw = imax 1 (w - 2 * bw), rh = imax 1 (span - 2 * bw) })
      (vcol k (i + 1) (used + span) x w gp ah bw)

-- the same along a row at `y`, `h` high
hrow :: Int -> Int -> Int -> Int -> Int -> Int -> Int -> Int -> List Rect
hrow k i used y h gp aw bw =
  if i >= k then Nil
  else
    let span = rdiv (aw - (k - 1) * gp - used) (k - i) in
    Cons (Rect { rx = gp + used + i * gp + bw, ry = y + bw, rw = imax 1 (span - 2 * bw), rh = imax 1 (h - 2 * bw) })
      (hrow k (i + 1) (used + span) y h gp aw bw)

-- `[M]` every window fills the output
monocleL :: Int -> Int -> Int -> List Rect
monocleL n w h =
  if n <= 0 then Nil
  else Cons (Rect { rx = 0, ry = 0, rw = imax 1 (w - 2), rh = imax 1 (h - 2) }) (monocleL (n - 1) w h)

-- `||` side-by-side columns of equal width, the last taking what is left
colL :: Int -> Int -> Int -> Int -> Int -> List Rect
colL n gp bw aw ah = colStep n 0 0 gp bw (imax 1 (aw - (n - 1) * gp)) (imax 1 (ah - 2 * bw))

colStep :: Int -> Int -> Int -> Int -> Int -> Int -> Int -> List Rect
colStep n i xoff gp bw usable colh =
  if i >= n then Nil
  else
    let ww = if i + 1 == n then usable - xoff else rdiv usable n in
    let next = xoff + ww + (if i + 1 < n then gp else 0) in
    Cons (Rect { rx = gp + xoff + bw, ry = gp + bw, rw = imax 1 (ww - 2 * bw), rh = colh })
      (colStep n (i + 1) next gp bw usable colh)

-- `>>>` columns `mf` percent wide on a strip that scrolls to keep column `sc` (the focused
-- window's) centred
scrollL :: Int -> Int -> Int -> Int -> Int -> Int -> Int -> List Rect
scrollL n mf gp bw aw ah sc =
  if n == 1 then Cons (Rect { rx = gp, ry = gp, rw = aw, rh = ah }) Nil
  else
    let cw = imax 1 (rdiv (aw * mf) 100) in
    let total = cw * n + gp * (n - 1) in
    let centre = imin sc (n - 1) * (cw + gp) + cw / 2 - aw / 2 in
    let off = imax 0 (imin centre (imax 0 (total - aw))) in
    scrollStep n 0 cw gp bw ah off

scrollStep :: Int -> Int -> Int -> Int -> Int -> Int -> Int -> List Rect
scrollStep n i cw gp bw ah off =
  if i >= n then Nil
  else
    Cons (Rect { rx = gp + i * (cw + gp) - off + bw, ry = gp + bw, rw = imax 1 (cw - 2 * bw), rh = imax 1 (ah - 2 * bw) })
      (scrollStep n (i + 1) cw gp bw ah off)

-- `[@]` each window takes a share of what is left — the first `mf` percent of the width, then by
-- halves, alternately across and down — and the last takes the rest
dwindleL :: Int -> Int -> Int -> Int -> Int -> Int -> List Rect
dwindleL n mf gp bw aw ah =
  if n == 1 then Cons (Rect { rx = gp, ry = gp, rw = aw, rh = ah }) Nil
  else dwindleStep n 0 mf gp bw gp gp aw ah

dwindleStep :: Int -> Int -> Int -> Int -> Int -> Int -> Int -> Int -> Int -> List Rect
dwindleStep n i mf gp bw x y w h =
  if i >= n then Nil
  else if i == n - 1 then
    Cons (Rect { rx = x + bw, ry = y + bw, rw = imax 1 (w - 2 * bw), rh = imax 1 (h - 2 * bw) }) Nil
  else if mod i 2 == 0 then
    let ratio = if i == 0 then mf else 50 in
    let ww = imax 1 (rdiv (imax 1 (w - gp) * ratio) 100) in
    Cons (Rect { rx = x + bw, ry = y + bw, rw = imax 1 (ww - 2 * bw), rh = imax 1 (h - 2 * bw) })
      (dwindleStep n (i + 1) mf gp bw (x + ww + gp) y (imax 1 (w - ww - gp)) h)
  else
    let wh = imax 1 (rdiv (imax 1 (h - gp) * 50) 100) in
    Cons (Rect { rx = x + bw, ry = y + bw, rw = imax 1 (w - 2 * bw), rh = imax 1 (wh - 2 * bw) })
      (dwindleStep n (i + 1) mf gp bw x (y + wh + gp) w (imax 1 (h - wh - gp)))

-- `(B)` the master windows in a row on top, `mf` percent high, the rest in a row below (two
-- windows side by side, as tile)
bstackL :: Int -> Int -> Int -> Int -> Int -> Int -> Int -> List Rect
bstackL n nm mf gp bw aw ah =
  let inM = imin n nm in
  let inS = n - inM in
  if n == 2 && inS > 0 then
    let mw = rdiv ((aw - gp) * mf) 100 in
    let sw = imax 1 (aw - mw - gp) in
    Cons (Rect { rx = gp + bw, ry = gp + bw, rw = imax 1 (mw - 2 * bw), rh = imax 1 (ah - 2 * bw) })
      (Cons (Rect { rx = gp + mw + gp + bw, ry = gp + bw, rw = imax 1 (sw - 2 * bw), rh = imax 1 (ah - 2 * bw) }) Nil)
  else if inS > 0 then
    let mh = rdiv ((ah - gp) * mf) 100 in
    let sh = imax 1 (ah - mh - gp) in
    hrow inM 0 0 gp mh gp aw bw ++ hrow inS 0 0 (gp + mh + gp) sh gp aw bw
  else hrow inM 0 0 gp ah gp aw bw

-- `|-|` the master column in the middle, the others alternately right and left of it
centeredL :: Int -> Int -> Int -> Int -> Int -> Int -> Int -> List Rect
centeredL n nm mf gp bw aw ah =
  let mc = imin n nm in
  let sc = n - mc in
  let rc = (sc + 1) / 2 in
  let lc = sc / 2 in
  if sc == 0 then vcol mc 0 0 gp aw gp ah bw
  else if sc == 1 then
    let ig = if mc > 0 then gp else 0 in
    let mw = if mc > 0 then rdiv ((aw - ig) * mf) 100 else 0 in
    vcol mc 0 0 gp mw gp ah bw ++ vcol 1 0 0 (gp + mw + ig) (imax 1 (aw - mw - ig)) gp ah bw
  else if mc > 0 then
    let mw = rdiv ((aw - 2 * gp) * mf) 100 in
    let side = imax 2 (aw - 2 * gp - mw) in
    let lw = side / 2 in
    let mx = gp + lw + gp in
    vcol mc 0 0 mx mw gp ah bw
      ++ interleave (vcol rc 0 0 (mx + mw + gp) (side - lw) gp ah bw) (vcol lc 0 0 gp lw gp ah bw)
  else
    let lw = (aw - gp) / 2 in
    interleave (vcol rc 0 0 (gp + lw + gp) (imax 1 (aw - gp - lw)) gp ah bw) (vcol lc 0 0 gp lw gp ah bw)

-- r1 l1 r2 l2 …
interleave :: List Rect -> List Rect -> List Rect
interleave rs ls = case rs of
  Nil -> ls
  Cons r rest -> Cons r (interleave ls rest)

-- Tell the core where each window goes: the tiled ones by the layout, a fullscreen one over the
-- whole output, a floating one where it was put (centred at half the output's size at first), a
-- hidden one off-screen; then each window's border.
arrange :: Wm -> Int
arrange wm =
  let ids = tiledIds (tagset wm) (clients wm) in
  let n = length ids in
  let rects = layoutRects wm n (indexOf (focus wm) ids 0) in
  -- as the layouts: no border on a lone tiled window, nor in monocle
  let tiledBw = if n > 1 && layout wm /= 1 then border wm else 0 in
  place ids rects + placeOthers wm (clients wm) + borders wm tiledBw (clients wm)

-- each visible window's border: the focused one's in `focusColor`, none when fullscreen
borders :: Wm -> Int -> List Client -> Int
borders wm tiledBw cs = case cs of
  Nil -> 0
  Cons c rest ->
    let w = cid c in
    let bw = if not (visibleOn (tagset wm) c) || cfull c then 0
             else if cfloat c then border wm else tiledBw in
    let color = if w == focus wm then focusColor wm else borderColor wm in
    coreSetBorder w bw color + borders wm tiledBw rest

place :: List Int -> List Rect -> Int
place ws rs = case ws of
  Nil -> 0
  Cons w restW -> case rs of
    Nil -> 0
    Cons r restR -> coreSetGeometry w (rx r) (ry r) (rw r) (rh r) + place restW restR

placeOthers :: Wm -> List Client -> Int
placeOthers wm cs = case cs of
  Nil -> 0
  Cons c rest ->
    let w = cid c in
    let done =
          if not (visibleOn (tagset wm) c) then
            coreSetGeometry w (0 - 100000) (0 - 100000) (coreGeometry w 2) (coreGeometry w 3)
          else if cfull c then coreSetGeometry w 0 0 (ow wm) (oh wm)
          else if cfloat c && fw c > 0 then coreSetGeometry w (fx c) (fy c) (fw c) (fh c)
          else if cfloat c then coreSetGeometry w (ow wm / 4) (oh wm / 4) (ow wm / 2) (oh wm / 2)
          else 0 in
    done + placeOthers wm rest

-- ─── list helpers ───────────────────────────────────────────────────────────────────────────────
imin :: Int -> Int -> Int
imin a b = if a < b then a else b

imax :: Int -> Int -> Int
imax a b = if a > b then a else b

-- the window after (dir 1) or before (dir -1) `x`, wrapping around; `x` itself when alone
neighbour :: Int -> Int -> List Int -> Int
neighbour dir x xs =
  let n = length xs in
  let i = indexOf x xs 0 in
  if n == 0 then 0 else nth (mod (i + dir + n) n) xs

indexOf :: Int -> List Int -> Int -> Int
indexOf x xs i = case xs of
  Nil -> 0
  Cons y rest -> if y == x then i else indexOf x rest (i + 1)

nth :: Int -> List Int -> Int
nth i xs = case xs of
  Nil -> 0
  Cons y rest -> if i == 0 then y else nth (i - 1) rest

headOr :: Int -> List Int -> Int
headOr d xs = case xs of
  Nil -> d
  Cons y _ -> y

-- the index of the lowest bit set in `t`, from `i`
lowBit :: Int -> Int -> Int
lowBit t i = if i >= 62 then 0 else if (t .&. shiftL 1 i) /= 0 then i else lowBit t (i + 1)

-- ─── actions ────────────────────────────────────────────────────────────────────────────────────
-- What a key does (rwl's `Action`, the ones ported so far). Masks are tag bit masks.
data Act
  = Spawn | Kill | FocusStack Int | IncNmaster Int | SetMfact Int | Zoom | ViewPrev
  | ViewNextOcc Int | SetLayout Int | CycleLayout | ToggleFloating | ToggleFullscreen
  | View Int | ToggleView Int | TagTo Int | ToggleTag Int | Quit | NoAct

act :: Wm -> Act -> Wm
act wm a = case a of
  Spawn -> spawnTerm wm
  Kill -> closeFocused wm
  FocusStack d -> focusOn wm (neighbour d (focus wm) (visibleIds (tagset wm) (clients wm)))
  IncNmaster d -> wm { nmaster = imax 0 (nmaster wm + d) }
  SetMfact d -> if mfact wm + d < 5 || mfact wm + d > 95 then wm else wm { mfact = mfact wm + d }
  Zoom -> zoom wm
  ViewPrev -> view wm 0
  ViewNextOcc d -> view wm (nextOccupied wm d)
  SetLayout l -> setLayout wm l
  CycleLayout -> setLayout wm (mod (layout wm + 1) nlayouts)
  ToggleFloating -> changeFocused wm FlipFloat
  ToggleFullscreen -> changeFocused wm FlipFull
  View m -> view wm m
  ToggleView m -> toggleView wm m
  TagTo m -> tagTo wm m
  ToggleTag m -> toggleTag wm m
  Quit -> wm { quit = True }
  NoAct -> wm

-- dwl's setlayout: a negative index goes back to the previous layout
setLayout :: Wm -> Int -> Wm
setLayout wm l =
  if l < 0 then wm { layout = prevLayout wm, prevLayout = layout wm }
  else if l == layout wm then wm
  else wm { layout = l, prevLayout = layout wm }

changeFocused :: Wm -> Change -> Wm
changeFocused wm ch = if focus wm == 0 then wm else wm { clients = change (focus wm) ch (clients wm) }

-- dwl's view: the tags `m` (0: the previous view), the current view remembered
view :: Wm -> Int -> Wm
view wm m =
  let mm = m .&. allTags wm in
  if mm == tagset wm then wm
  else if mm == 0 then refocus (wm { tagset = prevTags wm, prevTags = tagset wm })
  else refocus (wm { tagset = mm, prevTags = tagset wm })

toggleView :: Wm -> Int -> Wm
toggleView wm m =
  let t = xor (tagset wm) (m .&. allTags wm) in
  if t == 0 then wm else refocus (wm { tagset = t })

-- the focused window to the tags `m` (and the view with it when `follow`)
tagTo :: Wm -> Int -> Wm
tagTo wm m =
  let mm = m .&. allTags wm in
  if focus wm == 0 || mm == 0 then wm
  else if follow wm then view (wm { clients = change (focus wm) (SetTags mm) (clients wm) }) mm
  else refocus (wm { clients = change (focus wm) (SetTags mm) (clients wm) })

toggleTag :: Wm -> Int -> Wm
toggleTag wm m =
  let t = xor (tagsOf (focus wm) (clients wm)) (m .&. allTags wm) in
  if focus wm == 0 || t == 0 then wm
  else refocus (wm { clients = change (focus wm) (SetTags t) (clients wm) })

-- the next tag (dir 1) or previous one (dir -1) holding a window, from the lowest viewed tag
nextOccupied :: Wm -> Int -> Int
nextOccupied wm d =
  let cur = lowBit (tagset wm) 0 in
  let n = ntags wm in
  stepOccupied (occupied (clients wm)) cur (mod (cur + d + n) n) d n

stepOccupied :: Int -> Int -> Int -> Int -> Int -> Int
stepOccupied occ start j d n =
  if j == start then shiftL 1 start
  else if (occ .&. shiftL 1 j) /= 0 then shiftL 1 j
  else stepOccupied occ start (mod (j + d + n) n) d n

-- After the view or a window's tags changed: keep the focus if its window still shows, else the
-- first window that does.
refocus :: Wm -> Wm
refocus wm =
  let vis = visibleIds (tagset wm) (clients wm) in
  if focus wm /= 0 && elem (focus wm) vis then wm else focusOn wm (headOr 0 vis)

-- dwl's zoom: the focused tiled window becomes the master; the master gives way to the next one
zoom :: Wm -> Wm
zoom wm =
  let ids = tiledIds (tagset wm) (clients wm) in
  let f = focus wm in
  let target = if headOr 0 ids == f then nth 1 ids else f in
  if f == 0 || not (elem f ids) || target == 0 then wm
  else focusOn (wm { clients = toFront target (clients wm) }) target

-- Focus `w` (0: nothing) and remember it.
focusOn :: Wm -> Int -> Wm
focusOn wm w =
  if w == focus wm then wm
  else do
    _ <- coreFocus w
    wm { focus = w }

spawnTerm :: Wm -> Wm
spawnTerm wm = do
  _ <- coreSpawn (terminal 0)
  wm

closeFocused :: Wm -> Wm
closeFocused wm = do
  _ <- coreClose (focus wm)
  wm

terminal :: Int -> String
terminal d = let t = getEnv "AXRWL_TERM" in if strLen t == 0 then "foot" else t

-- ─── key bindings ───────────────────────────────────────────────────────────────────────────────
-- Modifier bits: Shift 1, Ctrl 4, Alt 8, Logo 64. Keys are X keysyms (unshifted: Mod+Shift+1 is 1).
data Key = Key { kmods :: Int, ksym :: Int, kact :: Act }

keyTable :: Int -> List Key
keyTable m =
  [ Key { kmods = m, ksym = 65293, kact = Spawn }            -- Return
  , Key { kmods = m, ksym = 113, kact = Kill }               -- q
  , Key { kmods = m, ksym = 106, kact = FocusStack 1 }       -- j
  , Key { kmods = m, ksym = 107, kact = FocusStack (0 - 1) } -- k
  , Key { kmods = m, ksym = 108, kact = SetMfact 5 }         -- l
  , Key { kmods = m, ksym = 104, kact = SetMfact (0 - 5) }   -- h
  , Key { kmods = m, ksym = 105, kact = IncNmaster 1 }       -- i
  , Key { kmods = m, ksym = 117, kact = IncNmaster (0 - 1) } -- u
  , Key { kmods = m, ksym = 122, kact = Zoom }               -- z
  , Key { kmods = m, ksym = 92, kact = ViewPrev }            -- backslash
  , Key { kmods = m, ksym = 65307, kact = ViewNextOcc 1 }    -- Escape
  , Key { kmods = m + 1, ksym = 65307, kact = ViewNextOcc (0 - 1) }
  , Key { kmods = m, ksym = 65289, kact = CycleLayout }      -- Tab
  , Key { kmods = m, ksym = 116, kact = SetLayout 0 }        -- t
  , Key { kmods = m, ksym = 111, kact = SetLayout 1 }        -- o
  , Key { kmods = m, ksym = 99, kact = SetLayout 2 }         -- c
  , Key { kmods = m, ksym = 110, kact = SetLayout 3 }        -- n
  , Key { kmods = m, ksym = 100, kact = SetLayout 4 }        -- d
  , Key { kmods = m, ksym = 97, kact = SetLayout (0 - 1) }   -- a
  , Key { kmods = m, ksym = 32, kact = ToggleFloating }      -- space
  , Key { kmods = 0, ksym = 65480, kact = ToggleFullscreen } -- F11
  , Key { kmods = m, ksym = 48, kact = View (0 - 1) }        -- 0: every tag
  , Key { kmods = m + 1, ksym = 48, kact = TagTo (0 - 1) }
  , Key { kmods = m + 1, ksym = 101, kact = Quit }           -- Shift+e
  ] ++ tagKeys m 1

-- dwl's TAGKEYS for tags 1…9
tagKeys :: Int -> Int -> List Key
tagKeys m i =
  if i > 9 then Nil
  else
    let t = shiftL 1 (i - 1) in
    Key { kmods = m, ksym = 48 + i, kact = View t }
      : Key { kmods = m + 4, ksym = 48 + i, kact = ToggleView t }
      : Key { kmods = m + 1, ksym = 48 + i, kact = TagTo t }
      : Key { kmods = m + 5, ksym = 48 + i, kact = ToggleTag t }
      : tagKeys m (i + 1)

-- binding `i` (1-based) is the i-th key of the table
bindKeys :: Int -> List Key -> ()
bindKeys i ks = case ks of
  Nil -> ()
  Cons k rest -> do
    _ <- coreBindKey (kmods k) (ksym k) i
    bindKeys (i + 1) rest

keyAct :: Int -> List Key -> Act
keyAct i ks = case ks of
  Nil -> NoAct
  Cons k rest -> if i == 1 then kact k else keyAct (i - 1) rest

-- ─── reacting to the core's events ──────────────────────────────────────────────────────────────
-- A new window goes on top of the stack — the master — on the viewed tags, and takes the focus.
opened :: Wm -> Int -> Wm
opened wm w =
  let c = Client { cid = w, ctags = tagset wm, cfloat = False, cfull = False
                 , fx = 0, fy = 0, fw = 0, fh = 0 } in
  let wm2 = focusOn (wm { clients = Cons c (clients wm) }) w in
  if test wm2 > 0 then wm2 { test = test wm2 - 1 } else wm2

-- A closed window leaves the list; the focus goes to the first window shown.
closed :: Wm -> Int -> Wm
closed wm w =
  let wm2 = wm { clients = dropClient w (clients wm), phase = if phase wm == 1 then 2 else phase wm } in
  if focus wm2 == w then refocus (wm2 { focus = 0 }) else wm2

-- One event (its kind `k`, its arguments from `coreEv`), traced on stderr with AXRWL_DEBUG=1.
event :: Wm -> Int -> Wm
event wm k = do
  _ <- trace ("event " ++ showInt k ++ " " ++ showInt (coreEv 0) ++ " " ++ showInt (coreEv 1))
  react wm k

trace :: String -> IO ()
trace msg = if getEnv "AXRWL_DEBUG" == "1" then ePutStrLn msg else putStr ""

react :: Wm -> Int -> Wm
react wm k =
  if k == 1 then opened wm (coreEv 0)
  else if k == 2 then closed wm (coreEv 0)
  else if k == 3 then act wm (keyAct (coreEv 0) (keyTable (modk wm)))
  else if k == 4 then wm { ow = coreEv 0, oh = coreEv 1 }
  else if k == 5 then wm { quit = True }
  else if k == 6 then focusOn wm (coreEv 0)
  else if k == 7 then hovered wm (coreEv 0)
  else if k == 8 then grabStart wm (coreEv 0) (coreEv 1) (coreEv 2) (coreEv 3)
  else if k == 9 then grabMotion wm (coreEv 0) (coreEv 1)
  else if k == 10 then wm { gmode = 0 }
  else wm

-- ─── the mouse: Mod + left button moves a window, Mod + right button resizes it (dwl) ──────────
-- The pointer entered window `w`: it takes the focus (unless a grab is under way).
hovered :: Wm -> Int -> Wm
hovered wm w = if sloppy wm && gmode wm == 0 then focusOn wm w else wm

-- The window floats from the grab on, where it was (a tiled one leaves the layout), and takes the
-- focus; a fullscreen one stays put.
grabStart :: Wm -> Int -> Int -> Int -> Int -> Wm
grabStart wm w b x y =
  if isFull w (clients wm) then wm
  else do
    let gx = coreGeometry w 0
    let gy = coreGeometry w 1
    let gw = coreGeometry w 2
    let gh = coreGeometry w 3
    let wm2 = wm { clients = change w (Float gx gy gw gh) (clients wm)
                 , gmode = if b == 1 then 1 else 2, gid = w, gpx = x, gpy = y
                 , gwx = gx, gwy = gy, gww = gw, gwh = gh }
    focusOn wm2 w

-- the pointer at `x`,`y` during a grab: the window follows it (moving) or its bottom-right corner
-- does (resizing, down to 50 x 50)
grabMotion :: Wm -> Int -> Int -> Wm
grabMotion wm x y =
  let dx = x - gpx wm in
  let dy = y - gpy wm in
  if gmode wm == 1 then
    wm { clients = change (gid wm) (Float (gwx wm + dx) (gwy wm + dy) (gww wm) (gwh wm)) (clients wm) }
  else if gmode wm == 2 then
    wm { clients = change (gid wm) (Float (gwx wm) (gwy wm) (imax 50 (gww wm + dx)) (imax 50 (gwh wm + dy))) (clients wm) }
  else wm

-- Every event queued, then the layout once.
drain :: Wm -> Wm
drain wm = do
  let k = coreNextEvent
  if k == 0
    then do
      _ <- arrange wm
      wm
    else drain (event wm k)

-- ─── test mode ──────────────────────────────────────────────────────────────────────────────────
-- The layout, the view, then each window in tiling order: `id x y w h` (`*` when focused, `F`
-- floating, `U` fullscreen, `bN` its border when it has one), or `id -` when hidden.
report :: Wm -> IO ()
report wm = do
  putStrLn (layoutSymbol (layout wm) ++ " tags " ++ showInt (tagset wm))
  reportClients wm (clients wm)

reportClients :: Wm -> List Client -> IO ()
reportClients wm cs = case cs of
  Nil -> putStrLn "--"
  Cons c rest -> do
    putStrLn (clientLine wm c)
    reportClients wm rest

clientLine :: Wm -> Client -> String
clientLine wm c =
  let w = cid c in
  let bw = coreBorder w in
  let flags = (if w == focus wm then " *" else "") ++ (if cfloat c then " F" else "")
        ++ (if cfull c then " U" else "") ++ (if bw > 0 then " b" ++ showInt bw else "") in
  if not (visibleOn (tagset wm) c) then showInt w ++ " -" ++ flags
  else showInt w ++ " " ++ showInt (coreGeometry w 0) ++ " " ++ showInt (coreGeometry w 1)
    ++ " " ++ showInt (coreGeometry w 2) ++ " " ++ showInt (coreGeometry w 3) ++ flags

-- one word of AXRWL_SCRIPT: `report`; the mouse, as the core reports it: `grab=1` / `grab=3`
-- (Mod + left / right button on the focused window, the pointer at 0,0), `drag=N` (the pointer
-- moved to N,N), `release`, `hover=ID` (the pointer entered window ID); or an action (`view=2`,
-- `layout=1`, `zoom`, …)
script :: Wm -> List String -> Wm
script wm ws = case ws of
  Nil -> wm
  Cons w rest ->
    let eq = findEq w 0 in
    let name = if eq < 0 then w else substr 0 eq w in
    let arg = if eq < 0 then 0 else readSigned (substr (eq + 1) (strLen w - eq - 1) w) in
    if name == "report" then do
      _ <- arrange wm
      report wm
      script wm rest
    else if name == "grab" then do
      _ <- arrange wm
      script (grabStart wm (focus wm) arg 0 0) rest
    else if name == "drag" then script (grabMotion wm arg arg) rest
    else if name == "release" then script (wm { gmode = 0 }) rest
    else if name == "hover" then script (hovered wm arg) rest
    else script (act wm (scriptAct w)) rest

scriptAct :: String -> Act
scriptAct w =
  let eq = findEq w 0 in
  let name = if eq < 0 then w else substr 0 eq w in
  let arg = if eq < 0 then 0 else readSigned (substr (eq + 1) (strLen w - eq - 1) w) in
  case name of
    "focus" -> FocusStack arg
    "nmaster" -> IncNmaster arg
    "mfact" -> SetMfact arg
    "zoom" -> Zoom
    "viewprev" -> ViewPrev
    "occ" -> ViewNextOcc arg
    "layout" -> SetLayout arg
    "cycle" -> CycleLayout
    "float" -> ToggleFloating
    "full" -> ToggleFullscreen
    "view" -> View arg
    "toggleview" -> ToggleView arg
    "tag" -> TagTo arg
    "toggletag" -> ToggleTag arg
    _ -> NoAct

-- a whole number, perhaps negative (`readInt` takes digits only); 0 when it is not one
readSigned :: String -> Int
readSigned s =
  if strLen s > 0 && charAt 0 s == 45 then 0 - fromMaybe 0 (readInt (substr 1 (strLen s - 1) s))
  else fromMaybe 0 (readInt s)

findEq :: String -> Int -> Int
findEq s i = if i >= strLen s then 0 - 1 else if charAt i s == 61 then i else findEq s (i + 1)

-- In test mode, once every window is placed: run the script, close the focused window; once it
-- is gone: print again and quit. `rounds` gives the clients a few more rounds to settle.
testStep :: Wm -> Wm
testStep wm =
  if test wm /= 0 then wm
  else if phase wm == 2 && rounds wm > 0 then wm { rounds = rounds wm - 1 }
  else if phase wm == 0 then do
    let wm2 = script wm (words (scriptText 0))
    _ <- coreClose (focus wm2)
    wm2 { phase = 1 }
  else if phase wm == 2 then do
    _ <- arrange wm
    report wm
    wm { quit = True }
  else wm

scriptText :: Int -> String
scriptText d = let s = getEnv "AXRWL_SCRIPT" in if strLen s == 0 then "report" else s

-- ─── main loop ──────────────────────────────────────────────────────────────────────────────────
run :: Wm -> IO ()
run wm =
  if quit wm then do
    _ <- coreQuit
    putStr ""
  else do
    _ <- coreDispatch 16
    let wm2 = testing (drain wm)
    run wm2

testing :: Wm -> Wm
testing wm = if phase wm < 0 then wm else testStep wm

-- the modifier bits of Mod (64 logo, the Super key; 8 alt)
modBits :: Int -> Int
modBits d = if getEnv "AXRWL_MOD" == "alt" then 8 else 64

-- start `n` terminals (test mode)
startTerms :: Int -> ()
startTerms n = if n <= 0 then () else do
  _ <- coreSpawn (terminal 0)
  startTerms (n - 1)

envInt :: String -> Int -> Int
envInt name d = fromMaybe d (readInt (getEnv name))

main :: IO ()
main = do
  let headless = if getEnv "AXRWL_HEADLESS" == "1" then 1 else 0
  let n = envInt "AXRWL_TEST" 0
  let m = modBits 0
  let ok = coreInit headless 1280 720
  if ok == 0
    then die "axrwl: the compositor core did not start"
    else do
      bindKeys 1 (keyTable m)
      _ <- coreSetMod m
      startTerms n
      run (Wm { clients = Nil, focus = 0, ow = 1280, oh = 720
              , tagset = 1, prevTags = 1, ntags = 9
              , layout = 0, prevLayout = 0, nmaster = 1, mfact = 55
              , gaps = envInt "AXRWL_GAPS" 0, smartGaps = True, border = envInt "AXRWL_BORDER" 1
              , follow = False, modk = m
              , borderColor = 0x99999955, focusColor = 0xdf73ffff, sloppy = True
              , gmode = 0, gid = 0, gpx = 0, gpy = 0, gwx = 0, gwy = 0, gww = 0, gwh = 0
              , quit = False, test = n, phase = if n > 0 then 0 else 0 - 1, rounds = 20 })
