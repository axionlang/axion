-- axwl Host — axwl as a client of another Wayland compositor (nested), pure. axwl opens one window
-- there and draws the clients' windows in it (axwl.axi); the host's keyboard and pointer become
-- their input. `hostEvent` answers each event the host sends: the requests to send back, and
-- what the server must do (map a new buffer, take the keymap fd, play input, stop).
--
-- The objects axwl makes on the host have fixed ids: the registry 2, the first sync 3, then
-- wl_compositor 4, wl_shm 5, xdg_wm_base 6, wl_seat 7, the surface 8, its xdg_surface 9 and
-- xdg_toplevel 10 (7 is a throwaway sync callback when the host has no seat). Then each object
-- takes the next free id when it is made: the keyboard and the pointer when the seat says it has
-- them, each buffer two (its pool and the wl_buffer). A compositor refuses an id that skips one
-- (libwayland and Smithay: "invalid new_id"), so ids are never skipped.
{-# PURE module #-}

import Wire
import Input
import Evdev
import Output

-- a global the host announced
data Glob = Glob { gname :: Int, giface :: String, gver :: Int }

-- the window: its globals, whether it was set up (after the first sync), its size (0 until the
-- host configures it; `pw`/`ph` what the last configure asked), its pool and buffer (0: none
-- yet), the next free id, the keyboard's and the pointer's ids (0: not asked for), and whether
-- the host has a seat (else 7 is not the seat). On a card (axwl.axi): its fd, whether seatd gave
-- it, its screens (Output.axi), whether the seat is with another session, the input devices'
-- seatd ids with their fd numbers, the touchpads, and the uevent source's fd (Hotplug.axi; -1:
-- none); `xkm`, `xst`: the keymap and its state for evdev's keys (Xkb.axi; 0: the US table);
-- `hbuf` the first screen's first framebuffer (0: none yet), `hfb2` its second (0: one buffer),
-- `hfront` which half of the canvas is shown (0, 1), `flipping` whether a frame is on its way to
-- the screens and `hpend` how many of their flips (or the vertical blank) are still to come,
-- `hlast` what changed in the last frame flipped to
-- `csel` the clipboard, `psel` the primary selection (`Sel`), `dnd` the drag going on (`Dnd`);
-- `hzones` the bands of the first screen the clients' panels keep clear of windows (top, bottom,
-- left, right); `locker` the client holding the session lock (ext_session_lock: 0 none, -1 one
-- that went away holding it — the screen stays locked, showing nothing), `lastIn` when the last
-- input came (uptimeMs: the idle notifications count from it); `htoks` the activation tokens given
-- and not yet used (xdg_activation: the last 16), `ntok` the number of the next; the pointer's
-- picture: `curImgs` the card's cursor images (Cursor.axi's pictures 1 …; Drm.axi), `curShape` the
-- shape shown (wp_cursor_shape_device_v1.shape; 0 hidden), `hshapes` the host's
-- wp_cursor_shape_device_v1 for its pointer (nested: the shape passed on; 0: none) and `penter`
-- the serial of the host pointer's last enter (0: not in the window)
data HostSt = HostSt { globs :: List Glob, started :: Bool, hw :: Int, hh :: Int, pw :: Int,
                       ph :: Int, hpool :: Int, hbuf :: Int, nextId :: Int, kbd :: Int, ptr :: Int,
                       seat :: Bool, dcard :: Int, seated :: Bool, houts :: List Output,
                       away :: Bool, inIds :: List (Int, Int), pads :: List Pad, hfb2 :: Int,
                       hfront :: Int, hpend :: Int, flipping :: Bool, hlast :: List Int,
                       hotFd :: Int, xkm :: Int, xst :: Int, csel :: Sel, psel :: Sel, dnd :: Dnd,
                       hzones :: List Int, locker :: Int, lastIn :: Int,
                       htoks :: List String, ntok :: Int, curImgs :: List Int, curShape :: Int,
                       hshapes :: Int, penter :: Int }

-- a selection: client `so`'s source `ss`, of types `sm` (0: none); `sshown` the client it was
-- last offered to (the one with the keyboard focus; 0: none yet)
data Sel = Sel { so :: Int, ss :: Int, sm :: List String, sshown :: Int }

noSel :: Sel
noSel = Sel 0 0 Nil 0

-- a drag: from client `dc`'s source `dsrc` (0: within the client) of types `dmimes` and actions
-- `dacts`; over client `tc`'s surface `tsf` (0: none), which accepted type `tmime` ("": none) and
-- action `tact`; `dropped` once let go on it (until it finishes). `dc` 0: no drag.
data Dnd = Dnd { dc :: Int, dsrc :: Int, dmimes :: List String, dacts :: Int, tc :: Int, tsf :: Int,
                 tmime :: String, tact :: Int, dropped :: Bool, dicon :: Int }

