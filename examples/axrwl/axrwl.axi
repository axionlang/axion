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
-- examples/axrwl/run.sh — on a TTY as the session itself (DRM, libinput, VT switching), in a
-- window on the current desktop (winit), or headless for the tests.
--
-- CONFIG: ~/.config/axrwl/config.lua, else rwl's own ~/.config/rwl/config.lua (or AXRWL_CONFIG;
-- $XDG_CONFIG_HOME over ~/.config), in rwl's format — its keys, buttons, rules,
-- auto_spawn, layouts, tags, gaps, borders and colours (see `configure`), its monitor_rules (each
-- screen's master width and count and layout here; its scale, rotation, place and VRR the
-- core's), and its Lua hooks (the core keeps the config's Lua: `on_window_rule` overrides read in
-- `opened`, the "lua" layout's `on_arrange` in `luaL`, `call` keys, the hooks' actions back as
-- events 19 and 20). Without one, or with AXRWL_CONFIG=none, the built-in keys below.
--
-- LOCK: rwl's screen locker (the `lock` action, `axrwl msg lock`; core/src/lock.rs: PAM service
-- rwl-lock) and lockers using ext-session-lock (swaylock). GAMMA: wlr gamma control on a TTY
-- (gammastep, wlsunset; core/src/gamma.rs).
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
-- EFFECTS (rwl's `effects` table, drawn by the core, core/src/effects.rs): windows fading in and
-- out, the view's windows sliding as it changes (`view` tells the core), the startup zoom.
--
-- COMMANDS (rwl's `rwl msg`, core/src/ipc.rs): `axrwl msg view 2`, `axrwl msg status`,
-- `axrwl msg watch`, `axrwl msg -title eDP-1 2 "#00ff88" text`, … — the running axrwl's socket is
-- in AXRWL_SOCK (and RWL_SOCK, so rwl's own `rwl msg` reaches it); its commands come here as event
-- 22 (`msgLine`), its queries read what `barStatus` and `clientStates` report every round.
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
-- The core's answers that are several numbers are C structs it fills (an import whose result is
-- a `foreign struct`): an event (its kind, 0 when none is queued, and its arguments), a rule
-- override, a rectangle.
foreign struct Event { evKind :: I64, ev0 :: I64, ev1 :: I64, ev2 :: I64, ev3 :: I64, ev4 :: I64, ev5 :: I64 }
foreign struct Override { roTags :: I64, roFloat :: I64, roSwitch :: I64, roMon :: I64, roScratch :: I64 }
foreign struct Box { boxX :: I64, boxY :: I64, boxW :: I64, boxH :: I64 }
foreign "libaxrwl_core.so" coreEvent = "axrwl_event" :: Event
foreign "libaxrwl_core.so" coreOverrides = "axrwl_rule_overrides" :: Int -> Override
foreign "libaxrwl_core.so" coreWindowBox = "axrwl_window_box" :: Int -> Box
foreign "libaxrwl_core.so" coreArrangedBox = "axrwl_arranged_box" :: Int -> Box
foreign "libaxrwl_core.so" coreBindKey = "axrwl_bind_key" :: Int -> Int -> Int -> Int
foreign "libaxrwl_core.so" coreSetGeometry = "axrwl_set_geometry" :: Int -> Int -> Int -> Int -> Int -> Int
foreign "libaxrwl_core.so" coreFocus = "axrwl_focus" :: Int -> Int
foreign "libaxrwl_core.so" coreKeyboardFocus = "axrwl_keyboard_focus" :: Int -> Int
foreign "libaxrwl_core.so" coreTestTap = "axrwl_test_tap" :: Int -> Int
foreign "libaxrwl_core.so" coreTestPointer = "axrwl_test_pointer" :: Int -> Int -> Int
foreign "libaxrwl_core.so" coreTestButton = "axrwl_test_button" :: Int -> Int
foreign "libaxrwl_core.so" coreClose = "axrwl_close" :: Int -> Int
foreign "libaxrwl_core.so" coreSpawn = "axrwl_spawn" :: String -> Int
foreign "libaxrwl_core.so" coreGeometry = "axrwl_geometry" :: Int -> Int -> Int
foreign "libaxrwl_core.so" coreQuit = "axrwl_quit" :: Int
foreign "libaxrwl_core.so" coreSetBorder = "axrwl_set_border" :: Int -> Int -> Int -> Int
foreign "libaxrwl_core.so" coreBindButton = "axrwl_bind_button" :: Int -> Int -> Int -> Int
foreign "libaxrwl_core.so" coreClearBindings = "axrwl_clear_bindings" :: Int
foreign "libaxrwl_core.so" coreMatches = "axrwl_matches" :: Int -> Int -> String -> Int
foreign "libaxrwl_core.so" coreLoadConfig = "axrwl_load_config" :: String -> String -> Int
foreign "libaxrwl_core.so" coreChvt = "axrwl_chvt" :: Int -> Int
foreign "libaxrwl_core.so" coreBorder = "axrwl_border" :: Int -> Int
foreign "libaxrwl_core.so" coreWarp = "axrwl_warp" :: Int -> Int -> Int
foreign "libaxrwl_core.so" coreBindKeyApp = "axrwl_bind_key_app" :: Int -> Int -> Int -> String -> Int
foreign "libaxrwl_core.so" coreBindButtonApp = "axrwl_bind_button_app" :: Int -> Int -> Int -> String -> Int
foreign "libaxrwl_core.so" coreSetPassthrough = "axrwl_set_passthrough" :: Int -> Int
foreign "libaxrwl_core.so" corePassthroughKey = "axrwl_passthrough_key" :: Int -> Int
foreign "libaxrwl_core.so" coreSendKeys = "axrwl_send_keys" :: String -> Int
foreign "libaxrwl_core.so" coreLookupKey = "axrwl_lookup_key" :: Int -> Int -> Int
foreign "libaxrwl_core.so" coreBarStatus = "axrwl_bar_status" :: Int -> Int -> Int -> Int -> Int -> Int -> Int -> Int -> Int -> String -> Int
foreign "libaxrwl_core.so" coreBarCommand = "axrwl_bar_command" :: String -> Int
foreign "libaxrwl_core.so" corePipToggle = "axrwl_pip_toggle" :: Int -> Int -> Int
foreign "libaxrwl_core.so" corePipMove = "axrwl_pip_move" :: Int
foreign "libaxrwl_core.so" coreOverviewAdd = "axrwl_overview_add" :: Int -> Int -> Int -> Int -> Int -> String -> Int
foreign "libaxrwl_core.so" coreOverviewShow = "axrwl_overview_show" :: String -> Int -> Int
foreign "libaxrwl_core.so" coreOverviewClose = "axrwl_overview_close" :: Int
foreign "libaxrwl_core.so" coreOverviewToggle = "axrwl_overview_toggle" :: Int -> Int
foreign "libaxrwl_core.so" coreOverviewKey = "axrwl_overview_key" :: Int -> Int
foreign "libaxrwl_core.so" corePlace = "axrwl_place" :: Int -> Int -> Int -> Int -> Int -> Int -> Int
foreign "libaxrwl_core.so" coreHide = "axrwl_hide" :: Int -> Int
foreign "libaxrwl_core.so" coreWantsFloat = "axrwl_wants_float" :: Int -> Int
foreign "libaxrwl_core.so" coreClientState = "axrwl_client_state" :: Int -> Int -> Int -> Int -> Int -> Int -> Int
foreign "libaxrwl_core.so" coreTagSwitch = "axrwl_tag_switch" :: Int -> Int -> Int -> Int
foreign "libaxrwl_core.so" coreMsg = "axrwl_msg" :: String -> Int
foreign "libaxrwl_core.so" coreCommandText = "axrwl_command_text" :: String
foreign "libaxrwl_core.so" coreOutputId = "axrwl_output_id" :: String -> Int
foreign "libaxrwl_core.so" coreMonRule = "axrwl_mon_rule" :: Int -> Int -> Int
foreign "libaxrwl_core.so" coreLock = "axrwl_lock" :: Int
foreign "libaxrwl_core.so" coreLocked = "axrwl_locked" :: Int
foreign "libaxrwl_core.so" corePointerAt = "axrwl_pointer_at" :: Int
foreign "libaxrwl_core.so" coreLocks = "axrwl_locks" :: Int
foreign "libaxrwl_core.so" coreTestLockKey = "axrwl_test_lock_key" :: Int -> Int
foreign "libaxrwl_core.so" coreCall = "axrwl_call" :: String -> Int
foreign "libaxrwl_core.so" coreWindowOpened = "axrwl_window_opened" :: Int -> Int -> Int -> Int -> Int
foreign "libaxrwl_core.so" coreLuaArrange = "axrwl_lua_arrange" :: Int -> Int -> Int -> Int -> Int -> Int -> Int -> String -> Int -> Int

-- ─── the window manager's state ─────────────────────────────────────────────────────────────────
-- A window: its id (from the core), its monitor, its tags (a bit mask), floating, fullscreen,
-- where it floats (`fw` 0: centred at half its monitor's size, until it is moved or resized), and
-- its scratchpad key ("" not a scratchpad; a hidden scratchpad has no tags), urgent (it asked for
-- the focus — activation — and has not had it since), and the view its rule's switch_to_tag left
-- (`cback`, 0 none: closing it goes back there — auto_back_empty_tag).
data Client = Client
  { cid :: Int, cmon :: Int, ctags :: Int, cfloat :: Bool, cfull :: Bool
  , fx :: Int, fy :: Int, fw :: Int, fh :: Int, cscratch :: String, curgent :: Bool, cback :: Int }
  deriving (Copy)

-- A monitor (a screen, as dwl's): its id (from the core), its place and size in the space, and
-- its own view, layout, master count and width.
data Mon = Mon
  { mmid :: Int, mmx :: Int, mmy :: Int, mmw :: Int, mmh :: Int
  , mtags :: Int, mprev :: Int, mlay :: Int, mplay :: Int, mnm :: Int, mmf :: Int, mcols :: List Int }
  deriving (Copy)

-- `clients`: every window in tiling order (the first visible tiled ones are the master area);
-- `focus`: the focused window (0: none). The selected monitor is held in the fields below — `mid`
-- its id, `mx`,`my` its corner, `ow` x `oh` its size, `tagset` … `mfact` its view and layout —
-- and the others in `mons` (selecting one swaps them); a new monitor starts with `defNm`,
-- `defMf`, `defLay` (the config's monitor_rules). `tagset` the viewed tags and
-- `prevTags` the view before; `layout` an index into `layoutSymbol` and `prevLayout` the one
-- before; `mfact`: the master area's share, in percent; `test`: windows still to wait for in test
-- mode, `phase` its step (-1 not testing, 0 waiting for the windows, 1 waiting for the close, 2
-- done); `modk`: the modifier bits of Mod; `borderColor` / `focusColor` (0xRRGGBBAA) the
-- borders of the other windows and of the focused one; `sloppy`: the focus follows the pointer.
-- A Mod + button grab: `gmode` (0 none, 1 moving, 2 resizing) of window `gid`, which was at
-- `gwx`,`gwy` `gww` x `gwh` when the pointer was at `gpx`,`gpy`; `gfloat` whether it floated
-- before (a tiled window moved floats only until the button is let go, as rwl) and `gmf` the
-- master width then (resizing a tiled window resizes the master area); `recent` the windows
-- focused, the latest first (the focus goes back there when one closes or hides). From the config (or built in):
-- `keys` and `buttons` (a binding's id is its place in the list, from 1), the window `rules`,
-- `autos` (rwl's auto_spawn), `lays` the layouts in order (`layout` is an index into it; a kind
-- is 0 tile … 6 centeredmaster); `gapsOn` (toggle_gaps); `unported` the config's actions not
-- ported yet (each named once); `pertags` rwl's pertag_layouts and `pins` the layouts set by hand
-- on a tag of a monitor; `passthrough`: every key goes to the window but its toggle; `autoBack`
-- (auto_back_empty_tag) and `hist` each monitor's past views, newest first.
data Wm = Wm
  { clients :: List Client, focus :: Int, mid :: Int, mx :: Int, my :: Int, ow :: Int, oh :: Int
  , mons :: List Mon, defNm :: Int, defMf :: Int, defLay :: Int
  , tagset :: Int, prevTags :: Int, ntags :: Int
  , layout :: Int, prevLayout :: Int, nmaster :: Int, mfact :: Int
  , gaps :: Int, smartGaps :: Bool, border :: Int, follow :: Bool, modk :: Int
  , borderColor :: Int, focusColor :: Int, sloppy :: Bool, gapsOn :: Bool
  , keys :: List Key, buttons :: List Key, rules :: List Rule, autos :: List Auto, lays :: List Int
  , lsyms :: List String
  , unported :: List String, pertags :: List Pertag, pins :: List Pin, passthrough :: Bool
  , autoBack :: Bool, hist :: List Hist
  , gmode :: Int, gid :: Int, gpx :: Int, gpy :: Int, gwx :: Int, gwy :: Int, gww :: Int, gwh :: Int
  , gfloat :: Bool, gmf :: Int, recent :: List Int, cols :: List Int, gcols :: List Int, gci :: Int
  , ovCells :: List OvCell, ovTyped :: String, ovSel :: Int, ovPad :: Int, ovKeys :: String
  , warpOn :: Bool, wantWarp :: Bool
  , quit :: Bool, test :: Int, phase :: Int, rounds :: Int }

allTags :: Wm -> Int
allTags wm = shiftL 1 (ntags wm) - 1

-- on monitor `m` and on its viewed tags `tags`
visibleOn :: Int -> Int -> Client -> Bool
visibleOn m tags c = cmon c == m && (ctags c .&. tags) /= 0

-- shown on its own monitor
shown :: Wm -> Client -> Bool
shown wm c = visibleOn (cmon c) (monTags wm (cmon c)) c

-- the windows of monitor `m` visible there and neither floating nor fullscreen, in tiling order
tiledIds :: Int -> Int -> List Client -> List Int
tiledIds m tags cs = case cs of
  Nil -> Nil
  Cons c rest ->
    if visibleOn m tags c && not (cfloat c) && not (cfull c) then Cons (cid c) (tiledIds m tags rest)
    else tiledIds m tags rest

visibleIds :: Int -> Int -> List Client -> List Int
visibleIds m tags cs = case cs of
  Nil -> Nil
  Cons c rest -> if visibleOn m tags c then Cons (cid c) (visibleIds m tags rest) else visibleIds m tags rest

-- every tag some window of monitor `m` is on
occupied :: Int -> List Client -> Int
occupied m cs = foldl (\t c -> if cmon c == m then t .|. ctags c else t) 0 cs

-- ─── monitors ───────────────────────────────────────────────────────────────────────────────────
-- the selected monitor as a `Mon`
curMon :: Wm -> Mon
curMon wm =
  Mon { mmid = mid wm, mmx = mx wm, mmy = my wm, mmw = ow wm, mmh = oh wm, mtags = tagset wm
      , mprev = prevTags wm, mlay = layout wm, mplay = prevLayout wm, mnm = nmaster wm
      , mmf = mfact wm, mcols = cols wm }

-- monitor `m` (the selected one when there is no such monitor)
monOf :: Wm -> Int -> Mon
monOf wm m = if m == mid wm then curMon wm else findMon m (mons wm) (curMon wm)

findMon :: Int -> List Mon -> Mon -> Mon
findMon m ms d = case ms of
  Nil -> d
  Cons x rest ->
    if mmid x == m then copy x else findMon m rest d

hasMon :: Int -> List Mon -> Bool
hasMon m ms = any (\x -> mmid x == m) ms

dropMon :: Int -> List Mon -> List Mon
dropMon m ms = case ms of
  Nil -> Nil
  Cons x rest -> if mmid x == m then rest else Cons x (dropMon m rest)

monTags :: Wm -> Int -> Int
monTags wm m = mtags (monOf wm m)

-- the monitor window `w` is on (0: none)
monOfClient :: Int -> List Client -> Int
monOfClient w cs = case cs of
  Nil -> 0
  Cons c rest -> if cid c == w then cmon c else monOfClient w rest

-- Monitor `m` selected: the selected one's state put in `mons`, `m`'s taken out of it.
selectMon :: Wm -> Int -> Wm
selectMon wm m =
  if m == mid wm || not (hasMon m (mons wm)) then wm
  else
    let t = findMon m (mons wm) (curMon wm) in
    wm { mons = Cons (curMon wm) (dropMon m (mons wm)), mid = mmid t, mx = mmx t, my = mmy t
       , ow = mmw t, oh = mmh t, tagset = mtags t, prevTags = mprev t, layout = mlay t
       , prevLayout = mplay t, nmaster = mnm t, mfact = mmf t
       , cols = mcols t }

-- every monitor's id, left to right
monIds :: Wm -> List Int
monIds wm = sortMons (Cons (curMon wm) (mons wm))

sortMons :: List Mon -> List Int
sortMons ms = case ms of
  Nil -> Nil
  Cons _ _ ->
    let x = minX ms 1000000000 in
    let m = idAtX x ms in
    Cons m (sortMons (dropMon m ms))

minX :: List Mon -> Int -> Int
minX ms best = foldl (\b m -> imin b (mmx m)) best ms

idAtX :: Int -> List Mon -> Int
idAtX x ms = case ms of
  Nil -> 0
  Cons m rest -> if mmx m == x then mmid m else idAtX x rest

-- A screen's area for the windows (event 4: the screen less what a bar reserves) at `x`,`y`,
-- `w` x `h`: the selected monitor (the first one), one already known (moved, resized, a bar
-- shown or hidden), or a new one with the config's view and layout.
-- (A new monitor's master width and count and layout: its monitor rule's, else the config's.)
outputAt :: Wm -> Int -> Int -> Int -> Int -> Int -> Wm
outputAt wm m x y w h =
  if mid wm == 0 then
    let l = ruleOr m 2 (layout wm) in
    wm { mid = m, mx = x, my = y, ow = w, oh = h, layout = l, prevLayout = l
       , nmaster = imax 0 (ruleOr m 1 (nmaster wm)), mfact = imax 5 (imin 95 (ruleOr m 0 (mfact wm))) }
  else if m == mid wm then wm { mx = x, my = y, ow = w, oh = h }
  else if hasMon m (mons wm) then wm { mons = moveMon m x y w h (mons wm) }
  else
    let l = ruleOr m 2 (defLay wm) in
    let n = Mon { mmid = m, mmx = x, mmy = y, mmw = w, mmh = h, mtags = 1, mprev = 1
                , mlay = l, mplay = l, mnm = imax 0 (ruleOr m 1 (defNm wm))
                , mmf = imax 5 (imin 95 (ruleOr m 0 (defMf wm))), mcols = Nil } in
    wm { mons = Cons n (mons wm) }

-- field `f` of monitor `m`'s rule (rwl's monitor_rules: 0 mfact, 1 nmaster, 2 layout), else `d`
ruleOr :: Int -> Int -> Int -> Int
ruleOr m f d = let v = coreMonRule m f in if v < 0 then d else v

moveMon :: Int -> Int -> Int -> Int -> Int -> List Mon -> List Mon
moveMon m x y w h ms = case ms of
  Nil -> Nil
  Cons t rest ->
    if mmid t == m then Cons (t { mmx = x, mmy = y, mmw = w, mmh = h }) rest
    else Cons t (moveMon m x y w h rest)

-- A screen gone (event 13): its windows go to the selected monitor (another one if it was the
-- selected one), shown on its view.
outputGone :: Wm -> Int -> Wm
outputGone wm m =
  if m /= mid wm then
    wm { mons = dropMon m (mons wm), clients = rehome m (mid wm) (tagset wm) (clients wm) }
  else case mons wm of
    Nil -> wm
    Cons t _ ->
      let wm2 = selectMon wm (mmid t) in
      refocus (wm2 { mons = dropMon m (mons wm2), clients = rehome m (mid wm2) (tagset wm2) (clients wm2) })

rehome :: Int -> Int -> Int -> List Client -> List Client
rehome from to tags cs = case cs of
  Nil -> Nil
  Cons c rest ->
    if cmon c == from then Cons (c { cmon = to, ctags = tags }) (rehome from to tags rest)
    else Cons c (rehome from to tags rest)

-- dwl's focusmon: the next (dir 1) or previous (dir -1) monitor, left to right, selected and its
-- top window focused; the pointer goes to its middle (rwl's warp)
focusMon :: Wm -> Int -> Wm
focusMon wm d =
  let t = neighbour d (mid wm) (monIds wm) in
  if t == mid wm || t == 0 then wm
  else do
    let wm2 = selectMon wm t
    _ <- if warpOn wm2 then coreWarp (mx wm2 + ow wm2 / 2) (my wm2 + oh wm2 / 2) else 0
    focusOn wm2 (headOr 0 (visibleIds (mid wm2) (tagset wm2) (clients wm2)))

-- dwl's tagmon: the focused window to the next / previous monitor, on its view; the focus stays
-- on this monitor
tagMon :: Wm -> Int -> Wm
tagMon wm d =
  let t = neighbour d (mid wm) (monIds wm) in
  if focus wm == 0 || t == mid wm || t == 0 then wm
  else refocus (wm { clients = toMon (focus wm) t (monTags wm t) (clients wm) })

toMon :: Int -> Int -> Int -> List Client -> List Client
toMon w m tags cs = case cs of
  Nil -> Nil
  Cons c rest -> if cid c == w then Cons (c { cmon = m, ctags = tags }) rest else Cons c (toMon w m tags rest)

isFull :: Int -> List Client -> Bool
isFull w cs = case cs of
  Nil -> False
  Cons c rest -> if cid c == w then cfull c else isFull w rest

tagsOf :: Int -> List Client -> Int
tagsOf w cs = case cs of
  Nil -> 0
  Cons c rest -> if cid c == w then ctags c else tagsOf w rest

-- a change to one window (`Float x y w h`: floating there)
data Change = SetTags Int | FlipFloat | FlipFull | Float Int Int Int Int | Urgent Bool | Back Int | Keep
  | Scratch String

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
  Urgent u -> c { curgent = u }
  Back t -> c { cback = t }
  Keep -> c
  Scratch k -> c { cscratch = k }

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
    if cid c == w then Just (copy c) else pick w rest

-- ─── layouts (rwl's src/features/layout) ────────────────────────────────────────────────────────
-- Each gives the geometry of `n` tiled windows, in tiling order, inside the work area: the output
-- less a `gp` gap all round (`aw` x `ah` at gp,gp); `bw` is the border, drawn inside each window.
data Rect = Rect { rx :: Int, ry :: Int, rw :: Int, rh :: Int }

-- the kind of layout in use (`layout` indexes the configured list)
kindOf :: Wm -> Int
kindOf wm = nth (layout wm) (lays wm)

layoutSymbol :: Int -> String
layoutSymbol l = case l of
  0 -> "[]="
  1 -> "[M]"
  2 -> "||"
  3 -> ">>>"
  4 -> "[@]"
  5 -> "(B)"
  6 -> "|-|"
  _ -> "[L]"

-- the symbol of the `i`-th configured layout: the config's, else its kind's
layoutSym :: Wm -> Int -> String
layoutSym wm i =
  let s = strAt i (lsyms wm) in
  if strLen s > 0 then s else layoutSymbol (nth i (lays wm))

strAt :: Int -> List String -> String
strAt i xs = case xs of
  Nil -> ""
  Cons x rest -> if i == 0 then x else strAt (i - 1) rest

-- rwl's layout kinds, as `kindOf` numbers them (7: "lua", the config's `on_arrange`; an unknown
-- one tiles)
kindNamed :: String -> Int
kindNamed k = case k of
  "monocle" -> 1
  "col" -> 2
  "scroll" -> 3
  "dwindle" -> 4
  "bstack" -> 5
  "centeredmaster" -> 6
  "lua" -> 7
  _ -> 0

-- the geometry of `n` tiled windows on monitor `m` (relative to its corner)
layoutRects :: Wm -> Mon -> Int -> Int -> List Rect
layoutRects wm m n sc =
  if n == 0 then Nil
  else
    let gp = if not (gapsOn wm) || (smartGaps wm && n <= 1) then 0 else gaps wm in
    let bw = if n > 1 then border wm else 0 in
    let aw = imax 1 (mmw m - 2 * gp) in
    let ah = imax 1 (mmh m - 2 * gp) in
    let nm = imax 0 (mnm m) in
    let mf = imax 5 (imin 95 (mmf m)) in
    let l = nth (mlay m) (lays wm) in
    case l of
      1 -> monocleL n (mmw m) (mmh m)
      2 -> colL n gp bw aw ah (mcols m)
      3 -> scrollL n mf gp bw aw ah sc
      4 -> dwindleL n mf gp bw aw ah
      5 -> bstackL n nm mf gp bw aw ah
      6 -> centeredL n nm mf gp bw aw ah
      7 -> luaL wm m n
      _ -> tileL n nm mf gp bw aw ah

-- rwl's "lua" layout: the config's `on_arrange(n, area, symbol)` gives the cells (in the space,
-- the border taken off them by the core); made relative to the monitor's corner
luaL :: Wm -> Mon -> Int -> List Rect
luaL wm m n =
  let k = coreLuaArrange n (mmx m) (mmy m) (mmw m) (mmh m) (mmf m) (mnm m) (layoutSym wm (mlay m)) (border wm) in
  arranged 0 k (mmx m) (mmy m)

arranged :: Int -> Int -> Int -> Int -> List Rect
arranged i k ox oy =
  if i >= k then Nil
  else
    let b = coreArrangedBox i in
    Cons (Rect { rx = boxX b - ox, ry = boxY b - oy, rw = boxW b, rh = boxH b }) (arranged (i + 1) k ox oy)

-- `a / b` rounded half away from zero (rwl rounds `f64`s)
rdiv :: Int -> Int -> Int
rdiv a b = if a >= 0 then (2 * a + b) / (2 * b) else -((2 * -a + b) / (2 * b))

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

-- `||` side-by-side columns, the last taking what is left: each `fs` thousandths of the width
-- (rwl's col_facts, set by resizing a column), of equal width when `fs` is not one per column
colL :: Int -> Int -> Int -> Int -> Int -> List Int -> List Rect
colL n gp bw aw ah fs =
  colStep n 0 0 gp bw (imax 1 (aw - (n - 1) * gp)) (imax 1 (ah - 2 * bw)) (length fs == n) fs

colStep :: Int -> Int -> Int -> Int -> Int -> Int -> Int -> Bool -> List Int -> List Rect
colStep n i xoff gp bw usable colh byF fs =
  if i >= n then Nil
  else
    let ww = if i + 1 == n then usable - xoff else if byF then rdiv (usable * nth i fs) 1000 else rdiv usable n in
    let next = xoff + ww + (if i + 1 < n then gp else 0) in
    Cons (Rect { rx = gp + xoff + bw, ry = gp + bw, rw = imax 1 (ww - 2 * bw), rh = colh })
      (colStep n (i + 1) next gp bw usable colh byF fs)

-- the column widths a resize starts from: the monitor's, else equal ones (thousandths)
colSnap :: List Int -> Int -> List Int
colSnap fs n = if length fs == n then copyInts fs else evenCols n n

copyInts :: List Int -> List Int
copyInts xs = copy xs

evenCols :: Int -> Int -> List Int
evenCols k n = if k <= 0 then Nil else Cons (1000 / imax 1 n) (evenCols (k - 1) n)

-- rwl's col resize: the boundary right of column `i` moved by `d` thousandths, the column and
-- its right neighbour sharing what they had, neither under 5% of the width
colDrag :: List Int -> Int -> Int -> List Int
colDrag fs i d =
  let a = nth i fs in
  let b = nth (i + 1) fs in
  let mn = imin 50 ((a + b) / 2) in
  let d2 = imax (mn - a) (imin (b - mn) d) in
  colSet fs i 0 (a + d2) (a + b - (a + d2))

colSet :: List Int -> Int -> Int -> Int -> Int -> List Int
colSet fs i j l r = case fs of
  Nil -> Nil
  Cons f rest ->
    Cons (if j == i then l else if j == i + 1 then r else f) (colSet rest i (j + 1) l r)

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
  arrangeMon wm (curMon wm) + arrangeMons wm (mons wm) + placeOthers wm (clients wm)
    + borders wm (clients wm)

arrangeMons :: Wm -> List Mon -> Int
arrangeMons wm ms = case ms of
  Nil -> 0
  Cons m rest -> arrangeMon wm m + arrangeMons wm rest

-- monitor `m`'s tiled windows by its layout, at its corner
arrangeMon :: Wm -> Mon -> Int
arrangeMon wm m =
  let ids = tiledIds (mmid m) (mtags m) (clients wm) in
  place (mmx m) (mmy m) ids (layoutRects wm m (length ids) (indexOf (focus wm) ids 0))

-- the border of a tiled window on monitor `m`: as the layouts, none on a lone tiled window, nor
-- in monocle
tiledBorder :: Wm -> Mon -> Int
tiledBorder wm m =
  let n = length (tiledIds (mmid m) (mtags m) (clients wm)) in
  if n > 1 && nth (mlay m) (lays wm) /= 1 then border wm else 0

-- each shown window's border: the focused one's in `focusColor`, none when fullscreen
borders :: Wm -> List Client -> Int
borders wm cs = case cs of
  Nil -> 0
  Cons c rest ->
    let w = cid c in
    let bw = if not (shown wm c) || cfull c then 0
             else if cfloat c then border wm else tiledBorder wm (monOf wm (cmon c)) in
    let color = if w == focus wm then focusColor wm else borderColor wm in
    coreSetBorder w bw color + borders wm rest

place :: Int -> Int -> List Int -> List Rect -> Int
place ox oy ws rs = case ws of
  Nil -> 0
  Cons w restW -> case rs of
    Nil -> 0
    Cons r restR -> corePlace w (ox + rx r) (oy + ry r) (rw r) (rh r) 0 + place ox oy restW restR

placeOthers :: Wm -> List Client -> Int
placeOthers wm cs = case cs of
  Nil -> 0
  Cons c rest ->
    let w = cid c in
    let m = monOf wm (cmon c) in
    let done =
          if not (shown wm c) then coreHide w
          else if cfull c then corePlace w (mmx m) (mmy m) (mmw m) (mmh m) 3
          else if cfloat c && fw c > 0 then corePlace w (fx c) (fy c) (fw c) (fh c) 1
          -- (rwl's: a floating window — a scratchpad, a dialog — at the size it chooses, centred)
          else if cfloat c then corePlace w (mmx m) (mmy m) (mmw m) (mmh m) 2
          else 0 in
    done + placeOthers wm rest

-- ─── rwl's overview ────────────────────────────────────────────────────────────────────────────
-- The windows shown on this monitor, or (`all`) every window by its lowest tag, scratchpads left
-- out, in rwl's grid over the monitor's work area: √n columns, the cells sharing it less `ovPad`
-- around and between them, each labelled with a hint to type (a key of `ovKeys`, two each when
-- there are more windows than keys). Again: closed. The core draws it; the keys typed while it
-- is open come here (event 21, `ovKey`) and a click picks the window under it (event 15). A pick
-- is shown: its monitor selected, its tags viewed unless they are, the focus.
-- `ovCells` the cells in order, `ovTyped` the hint typed so far, `ovSel` the cell the arrows
-- reached (-1: none).
data OvCell = OvCell { ovWin :: Int, ovHint :: String }

overview :: Wm -> Bool -> Wm
overview wm all =
  if coreOverviewClose == 1 then ovReset wm
  else
    let ws = if all then byTag wm 0 else visibleIds (mid wm) (tagset wm) (filter (\c -> strLen (cscratch c) == 0) (clients wm)) in
    let n = length ws in
    let cells = ovCellsOf ws 0 n (ovKeys wm) in
    do
      _ <- ovPlace wm cells 0 n
      _ <- coreOverviewToggle (mid wm)
      wm { ovCells = cells, ovTyped = "", ovSel = -1 }

ovReset :: Wm -> Wm
ovReset wm = wm { ovCells = Nil, ovTyped = "", ovSel = -1 }

ovCellsOf :: List Int -> Int -> Int -> String -> List OvCell
ovCellsOf ws i n hk = case ws of
  Nil -> Nil
  Cons w rest -> Cons (OvCell { ovWin = w, ovHint = hintAt i n hk }) (ovCellsOf rest (i + 1) n hk)

-- the `i`-th of `n` hints: a key each while they last, else two (rwl's; none past k × k)
hintAt :: Int -> Int -> String -> String
hintAt i n hk =
  let k = strLen hk in
  if k == 0 then ""
  else if n <= k then chr (charAt i hk)
  else if i >= k * k then ""
  else chr (charAt (i / k) hk) ++ chr (charAt (mod i k) hk)

-- the smallest c with c × c ≥ n
ceilSqrt :: Int -> Int -> Int
ceilSqrt n c = if c * c >= n then c else ceilSqrt n (c + 1)

-- each cell to the core, in its place in the grid
ovPlace :: Wm -> List OvCell -> Int -> Int -> Int
ovPlace wm cells i n = case cells of
  Nil -> 0
  Cons c rest ->
    let pad = ovPad wm in
    let cs = imax 1 (ceilSqrt n 1) in
    let rows = imax 1 ((n + cs - 1) / cs) in
    let cw = imax 1 ((ow wm - pad) / cs - pad) in
    let ch = imax 1 ((oh wm - pad) / rows - pad) in
    let x = mx wm + pad + (cw + pad) * mod i cs in
    let y = my wm + pad + (ch + pad) * (i / cs) in
    coreOverviewAdd (ovWin c) x y cw ch (ovHint c) + ovPlace wm rest (i + 1) n

-- a key while the overview is open (`hov` the window under the pointer, or 0): Escape closes it,
-- Return picks the one cell the typed hint matches, else the selected one, else the one under the
-- pointer; the arrows move the selection, BackSpace unsays a character, and a hint typed whole
-- picks its window (a character no hint goes on with is ignored)
ovKey :: Wm -> Int -> Int -> Wm
ovKey wm sym hov = case sym of
  65307 -> ovClose wm
  65293 -> ovEnter wm hov
  65288 -> ovShow (wm { ovTyped = substr 0 (imax 0 (strLen (ovTyped wm) - 1)) (ovTyped wm) })
  _ ->
    if sym >= 65361 && sym <= 65364 then ovArrow wm (sym == 65363 || sym == 65364)
    else if sym > 32 && sym < 127 then ovType wm (ovTyped wm ++ toLower (chr sym))
    else wm

ovClose :: Wm -> Wm
ovClose wm = do
  _ <- coreOverviewClose
  ovReset wm

ovPick :: Wm -> Int -> Wm
ovPick wm w = picked (ovClose wm) w

ovShow :: Wm -> Wm
ovShow wm = do
  _ <- coreOverviewShow (ovTyped wm) (ovSel wm)
  wm

ovEnter :: Wm -> Int -> Wm
ovEnter wm hov =
  let t = ovTyped wm in
  let ms = filter (\c -> hasPrefix t (ovHint c)) (ovCells wm) in
  if strLen t > 0 && length ms == 1 then ovPick wm (ovWinAt 0 ms)
  else if ovSel wm >= 0 then ovPick wm (ovWinAt (ovSel wm) (ovCells wm))
  else if hov /= 0 then ovPick wm hov
  else wm

ovWinAt :: Int -> List OvCell -> Int
ovWinAt i cs = case cs of
  Nil -> 0
  Cons c rest -> if i == 0 then ovWin c else ovWinAt (i - 1) rest

ovArrow :: Wm -> Bool -> Wm
ovArrow wm fwd =
  let n = length (ovCells wm) in
  let s = ovSel wm in
  if n == 0 then wm
  else
    let s2 = if s < 0 then (if fwd then 0 else n - 1) else if fwd then mod (s + 1) n else mod (s + n - 1) n in
    ovShow (wm { ovTyped = "", ovSel = s2 })

ovType :: Wm -> String -> Wm
ovType wm t =
  if any (\c -> hasPrefix t (ovHint c)) (ovCells wm) then
    case find (\c -> ovHint c == t) (ovCells wm) of
      Just c -> ovPick wm (ovWin c)
      Nothing -> ovShow (wm { ovTyped = t })
  else wm

-- every window whose lowest tag is `i`, then `i + 1`, …
byTag :: Wm -> Int -> List Int
byTag wm i = if i >= ntags wm then Nil else lowestTag i (clients wm) ++ byTag wm (i + 1)

lowestTag :: Int -> List Client -> List Int
lowestTag i cs = case cs of
  Nil -> Nil
  Cons c rest ->
    if ctags c /= 0 && strLen (cscratch c) == 0 && lowBit (ctags c) 0 == i then Cons (cid c) (lowestTag i rest)
    else lowestTag i rest

-- An app asked for window `w` to be focused (xdg-activation): marked urgent; shown and focused
-- when the request came from an input in the focused app (rwl's, as dwl's urgent).
activated :: Wm -> Int -> Bool -> Wm
activated wm w may =
  if w == focus wm then wm
  else
    let wm2 = wm { clients = change w (Urgent True) (clients wm) } in
    if may then picked wm2 w else wm2

picked :: Wm -> Int -> Wm
picked wm w =
  let wm2 = selectMon wm (monOfClient w (clients wm)) in
  let t = tagsOf w (clients wm2) in
  let wm3 = if t == 0 || (t .&. tagset wm2) /= 0 then wm2 else view wm2 t in
  let wm4 = focusOn wm3 w in
  wm4 { wantWarp = True }

-- ─── rwl's bar ─────────────────────────────────────────────────────────────────────────────────
-- Each monitor's status for the bar (the core writes rwl's status lines; only what changed): the
-- window focused there — the focus on the selected monitor, the first one shown on another — its
-- fullscreen / floating, the monitor selected or not, its tags (occupied, viewed, the window's),
-- its layout's symbol.
barStatus :: Wm -> Int
barStatus wm = monStatus wm (curMon wm) + monsStatus wm (mons wm)

monsStatus :: Wm -> List Mon -> Int
monsStatus wm ms = case ms of
  Nil -> 0
  Cons m rest -> monStatus wm m + monsStatus wm rest

monStatus :: Wm -> Mon -> Int
monStatus wm m =
  let here = mmid m == mid wm in
  let vis = visibleIds (mmid m) (mtags m) (clients wm) in
  let w = if here && elem (focus wm) vis then focus wm else headOr 0 vis in
  coreBarStatus (mmid m) w (flagOf w True (clients wm)) (flagOf w False (clients wm))
    (if here then 1 else 0) (occupied (mmid m) (clients wm)) (mtags m) (tagsOf w (clients wm))
    (urgentTags (mmid m) (clients wm))
    (layoutSym wm (mlay m))

-- the tags of monitor `m`'s urgent windows
urgentTags :: Int -> List Client -> Int
urgentTags m cs = foldl (\t c -> if cmon c == m && curgent c then t .|. ctags c else t) 0 cs

-- window `w`'s fullscreen (`full`) or floating flag, as 0 / 1
flagOf :: Int -> Bool -> List Client -> Int
flagOf w full cs = case cs of
  Nil -> 0
  Cons c rest ->
    if cid c == w then (if (if full then cfull c else cfloat c) then 1 else 0) else flagOf w full rest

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
-- `SpawnCmd c` runs the shell command `c`; `ViewTagSpawn m` views tags `m` and, when nothing is
-- on them, runs that tag's auto_spawn command; `MoveGrab` / `ResizeGrab` are button bindings.
data Act
  = Spawn | Kill | FocusStack Int | IncNmaster Int | SetMfact Int | Zoom | ViewPrev
  | ViewNextOcc Int | SetLayout Int | CycleLayout | ToggleFloating | ToggleFullscreen
  | View Int | ToggleView Int | TagTo Int | ToggleTag Int | Quit | NoAct
  | SpawnCmd String | ViewTagSpawn Int | ToggleGaps | Reload | MoveGrab | ResizeGrab | Chvt Int
  | FocusMon Int | TagMon Int
  | ToggleScratch String String | FocusScratch String String | FocusMatchScratch String String
  | ResetLayout | TogglePassthrough | SendKeys String | ToggleBar | BarPrompt
  | TogglePip | MovePip | ToggleOverview Bool | FocusUrgent | Lock | Call String

act :: Wm -> Act -> Wm
act wm a = case a of
  Spawn -> spawnTerm wm
  Kill -> closeFocused wm
  FocusStack d -> focusOn wm (neighbour d (focus wm) (visibleIds (mid wm) (tagset wm) (clients wm)))
  IncNmaster d -> wm { nmaster = imax 0 (nmaster wm + d) }
  SetMfact d -> if mfact wm + d < 5 || mfact wm + d > 95 then wm else wm { mfact = mfact wm + d }
  Zoom -> zoom wm
  ViewPrev -> view wm 0
  ViewNextOcc d -> view wm (nextOccupied wm d)
  SetLayout l -> setLayout wm l
  CycleLayout -> setLayout wm (mod (layout wm + 1) (imax 1 (length (lays wm))))
  ToggleFloating -> changeFocused wm FlipFloat
  ToggleFullscreen -> changeFocused wm FlipFull
  View m -> view wm m
  ToggleView m -> toggleView wm m
  TagTo m -> tagTo wm m
  ToggleTag m -> toggleTag wm m
  Quit -> wm { quit = True }
  NoAct -> wm
  SpawnCmd c -> do
    _ <- coreSpawn c
    wm
  ViewTagSpawn m -> viewTagSpawn wm m
  ToggleGaps -> wm { gapsOn = not (gapsOn wm) }
  Reload -> reload wm
  MoveGrab -> wm
  ResizeGrab -> wm
  Chvt n -> do
    _ <- coreChvt n
    wm
  FocusMon d -> focusMon wm d
  TagMon d -> tagMon wm d
  ToggleScratch k c -> warpAfter (toggleScratch wm k c)
  FocusScratch k c -> warpAfter (focusScratch wm k c)
  FocusMatchScratch k c -> warpAfter (matchScratch wm k c)
  ResetLayout -> resetLayout wm
  TogglePassthrough -> do
    _ <- coreSetPassthrough (if passthrough wm then 0 else 1)
    wm { passthrough = not (passthrough wm) }
  SendKeys ks -> do
    _ <- coreSendKeys ks
    wm
  -- rwl's: the bar shown / hidden, the gaps with it; its prompt (a launcher) on the selected screen
  ToggleBar -> do
    _ <- coreBarCommand "all toggle-visibility"
    wm { gapsOn = not (gapsOn wm) }
  BarPrompt -> do
    _ <- coreBarCommand "selected prompt"
    wm
  -- rwl's pip: the focused window shown small in a corner of this monitor (again: off)
  TogglePip -> do
    _ <- corePipToggle (focus wm) (mid wm)
    wm
  MovePip -> do
    _ <- corePipMove
    wm
  ToggleOverview all -> overview wm all
  FocusUrgent -> focusUrgent wm
  -- rwl's screen locker (the core's)
  Lock -> do
    _ <- coreLock
    wm
  -- rwl's `call`: a function of the config's Lua (its actions come back as events 19 and 20)
  Call f -> do
    _ <- coreCall f
    wm

-- rwl's focus_urgent: the urgent window most recently focused (else the first), its monitor
-- selected, its tags viewed there, focused
focusUrgent :: Wm -> Wm
focusUrgent wm =
  let u = latestIn (recent wm) (urgentIds (clients wm)) (headOr 0 (urgentIds (clients wm))) in
  if u == 0 then wm
  else
    let wm2 = selectMon wm (monOfClient u (clients wm)) in
    let t = tagsOf u (clients wm2) in
    focusOn (if t == 0 then wm2 else view wm2 t) u

urgentIds :: List Client -> List Int
urgentIds cs = case cs of
  Nil -> Nil
  Cons c rest -> if curgent c then Cons (cid c) (urgentIds rest) else urgentIds rest

-- rwl's view_tag_spawn: view tags `m`; when no window is on them, run the first tag's auto_spawn
viewTagSpawn :: Wm -> Int -> Wm
viewTagSpawn wm m =
  let mm = m .&. allTags wm in
  let busy = (occupied (mid wm) (clients wm) .&. mm) /= 0 in
  let cmd = autoCmd (lowBit mm 0 + 1) (autos wm) in
  if busy || mm == 0 || strLen cmd == 0 then view wm m
  else do
    _ <- coreSpawn cmd
    view wm m

autoCmd :: Int -> List Auto -> String
autoCmd t xs = case xs of
  Nil -> ""
  Cons a rest -> if atag a == t then acmd a else autoCmd t rest

-- dwl's setlayout: a negative index goes back to the previous layout; with per-tag layouts, the
-- layout set on a single tag is pinned there (until reset_layout)
setLayout :: Wm -> Int -> Wm
setLayout wm l =
  let wm2 =
        if l < 0 then wm { layout = prevLayout wm, prevLayout = layout wm }
        else if l == layout wm then wm
        else wm { layout = l, prevLayout = layout wm } in
  if length (pertags wm2) == 0 || not (single (tagset wm2)) then wm2
  else wm2 { pins = Cons (Pin { pmon = mid wm2, ptg = lowBit (tagset wm2) 0 + 1, plt = layout wm2 })
                         (unpin (mid wm2) (lowBit (tagset wm2) 0 + 1) (pins wm2)) }

-- ─── per-tag layouts (rwl's pertag_layouts) ─────────────────────────────────────────────────────
-- A tag's layout: fixed (`pfixed`, the first of `pnames`), or by the number of tiled windows (the
-- n-th of `pnames`, the last beyond); a name is a layout kind ("tile", …) or `#i` an index. A
-- layout set by hand on a single tag is pinned there (`Pin`), until reset_layout.
data Pertag = Pertag { ptag :: Int, pfixed :: Bool, pnames :: List String }
data Pin = Pin { pmon :: Int, ptg :: Int, plt :: Int }

single :: Int -> Bool
single t = t /= 0 && (t .&. (t - 1)) == 0

-- the pinned layout of tag `t` on monitor `m` (-1 none)
pinOf :: Int -> Int -> List Pin -> Int
pinOf m t ps = case ps of
  Nil -> -1
  Cons p rest -> if pmon p == m && ptg p == t then plt p else pinOf m t rest

unpin :: Int -> Int -> List Pin -> List Pin
unpin m t ps = case ps of
  Nil -> Nil
  Cons p rest -> if pmon p == m && ptg p == t then rest else Cons p (unpin m t rest)

-- is tag `t`'s rule a fixed layout?
pertagFixed :: Int -> List Pertag -> Bool
pertagFixed t ps = case ps of
  Nil -> False
  Cons p rest -> if ptag p == t then pfixed p else pertagFixed t rest

-- the layout tag `t`'s rule names for `n` tiled windows ("" none)
pertagName :: Int -> Int -> List Pertag -> String
pertagName t n ps = case ps of
  Nil -> ""
  Cons p rest -> if ptag p == t then nameAt n (pnames p) else pertagName t n rest

-- the `i`-th name, the last beyond the end
nameAt :: Int -> List String -> String
nameAt i ns = case ns of
  Nil -> ""
  Cons n rest -> if i <= 0 || length rest == 0 then n else nameAt (i - 1) rest

-- a layout's index in the configured list, by its kind's name or as `#i`
layoutIndex :: Wm -> String -> Int
layoutIndex wm name =
  if strLen name > 0 && charAt 0 name == 35 then readSigned (substr 1 (strLen name - 1) name)
  else posOf (kindNamed name) (lays wm) 0

posOf :: Int -> List Int -> Int -> Int
posOf k xs i = case xs of
  Nil -> 0
  Cons x rest -> if x == k then i else posOf k rest (i + 1)

-- the layout of a single viewed tag, set without pinning (as dwl's setlayout)
quietLayout :: Wm -> Int -> Wm
quietLayout wm l = if l == layout wm || l < 0 then wm else wm { layout = l, prevLayout = layout wm }

-- After the view changed: a single tag's pinned layout, else its fixed one.
pertagView :: Wm -> Wm
pertagView wm =
  let t = lowBit (tagset wm) 0 + 1 in
  if length (pertags wm) == 0 || not (single (tagset wm)) then wm
  else
    let p = pinOf (mid wm) t (pins wm) in
    if p >= 0 then quietLayout wm p
    else if pertagFixed t (pertags wm) then quietLayout wm (layoutIndex wm (pertagName t 0 (pertags wm)))
    else wm

-- Before a layout pass: a single unpinned tag laid out by its window count.
pertagCount :: Wm -> Wm
pertagCount wm =
  let t = lowBit (tagset wm) 0 + 1 in
  let n = length (tiledIds (mid wm) (tagset wm) (clients wm)) in
  let name = pertagName t (imax 0 (n - 1)) (pertags wm) in
  if length (pertags wm) == 0 || not (single (tagset wm)) || pinOf (mid wm) t (pins wm) >= 0
     || pertagFixed t (pertags wm) || strLen name == 0 then wm
  else quietLayout wm (layoutIndex wm name)

-- rwl's reset_layout: the tag's pin dropped, its rule applied again
resetLayout :: Wm -> Wm
resetLayout wm =
  let t = lowBit (tagset wm) 0 + 1 in
  if not (single (tagset wm)) then wm
  else pertagView (wm { pins = unpin (mid wm) t (pins wm) })

-- ─── scratchpads (rwl's: a window a rule gave a scratch key) ────────────────────────────────────
-- the window with scratch key `k` (0: none)
scratchOf :: String -> List Client -> Int
scratchOf k cs = case cs of
  Nil -> 0
  Cons c rest -> if strLen k > 0 && cscratch c == k then cid c else scratchOf k rest

-- …or, for the "matching" kind, one whose app id contains the command's first word
matchingOf :: String -> String -> List Client -> Int
matchingOf k app cs = case cs of
  Nil -> 0
  Cons c rest ->
    if (strLen k > 0 && cscratch c == k) || (strLen app > 0 && coreMatches (cid c) 0 app == 1) then cid c
    else matchingOf k app rest

-- shown on the selected monitor's view and focused; hidden (no tags), the focus to the next one
showScratch :: Wm -> Int -> Wm
showScratch wm w = focusOn (wm { clients = toMon w (mid wm) (tagset wm) (clients wm) }) w

hideScratch :: Wm -> Int -> Wm
hideScratch wm w = refocus (wm { clients = toMon w (mid wm) 0 (clients wm) })

isShownHere :: Wm -> Int -> List Client -> Bool
isShownHere wm w cs = case cs of
  Nil -> False
  Cons c rest -> if cid c == w then visibleOn (mid wm) (tagset wm) c else isShownHere wm w rest

-- toggle_scratch: shown → hidden, hidden → shown; none yet: its command runs
toggleScratch :: Wm -> String -> String -> Wm
toggleScratch wm k cmd =
  let w = scratchOf k (clients wm) in
  if w == 0 then spawnCmd wm cmd
  else if isShownHere wm w (clients wm) then hideScratch wm w
  else showScratch wm w

-- focus_or_toggle_scratch: focused → hidden, else shown and focused
focusScratch :: Wm -> String -> String -> Wm
focusScratch wm k cmd =
  let w = scratchOf k (clients wm) in
  if w == 0 then spawnCmd wm cmd
  else if focus wm == w then hideScratch wm w
  else showScratch wm w

-- focus_or_toggle_matching_scratch: as toggle_scratch, over the scratchpad or a window of its
-- program (the command's first word)
matchScratch :: Wm -> String -> String -> Wm
matchScratch wm k cmd =
  let w = matchingOf k (headWord cmd) (clients wm) in
  if w == 0 then spawnCmd wm cmd
  else if isShownHere wm w (clients wm) then hideScratch wm w
  else showScratch wm w

spawnCmd :: Wm -> String -> Wm
spawnCmd wm cmd = do
  _ <- coreSpawn cmd
  wm

headWord :: String -> String
headWord s = let i = findSpace s 0 in if i < 0 then s else substr 0 i s

findSpace :: String -> Int -> Int
findSpace s i = if i >= strLen s then -1 else if charAt i s == 32 then i else findSpace s (i + 1)

changeFocused :: Wm -> Change -> Wm
changeFocused wm ch = if focus wm == 0 then wm else wm { clients = change (focus wm) ch (clients wm) }

-- dwl's view: the tags `m` (0: the previous view), the current view remembered
-- (rwl's tag transition: the core slides the windows of the view left out, the new ones in)
view :: Wm -> Int -> Wm
view wm m = viewing True wm m

-- (`slide`: the core told, for rwl's tag transition; a view a new window's rule switches to
-- shows at once instead — the core keeps the old frame until the window has drawn, so it opens
-- straight on its tag, in its place)
viewing :: Bool -> Wm -> Int -> Wm
viewing slide wm m =
  let mm = m .&. allTags wm in
  let nt = if mm == 0 then prevTags wm else mm in
  if mm == tagset wm then wm
  else do
    _ <- if slide then coreTagSwitch (mid wm) (tagset wm) nt else 0
    pertagView (refocus (remember (wm { tagset = nt, prevTags = tagset wm }) (tagset wm)))

toggleView :: Wm -> Int -> Wm
toggleView wm m =
  let t = xor (tagset wm) (m .&. allTags wm) in
  if t == 0 then wm else refocus (remember (wm { tagset = t }) (tagset wm))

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
  stepOccupied (occupied (mid wm) (clients wm)) cur (mod (cur + d + n) n) d n

stepOccupied :: Int -> Int -> Int -> Int -> Int -> Int
stepOccupied occ start j d n =
  if j == start then shiftL 1 start
  else if (occ .&. shiftL 1 j) /= 0 then shiftL 1 j
  else stepOccupied occ start (mod (j + d + n) n) d n

-- After the view or a window's tags changed: keep the focus if its window still shows, else the
-- first window that does.
refocus :: Wm -> Wm
refocus wm =
  let vis = visibleIds (mid wm) (tagset wm) (clients wm) in
  if focus wm /= 0 && elem (focus wm) vis then wm
  else focusOn wm (latestIn (recent wm) vis (headOr 0 vis))

-- the window focused most recently among `vis` (dwl's focus stack), else `d`
latestIn :: List Int -> List Int -> Int -> Int
latestIn rs vis d = case rs of
  Nil -> d
  Cons r rest -> if elem r vis then r else latestIn rest vis d

-- dwl's zoom: the focused tiled window becomes the master; the master gives way to the next one
zoom :: Wm -> Wm
zoom wm =
  let ids = tiledIds (mid wm) (tagset wm) (clients wm) in
  let f = focus wm in
  let target = if headOr 0 ids == f then nth 1 ids else f in
  if f == 0 || not (elem f ids) || target == 0 then wm
  else focusOn (wm { clients = toFront target (clients wm) }) target

-- Focus `w` (0: nothing) and remember it; a window on another monitor selects that monitor.
focusOn :: Wm -> Int -> Wm
focusOn wm w =
  let m = monOfClient w (clients wm) in
  let wm2 = if w /= 0 && m /= 0 && m /= mid wm then selectMon wm m else wm in
  if w == focus wm2 then wm2
  else do
    _ <- coreFocus w
    -- (focused, a window is no longer urgent; `w` 0 matches none)
    wm2 { focus = w, clients = change w (Urgent False) (clients wm2)
        , recent = bump w (recent wm2) }

-- `w` first in the focus history (0: none, the history as it was)
bump :: Int -> List Int -> List Int
bump w rs = let rest = filter (\r -> r /= w) rs in if w == 0 then rest else Cons w rest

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
-- (`kapp`: only while a window whose app id contains it is focused; "" any window)
data Key = Key { kmods :: Int, ksym :: Int, kact :: Act, kapp :: String }

keyTable :: Int -> List Key
keyTable m =
  [ Key { kmods = m, ksym = 65293, kapp = "", kact = Spawn }            -- Return
  , Key { kmods = m, ksym = 113, kapp = "", kact = Kill }               -- q
  , Key { kmods = m, ksym = 106, kapp = "", kact = FocusStack 1 }       -- j
  , Key { kmods = m, ksym = 107, kapp = "", kact = FocusStack (-1) } -- k
  , Key { kmods = m, ksym = 108, kapp = "", kact = SetMfact 5 }         -- l
  , Key { kmods = m, ksym = 104, kapp = "", kact = SetMfact (-5) }   -- h
  , Key { kmods = m, ksym = 105, kapp = "", kact = IncNmaster 1 }       -- i
  , Key { kmods = m, ksym = 117, kapp = "", kact = IncNmaster (-1) } -- u
  , Key { kmods = m, ksym = 122, kapp = "", kact = Zoom }               -- z
  , Key { kmods = m, ksym = 92, kapp = "", kact = ViewPrev }            -- backslash
  , Key { kmods = m, ksym = 65307, kapp = "", kact = ViewNextOcc 1 }    -- Escape
  , Key { kmods = m + 1, ksym = 65307, kapp = "", kact = ViewNextOcc (-1) }
  , Key { kmods = m, ksym = 65289, kapp = "", kact = CycleLayout }      -- Tab
  , Key { kmods = m, ksym = 116, kapp = "", kact = SetLayout 0 }        -- t
  , Key { kmods = m, ksym = 111, kapp = "", kact = SetLayout 1 }        -- o
  , Key { kmods = m, ksym = 99, kapp = "", kact = SetLayout 2 }         -- c
  , Key { kmods = m, ksym = 110, kapp = "", kact = SetLayout 3 }        -- n
  , Key { kmods = m, ksym = 100, kapp = "", kact = SetLayout 4 }        -- d
  , Key { kmods = m, ksym = 97, kapp = "", kact = SetLayout (-1) }   -- a
  , Key { kmods = m, ksym = 32, kapp = "", kact = ToggleFloating }      -- space
  , Key { kmods = 0, ksym = 65480, kapp = "", kact = ToggleFullscreen } -- F11
  , Key { kmods = m, ksym = 48, kapp = "", kact = View (-1) }        -- 0: every tag
  , Key { kmods = m + 1, ksym = 48, kapp = "", kact = TagTo (-1) }
  , Key { kmods = m + 1, ksym = 101, kapp = "", kact = Quit }           -- Shift+e
  ] ++ tagKeys m 1

-- dwl's TAGKEYS for tags 1…9
tagKeys :: Int -> Int -> List Key
tagKeys m i =
  if i > 9 then Nil
  else
    let t = shiftL 1 (i - 1) in
    Key { kmods = m, ksym = 48 + i, kapp = "", kact = View t }
      : Key { kmods = m + 4, ksym = 48 + i, kapp = "", kact = ToggleView t }
      : Key { kmods = m + 1, ksym = 48 + i, kapp = "", kact = TagTo t }
      : Key { kmods = m + 5, ksym = 48 + i, kapp = "", kact = ToggleTag t }
      : tagKeys m (i + 1)

-- binding `i` (1-based) is the i-th key of the table
bindKeys :: Int -> List Key -> ()
bindKeys i ks = case ks of
  Nil -> ()
  Cons k rest -> do
    _ <- coreBindKeyApp (kmods k) (ksym k) i (kapp k)
    _ <- if isPassthrough (kact k) then corePassthroughKey i else 0
    bindKeys (i + 1) rest

isPassthrough :: Act -> Bool
isPassthrough a = case a of
  TogglePassthrough -> True
  _ -> False

-- the same for buttons (`ksym` an evdev code: 0x110 left, 0x111 right, …); a move / resize is
-- the core's grab (-1 / -2), the others come back as event 11
bindButtons :: Int -> List Key -> ()
bindButtons i bs = case bs of
  Nil -> ()
  Cons b rest -> do
    _ <- coreBindButtonApp (kmods b) (ksym b) (grabBinding i (kact b)) (kapp b)
    bindButtons (i + 1) rest

grabBinding :: Int -> Act -> Int
grabBinding i a = case a of
  MoveGrab -> -1
  ResizeGrab -> -2
  _ -> i

-- dwl's: Mod + left button moves, Mod + right button resizes
defaultButtons :: Int -> List Key
defaultButtons m =
  [ Key { kmods = m, ksym = 0x110, kapp = "", kact = MoveGrab }, Key { kmods = m, ksym = 0x111, kapp = "", kact = ResizeGrab } ]

bindAll :: Wm -> ()
bindAll wm = do
  bindKeys 1 (keys wm)
  bindButtons 1 (buttons wm)

keyAct :: Int -> List Key -> Act
keyAct i ks = case ks of
  Nil -> NoAct
  Cons k rest -> if i == 1 then kact k else keyAct (i - 1) rest

-- ─── reacting to the core's events ──────────────────────────────────────────────────────────────
-- A new window goes on top of the stack — the master. The rules it matches (dwl's: every one
-- that matches) give its tags (else the viewed ones), make it float, and with switch_to_tag view
-- its tags; it takes the focus when it shows.
-- rwl's `on_window_rule` (the config's Lua, run by the core as the window came) may override
-- each: its tags, floating, the monitor (an index, left to right), switch_to_tag, the scratch key.
opened :: Wm -> Int -> Wm
opened wm w =
  let ro = coreOverrides w in
  let ot = roTags ro .&. allTags wm in
  let ofl = roFloat ro in
  let osw = roSwitch ro in
  let omi = roMon ro in
  let osk = roScratch ro in
  let om = if omi >= 0 && omi < length (monIds wm) then nth omi (monIds wm) else mid wm in
  let rt = if ot /= 0 then ot else ruleTags w (rules wm) .&. allTags wm in
  let tags = if rt == 0 then monTags wm om else rt in
  let floats = if ofl >= 0 then ofl == 1 else ruleFloat w (rules wm) || coreWantsFloat w == 1 in
  let sk = if osk > 0 then chr osk else ruleScratch w (rules wm) in
  let c = Client { cid = w, cmon = om, ctags = tags, cfloat = floats, cfull = False
                 , fx = 0, fy = 0, fw = 0, fh = 0, cscratch = sk, curgent = False
                 , cback = 0 } in
  let wm1 = wm { clients = Cons c (clients wm) } in
  let sw = if osw >= 0 then osw == 1 else ruleSwitch w (rules wm1) in
  let switched = om == mid wm1 && rt /= 0 && sw && tags /= tagset wm1 in
  -- (the view left behind is remembered: closing the window goes back there)
  let wm2 = if switched then viewing False (wm1 { clients = change w (Back (tagset wm1)) (clients wm1) }) tags else wm1 in
  let wm3a = if om == mid wm2 && (tags .&. tagset wm2) /= 0 then focusOn wm2 w else wm2 in
  -- (rwl's warp: onto the new window when it took the focus)
  let wm3 = wm3a { wantWarp = wantWarp wm3a || focus wm3a == w } in
  do
    -- rwl's on_window_open runs now: what it asks comes as events this round, before the layout
    _ <- coreWindowOpened w om tags (if floats then 1 else 0)
    if test wm3 > 0 then wm3 { test = test wm3 - 1 } else wm3

-- ─── window rules (rwl's `rules`: an app id or a title containing a pattern) ───────────────────
data Rule = Rule
  { rtitle :: Bool, rpat :: String, rtags :: Int, rswitch :: Bool, rfloat :: Bool, rscratch :: String }

-- the scratchpad key of the first matching rule that gives one
ruleScratch :: Int -> List Rule -> String
ruleScratch w rs = case rs of
  Nil -> ""
  Cons r rest -> if strLen (rscratch r) > 0 && ruleMatches w r then rscratch r else ruleScratch w rest

ruleMatches :: Int -> Rule -> Bool
ruleMatches w r = coreMatches w (if rtitle r then 1 else 0) (rpat r) == 1

ruleTags :: Int -> List Rule -> Int
ruleTags w rs = case rs of
  Nil -> 0
  Cons r rest -> (if ruleMatches w r then rtags r else 0) .|. ruleTags w rest

ruleFloat :: Int -> List Rule -> Bool
ruleFloat w rs = any (\r -> rfloat r && ruleMatches w r) rs

ruleSwitch :: Int -> List Rule -> Bool
ruleSwitch w rs = any (\r -> rswitch r && rtags r /= 0 && ruleMatches w r) rs

-- rwl's auto_spawn: the command run by view_tag_spawn on an empty tag
data Auto = Auto { atag :: Int, acmd :: String }

-- ─── the config: rwl's config.lua ──────────────────────────────────────────────────────────────
-- The core runs it (Lua 5.4, as rwl) and writes what is read here as lines of tab-separated fields
-- (`axrwl_load_config`). AXRWL_CONFIG names the file (default ~/.config/axrwl/config.lua, else
-- rwl's ~/.config/rwl/config.lua, under $XDG_CONFIG_HOME when set; `none`:
-- the built-in keys and settings). Read: the keys and buttons, the rules, auto_spawn, the layouts'
-- order and symbols, tags.number, windows.{follow, border_px, gaps_px, smart_gaps, border_color,
-- focus_color}, monitor_rules.{mfact, nmaster, layout} (the rule of a screen no rule names; each
-- screen's own through `coreMonRule`), cursor.mouse_focus; startup_cmds the core runs once. The
-- actions not ported yet are named
-- once on stderr and left unbound (the key reaches the window).
configPath :: Int -> String
configPath d =
  let p = getEnv "AXRWL_CONFIG" in
  if strLen p > 0 then p
  else
    let mine = configHome 0 ++ "/axrwl/config.lua" in
    if fileExists mine == 1 then mine else configHome 0 ++ "/rwl/config.lua"

configHome :: Int -> String
configHome d =
  let x = getEnv "XDG_CONFIG_HOME" in
  if strLen x > 0 then x else getEnv "HOME" ++ "/.config"

-- `wm` with the config's tables and settings, or the built-in ones; then AXRWL_GAPS and
-- AXRWL_BORDER, when set, over the config's
configure :: Wm -> Wm
configure wm =
  let path = configPath 0 in
  let base = builtin wm in
  let wm2 = if path == "none" || fileExists path == 0 then base else loaded path base in
  wm2 { gaps = envInt "AXRWL_GAPS" (gaps wm2), border = envInt "AXRWL_BORDER" (border wm2) }

-- the config at `path` run by the core into a file, then read over `base`
loaded :: String -> Wm -> Wm
loaded path base = do
  let out = runtimeDir 0 ++ "/axrwl-config"
  let n = coreLoadConfig path out
  if n < 0 then base
  else fromConfig (base { keys = Nil, buttons = Nil, lays = Nil, lsyms = Nil }) (lines (readFile out))

runtimeDir :: Int -> String
runtimeDir d = let r = getEnv "XDG_RUNTIME_DIR" in if strLen r == 0 then "/tmp" else r

builtin :: Wm -> Wm
builtin wm =
  wm { keys = keyTable (modk wm), buttons = defaultButtons (modk wm), rules = Nil, autos = Nil
     , lays = [0, 1, 2, 3, 4, 5, 6], lsyms = Nil, pertags = Nil }

-- the lines folded in; lists are built backwards, then put in the config's order (the first
-- binding of a combination wins); a config without keys or layouts keeps the built-in ones
fromConfig :: Wm -> List String -> Wm
fromConfig wm ls = case ls of
  Nil ->
    let ks = reverse (keys wm) in
    let bs = reverse (buttons wm) in
    let ys = reverse (lays wm) in
    let ss = reverse (lsyms wm) in
    wm { keys = if length ks == 0 then keyTable (modk wm) else ks
       , lsyms = if length ys == 0 then Nil else ss
       , buttons = if length bs == 0 then defaultButtons (modk wm) else bs
       , rules = reverse (rules wm), autos = reverse (autos wm)
       , lays = if length ys == 0 then [0, 1, 2, 3, 4, 5, 6] else ys }
  Cons l rest -> fromConfig (configLine wm (splitOn 9 l)) rest

fieldAt :: Int -> List String -> String
fieldAt i fs = case fs of
  Nil -> ""
  Cons f rest -> if i == 0 then f else fieldAt (i - 1) rest

intAt :: Int -> List String -> Int
intAt i fs = readSigned (fieldAt i fs)

configLine :: Wm -> List String -> Wm
configLine wm fs =
  let kind = fieldAt 0 fs in
  if kind == "set" then setting wm (fieldAt 1 fs) (intAt 2 fs)
  else if kind == "layout" then wm { lays = Cons (kindNamed (fieldAt 1 fs)) (lays wm), lsyms = Cons (fieldAt 2 fs) (lsyms wm) }
  else if kind == "key" || kind == "button" then
    -- kind mods code action arg cmd scratch_key app_id
    bound wm (fieldAt 3 fs) (actionOf (fieldAt 3 fs) (intAt 4 fs) (fieldAt 5 fs) (fieldAt 6 fs))
      (kind == "key") (intAt 1 fs) (intAt 2 fs) (fieldAt 7 fs)
  else if kind == "rule" then
    wm { rules = Cons (Rule { rtitle = fieldAt 1 fs == "title", rpat = fieldAt 2 fs, rtags = intAt 3 fs
                            , rswitch = intAt 4 fs /= 0, rfloat = intAt 5 fs /= 0
                            , rscratch = fieldAt 6 fs }) (rules wm) }
  else if kind == "pertag" then
    wm { pertags = Cons (Pertag { ptag = intAt 1 fs, pfixed = intAt 2 fs /= 0
                                , pnames = splitOn 44 (fieldAt 3 fs) }) (pertags wm) }
  else if kind == "ovkeys" then wm { ovKeys = fieldAt 1 fs }
  else if kind == "autospawn" then
    wm { autos = Cons (Auto { atag = intAt 1 fs, acmd = fieldAt 2 fs }) (autos wm) }
  else wm

-- a key (`isKey`) or button binding, unless its action is not ported yet (named on stderr)
bound :: Wm -> String -> Maybe Act -> Bool -> Int -> Int -> String -> Wm
bound wm name a isKey m code app = case a of
  Nothing ->
    if hasStr name (unported wm) then wm
    else do
      _ <- ePutStrLn ("axrwl: config: action " ++ name ++ " is not supported yet (left unbound)")
      wm { unported = Cons name (unported wm) }
  Just x ->
    let k = Key { kmods = m, ksym = code, kapp = app, kact = x } in
    if isKey then wm { keys = Cons k (keys wm) } else wm { buttons = Cons k (buttons wm) }

hasStr :: String -> List String -> Bool
hasStr x xs = any (\y -> y == x) xs

setting :: Wm -> String -> Int -> Wm
setting wm name v = case name of
  "tags" -> wm { ntags = imax 1 (imin 31 v) }
  "follow" -> wm { follow = v /= 0 }
  "border_px" -> wm { border = v }
  "gaps_px" -> wm { gaps = v }
  "smart_gaps" -> wm { smartGaps = v /= 0 }
  "border_color" -> wm { borderColor = v }
  "focus_color" -> wm { focusColor = v }
  "mfact" -> wm { mfact = imax 5 (imin 95 v), defMf = imax 5 (imin 95 v) }
  "nmaster" -> wm { nmaster = imax 0 v, defNm = imax 0 v }
  "layout" -> wm { layout = imax 0 v, prevLayout = imax 0 v, defLay = imax 0 v }
  "mouse_focus" -> wm { sloppy = v /= 0 }
  "auto_back_empty_tag" -> wm { autoBack = v /= 0 }
  "warp_cursor" -> wm { warpOn = v /= 0 }
  "overview_padding" -> wm { ovPad = imax 0 v }
  _ -> wm

-- rwl's action names (the step of set_mfact in percent, set_layout's "toggle" as -1)
actionOf :: String -> Int -> String -> String -> Maybe Act
actionOf name a cmd skey = case name of
  "spawn" -> Just (SpawnCmd cmd)
  "kill_client" -> Just Kill
  "focus_stack" -> Just (FocusStack a)
  "inc_nmaster" -> Just (IncNmaster a)
  "set_mfact" -> Just (SetMfact a)
  "zoom" -> Just Zoom
  "view_prev" -> Just ViewPrev
  "view_next_occ_tag" -> Just (ViewNextOcc a)
  "set_layout" -> Just (SetLayout a)
  "cycle_layout" -> Just CycleLayout
  "toggle_floating" -> Just ToggleFloating
  "toggle_fullscreen" -> Just ToggleFullscreen
  "view" -> Just (View a)
  "toggle_view" -> Just (ToggleView a)
  "tag" -> Just (TagTo a)
  "toggle_tag" -> Just (ToggleTag a)
  "view_tag_spawn" -> Just (ViewTagSpawn a)
  "toggle_gaps" -> Just ToggleGaps
  "reload_config" -> Just Reload
  "quit" -> Just Quit
  "chvt" -> Just (Chvt a)
  "toggle_scratch" -> Just (ToggleScratch skey cmd)
  "focus_or_toggle_scratch" -> Just (FocusScratch skey cmd)
  "focus_or_toggle_matching_scratch" -> Just (FocusMatchScratch skey cmd)
  "reset_layout" -> Just ResetLayout
  "toggle_passthrough" -> Just TogglePassthrough
  "send_keys" -> Just (SendKeys cmd)
  "toggle_bar" -> Just ToggleBar
  "toggle_pip" -> Just TogglePip
  "move_pip" -> Just MovePip
  "toggle_overview" -> Just (ToggleOverview False)
  "toggle_overview_all" -> Just (ToggleOverview True)
  "bar_prompt" -> Just BarPrompt
  "lock" -> Just Lock
  "call" -> if strLen cmd > 0 then Just (Call cmd) else Nothing
  "focus_mon" -> Just (FocusMon a)
  "tag_mon" -> Just (TagMon a)
  "move" -> Just MoveGrab
  "resize" -> Just ResizeGrab
  _ -> Nothing

-- reload_config: the config read again and bound anew (the windows stay where they are)
reload :: Wm -> Wm
reload wm = do
  _ <- coreClearBindings
  _ <- coreBarCommand "all reload"
  let wm2 = configure wm
  bindAll wm2
  wm2

-- A closed window leaves the list; the focus goes to the first window shown.
closed :: Wm -> Int -> Wm
closed wm w =
  let m = monOfClient w (clients wm) in
  let back = backOf w (clients wm) in
  -- (a closing floating window — a dialog — or one not shown does not move the view)
  let trigger = autoBack wm && isShown wm w (clients wm) && not (isFloat w (clients wm)) in
  let wm2 = wm { clients = dropClient w (clients wm), phase = if phase wm == 1 then 2 else phase wm
               , recent = filter (\r -> r /= w) (recent wm) } in
  let wm3 = if focus wm2 == w then refocus (wm2 { focus = 0 }) else wm2 in
  -- (rwl's warp: onto what has the focus now, when the window closed was shown)
  let shown = isShown wm w (clients wm) in
  let wm4 = if trigger then autoBackOn wm3 m back else wm3 in
  wm4 { wantWarp = wantWarp wm4 || shown }

-- ─── auto_back_empty_tag (rwl's) ───────────────────────────────────────────────────────────────
-- A view's change remembered: the view left, `old`, at the head of the monitor's history (once;
-- 16 kept).
data Hist = Hist { hmon :: Int, htags :: Int }

remember :: Wm -> Int -> Wm
remember wm old =
  if old == tagset wm || old == 0 then wm
  else wm { hist = Cons (Hist { hmon = mid wm, htags = old }) (takeHist 15 (forget (mid wm) old (hist wm))) }

forget :: Int -> Int -> List Hist -> List Hist
forget m t hs = case hs of
  Nil -> Nil
  Cons h rest -> if hmon h == m && htags h == t then forget m t rest else Cons h (forget m t rest)

takeHist :: Int -> List Hist -> List Hist
takeHist n hs = if n <= 0 then Nil else case hs of
  Nil -> Nil
  Cons h rest -> Cons h (takeHist (n - 1) rest)

-- a window of monitor `m` on the tags `t`
hasWindows :: Int -> Int -> List Client -> Bool
hasWindows m t cs = any (\c -> cmon c == m && (ctags c .&. t) /= 0) cs

-- the newest view of monitor `m`'s history, other than `cur`, with a window on it (0 none)
histTarget :: Int -> Int -> List Hist -> List Client -> Int
histTarget m cur hs cs = case hs of
  Nil -> 0
  Cons h rest ->
    if hmon h == m && htags h /= cur && hasWindows m (htags h) cs then htags h else histTarget m cur rest cs

-- the tags of monitor `m`'s first window (0 none)
firstTags :: Int -> List Client -> Int
firstTags m cs = case cs of
  Nil -> 0
  Cons c rest -> if cmon c == m && ctags c /= 0 then ctags c else firstTags m rest

backOf :: Int -> List Client -> Int
backOf w cs = case cs of
  Nil -> 0
  Cons c rest -> if cid c == w then cback c else backOf w rest

isFloat :: Int -> List Client -> Bool
isFloat w cs = case cs of
  Nil -> False
  Cons c rest -> if cid c == w then cfloat c else isFloat w rest

isShown :: Wm -> Int -> List Client -> Bool
isShown wm w cs = case cs of
  Nil -> False
  Cons c rest -> if cid c == w then shown wm c else isShown wm w rest

-- Monitor `m`'s view left empty by a close: it goes to the view the window's rule switched away
-- from, else the newest view of its history with windows, else its previous view, else its first
-- window's tags (rwl's order); the view replaces the empty one (the previous view stays).
autoBackOn :: Wm -> Int -> Int -> Wm
autoBackOn wm m back =
  if m == 0 then wm
  else if m /= mid wm then
    let here = mid wm in
    selectMon (autoBackOn (selectMon wm m) m back) here
  else
    let cur = tagset wm in
    if cur == 0 || hasWindows m cur (clients wm) then wm
    else
      let t = backTarget wm m back cur in
      let wm2 = wm { hist = forget m cur (hist wm) } in
      if t == 0 then wm2 else refocus (pertagView (wm2 { tagset = t }))

-- the view to go back to from the empty view `cur` of monitor `m` (0 none), in rwl's order
backTarget :: Wm -> Int -> Int -> Int -> Int
backTarget wm m back cur =
  let p = prevTags wm in
  if back /= 0 && back /= cur && hasWindows m back (clients wm) then back
  else
    let h = histTarget m cur (hist wm) (clients wm) in
    if h /= 0 then h
    else if p /= 0 && p /= cur && hasWindows m p (clients wm) then p
    else firstTags m (clients wm)

-- One event (its kind and arguments, as the core filled them), traced on stderr with
-- AXRWL_DEBUG=1.
event :: Wm -> Buffer a -> Wm
event wm ev = do
  _ <- trace ("event " ++ showInt (evKind ev) ++ " " ++ showInt (ev0 ev) ++ " " ++ showInt (ev1 ev))
  react wm ev

trace :: String -> IO ()
trace msg = if getEnv "AXRWL_DEBUG" == "1" then ePutStrLn msg else putStr ""

react :: Wm -> Buffer a -> Wm
react wm ev = case evKind ev of
  1 -> opened wm (ev0 ev)
  2 -> closed wm (ev0 ev)
  3 -> act wm (keyAct (ev0 ev) (keys wm))
  4 -> outputAt wm (ev0 ev) (ev1 ev) (ev2 ev) (ev3 ev) (ev4 ev)
  5 -> wm { quit = True }
  6 -> focusOn wm (ev0 ev)
  7 -> hovered wm (ev0 ev)
  8 -> grabStart wm (ev0 ev) (ev1 ev) (ev2 ev) (ev3 ev)
  9 -> grabMotion wm (ev0 ev) (ev1 ev)
  10 -> grabEnd wm
  11 -> act wm (keyAct (ev0 ev) (buttons wm))
  13 -> outputGone wm (ev0 ev)
  14 -> if sloppy wm && gmode wm == 0 then selectMon wm (ev0 ev) else wm
  15 -> picked (ovReset wm) (ev0 ev)
  17 -> activated wm (ev0 ev) (ev1 ev /= 0)
  18 -> fullRequest wm (ev0 ev) (ev1 ev /= 0)
  20 -> winCommand wm (ev0 ev) (ev1 ev) (ev2 ev)
  21 -> ovKey wm (ev0 ev) (ev1 ev)
  22 -> msgLine wm coreCommandText
  _ -> wm

-- ─── rwl's command socket (`axrwl msg`, the core's ipc.rs) ────────────────────────────────────────
-- A command line (event 22): from `axrwl msg` (the core keeps its own: chvt, spawn, wallpaper,
-- lock, resume, and the queries) or a Lua hook. rwl's `msg` names — `view`, `toggleview` and
-- `setlayout` per screen (`[selected|all|NAME] VALUE`), `setmfact` a fraction (`+0.05`) — and
-- else the config's action names (`toggle_overview`, `focus_stack 1`, …): whatever a key can do.
msgLine :: Wm -> String -> Wm
msgLine wm line =
  let ws = filter (\w -> strLen w > 0) (splitOn 32 line) in
  let cmd = fieldAt 0 ws in
  let args = drop 1 ws in
  if strLen cmd == 0 then wm
  else if cmd == "view" || cmd == "toggleview" || cmd == "setlayout" then perOutput wm cmd args
  else case msgAction cmd args of
    Just a -> act wm a
    Nothing -> do
      _ <- ePutStrLn ("axrwl: msg: unknown command: " ++ cmd)
      wm

-- `view [OUTPUT] TAGS` (and toggleview, setlayout): on the selected screen, every screen (`all`)
-- or the one named, the selection then put back
perOutput :: Wm -> String -> List String -> Wm
perOutput wm cmd args =
  let n = length args in
  let out = if n >= 2 then fieldAt 0 args else "selected" in
  let v = readSigned (fieldAt (n - 1) args) in
  if n == 0 then wm
  else if out == "selected" then act wm (screenAct cmd v)
  else if out == "all" then onMons wm (Cons (mid wm) (map (\m -> mmid m) (mons wm))) cmd v
  else
    let m = coreOutputId out in
    if m == 0 then wm else onMon wm m cmd v

screenAct :: String -> Int -> Act
screenAct cmd v = case cmd of
  "view" -> View v
  "toggleview" -> ToggleView v
  _ -> SetLayout v

onMons :: Wm -> List Int -> String -> Int -> Wm
onMons wm ms cmd v = foldl (\w m -> onMon w m cmd v) wm ms

-- done on monitor `m`, the selection then put back (the focus, moved by the command there, back
-- to a window shown here)
onMon :: Wm -> Int -> String -> Int -> Wm
onMon wm m cmd v =
  if m == mid wm then act wm (screenAct cmd v)
  else if hasMon m (mons wm) then
    let here = mid wm in
    refocus (selectMon (act (selectMon wm m) (screenAct cmd v)) here)
  else wm

-- rwl's `msg` names, else the config's
msgAction :: String -> List String -> Maybe Act
msgAction cmd args =
  let a = readSigned (fieldAt 0 args) in
  case cmd of
    "tag" -> Just (TagTo a)
    "toggletag" -> Just (ToggleTag a)
    "focusstack" -> Just (FocusStack a)
    "incnmaster" -> Just (IncNmaster a)
    "viewnextocctag" -> Just (ViewNextOcc a)
    "focusmon" -> Just (FocusMon a)
    "tagmon" -> Just (TagMon a)
    "viewtag_spawn" -> Just (ViewTagSpawn a)
    "setmfact" -> Just (SetMfact (percentOf (fieldAt 0 args)))
    "cyclelayout" -> Just CycleLayout
    "zoom" -> Just Zoom
    "viewprev" -> Just ViewPrev
    "killclient" -> Just Kill
    "togglefloating" -> Just ToggleFloating
    "togglefullscreen" -> Just ToggleFullscreen
    "togglepassthrough" -> Just TogglePassthrough
    "reloadconfig" -> Just Reload
    "quit" -> Just Quit
    "focusurgent" -> Just FocusUrgent
    "togglebar" -> Just ToggleBar
    "barprompt" -> Just BarPrompt
    "togglegaps" -> Just ToggleGaps
    "resetlayout" -> Just ResetLayout
    _ -> actionOf cmd a (strJoin " " (drop 1 args)) ""

-- a fraction (`0.05`, `-0.1`, `+0.055`) in percent, rounded (rwl's mfact step)
percentOf :: String -> Int
percentOf s =
  let neg = strLen s > 0 && charAt 0 s == 45 in
  let body = if strLen s > 0 && (charAt 0 s == 45 || charAt 0 s == 43) then substr 1 (strLen s - 1) s else s in
  let dot = strIndex 46 body in
  let whole = fromMaybe 0 (readInt (if dot < 0 then body else substr 0 dot body)) in
  let frac = if dot < 0 then "" else substr (dot + 1) (strLen body - dot - 1) body in
  let d i = if i < strLen frac then charAt i frac - 48 else 0 in
  let p = whole * 100 + d 0 * 10 + d 1 + (if d 2 >= 5 then 1 else 0) in
  if neg then -p else p

-- A Lua hook's action on window `w` (event 20; the core's hooks.rs): 1 its tags, 2 floating or
-- not, 3 focused, 4 fullscreen or not, 5 tags toggled, 6 to the next / previous monitor, 7 focused
-- with the pointer on it, 8 its scratch key (a character, 0 none).
winCommand :: Wm -> Int -> Int -> Int -> Wm
winCommand wm code w a =
  if not (hasClient w (clients wm)) then wm
  else case code of
    1 ->
      let mm = a .&. allTags wm in
      if mm == 0 then wm else refocus (wm { clients = change w (SetTags mm) (clients wm) })
    2 -> if isFloat w (clients wm) == (a /= 0) then wm else wm { clients = change w FlipFloat (clients wm) }
    3 -> focusOn wm w
    4 -> fullRequest wm w (a /= 0)
    5 ->
      let t = xor (tagsOf w (clients wm)) (a .&. allTags wm) in
      if t == 0 then wm else refocus (wm { clients = change w (SetTags t) (clients wm) })
    6 ->
      let from = monOfClient w (clients wm) in
      let t = neighbour a from (monIds wm) in
      if t == from || t == 0 then wm
      else refocus (wm { clients = toMon w t (monTags wm t) (clients wm) })
    7 -> do
      let wm2 = focusOn wm w
      let g = coreWindowBox w
      _ <- coreWarp (boxX g + boxW g / 2) (boxY g + boxH g / 2)
      wm2
    8 -> wm { clients = change w (Scratch (if a > 0 then chr a else "")) (clients wm) }
    _ -> wm

-- each window's state for the core's queries (`clients`, `info`, `watch`)
clientStates :: List Client -> Int
clientStates cs = case cs of
  Nil -> 0
  Cons c rest ->
    coreClientState (cid c) (cmon c) (ctags c) (if cfloat c then 1 else 0) (if cfull c then 1 else 0)
      (if curgent c then 1 else 0) + clientStates rest

-- ─── the mouse: Mod + left button moves a window, Mod + right button resizes it (dwl) ──────────
-- The pointer entered window `w`: it takes the focus (unless a grab is under way).
hovered :: Wm -> Int -> Wm
hovered wm w = if sloppy wm && gmode wm == 0 then focusOn wm w else wm

-- rwl's grabs. Moving: the window floats where it was (a tiled one leaves the layout until the
-- button is let go) and follows the pointer. Resizing: a floating window's bottom-right corner
-- follows the pointer (down to 50 x 50); a tiled one resizes the master area instead, by the
-- pointer's way across the screen (down for bstack; in col the boundary right of the grabbed
-- column moves, as rwl; monocle has nothing to resize). The window takes the focus; a fullscreen
-- one stays put.
grabStart :: Wm -> Int -> Int -> Int -> Int -> Wm
grabStart wm w b x y =
  if isFull w (clients wm) then wm
  else do
    let g = coreWindowBox w
    let gx = boxX g
    let gy = boxY g
    let gw = boxW g
    let gh = boxH g
    let wasFloat = isFloat w (clients wm)
    let moving = b == 1
    let ch = if moving || wasFloat then Float gx gy gw gh else Keep
    let wm2 = wm { clients = change w ch (clients wm), gmode = if moving then 1 else 2, gid = w
                 , gpx = x, gpy = y, gwx = gx, gwy = gy, gww = gw, gwh = gh, gfloat = wasFloat }
    grabCols (grabMf (focusOn wm2 w)) w

-- (the master width when the grab starts, on the window's monitor)
grabMf :: Wm -> Wm
grabMf wm = wm { gmf = mfact wm }

-- (the column widths then, and the window's column — rwl's col resize)
grabCols :: Wm -> Int -> Wm
grabCols wm w =
  let ids = tiledIds (mid wm) (tagset wm) (clients wm) in
  wm { gci = indexOf w ids 0, gcols = colSnap (cols wm) (length ids) }

-- the pointer at `x`,`y` during a grab
grabMotion :: Wm -> Int -> Int -> Wm
grabMotion wm x y =
  let dx = x - gpx wm in
  let dy = y - gpy wm in
  if gmode wm == 1 then
    wm { clients = change (gid wm) (Float (gwx wm + dx) (gwy wm + dy) (gww wm) (gwh wm)) (clients wm) }
  else if gmode wm == 2 && gfloat wm then
    wm { clients = change (gid wm) (Float (gwx wm) (gwy wm) (imax 50 (gww wm + dx)) (imax 50 (gwh wm + dy))) (clients wm) }
  else if gmode wm == 2 then
    let k = kindOf wm in
    let d = if k == 5 then dy * 100 / imax 1 (oh wm) else dx * 100 / imax 1 (ow wm) in
    if k == 2 then colMotion wm dx
    else if k == 1 then wm else wm { mfact = imax 5 (imin 95 (gmf wm + d)) }
  else wm

colMotion :: Wm -> Int -> Wm
colMotion wm dx =
  if gci wm + 1 >= length (gcols wm) then wm
  else wm { cols = colDrag (gcols wm) (gci wm) (dx * 1000 / imax 1 (ow wm)) }

-- the button let go: a tiled window that was moved goes back to the layout (rwl's end_grab)
grabEnd :: Wm -> Wm
grabEnd wm =
  if gmode wm == 1 && not (gfloat wm) && isFloat (gid wm) (clients wm)
  then wm { gmode = 0, clients = change (gid wm) FlipFloat (clients wm) }
  else wm { gmode = 0 }

-- a window asked to be fullscreen (`on`) or not any more (a video player's `f`)
fullRequest :: Wm -> Int -> Bool -> Wm
fullRequest wm w on =
  if not (hasClient w (clients wm)) || isFull w (clients wm) == on then wm
  else wm { clients = change w FlipFull (clients wm) }

hasClient :: Int -> List Client -> Bool
hasClient w cs = any (\c -> cid c == w) cs

-- Every event queued, then the layout once.
drain :: Wm -> Wm
drain wm = do
  let ev = coreEvent
  if evKind ev == 0
    then do
      let wm1 = pertagCount wm
      _ <- arrange wm1
      let wm2 = warpNow wm1
      _ <- barStatus wm2
      _ <- clientStates (clients wm2)
      wm2
    else drain (event wm ev)

-- ─── test mode ──────────────────────────────────────────────────────────────────────────────────
-- The layout, the view, then each window in tiling order: `id x y w h` (`*` when focused, `F`
-- floating, `U` fullscreen, `bN` its border when it has one, `mN` its monitor when there are
-- several — the selected one's id follows the view), or `id -` when hidden.
report :: Wm -> IO ()
report wm = do
  let many = length (mons wm) > 0
  putStrLn (layoutSymbol (kindOf wm) ++ " tags " ++ showInt (tagset wm)
    ++ (if many then " mon " ++ showInt (mid wm) else ""))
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
  -- (`kb!`: the keyboard is not where the focus is — on this window though unfocused, or away
  -- from this focused one)
  let kb = coreKeyboardFocus 0 in
  let flags = (if w == focus wm then " *" else "") ++ (if cfloat c then " F" else "")
        ++ (if (w == focus wm) /= (kb == w) && kb >= 0 then " kb!" else "")
        ++ (if cfull c then " U" else "") ++ (if bw > 0 then " b" ++ showInt bw else "")
        ++ (if length (mons wm) > 0 then " m" ++ showInt (cmon c) else "") in
  if not (shown wm c) then showInt w ++ " -" ++ flags
  else showInt w ++ " " ++ showInt (coreGeometry w 0) ++ " " ++ showInt (coreGeometry w 1)
    ++ " " ++ showInt (coreGeometry w 2) ++ " " ++ showInt (coreGeometry w 3) ++ flags

-- one word of AXRWL_SCRIPT: `report`; the mouse, as the core reports it: `grab=1` / `grab=3`
-- (Mod + left / right button on the focused window, the pointer at 0,0), `drag=N` (the pointer
-- moved to N,N), `release`, `hover=ID` (the pointer entered window ID); `ptr=X*100000+Y` and
-- `btn=1`/`btn=0` (real pointer motion and left button, a drag and drop); `key=I` (the I-th key
-- of the table); `press=M*100000+SYM` (the key the core would take for those modifiers and keysym:
-- per-app keys, passthrough); or an action (`view=2`,
-- `layout=1`, `zoom`, …)
script :: Wm -> List String -> Wm
script wm ws = case ws of
  Nil -> wm
  Cons w rest ->
    let eq = strIndex 61 w in
    let name = if eq < 0 then w else substr 0 eq w in
    let arg = if eq < 0 then 0 else readSigned (substr (eq + 1) (strLen w - eq - 1) w) in
    if name == "report" then do
      let wm2 = pertagCount wm
      _ <- arrange wm2
      report wm2
      script wm2 rest
    else if name == "grab" then do
      _ <- arrange wm
      script (grabStart wm (focus wm) arg 0 0) rest
    else if name == "drag" then script (grabMotion wm arg arg) rest
    else if name == "release" then script (grabEnd wm) rest
    else if name == "hover" then script (hovered wm arg) rest
    else if name == "key" then script (act wm (keyAct arg (keys wm))) rest
    else if name == "overviewall" then script (act wm (ToggleOverview True)) rest
    else if name == "ovkey" then do
      _ <- coreOverviewKey arg
      script wm rest
    else if name == "events" then script (drain wm) rest
    else if name == "tap" then do
      _ <- coreTestTap arg
      script wm rest
    -- the pointer as a mouse moves it (`ptr=X*100000+Y`) and the left button (`btn=1` / `btn=0`),
    -- sent to the windows as real input (a drag and drop)
    else if name == "ptr" then do
      _ <- coreTestPointer (arg / 100000) (mod arg 100000)
      script wm rest
    else if name == "btn" then do
      _ <- coreTestButton arg
      script wm rest
    else if name == "pip" then script (act wm TogglePip) rest
    -- rwl's lock: put up, a key typed into it (a keysym), whether the session is locked
    else if name == "lock" then script (act wm Lock) rest
    else if name == "lockkey" then do
      _ <- coreTestLockKey arg
      script wm rest
    else if name == "locked" then do
      putStrLn ("locked " ++ showInt coreLocked)
      script wm rest
    else if name == "locks" then do
      let l = coreLocks
      putStrLn ("locks caps " ++ showInt (l .&. 1) ++ " num " ++ showInt (shiftR l 1 .&. 1)
                ++ " lights caps " ++ showInt (shiftR l 2 .&. 1) ++ " num " ++ showInt (shiftR l 3 .&. 1))
      script wm rest
    else if name == "pointer" then do
      let p = corePointerAt
      putStrLn ("pointer " ++ showInt (p / 100000) ++ " " ++ showInt (mod p 100000))
      script wm rest
    else if name == "wait" then script (waitRounds wm arg) rest
    else if name == "press" then script (pressed wm (coreLookupKey (arg / 100000) (mod arg 100000))) rest
    else script (act wm (scriptAct w)) rest

-- a key press as the core resolves it (binding `b`, 0: the key goes to the window)
pressed :: Wm -> Int -> Wm
pressed wm b = if b == 0 then wm else act wm (keyAct b (keys wm))

scriptAct :: String -> Act
scriptAct w =
  let eq = strIndex 61 w in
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
    "focusmon" -> FocusMon arg
    "tagmon" -> TagMon arg
    "resetlayout" -> ResetLayout
    _ -> NoAct

-- a whole number, perhaps negative (`readInt` takes digits only); 0 when it is not one
readSigned :: String -> Int
readSigned s =
  if strLen s > 0 && charAt 0 s == 45 then -(fromMaybe 0 (readInt (substr 1 (strLen s - 1) s)))
  else fromMaybe 0 (readInt s)


-- In test mode, once every window is placed: run the script, close the focused window; once it
-- is gone: print again and quit. `rounds` gives the clients a few more rounds to settle.
testStep :: Wm -> Wm
testStep wm =
  if test wm /= 0 then wm
  else if phase wm == 2 && rounds wm > 0 then wm { rounds = rounds wm - 1 }
  else if phase wm == 0 && strLen (getEnv "AXRWL_TEST_EXTRA") > 0 then do
    -- AXRWL_TEST_EXTRA: one more window once the terminals are in (a scratchpad to test)
    _ <- coreSpawn (getEnv "AXRWL_TEST_EXTRA")
    wm { test = 1, phase = 3 }
  else if phase wm == 0 || phase wm == 3 then do
    let wm2 = script wm (words (scriptText 0))
    _ <- coreClose (focus wm2)
    wm2 { phase = 1 }
  else if phase wm == 2 then do
    _ <- arrange wm
    report wm
    wm { quit = True }
  else wm

-- ─── rwl's warp_cursor ──────────────────────────────────────────────────────────────────────────
-- The pointer to the middle of the focused window (an empty view: of the monitor) after what moves
-- the focus without it — at the start, a window opening focused or a shown one closing, a
-- scratchpad shown or hidden, the overview's pick (focusmon goes to the monitor's middle):
-- `wantWarp` asks, and it is done once the layout has placed the windows (`drain`).
warpAfter :: Wm -> Wm
warpAfter wm = wm { wantWarp = True }

warpNow :: Wm -> Wm
warpNow wm =
  if not (wantWarp wm) then wm
  else if not (warpOn wm) then wm { wantWarp = False }
  else if focus wm /= 0 then do
    let g = coreWindowBox (focus wm)
    _ <- coreWarp (boxX g + boxW g / 2) (boxY g + boxH g / 2)
    wm { wantWarp = False }
  else do
    _ <- coreWarp (mx wm + ow wm / 2) (my wm + oh wm / 2)
    wm { wantWarp = False }

-- `n` rounds of the core's event loop (frames drawn meanwhile: pip, the overview)
waitRounds :: Wm -> Int -> Wm
waitRounds wm n = if n <= 0 then wm else do
  _ <- coreDispatch 16
  waitRounds (drain wm) (n - 1)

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
  -- `axrwl msg …`: a command to the running axrwl (rwl's `rwl msg`), the arguments one per line
  let args = getArgs 0
  if args == "msg" || hasPrefix "msg\n" args
    then exitWith (coreMsg (substr 4 (imax 0 (strLen args - 4)) args))
    else session 0

session :: Int -> IO ()
session d = do
  let headless = if getEnv "AXRWL_HEADLESS" == "1" then 1 else 0
  let n = envInt "AXRWL_TEST" 0
  let m = modBits 0
  let ok = coreInit headless 1280 720
  if ok == 0
    then die "axrwl: the compositor core did not start"
    else do
      let wm = configure (Wm { clients = Nil, focus = 0, mid = 0, mx = 0, my = 0, ow = 1280, oh = 720
              , mons = Nil, defNm = 1, defMf = 55, defLay = 0
              , tagset = 1, prevTags = 1, ntags = 9
              , layout = 0, prevLayout = 0, nmaster = 1, mfact = 55
              , gaps = 0, smartGaps = True, border = 1
              , follow = False, modk = m
              , borderColor = 0x99999955, focusColor = 0xdf73ffff, sloppy = True, gapsOn = True
              , keys = Nil, buttons = Nil, rules = Nil, autos = Nil, lays = Nil, lsyms = Nil, unported = Nil
              , pertags = Nil, pins = Nil, passthrough = False, autoBack = True, hist = Nil
              , gmode = 0, gid = 0, gpx = 0, gpy = 0, gwx = 0, gwy = 0, gww = 0, gwh = 0
              , gfloat = False, gmf = 55, recent = Nil, cols = Nil, gcols = Nil, gci = 0
              , ovCells = Nil, ovTyped = "", ovSel = -1, ovPad = 40, ovKeys = "asdfghjkl"
              , warpOn = True, wantWarp = True
              , quit = False, test = n, phase = if n > 0 then 0 else -1, rounds = 20 })
      bindAll wm
      startTerms n
      run wm
