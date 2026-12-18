-- axwl Proto — what the server answers to each request, pure. A client's state is its objects (a
-- table of object id and interface), its buffers (where in which pool their pixels are) and its
-- surfaces (the buffer attached, the frame callbacks waiting, the xdg role and whether it was
-- configured). A request comes in as a `Msg`; `handle` gives the new state, the event words to send
-- back, and the buffers a commit has just shown. What needs the operating system (the fd of a shm
-- pool, mapping it, reading a shown buffer's pixels) is the server's part (axwl.axi): it sees the
-- same messages first.
{-# PURE module #-}

import Wire

-- ─── interfaces ──────────────────────────────────────────────────────────────────────────────────
ifNone :: Int
ifNone = 0
ifDisplay :: Int
ifDisplay = 1
ifRegistry :: Int
ifRegistry = 2
ifCallback :: Int
ifCallback = 3
ifCompositor :: Int
ifCompositor = 4
ifShm :: Int
ifShm = 5
ifPool :: Int
ifPool = 6
ifBuffer :: Int
ifBuffer = 7
ifSurface :: Int
ifSurface = 8
ifRegion :: Int
ifRegion = 9
ifWmBase :: Int
ifWmBase = 10
ifPositioner :: Int
ifPositioner = 11
ifXdgSurface :: Int
ifXdgSurface = 12
ifSeat :: Int
ifSeat = 13
ifInput :: Int
ifInput = 14
ifSubcompositor :: Int
ifSubcompositor = 15
ifSubsurface :: Int
ifSubsurface = 16
ifToplevel :: Int
ifToplevel = 17
ifDataManager :: Int
ifDataManager = 18
ifDataDevice :: Int
ifDataDevice = 19
ifDataSource :: Int
ifDataSource = 20
ifOutput :: Int
ifOutput = 21
ifPointer :: Int
ifPointer = 22
ifKeyboard :: Int
ifKeyboard = 23
ifDecoManager :: Int
ifDecoManager = 24
ifDecoration :: Int
ifDecoration = 25

ifaceName :: Int -> String
ifaceName i = case i of
  1 -> "wl_display"
  2 -> "wl_registry"
  3 -> "wl_callback"
  4 -> "wl_compositor"
  5 -> "wl_shm"
  6 -> "wl_shm_pool"
  7 -> "wl_buffer"
  8 -> "wl_surface"
  9 -> "wl_region"
  10 -> "xdg_wm_base"
  11 -> "xdg_positioner"
  12 -> "xdg_surface"
  13 -> "wl_seat"
  14 -> "wl_touch"
  15 -> "wl_subcompositor"
  16 -> "wl_subsurface"
  17 -> "xdg_toplevel"
  18 -> "wl_data_device_manager"
  19 -> "wl_data_device"
  20 -> "wl_data_source"
  21 -> "wl_output"
  22 -> "wl_pointer"
  23 -> "wl_keyboard"
  24 -> "zxdg_decoration_manager_v1"
  25 -> "zxdg_toplevel_decoration_v1"
  _ -> "unknown"

-- the interface a global is bound as
ifaceCode :: String -> Int
ifaceCode s = case s of
  "wl_compositor" -> ifCompositor
  "wl_shm" -> ifShm
  "xdg_wm_base" -> ifWmBase
  "wl_seat" -> ifSeat
  "wl_subcompositor" -> ifSubcompositor
  "wl_data_device_manager" -> ifDataManager
  "wl_output" -> ifOutput
  "zxdg_decoration_manager_v1" -> ifDecoManager
  _ -> ifNone

-- ─── globals ─────────────────────────────────────────────────────────────────────────────────────
-- (name, interface, version) as wl_registry.global events to registry `r`
global :: Int -> Int -> String -> Int -> List Int
global r name iface v = msg r 0 (Cons name (strWords iface ++ [v]))

globalsTo :: Int -> List Int
globalsTo r =
  global r 1 "wl_compositor" 4 ++ global r 2 "wl_shm" 1 ++ global r 3 "xdg_wm_base" 1
    ++ global r 4 "wl_seat" 5 ++ global r 5 "wl_subcompositor" 1
    ++ global r 6 "wl_data_device_manager" 3 ++ global r 7 "wl_output" 3
    ++ global r 8 "zxdg_decoration_manager_v1" 1

-- the events a newly bound global sends (at the version the client asked for): wl_shm its formats
-- (argb8888, xrgb8888), wl_seat its capabilities (pointer | keyboard) and, from version 2, its name
bindEvents :: Int -> Int -> Int -> List Int
bindEvents i id v =
  if i == ifShm then msg id 0 [0] ++ msg id 0 [1]
  else if i == ifSeat then msg id 0 [3] ++ (if v >= 2 then msg id 1 (strWords "seat0") else Nil)
  else if i == ifOutput then outputEvents id v
  else Nil

-- the one output, headless: 1920x1080 at 60 Hz, 520x290 mm, scale 1. geometry(x, y, mm width,
-- mm height, subpixel, make, model, transform), mode(current | preferred, width, height, mHz),
-- then from version 2 scale(1) and done
outputEvents :: Int -> Int -> List Int
outputEvents id v =
  msg id 0 ([0, 0, 520, 290, 0] ++ strWords "axwl" ++ strWords "headless" ++ [0])
    ++ msg id 1 [3, 1920, 1080, 60000]
    ++ (if v >= 2 then msg id 3 [1] ++ msg id 2 Nil else Nil)

-- ─── state ───────────────────────────────────────────────────────────────────────────────────────
-- a wl_buffer: its pixels are `bh` rows of `bstride` bytes from `boff` in pool `bpool`
data Buf = Buf { bid :: Int, bpool :: Int, boff :: Int, bw :: Int, bh :: Int, bstride :: Int }

-- a wl_surface: the buffer attached since the last commit (0: none), the frame callbacks to fire
-- at the next commit, its xdg_surface and xdg_toplevel (0: none yet), whether the toplevel was
-- sent its first configure, the buffer it shows (0: none yet), the damage since the last commit
-- and the damage of the frame it shows (rectangles as x, y, w, h quads; see `addDamage`)
data Surf = Surf { sid :: Int, attached :: Int, frames :: List Int, xdg :: Int, top :: Int,
                   configured :: Bool, current :: Int, pdamage :: List Int, damage :: List Int }

-- a client's state: its objects, buffers and surfaces, the next serial; its wl_keyboards and
-- wl_pointers, the surface with its keyboard focus and the one under the pointer (0: none), the
-- version its wl_seat was bound at, the size of the keymap its keyboards are sent (the fd that
-- goes with it is the server's part), and the size its toplevels are given (0x0: they choose;
-- else they are told they are maximized and active)
data St = St { objs :: List (Int, Int), bufs :: List Buf, surfs :: List Surf, serial :: Int,
               keyboards :: List Int, pointers :: List Int, focus :: Int, pfocus :: Int,
               seatV :: Int, kmSize :: Int, cfgW :: Int, cfgH :: Int }

-- a new client: only wl_display (object 1) exists
fresh :: St
fresh = St [(1, ifDisplay)] Nil Nil 1 Nil Nil 0 0 1 0 0 0

ifaceOf :: Int -> List (Int, Int) -> Int
ifaceOf o t = fromMaybe ifNone (lookup o t)

without :: Int -> List (Int, Int) -> List (Int, Int)
without o t = filter (\p -> fst p /= o) t

bufOf :: Int -> List Buf -> Maybe Buf
bufOf o bs = find (\b -> bid b == o) bs

surfOf :: Int -> List Surf -> Maybe Surf
surfOf o ss = find (\s -> sid s == o) ss

-- the surface whose xdg_surface is `x`
surfOfXdg :: Int -> List Surf -> Maybe Surf
surfOfXdg x ss = find (\s -> xdg s == x) ss

-- the surfaces with surface `o` replaced
putSurf :: Surf -> List Surf -> List Surf
putSurf n ss = map (\s -> if sid s == sid n then n else s) ss

-- wl_display.delete_id: the client may reuse the id
deleted :: Int -> List Int
deleted o = msg 1 1 [o]

-- what a request gives: the state after it, the events, the buffers shown
data Out = Out { st :: St, events :: List Int, shown :: List Int }

-- the state with object `o` added as interface `i`
added :: Int -> Int -> St -> St
added o i s = s { objs = Cons (o, i) (objs s) }

-- object `o` destroyed by the client
destroyed :: Int -> St -> Out
destroyed o s = Out (s { objs = without o (objs s), bufs = filter (\b -> bid b /= o) (bufs s),
                         surfs = filter (\x -> sid x /= o) (surfs s),
                         keyboards = filter (\k -> k /= o) (keyboards s),
                         pointers = filter (\k -> k /= o) (pointers s),
                         focus = if focus s == o then 0 else focus s,
                         pfocus = if pfocus s == o then 0 else pfocus s })
                    (deleted o) Nil

quiet :: St -> Out
quiet s = Out s Nil Nil

-- ─── requests ────────────────────────────────────────────────────────────────────────────────────
handle :: St -> Msg -> Out
handle s m =
  let i = ifaceOf (obj m) (objs s) in
  let o = op m in
  let a = args m in
  let a0 = argAt 0 a in
  if i == ifDisplay then
    -- sync(callback): done at once, then the callback is gone; get_registry(registry)
    if o == 0 then Out s (msg a0 0 [serial s] ++ deleted a0) Nil
    else if o == 1 then Out (added a0 ifRegistry s) (globalsTo a0) Nil
    else quiet s
  else if i == ifRegistry then
    -- bind(name, interface, version, id)
    let rest = drop 1 a in
    let code = ifaceCode (argString rest) in
    let after = afterString rest in
    let s2 = if code == ifSeat then s { seatV = argAt 0 after } else s in
    Out (added (argAt 1 after) code s2) (bindEvents code (argAt 1 after) (argAt 0 after)) Nil
  else if i == ifCompositor then
    -- create_surface(id), create_region(id)
    if o == 0 then
      Out ((added a0 ifSurface s) { surfs = Cons (Surf a0 0 Nil 0 0 False 0 Nil Nil) (surfs s) }) Nil Nil
    else if o == 1 then quiet (added a0 ifRegion s)
    else quiet s
  else if i == ifShm then
    -- create_pool(id, fd, size): the fd is the server's part
    if o == 0 then quiet (added a0 ifPool s) else quiet s
  else if i == ifPool then
    -- create_buffer(id, offset, width, height, stride, format), destroy, resize(size)
    if o == 0 then
      Out ((added a0 ifBuffer s) { bufs = Cons (Buf a0 (obj m) (argAt 1 a) (argAt 2 a) (argAt 3 a)
                                                    (argAt 4 a)) (bufs s) }) Nil Nil
    else if o == 1 then destroyed (obj m) s
    else quiet s
  else if i == ifSurface then surfaceRequest s m
  else if i == ifWmBase then
    -- destroy, create_positioner(id), get_xdg_surface(id, surface), pong(serial)
    if o == 0 then destroyed (obj m) s
    else if o == 1 then quiet (added a0 ifPositioner s)
    else if o == 2 then case surfOf (argAt 1 a) (surfs s) of
      Just x -> quiet ((added a0 ifXdgSurface s) { surfs = putSurf (x { xdg = a0 }) (surfs s) })
      Nothing -> quiet (added a0 ifXdgSurface s)
    else quiet s
  else if i == ifXdgSurface then
    -- destroy, get_toplevel(id), get_popup, set_window_geometry, ack_configure(serial)
    if o == 0 then destroyed (obj m) s
    else if o == 1 then case surfOfXdg (obj m) (surfs s) of
      Just x -> quiet ((added a0 ifToplevel s) { surfs = putSurf (x { top = a0 }) (surfs s) })
      Nothing -> quiet (added a0 ifToplevel s)
    else quiet s
  else if i == ifSeat then
    -- get_pointer(id), get_keyboard(id), get_touch(id), release
    if o == 0 then quiet ((added a0 ifPointer s) { pointers = Cons a0 (pointers s) })
    else if o == 1 then newKeyboard a0 s
    else if o == 2 then quiet (added a0 ifInput s)
    else destroyed (obj m) s
  else if i == ifPointer then
    -- set_cursor(serial, surface, x, y): the cursor is not drawn; release (1)
    if o == 1 then destroyed (obj m) s else quiet s
  else if i == ifKeyboard then
    -- release (0)
    if o == 0 then destroyed (obj m) s else quiet s
  else if i == ifSubcompositor then
    -- destroy, get_subsurface(id, surface, parent)
    if o == 0 then destroyed (obj m) s
    else if o == 1 then quiet (added a0 ifSubsurface s)
    else quiet s
  else if i == ifDecoManager then
    -- destroy, get_toplevel_decoration(id, toplevel): always drawn by the server (mode 2)
    if o == 0 then destroyed (obj m) s
    else if o == 1 then Out (added a0 ifDecoration s) (msg a0 0 [2]) Nil
    else quiet s
  else if i == ifDecoration then
    -- destroy, set_mode(mode), unset_mode: the mode stays server-side
    if o == 0 then destroyed (obj m) s else Out s (msg (obj m) 0 [2]) Nil
  else if i == ifOutput then
    -- release (3, version 3)
    if o == 0 then destroyed (obj m) s else quiet s
  else if i == ifDataManager then
    -- create_data_source(id), get_data_device(id, seat)
    if o == 0 then quiet (added a0 ifDataSource s)
    else if o == 1 then quiet (added a0 ifDataDevice s)
    else quiet s
  else if i == ifDataDevice then
    -- start_drag, set_selection, release (2): no clipboard yet
    if o == 2 then destroyed (obj m) s else quiet s
  else if i == ifDataSource then
    -- offer, destroy (1), set_actions
    if o == 1 then destroyed (obj m) s else quiet s
  else if i == ifRegion || i == ifBuffer || i == ifPositioner || i == ifSubsurface
          || i == ifToplevel then
    -- destroy is request 0 of each
    if o == 0 then destroyed (obj m) s else quiet s
  else quiet s

-- wl_surface: destroy, attach(buffer, x, y), damage(x, y, w, h) 2, frame(callback), commit,
-- damage_buffer(x, y, w, h) 9; the rest (regions, scale, …) does not change what this server shows.
-- Surface and buffer coordinates are the same here (scale 1, no transform).
surfaceRequest :: St -> Msg -> Out
surfaceRequest s m =
  let o = op m in
  let a0 = argAt 0 (args m) in
  case surfOf (obj m) (surfs s) of
    Nothing -> quiet s
    Just x ->
      if o == 0 then destroyed (obj m) s
      else if o == 1 then quiet (s { surfs = putSurf (x { attached = a0 }) (surfs s) })
      else if o == 3 then
        quiet ((added a0 ifCallback s) { surfs = putSurf (x { frames = frames x ++ [a0] }) (surfs s) })
      else if o == 6 then commit s x
      else if o == 2 || o == 9 then
        let a = args m in
        let r = [signed a0, signed (argAt 1 a), signed (argAt 2 a), signed (argAt 3 a)] in
        quiet (s { surfs = putSurf (x { pdamage = addDamage r (pdamage x) }) (surfs s) })
      else quiet s

-- the most rectangles of damage kept for a frame: past them, the whole buffer counts as damaged
maxDamage :: Int
maxDamage = 16

-- the whole buffer as one rectangle (clipped to the buffer where it is used)
wholeDamage :: List Int
wholeDamage = [0, 0, 2147483647, 2147483647]

-- rectangle `r` (x, y, w, h) added to damage `ds`; an empty one is dropped
addDamage :: List Int -> List Int -> List Int
addDamage r ds =
  if argAt 2 r <= 0 || argAt 3 r <= 0 then ds
  else if length ds >= 4 * maxDamage then wholeDamage
  else ds ++ r

-- a commit: the attached buffer is shown and released, the frame callbacks fire; the first commit
-- of a toplevel is answered with its first configure (size 0x0: the client chooses), and its first
-- buffer gives it the keyboard focus when the client has none
commit :: St -> Surf -> Out
commit s x =
  let b = attached x in
  let shownNow = if b /= 0 then [b] else Nil in
  let release = if b /= 0 then msg b 0 Nil else Nil in
  let done = concatMap (\cb -> msg cb 0 [serial s] ++ deleted cb) (frames x) in
  let first = top x /= 0 && not (configured x) in
  let configure = if first then msg (top x) 0 (sizeArgs s) ++ msg (xdg x) 0 [serial s] else Nil in
  -- the damage goes with the buffer it describes; a commit without one shows nothing new
  let x2 = x { attached = 0, frames = Nil, configured = configured x || first,
               current = if b /= 0 then b else current x,
               damage = if b /= 0 then pdamage x else damage x, pdamage = Nil } in
  let objs2 = filter (\p -> not (elem (fst p) (frames x))) (objs s) in
  let s2 = s { objs = objs2, surfs = putSurf x2 (surfs s), serial = serial s + 1 } in
  -- a toplevel's first buffer takes the keyboard focus when the client has none
  if b /= 0 && top x /= 0 && configured x && current x == 0 && focus s == 0 then
    case focusSurface s2 (sid x) of
      Out s3 ev _ -> Out s3 (configure ++ release ++ done ++ ev) shownNow
  else Out s2 (configure ++ release ++ done) shownNow

-- xdg_toplevel.configure's arguments: the size (0x0: the client chooses) and no states (a
-- floating window)
sizeArgs :: St -> List Int
sizeArgs s = if cfgW s > 0 then [cfgW s, cfgH s, 0] else [0, 0, 0]

-- the client's toplevels told their new size (`w`x`h`)
reconfigure :: St -> Int -> Int -> Out
reconfigure s w h =
  let s2 = s { cfgW = w, cfgH = h } in
  let n = serial s in
  let tops = filter (\x -> top x /= 0 && configured x) (surfs s) in
  let ev = concatMap (\x -> msg (top x) 0 (sizeArgs s2) ++ msg (xdg x) 0 [n]) tops in
  Out (s2 { serial = n + 1 }) ev Nil

-- toplevel surface `o` alone told its new size `w`x`h` (its window resized by a drag); the size
-- new toplevels get stays
resizeTop :: St -> Int -> Int -> Int -> Out
resizeTop s o w h =
  let n = serial s in
  let tops = filter (\x -> sid x == o && top x /= 0 && configured x) (surfs s) in
  let ev = concatMap (\x -> msg (top x) 0 [w, h, 0] ++ msg (xdg x) 0 [n]) tops in
  Out (s { serial = n + 1 }) ev Nil

-- the damage of the frame the surface showing buffer `b` shows (x, y, w, h quads)
damageShowing :: Int -> St -> List Int
damageShowing b s = case find (\x -> current x == b) (surfs s) of
  Just x -> damage x
  Nothing -> wholeDamage

-- the toplevel surface showing buffer `b` (0: none, or not a toplevel)
topShowing :: Int -> St -> Int
topShowing b s = case find (\x -> current x == b && top x /= 0) (surfs s) of
  Just x -> sid x
  Nothing -> 0

-- whether surface `o` is a toplevel showing a buffer
isShownTop :: Int -> St -> Bool
isShownTop o s = any (\x -> sid x == o && top x /= 0 && current x /= 0) (surfs s)

-- the surface showing buffer `b` (0: none)
surfShowing :: Int -> St -> Int
surfShowing b s = case find (\x -> current x == b) (surfs s) of
  Just x -> sid x
  Nothing -> 0

-- ─── input ───────────────────────────────────────────────────────────────────────────────────────
-- wl_keyboard events: keymap(format, fd, size) 0, enter(serial, surface, keys) 1,
-- leave(serial, surface) 2, key(serial, time, key, state) 3, modifiers(serial, depressed, latched,
-- locked, group) 4, repeat_info(rate, delay) 5 (version 4). wl_pointer events: enter(serial,
-- surface, x, y) 0, leave(serial, surface) 1, motion(time, x, y) 2, button(serial, time, button,
-- state) 3, frame 5 (version 5). Coordinates are fixed-point (24.8), times in ms.

-- a new wl_keyboard `k`: its keymap (xkb v1; the fd goes with it), the repeat rate (25/s after
-- 600 ms) and, when the client has the focus, enter and modifiers
newKeyboard :: Int -> St -> Out
newKeyboard k s =
  let s2 = (added k ifKeyboard s) { keyboards = Cons k (keyboards s) } in
  let repeat = if seatV s >= 4 then msg k 5 [25, 600] else Nil in
  let enter = if focus s /= 0 then msg k 1 [serial s, focus s, 0] ++ msg k 4 [serial s, 0, 0, 0, 0]
              else Nil in
  Out (s2 { serial = serial s + 1 }) (msg k 0 [1, kmSize s] ++ repeat ++ enter) Nil

-- the keyboard focus moved to surface `x` (0: away from this client)
focusSurface :: St -> Int -> Out
focusSurface s x =
  if focus s == x then quiet s
  else
    let n = serial s in
    let leave = if focus s /= 0 then concatMap (\k -> msg k 2 [n, focus s]) (keyboards s) else Nil in
    let enter = if x /= 0 then concatMap (\k -> msg k 1 [n, x, 0] ++ msg k 4 [n, 0, 0, 0, 0])
                                         (keyboards s)
                else Nil in
    Out (s { focus = x, serial = n + 1 }) (leave ++ enter) Nil

-- key `key` (an evdev code) pressed (1) or released (0) on the focused surface
keyEvent :: St -> Int -> Int -> Out
keyEvent s key state =
  if focus s == 0 then quiet s
  else
    let n = serial s in
    let ev = concatMap (\k -> msg k 3 [n, 10 * n, key, state]) (keyboards s) in
    Out (s { serial = n + 1 }) ev Nil

-- the modifiers now: xkb masks held, latched and locked (shift 1, caps lock 2, ctrl 4, alt 8,
-- logo 64), and the layout group
modifiersEvent :: St -> Int -> Int -> Int -> Int -> Out
modifiersEvent s held latched locked group =
  if focus s == 0 then quiet s
  else
    let n = serial s in
    let ev = concatMap (\k -> msg k 4 [n, held, latched, locked, group]) (keyboards s) in
    Out (s { serial = n + 1 }) ev Nil

-- the pointer at (x, y) on surface `x0` (0: off this client's surfaces): leave and enter when the
-- surface changes, else motion; a frame ends it (version 5)
pointerAt :: St -> Int -> Int -> Int -> Out
pointerAt s x0 x y =
  let n = serial s in
  let fx = 256 * x in
  let fy = 256 * y in
  let v5 = seatV s >= 5 in
  let ps = pointers s in
  let old = pfocus s in
  let frames = concatMap (\p -> if v5 then msg p 5 Nil else Nil) ps in
  if old == x0 then
    if x0 == 0 then quiet s
    else Out s (concatMap (\p -> msg p 2 [10 * n, fx, fy]) ps ++ frames) Nil
  else
    let leave = if old /= 0 then concatMap (\p -> msg p 1 [n, old]) ps else Nil in
    let enter = if x0 /= 0 then concatMap (\p -> msg p 0 [n, x0, fx, fy]) ps else Nil in
    Out (s { pfocus = x0, serial = n + 1 }) (leave ++ enter ++ frames) Nil

-- a scroll on axis `ax` (0 vertical, 1 horizontal) by `v` (24.8 fixed point)
pointerAxis :: St -> Int -> Int -> Out
pointerAxis s ax v =
  if pfocus s == 0 then quiet s
  else
    let n = serial s in
    let v5 = seatV s >= 5 in
    let ev = concatMap (\p -> msg p 4 [10 * n, ax, v] ++ (if v5 then msg p 5 Nil else Nil))
                       (pointers s) in
    Out s ev Nil

-- button `b` (an evdev code: left 272, right 273, middle 274) pressed (1) or released (0)
pointerButton :: St -> Int -> Int -> Out
pointerButton s b state =
  if pfocus s == 0 then quiet s
  else
    let n = serial s in
    let v5 = seatV s >= 5 in
    let ev = concatMap (\p -> msg p 3 [n, 10 * n, b, state] ++ (if v5 then msg p 5 Nil else Nil))
                       (pointers s) in
    Out (s { serial = n + 1 }) ev Nil

-- "wl_registry@2.0" for the log
describe :: St -> Msg -> String
describe s m =
  let i = ifaceOf (obj m) (objs s) in
  let base = ifaceName i ++ "@" ++ showInt (obj m) ++ "." ++ showInt (op m) in
  -- a damage rectangle, with where and how big
  if i == ifSurface && (op m == 2 || op m == 9) then
    base ++ " " ++ unwords (map (\k -> showInt (signed (argAt k (args m)))) [0, 1, 2, 3])
  else base