noDnd :: Dnd
noDnd = Dnd 0 0 Nil 0 0 0 "" 0 False 0

-- what the server must do for an event
data HAct = HBuffer Int Int | HKeymap Int | HInput Act | HClose | HFail String

data HOut = HOut { hst :: HostSt, reqs :: List Int, hacts :: List HAct }

hostFresh :: HostSt
hostFresh = HostSt Nil False 0 0 0 0 0 0 11 0 0 False (-1) False Nil False Nil Nil 0 0 0 False Nil (-1) 0 0 noSel noSel noDnd
                   [0, 0, 0, 0] 0 0 Nil 0 Nil 1 0 0

-- the first requests: wl_display.get_registry(2) and sync(3)
hostHello :: List Int
hostHello = msg 1 1 [2] ++ msg 1 0 [3]

-- the window's size when the host leaves it to the client
defaultW :: Int
defaultW = 800
defaultH :: Int
defaultH = 600

hquiet :: HostSt -> HOut
hquiet h = HOut h Nil Nil

globOf :: String -> List Glob -> Maybe Glob
globOf i gs = find (\g -> giface g == i) gs

-- wl_registry.bind(name, interface, version, id) at the lower of the host's version and `v`
bindReq :: Glob -> Int -> Int -> List Int
bindReq g v id = msg 2 0 (Cons (gname g) (strWords (giface g) ++ [min v (gver g), id]))

-- after the first sync: bind what is needed and make the window (title "axwl"), committed with
-- no buffer so the host configures it
setUp :: HostSt -> HOut
setUp h =
  let gs = globs h in
  case (globOf "wl_compositor" gs, globOf "wl_shm" gs, globOf "xdg_wm_base" gs) of
    (Just c, Just s, Just w) ->
      let seatG = globOf "wl_seat" gs in
      -- id 7 is the seat, or a sync callback in its place (ignored) so that no id is skipped
      let bindSeat = maybe (msg 1 0 [7]) (\g -> bindReq g 5 7) seatG in
      HOut (h { started = True, seat = isJust seatG })
           (bindReq c 4 4 ++ bindReq s 1 5 ++ bindReq w 1 6 ++ bindSeat
              ++ msg 4 0 [8] ++ msg 6 2 [9, 8] ++ msg 9 1 [10] ++ msg 10 2 (strWords "axwl")
              ++ msg 10 3 (strWords "axwl") ++ msg 8 6 Nil)
           Nil
    _ -> HOut h Nil [HFail "the host has no wl_compositor, wl_shm or xdg_wm_base"]

-- the requests that make the next buffer (`w`x`h` xrgb8888 in a pool of the memfd the server
-- sends with them), show it and drop the old one
bufferReqs :: HostSt -> Int -> Int -> List Int
bufferReqs h w ht =
  let pool = nextId h in
  let buf = nextId h + 1 in
  let old = if hbuf h /= 0 then msg (hbuf h) 0 Nil ++ msg (hpool h) 1 Nil else Nil in
  msg 5 0 [pool, w * ht * 4] ++ msg pool 0 [buf, 0, w, ht, w * 4, 1] ++ old
    ++ presentReqs buf w ht

-- the window's buffer shown again (its pixels changed)
presentReqs :: Int -> Int -> Int -> List Int
presentReqs buf w ht = presentRects buf [0, 0, w, ht]

-- the window's buffer shown again, the rectangles `rs` (x, y, w, h quads) changed:
-- attach, damage_buffer for each, commit
presentRects :: Int -> List Int -> List Int
presentRects buf rs = msg 8 1 [buf, 0, 0] ++ damageReqs rs ++ msg 8 6 Nil

damageReqs :: List Int -> List Int
damageReqs rs = case rs of
  Cons x (Cons y (Cons w (Cons h rest))) -> msg 8 9 [x, y, w, h] ++ damageReqs rest
  _ -> Nil

-- the state once that buffer is the window's
withBuffer :: HostSt -> Int -> Int -> HostSt
withBuffer h w ht = h { hw = w, hh = ht, hpool = nextId h, hbuf = nextId h + 1, nextId = nextId h + 2 }

-- a 24.8 fixed-point coordinate as whole pixels
pixels :: Int -> Int
pixels f = signed f / 256

-- ─── events ──────────────────────────────────────────────────────────────────────────────────────
hostEvent :: HostSt -> Msg -> HOut
hostEvent h m =
  let o = obj m in
  let e = op m in
  let a = args m in
  let a0 = argAt 0 a in
  if o == 1 then
    -- error(object, code, message), delete_id
    if e == 0 then
      HOut h Nil [HFail ("host error " ++ showInt (argAt 1 a) ++ " on object " ++ showInt a0 ++ ": "
                         ++ argString (drop 2 a))]
    else hquiet h
  else if o == 2 then
    -- global(name, interface, version)
    if e == 0 then
      let rest = drop 1 a in
      hquiet (h { globs = Cons (Glob a0 (argString rest) (argAt 0 (afterString rest))) (globs h) })
    else hquiet h
  else if o == 3 then (if started h then hquiet h else setUp h)
  else if o == 6 then
    -- ping(serial) → pong
    HOut h (msg 6 3 [a0]) Nil
  else if o == 10 then
    -- configure(width, height, states): applied at the xdg_surface.configure after it; close
    if e == 0 then hquiet (h { pw = signed a0, ph = signed (argAt 1 a) })
    else if e == 1 then HOut h Nil [HClose]
    else hquiet h
  else if o == 9 then
    -- configure(serial): ack it; a new buffer when the size changed (or there is none yet)
    let w = if pw h > 0 then pw h else if hw h > 0 then hw h else defaultW in
    let ht = if ph h > 0 then ph h else if hh h > 0 then hh h else defaultH in
    if w /= hw h || ht /= hh h then HOut h (msg 9 4 [a0]) [HBuffer w ht]
    else HOut h (msg 9 4 [a0]) Nil
  else if o == 7 && seat h then
    -- capabilities(pointer 1 | keyboard 2): ask for each once, the keyboard first, each with the
    -- next free id
    if e == 0 then
      let wantK = a0 .&. 2 /= 0 && kbd h == 0 in
      let wantP = a0 .&. 1 /= 0 && ptr h == 0 in
      let k = if wantK then nextId h else kbd h in
      let n1 = if wantK then nextId h + 1 else nextId h in
      let p = if wantP then n1 else ptr h in
      let n2 = if wantP then n1 + 1 else n1 in
      -- (with the pointer, the host's cursor shapes when it has them: a manager, then the
      -- pointer's shape device)
      let shapesG = if wantP then globOf "wp_cursor_shape_manager_v1" (globs h) else Nothing in
      let n3 = if isJust shapesG then n2 + 2 else n2 in
      let shapeReq = maybe Nil (\g -> bindReq g 1 n2 ++ msg n2 1 [n2 + 1, p]) shapesG in
      HOut (h { kbd = k, ptr = p, nextId = n3, hshapes = if isJust shapesG then n2 + 1 else hshapes h })
           ((if wantK then msg 7 1 [k] else Nil) ++ (if wantP then msg 7 0 [p] else Nil) ++ shapeReq) Nil
    else hquiet h
  else if o == kbd h && o /= 0 then
    -- keymap(format, size; the fd beside), key(serial, time, key, state), modifiers(serial,
    -- depressed, latched, locked, group)
    if e == 0 then HOut h Nil [HKeymap (argAt 1 a)]
    else if e == 3 then HOut h Nil [HInput (Key (argAt 2 a) (argAt 3 a))]
    else if e == 4 then HOut h Nil [HInput (Mods (argAt 1 a) (argAt 2 a) (argAt 3 a) (argAt 4 a))]
    else hquiet h
  else if o == ptr h && o /= 0 then
    -- enter(serial, surface, x, y), leave, motion(time, x, y), button(serial, time, button,
    -- state), axis(time, axis, value)
    -- (an enter: the shape shown passed on again, with its serial)
    if e == 0 then
      let h2 = h { penter = a0 } in
      HOut h2 (shapeReqs h2 (curShape h2)) [HInput (Move (pixels (argAt 2 a)) (pixels (argAt 3 a)))]
    else if e == 1 then HOut (h { penter = 0 }) Nil [HInput Leave]
    else if e == 2 then HOut h Nil [HInput (Move (pixels (argAt 1 a)) (pixels (argAt 2 a)))]
    else if e == 3 then HOut h Nil [HInput (Button (argAt 2 a) (argAt 3 a))]
    else if e == 4 then HOut h Nil [HInput (Axis (argAt 1 a) (argAt 2 a))]
    else hquiet h
  else hquiet h

-- the pointer's shape `s` (0: hidden) passed on to the host, when it draws named shapes and the
-- pointer is in the window
shapeReqs :: HostSt -> Int -> List Int
shapeReqs h s =
  if hshapes h == 0 || penter h == 0 then Nil
  else if s == 0 then msg (ptr h) 0 [penter h, 0, 0, 0]
  else msg (hshapes h) 1 [penter h, s]

-- the events in order
hostEvents :: HostSt -> List Msg -> HOut
hostEvents h ms = case ms of
  Nil -> hquiet h
  Cons m rest -> case hostEvent h m of
    HOut h2 r xs -> case hostEvents h2 rest of
      HOut h3 r2 xs2 -> HOut h3 (r ++ r2) (xs ++ xs2)
