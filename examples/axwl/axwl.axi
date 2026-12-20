-- axwl — a headless Wayland server in Axión (prototype). One poll loop over the listening socket
-- and every client: a readable client's bytes are cut into messages (Wire), each answered (Proto);
-- what needs the operating system is done here: the fd that comes with wl_shm.create_pool is taken
-- and mapped, and the mapping lives (linear) in the client until the pool is destroyed or the
-- client goes away.
--
--   axwl [SOCKET]        default $XDG_RUNTIME_DIR/axwl-0; a client takes WAYLAND_DISPLAY=SOCKET
--   AXWL_DEBUG=1         log every request on stderr
--   AXWL_ONCE=1          stop when the first clients have all gone
--   AXWL_IDLE=N          stop after N seconds without a client (default: never)
--   AXWL_SHOT=FILE       write each window-sized frame shown to FILE (a text PPM image); on a card,
--                        the screen at half size, each frame as it is flipped to
--   AXWL_KEYMAP=FILE     the xkb keymap sent to keyboards (default: libxkbcommon's, from the
--                        XKB_DEFAULT_LAYOUT/VARIANT/OPTIONS/MODEL/RULES variables, which also
--                        works out the modifiers of evdev's keys: Xkb.axi; with a FILE they come
--                        from a US table)
--   AXWL_INPUT=SCRIPT    input to play to the focused window (see Input.axi), a step each time
--                        the clients have gone quiet
--   AXWL_HOST=DISPLAY    nested: open a window on that Wayland display (a socket path, or a name
--                        in $XDG_RUNTIME_DIR like wayland-1) and show the clients' toplevels in it
--                        as windows, with the host's keyboard and pointer as their input (Host.axi)
--   AXWL_DRM=/dev/dri/cardN  show the clients on that card's screen through KMS (Drm.axi), with no
--                        other compositor: the card must be free (not driven by a running one).
--                        The card and the keyboards and mice come from seatd (Seat.axi, Evdev.axi;
--                        $SEATD_SOCK, else /run/seatd.sock); without seatd the card is opened here
--                        and there is no input. Ctrl+Alt+F1…F12 switches VT, Ctrl+Alt+Backspace stops
--   AXWL_SEAT=1|0        the seat taken headless too (1), or not even on a card (0)
--   AXWL_EVDEV=PATH,…    input devices opened here (evdev nodes, or a FIFO of input events)
--   AXWL_UEVENTS=PATH    read the kernel's device announcements from a FIFO, not its netlink
--                        socket (seated, input devices plugged in are asked of seatd: Hotplug.axi)
--   AXWL_CSD=1           offer no decoration manager: clients draw their own title bars and
--                        borders (foot does, as subsurfaces)
--
-- Windows (nested): each toplevel is a window, placed in a cascade from the top left and given two
-- thirds of the host window's size; a new one goes on top. A click raises the window under the
-- pointer and gives it the keyboard focus; the pointer goes to the window under it. Alt+drag (or
-- Super+drag with AXWL_MOD=super, for a host that keeps Alt) with the left button moves a window,
-- with the right button resizes it: its client is asked for the new size, and the window takes
-- it with the client's next frame.
--
-- Popups (menus, tooltips) and subsurfaces are windows of their own, tied to their toplevel: placed
-- where their positioner or set_position puts them from it, moved, raised and gone with it, on top
-- of it. The pointer goes to the surface under it, popup or not. A popup with the grab has the
-- keyboard; a click outside the client's popups dismisses them (popup_done) and goes nowhere else.
--
-- Keyboard focus: a toplevel takes it with its first buffer, and the client that had it is sent
-- leave; when the focused window goes, the top window takes it. Keys and modifiers go to the
-- focused surface (and, played from AXWL_INPUT, the pointer too).
--
-- Clipboard (wl_data_device): only the client with the keyboard focus sets the selection (with a
-- serial given since it got the focus; a source refused is cancelled), is offered it (again when
-- the focus comes to it) and reads it; the data goes from the source's client straight to the
-- reader through the pipe it sent. The primary selection (zwp_primary_selection: text selected,
-- pasted with the middle button) is a second one, kept and offered the same way.
--
-- Drag and drop (wl_data_device.start_drag, from a client the pointer is on): while the button is
-- held the pointer carries the drag, entering the surfaces under it with an offer of the source's
-- types (a drag without a source only enters its own client's); the target accepting a type and
-- choosing an action tells the source (target, action). Let go over a target that accepted a type
-- (and an action, when the source offers any), it is dropped: the target reads the data through a
-- pipe as for the clipboard and says it is finished, and the source is told; else it is
-- cancelled. The drag's icon surface is drawn on top of every window while the drag goes on, at
-- the pointer moved by the offsets its buffers were attached with (a client centres its icon so);
-- it takes no input. Each client's first data device is the one told.
--
-- Layer surfaces (zwlr_layer_shell_v1: panels, wallpapers like swaybg, launchers, overlays) are
-- placed by the server on their screen, at the edges they are anchored to (with their margins),
-- told the size they get (a panel anchored left and right: the screen's width); they are not
-- windows: the background and bottom layers stay below every window, the top and overlay layers
-- above them, they are neither moved nor resized nor raised, and a click gives them the keyboard
-- only when they take it. One taking it exclusively takes it when it is shown, and keeps it from
-- clicks elsewhere while it is. A panel's exclusive zone keeps new windows out of its band (the
-- cascade starts below or beside it). Clients are told of each screen by name (wl_output 4, and
-- zxdg_output_v1: its place and size on the canvas), as swaybg and wofi need; nested, the screen is
-- the host window. A wl_shm_pool destroyed while its buffers
-- live keeps its memory until the last of them goes (swaybg destroys it at once).
--
-- A client can lock the session (ext_session_lock_v1, swaylock): it is told `locked`, and its
-- lock surfaces (told the screen's size at once) are then all that is drawn or under the pointer,
-- and the keyboard is theirs, until it unlocks; the top window gets the keyboard back. A second
-- lock while one holds is refused (`finished`). A locker that dies without unlocking leaves the
-- screen locked and blank (as the protocol asks: a crashed locker must not unlock), until another
-- client locks and unlocks. Idle notifications (ext_idle_notifier_v1, swayidle) are told `idled`
-- once no input came for their time, and `resumed` at the next input (counted at each turn, so
-- up to a second late when nothing else happens).
--
-- Activation (xdg_activation_v1: a launcher, or a client opening a link in another): a client
-- asks for a token, is given one (`axwl-N`; the last 16 kept), and a surface activated with it is
-- raised and given the keyboard, once; an unknown or used token does nothing, and nothing is
-- activated while the session is locked. Nested, a resize of the host window tells every
-- wl_output its new mode (and zxdg_output its logical size).
--
-- Viewports (wp_viewporter): a surface shows a rectangle of its buffer at a size of its own (a
-- video scaled, foot's buffer at its logical size); the window is that size, its picture scaled
-- (nearest pixel), a scaled one drawn again whole each frame. Fractional scale
-- (wp_fractional_scale_v1): every surface is told 1 (120ths), the only scale axwl draws at.
--
-- The pointer's shape (wp_cursor_shape_v1, foot's text cursor): the client under the pointer
-- names one, or hides the pointer (wl_pointer.set_cursor with no surface; a cursor surface of its
-- own is not drawn, the default instead). On a card each screen's cursor plane shows it, one of a
-- few pictures standing for the shapes (Cursor.axi); nested it is passed on to the host when the
-- host draws named shapes.
import Wire
import Proto
import Input
import Host
import Drm
import Seat
import Evdev
import Hotplug
import Xkb
import Output
import Cursor

data Pool = Pool { poolId :: Int, mem :: Mapping }

data Client = Client { sock :: Sock, cid :: Int, cst :: St, pending :: List Int,
                       pools :: List Pool }

-- ─── buffers ─────────────────────────────────────────────────────────────────────────────────────
pokeAll :: Buffer U8 -> Int -> List Int -> Int
pokeAll b off xs = case xs of
  Nil -> 0
  Cons x rest -> do
    _ <- pokeU32 b off x
    pokeAll b (off + 4) rest

packed :: List Int -> Buffer U8
packed xs = do
  let b = newBuffer (4 * length xs)
  _ <- pokeAll b 0 xs
  b

words32 :: Buffer U8 -> Int -> Int -> List Int
words32 b off n = if off + 4 > n then Nil else Cons (peekU32 b off) (words32 b (off + 4) n)

-- send event words (nothing when there are none)
sendWords :: Sock -> List Int -> Int
sendWords s ws = if length ws == 0 then 0 else netSendBuf s (packed ws) 0 (4 * length ws)

-- ─── pools ───────────────────────────────────────────────────────────────────────────────────────
unmapAll :: List Pool %1 -> Int
unmapAll ps = case ps of
  Nil -> 0
  Cons p rest -> case p of
    Pool i m -> do
      _ <- mapUnmap m
      unmapAll rest

-- pool `o` grown to `n` bytes
resizePool :: Int -> Int -> List Pool %1 -> List Pool
resizePool o n ps = case ps of
  Nil -> Nil
  Cons p rest -> case p of
    Pool i m -> if i == o then Cons (Pool i (mapResize m n)) rest
                else Cons (Pool i m) (resizePool o n rest)

-- the pools after request `m`, on object `i` of interface `iface`: wl_shm.create_pool takes the
-- fd that came with it and maps it, wl_shm_pool.resize remaps, wl_shm_pool.destroy keeps it under
-- id `k` (Proto's `poolGone`: its buffers still show it; `sweepPools` unmaps it after them)
poolsAfter :: Sock -> Int -> Msg -> Int -> List Pool %1 -> List Pool
poolsAfter s iface m k ps =
  if iface == ifShm && op m == 0 then
    Cons (Pool (argAt 0 (args m)) (fdMap (netTakeFd s) (argAt 1 (args m)))) ps
  else if iface == ifPool && op m == 1 then renamePool (obj m) k ps
  else if iface == ifPool && op m == 2 then resizePool (obj m) (argAt 0 (args m)) ps
  else ps

-- pool `o` known as `k` from now on
renamePool :: Int -> Int -> List Pool %1 -> List Pool
renamePool o k ps = case ps of
  Nil -> Nil
  Cons p rest -> case p of
    Pool i m -> if i == o then Cons (Pool k m) rest else Cons (Pool i m) (renamePool o k rest)

-- the pools without those destroyed whose buffers are all gone (unmapped)
sweepPools :: St -> List Pool %1 -> List Pool
sweepPools t ps = case ps of
  Nil -> Nil
  Cons p rest -> case p of
    Pool i m ->
      if i >= serverIds && not (any (\b -> bpool b == i) (bufs t)) then do
        _ <- mapUnmap m
        sweepPools t rest
      else Cons (Pool i m) (sweepPools t rest)

-- "pool 5: 16 bytes, first word 7" for the log (or nothing when there is no pool `o`)
poolInfo :: Int -> List Pool -> String
poolInfo o ps = case ps of
  Nil -> ""
  Cons p rest ->
    if poolId p == o then
      "pool " ++ showInt o ++ ": " ++ showInt (mapLen (mem p)) ++ " bytes, first word "
        ++ showInt (if mapLen (mem p) >= 4 then mapReadU32 (mem p) 0 else 0)
    else poolInfo o rest

-- the u32 at byte `off` of pool `o` (-1 when there is no such pool or it is too short)
pixelAt :: Int -> Int -> List Pool -> Int
pixelAt o off ps = case ps of
  Nil -> -1
  Cons p rest ->
    if poolId p == o then (if off >= 0 && off + 4 <= mapLen (mem p) then mapReadU32 (mem p) off else -1)
    else pixelAt o off rest

hex :: Int -> String
hex n = if n < 0 then "-" else strConcat (hexDigits n Nil)

-- the hex digits of `n` in front of `acc`
hexDigits :: Int -> List String -> List String
hexDigits n acc =
  let d = Cons (substr (mod n 16) 1 "0123456789abcdef") acc in
  if n < 16 then d else hexDigits (n / 16) d

-- "frame 700x500: top left ff242424, centre ff242424" for buffer `b` just shown
frameInfo :: St -> List Pool -> Int -> String
frameInfo t ps b = case bufOf b (bufs t) of
  Nothing -> "frame: buffer " ++ showInt b ++ " unknown"
  Just f ->
    let centre = boff f + (bh f / 2) * bstride f + (bw f / 2) * 4 in
    "frame " ++ showInt (bw f) ++ "x" ++ showInt (bh f) ++ ": top left " ++ hex (pixelAt (bpool f) (boff f) ps)
      ++ ", centre " ++ hex (pixelAt (bpool f) centre ps)

-- a frame as a text PPM (P3): the pixels of buffer `f` (xrgb / argb8888, little-endian words)
ppm :: Buf -> List Pool -> String
ppm f ps =
  strJoin "\n" (Cons ("P3\n" ++ showInt (bw f) ++ " " ++ showInt (bh f) ++ "\n255")
                      (map (\y -> ppmRow f ps y) (range 0 (bh f - 1))))
    ++ "\n"

ppmRow :: Buf -> List Pool -> Int -> String
ppmRow f ps y =
  strJoin " " (map (\x -> rgb (pixelAt (bpool f) (boff f + y * bstride f + x * 4) ps))
                   (range 0 (bw f - 1)))

rgb :: Int -> String
rgb p = showInt (shiftR p 16 .&. 255) ++ " " ++ showInt (shiftR p 8 .&. 255) ++ " " ++ showInt (p .&. 255)

-- write buffer `b` to $AXWL_SHOT when it is window-sized (at least 200x100): with no card
shot :: St -> List Pool -> Int -> Int
shot t ps b = case bufOf b (bufs t) of
  Nothing -> 0
  Just f ->
    if getEnv "AXWL_SHOT" == "" || bw f < 200 || bh f < 100 then 0
    else writeFile (getEnv "AXWL_SHOT") (ppm f ps)

-- ─── the keymap ──────────────────────────────────────────────────────────────────────────────────
-- the system's US layout, which each client compiles from its xkeyboard-config
defaultKeymap :: String
defaultKeymap =
  "xkb_keymap {\n  xkb_keycodes { include \"evdev+aliases(qwerty)\" };\n"
    ++ "  xkb_types { include \"complete\" };\n  xkb_compat { include \"complete\" };\n"
    ++ "  xkb_symbols { include \"pc+us+inet(evdev)\" };\n};\n"

pokeText :: Buffer U8 -> String -> Int -> Int
pokeText b t i =
  if i >= strLen t then 0
  else do
    _ <- pokeU8 b i (charAt i t)
    pokeText b t (i + 1)

-- the keymap text as a sealed memfd, NUL-terminated as clients read it; its size
keymapFd :: String -> (Fd, Int)
keymapFd t = do
  let b = newBuffer (strLen t + 1)
  _ <- pokeText b t 0
  _ <- pokeU8 b (strLen t) 0
  let f = fdFromBuffer b
  _ <- free b
  (f, strLen t + 1)

-- ─── clients ─────────────────────────────────────────────────────────────────────────────────────
debug :: Int -> Bool
debug u = getEnv "AXWL_DEBUG" /= ""

clientFd :: Client -> Int
clientFd c = sockFd (sock c)

clientFds :: List Client -> List Int
clientFds cs = map clientFd cs

-- the input devices' fds (for the poll), and all of them closed
inputFds :: List Fd -> List Int
inputFds xs = map fdNum xs

closeFds :: List Fd %1 -> Int
closeFds xs = case xs of
  Nil -> 0
  Cons f rest -> do
    _ <- fdClose f
    closeFds rest

closeClient :: Client %1 -> Int
closeClient c = case c of
  Client s i t p ps -> do
    _ <- unmapAll ps
    _ <- if debug 0 then ePutStrLn ("client " ++ showInt i ++ " gone") else putStr ""
    _ <- netClose s
    0

-- ─── the windows (nested) ────────────────────────────────────────────────────────────────────────
-- Nested, the host window shows every client's toplevels as windows, stacked bottom to top. Each
-- keeps a copy of its last frame (`back`, `ww`x`wh` xrgb words): any part of the host window can
-- be drawn again from the copies, without the clients' buffers, which they reuse once released.
-- A popup's or a subsurface's window has its toplevel's surface as `wroot` (a toplevel's is its
-- own) and its offset from it, `wrx`, `wry`; it stays off screen while its toplevel has no window.
-- `wrank`: where it goes among the others, bottom to top (Proto's `layerRank`: a background or
-- bottom layer surface below the windows, a top or overlay one above them; the drag icon 9, on
-- top of all), the windows kept in that order (`restack`)
data Win = Win { wcid :: Int, wsurf :: Int, wroot :: Int, wrx :: Int, wry :: Int, wx :: Int,
                 wy :: Int, ww :: Int, wh :: Int, back :: Mapping, wrank :: Int }

-- where a child window waits for its toplevel's
offscreen :: Int
offscreen = -1000000

-- the `wroot` of the drag icon's window: no toplevel's (`iconSync` places it)
iconRoot :: Int
iconRoot = -2

-- the drag icon's `wrank`, and a window's (a toplevel's and its popups' and subsurfaces')
iconRank :: Int
iconRank = 9
winRank :: Int
winRank = 2

-- the windows in the order of their ranks, bottom to top (the order within a rank kept)
restack :: List Win %1 -> List Win
restack vs = restackInto Nil vs

restackInto :: List Win %1 -> List Win %1 -> List Win
restackInto acc vs = case vs of
  Nil -> acc
  Cons v rest -> restackInto (insertWin v acc) rest

insertWin :: Win %1 -> List Win %1 -> List Win
insertWin v ws = case ws of
  Nil -> Cons v Nil
  Cons w rest -> if wrank w > wrank v then Cons v (Cons w rest) else Cons w (insertWin v rest)

-- a window's place: its client, surface, x and y
data WPos = WPos Int Int Int Int

positions :: List Win -> List WPos
positions vs = case vs of
  Nil -> Nil
  Cons v rest -> Cons (WPos (wcid v) (wsurf v) (wx v) (wy v)) (positions rest)

-- [x, y] of client `i`'s window for surface `sf` (Nil: none)
posOf :: Int -> Int -> List WPos -> List Int
posOf i sf ps = case ps of
  Nil -> Nil
  Cons p rest -> case p of
    WPos c s x y -> if c == i && s == sf then [x, y] else posOf i sf rest

-- [x, y, w, h] of client `i`'s window for surface `sf` (Nil: none)
geomOf :: Int -> Int -> List Win -> List Int
geomOf i sf vs = case vs of
  Nil -> Nil
  Cons v rest -> if wcid v == i && wsurf v == sf then [wx v, wy v, ww v, wh v] else geomOf i sf rest

-- the rectangles of client `i`'s windows of toplevel `root`
groupRects :: Int -> Int -> List Win -> List Int
groupRects i root vs = case vs of
  Nil -> Nil
  Cons v rest ->
    if wcid v == i && wroot v == root then [wx v, wy v, ww v, wh v] ++ groupRects i root rest
    else groupRects i root rest

-- a drag going on: none, or Grab kind (1 move, 2 resize), the window's client and surface, where
-- the pointer was and the window's x, y, width and height when it began, and the size its client
-- was last asked for; or Eaten: a press that dismissed popups, whose release goes nowhere either
data Grab = NoGrab | Grab Int Int Int Int Int Int Int Int Int Int Int | Eaten

-- the host window's pixels, its windows bottom to top, where the pointer is in it, how many
-- windows were placed so far (where the next goes), the modifiers held (xkb mask) and the drag
-- going on
data Scene = Scene { scard :: Fd, smem :: Mapping, sdmg :: List Int, sinput :: List Fd, wins :: List Win, spx :: Int, spy :: Int, placed :: Int,
                     smods :: Int, sgrab :: Grab }

-- the modifier that makes a press a drag: Alt (8), or Super (64) with AXWL_MOD=super
dragMod :: Int -> Int
dragMod d = if getEnv "AXWL_MOD" == "super" then 64 else 8

-- the smallest size a resize leaves a window
minW :: Int
minW = 64
minH :: Int
minH = 48

background :: Int
background = 4280295456

-- where the `k`th window goes, across and down: a cascade from the top left
placeAt :: Int -> Int
placeAt k = 16 + 32 * mod k 8

-- the screens clients are told of: the card's; nested, one the size of the host window; else the
-- headless one
screensFor :: HostSt -> List Output
screensFor hs =
  if length (houts hs) > 0 then houts hs
  else if hw hs > 0 then [Output 0 0 0 0 (hw hs) (hh hs) 0 0 0 0 60000 "nested"]
  else headless

-- the places and sizes of screens `os`, to tell whether they changed
screenKey :: List Output -> List Int
screenKey os = concatMap (\o -> [ox o, ow o, oh o]) os

-- the bands of the first screen the clients' panels keep clear of windows: [top, bottom, left,
-- right]
allZones :: List Client -> List Int
allZones cs = foldl (\z c -> zipWith (\a b -> a + b) z (zonesOn 0 (cst c))) [0, 0, 0, 0] cs

-- the size a new toplevel is given, from the host window's (two thirds; 0: the client chooses)
newSize :: Int -> Int
newSize n = n * 2 / 3

-- rectangle (x, y, w, h) clipped to (0, 0, cw, ch): one x, y, w, h quad, or none
clipTo :: Int -> Int -> Int -> Int -> Int -> Int -> List Int
clipTo cw ch x y w h =
  let x0 = max 0 x in
  let y0 = max 0 y in
  let x1 = min cw (x + w) in
  let y1 = min ch (y + h) in
  if x1 > x0 && y1 > y0 then [x0, y0, x1 - x0, y1 - y0] else Nil

clipAll :: Int -> Int -> List Int -> List Int
clipAll cw ch rs = case rs of
  Cons x (Cons y (Cons w (Cons h rest))) -> clipTo cw ch x y w h ++ clipAll cw ch rest
  _ -> Nil

-- the rectangles moved by (dx, dy)
moved :: Int -> Int -> List Int -> List Int
moved dx dy rs = case rs of
  Cons x (Cons y (Cons w (Cons h rest))) -> [x + dx, y + dy, w, h] ++ moved dx dy rest
  _ -> Nil

-- a window's copy: `w`x`h` words of memory of ours
newCopy :: Int -> Int -> Mapping
newCopy w h = fdMap (fdMemfd (w * h * 4)) (w * h * 4)

-- whether all of client buffer `f` lies inside pool mapping `src`
inPool :: Buf -> Mapping -> Bool
inPool f src =
  bw f > 0 && bh f > 0 && boff f >= 0 && bstride f >= bw f * 4
    && boff f + (bh f - 1) * bstride f + bw f * 4 <= mapLen src

-- rows y … y1 - 1, columns x … x + w - 1 of client buffer `f` (in pool mapping `src`) copied
-- into window copy `m`
takeRows :: Mapping -> Buf -> Mapping -> Int -> Int -> Int -> Int -> Int
takeRows m f src x y y1 w =
  if y >= y1 then 0
  else do
    _ <- mapCopy m ((y * bw f + x) * 4) src (boff f + y * bstride f + x * 4) (w * 4)
    takeRows m f src x (y + 1) y1 w

-- rectangles `rs` (inside `f`) copied
takeRects :: Mapping -> Buf -> Mapping -> List Int -> Int
takeRects m f src rs = case rs of
  Cons x (Cons y (Cons w (Cons h rest))) -> do
    _ <- if mapLen m >= bw f * bh f * 4 then takeRows m f src x y (y + h) w else 0
    takeRects m f src rest
  _ -> 0

-- column x … dw - 1 of row `d` (a byte offset) of a window copy `m` taken from the buffer row at
-- `row` (a byte offset in pool mapping `src`): pixel x from pixel sx + x * sw / dw (nearest)
scaleRow :: Mapping -> Int -> Mapping -> Int -> Int -> Int -> Int -> Int -> Int
scaleRow m d src row sx sw dw x =
  if x >= dw then 0
  else do
    _ <- mapWriteU32 m (d + x * 4) (mapReadU32 src (row + (sx + x * sw / dw) * 4))
    scaleRow m d src row sx sw dw (x + 1)

-- rows y … of window copy `m` (dw x dh) drawn from rectangle (sx, sy, sw, sh) of client buffer `f`
-- scaled to it (`vp`: [sx, sy, sw, sh, dw, dh]; see `viewOf`): a row whole when the width is
-- kept, a row taken from the same buffer row as the one above copied from it; `prev` that row
scaleRows :: Mapping -> Buf -> Mapping -> List Int -> Int -> Int -> Int
scaleRows m f src vp y prev =
  if y >= argAt 5 vp then 0
  else do
    let dw = argAt 4 vp
    let r = argAt 1 vp + y * argAt 3 vp / argAt 5 vp
    let d = y * dw * 4
    _ <- if r == prev then mapCopy m d m (d - dw * 4) (dw * 4)
         else if argAt 2 vp == dw then mapCopy m d src (boff f + r * bstride f + argAt 0 vp * 4) (dw * 4)
         else scaleRow m d src (boff f + r * bstride f) (argAt 0 vp) (argAt 2 vp) dw 0
    scaleRows m f src vp (y + 1) r

-- window copy `m` brought up to date from client buffer `f` (pool mapping `src`): with no
-- viewport (`vp` Nil) damage `rs` copied, else all of it drawn again scaled; the rectangles of
-- the window that changed
refill :: Mapping -> Buf -> Mapping -> List Int -> List Int -> List Int
refill m f src vp rs = case vp of
  Nil -> do
    _ <- takeRects m f src rs
    rs
  _ -> do
    _ <- if mapLen m >= argAt 4 vp * argAt 5 vp * 4 then scaleRows m f src vp 0 (0 - 1) else 0
    [0, 0, argAt 4 vp, argAt 5 vp]

-- the size a window shows buffer `f` at, through viewport `vp` (`viewOf`)
viewW :: List Int -> Buf -> Int
viewW vp f = if length vp == 6 then argAt 4 vp else bw f

viewH :: List Int -> Buf -> Int
viewH vp f = if length vp == 6 then argAt 5 vp else bh f

-- the shape the pointer shows (wp_cursor_shape_device_v1.shape; 0 hidden): that of the client
-- under it, the default over none
wantedShape :: List Client -> Int
wantedShape cs = case find (\c -> pfocus (cst c) /= 0) cs of
  Just c -> cshape (cst c)
  Nothing -> 1

-- the pointer (at `px`, `py`) showing the shape of the client under it, when that changed: on a
-- card its picture in every screen's cursor plane (Cursor.axi), nested passed on to the host
cursorTurn :: Sock -> Int -> Int -> List Client -> HostSt -> HostSt
cursorTurn host px py cs hs = do
  let want = wantedShape cs
  if want == curShape hs then hs
  else do
    let cls = shapeClass want
    let arrow = fromMaybe 0 (head (curImgs hs))
    let img = if cls == 0 then 0 else fromMaybe arrow (head (drop (cls - 1) (curImgs hs)))
    let h = if img < 0 then arrow else img
    let r = if dcard hs >= 0 then do
              let r1 = drmShowCursor (dcard hs) (houts hs) h
              _ <- drmMoveCursor (dcard hs) (houts hs) px py (cursorHotX cls) (cursorHotY cls)
              r1
            else if sockFd host >= 0 then do
              _ <- sendWords host (shapeReqs hs want)
              0
            else 0
    _ <- if r /= 0 then ePutStrLn ("axwl: the cursor plane refused the " ++ className cls ++ " picture (" ++ showInt r ++ ")")
         else if debug 0 then ePutStrLn ("axwl: cursor " ++ showInt want ++ " (" ++ className cls ++ ")")
         else putStr ""
    hs { curShape = want }

-- the windows after a change, the rectangles of the host window it changed, and whether a window
-- was placed
data Drawn = Drawn { dwins :: List Win, drs :: List Int, dnew :: Bool }

-- client `i`'s surface `sf` (of toplevel `root`, at `rx`, `ry` from it) showing buffer `f` (pool
-- mapping `src`) through viewport `vp` (`viewOf`) with damage `ds`, its window brought up to date:
-- the damage copied, or all of it at a new size; its rank `rk`. A new window goes on top: a
-- toplevel's (or a layer surface's) at `at` ([x, y]), a child off screen until `relayout` places it
frameIn :: Int -> Int -> Int -> Int -> Int -> Buf -> List Int -> List Int -> Mapping -> List Int -> Int
        -> List Win %1 -> Drawn
frameIn i sf root rx ry f vp ds src at rk vs = case vs of
  Nil -> do
    let vw = viewW vp f
    let vh = viewH vp f
    let m = newCopy vw vh
    _ <- refill m f src vp [0, 0, bw f, bh f]
    if sf == root then do
      let x = argAt 0 at
      let y = argAt 1 at
      Drawn (Cons (Win i sf root 0 0 x y vw vh m rk) Nil) [x, y, vw, vh] True
    else Drawn (Cons (Win i sf root rx ry offscreen offscreen vw vh m rk) Nil) Nil True
  Cons v rest ->
    if wcid v == i && wsurf v == sf then case v of
      Win _ _ _ _ _ x y w h m _ -> do
        let vw = viewW vp f
        let vh = viewH vp f
        if w == vw && h == vh then do
          let rs = refill m f src vp (clipAll w h ds)
          Drawn (Cons (Win i sf root rx ry x y w h m rk) rest) (moved x y rs) False
        else do
          _ <- mapUnmap m
          let m2 = newCopy vw vh
          _ <- refill m2 f src vp [0, 0, bw f, bh f]
          Drawn (Cons (Win i sf root rx ry x y vw vh m2 rk) rest) [x, y, max w vw, max h vh] False
    else case frameIn i sf root rx ry f vp ds src at rk rest of
      Drawn ws rs n -> Drawn (Cons v ws) rs n

-- the same, with `f`'s pool found in the client's pools `ps` (unknown, or `f` not inside it:
-- nothing changes)
frameFrom :: Int -> Int -> Int -> Int -> Int -> Buf -> List Int -> List Int -> List Pool -> List Int
          -> Int -> List Win %1 -> Drawn
frameFrom i sf root rx ry f vp ds ps at rk vs = case ps of
  Nil -> Drawn vs Nil False
  Cons p rest ->
    if poolId p == bpool f then
      (if inPool f (mem p) then frameIn i sf root rx ry f vp ds (mem p) at rk vs else Drawn vs Nil False)
    else frameFrom i sf root rx ry f vp ds rest at rk vs

-- x and y of a child at offset `ox`, `oy` from its toplevel's window at `p` ([x, y]; Nil: none)
childX :: List Int -> Int -> Int
childX p ox = case p of
  Cons x _ -> x + ox
  Nil -> offscreen

childY :: List Int -> Int -> Int
childY p oy = case p of
  Cons _ (Cons y _) -> y + oy
  _ -> offscreen

-- client `i`'s child windows put where its state `t` places them now, from their toplevel's window
-- (`ps`, every window's place): the windows, and the rectangles they left and now cover
relayout :: Int -> St -> List WPos -> List Win %1 -> Drawn
relayout i t ps vs = case vs of
  Nil -> Drawn Nil Nil False
  Cons v rest -> case relayout i t ps rest of
    Drawn ws rs n ->
      if wcid v /= i || wsurf v == wroot v then Drawn (Cons v ws) rs n
      else case drawnAt (wsurf v) t of
        Cons r (Cons ox (Cons oy _)) -> do
          let p = posOf i r ps
          let tx = childX p ox
          let ty = childY p oy
          if tx == wx v && ty == wy v && r == wroot v then Drawn (Cons v ws) rs n
          else case v of
            Win c sf _ _ _ x y w h m rk ->
              Drawn (Cons (Win c sf r ox oy tx ty w h m rk) ws) ([x, y, w, h, tx, ty, w, h] ++ rs) n
        _ -> Drawn (Cons v ws) rs n

-- rows y … y1 - 1, columns x … x + w - 1 of the host window filled with the background (`base`:
-- the pixel of `dst` where the host window starts)
fillRows :: Mapping -> Int -> HostSt -> Int -> Int -> Int -> Int -> Int
fillRows dst base hs x y y1 w =
  if y >= y1 then 0
  else do
    _ <- mapFill32 dst ((base + y * hw hs + x) * 4) w background
    fillRows dst base hs x (y + 1) y1 w

-- the same rows and columns (host window coordinates, inside window `v`) drawn from its copy
copyWinRows :: Mapping -> Int -> HostSt -> Win -> Int -> Int -> Int -> Int -> Int
copyWinRows dst base hs v x y y1 w =
  if y >= y1 then 0
  else do
    _ <- mapCopy dst ((base + y * hw hs + x) * 4) (back v) (((y - wy v) * ww v + x - wx v) * 4) (w * 4)
    copyWinRows dst base hs v x (y + 1) y1 w

-- the windows `vs`, bottom first, drawn over rectangle (x, y, w, h) of the host window
overlay :: Mapping -> Int -> HostSt -> List Win -> Int -> Int -> Int -> Int -> Int
overlay dst base hs vs x y w h = case vs of
  Nil -> 0
  Cons v rest -> do
    let x0 = max x (wx v)
    let y0 = max y (wy v)
    let x1 = min (x + w) (wx v + ww v)
    let y1 = min (y + h) (wy v + wh v)
    _ <- if x1 > x0 && y1 > y0 && seenBy (locker hs) v && mapLen (back v) >= ww v * wh v * 4
         then copyWinRows dst base hs v x0 y0 y1 (x1 - x0) else 0
    overlay dst base hs rest x y w h

-- rectangles `rs` (inside the host window) drawn again: the background, then each window
compose :: Mapping -> Int -> HostSt -> List Win -> List Int -> Int
compose dst base hs vs rs = case rs of
  Cons x (Cons y (Cons w (Cons h rest))) -> do
    _ <- fillRows dst base hs x y (y + h) w
    _ <- overlay dst base hs vs x y w h
    compose dst base hs vs rest
  _ -> 0

-- rectangles `rs` of the host window drawn again and shown: clipped to it; nested, composed and
-- sent to the host as the damage; on a card, kept for the next frame (`frameOut`)
redraw :: Sock -> Scene %1 -> HostSt -> List Int -> Scene
redraw host sc hs rs =
  let cs = clipAll (hw hs) (hh hs) rs in
  if hbuf hs == 0 || cs == Nil || mapLen (smem sc) < hw hs * hh hs * 4 then sc
  else if dcard hs >= 0 then case sc of
    Scene cd m dm ins vs px py k md g ->
      Scene cd m (moreDamage (hw hs) (hh hs) dm cs) ins vs px py k md g
  else do
    _ <- compose (smem sc) 0 hs (wins sc) cs
    _ <- sendWords host (presentRects (hbuf hs) cs)
    sc

-- rectangles `rs` added to `dm` (a screen of `w` x `h`): past 64 of them, the whole screen
moreDamage :: Int -> Int -> List Int -> List Int -> List Int
moreDamage w h dm rs =
  if length dm + length rs > 4 * 64 then [0, 0, w, h] else dm ++ rs

-- ─── frames on a card ────────────────────────────────────────────────────────────────────────────
-- On a card the screen changes once per vertical blank at most. What changed since the last frame
-- (the scene's damage) is composed into the framebuffer not shown, with what changed in the
-- frame before (shown from the other buffer, so missing from this one), and flipped to: the card
-- shows it from the next vertical blank and then says so (an event on its fd). Until then nothing
-- is drawn: either buffer is on the screen or about to be. The frame callbacks the clients
-- committed go with the frame, and fire when it is shown, so that a client draws once per
-- refresh of the screen, no faster. With nothing changed but callbacks waiting (a client drawing
-- what does not show), the next vertical blank is asked for instead. One framebuffer (the card
-- refused two): drawn into as it is shown, and the vertical blank asked for to pace the clients.

-- the first pixel of the framebuffer drawn into: on a card with two, the one not shown
backBase :: HostSt -> Int
backBase hs = if hfb2 hs > 0 && hfront hs == 0 then hw hs * hh hs else 0

-- the scene, the host's state and the clients after a frame went out
data Framed = Framed { frsc :: Scene, frhs :: HostSt, frcs :: List Client }

-- the next frame drawn and flipped to (or a vertical blank asked for), when on a card, with the
-- seat, no frame on its way and something to show or callbacks waiting. Should the card refuse,
-- the callbacks fire at once (the clients are not left waiting).
frameOut :: Scene %1 -> HostSt -> List Client %1 -> Framed
frameOut sc hs cs =
  if dcard hs < 0 || flipping hs || away hs
     || (sdmg sc == Nil && not (any (\c -> held (cst c) /= Nil) cs)) then Framed sc hs cs
  else case sc of
    Scene cd m dm ins vs px py k md g -> do
      let fd = dcard hs
      let two = hfb2 hs > 0
      let base = backBase hs
      let empty = dm == Nil
      _ <- compose m base hs vs dm
      _ <- if two && not empty then compose m base hs vs (hlast hs) else 0
      -- (every screen flips; one vertical blank, the first screen's, paces the rest)
      let pipe = maybe 0 opipe (head (houts hs))
      let fl = if empty || not two then Flips 0 0 else drmFlipAll fd (houts hs) (1 - hfront hs)
      let r = if empty then drmVblank fd pipe
              else if two then (if fasked fl > 0 then 0 else ferr fl)
              else do
                _ <- sum (map (\o -> drmDirty fd (ofb o)) (houts hs))
                drmVblank fd pipe
      let pend = if empty || not two then 1 else fasked fl
      _ <- if empty || getEnv "AXWL_SHOT" == "" then 0
           else writeFile (getEnv "AXWL_SHOT") (screenPpm m base (hw hs) (hh hs))
      let flipped = r == 0 && two && not empty
      let hs2 = if flipped then hs { flipping = True, hpend = pend, hfront = 1 - hfront hs, hlast = dm }
                else hs { flipping = r == 0, hpend = pend }
      let sc2 = Scene cd m Nil ins vs px py k md g
      _ <- if r /= 0 && debug 0 then ePutStrLn ("axwl: the card refused the frame (" ++ showInt r ++ ")")
           else putStr ""
      if r == 0 then Framed sc2 hs2 (map (\c -> apply (\t -> Out (armFrames t) Nil Nil) c) cs)
      else Framed sc2 hs2 (fireAll nowMs (map (\c -> apply (\t -> Out (armFrames t) Nil Nil) c) cs))

-- client `i`'s windows with the screens each is on (surface, screen index): those its rectangle
-- overlaps on the canvas, or the one screen with no card (nested, headless) for a window placed
screensOf :: Int -> List Win -> List Output -> List (Int, Int)
screensOf i ws os = case ws of
  Nil -> Nil
  Cons w rest ->
    if wcid w /= i || wx w <= offscreen then screensOf i rest os
    else if length os == 0 then Cons (wsurf w, 0) (screensOf i rest os)
    else map (\k -> (wsurf w, k)) (overlapped (wx w) (wy w) (ww w) (wh w) os 0) ++ screensOf i rest os

-- the indices (from `k`) of the screens a rectangle overlaps
overlapped :: Int -> Int -> Int -> Int -> List Output -> Int -> List Int
overlapped x y w h os k = case os of
  Nil -> Nil
  Cons o rest ->
    if x < ox o + ow o && x + w > ox o && y < oh o && y + h > 0
    then Cons k (overlapped x y w h rest (k + 1))
    else overlapped x y w h rest (k + 1)

-- the frame on its way shown at `ms`: every client's callbacks for it fire
fireAll :: Int -> List Client %1 -> List Client
fireAll ms cs = map (\c -> apply (\t -> fireFrames t ms) c) cs

-- the card's events read (it is ready): how many vertical blanks and flips are among them, and
-- the time of the last (-1: none)
data CardEv = CardEv { cevs :: Int, cms :: Int }

cardEvent :: Fd -> CardEv
cardEvent card = do
  let b = fdRead card 1024
  let ts = drmEvents b 0 (bufLen b)
  CardEv (length ts) (fromMaybe (-1) (last ts))

-- the screen (on a card) as a text PPM at half size: every other pixel of every other row of the
-- framebuffer from pixel `base`
screenPpm :: Mapping -> Int -> Int -> Int -> String
screenPpm m base w h =
  strJoin "\n" (Cons ("P3\n" ++ showInt (w / 2) ++ " " ++ showInt (h / 2) ++ "\n255")
                      (screenRows m base w (h / 2) 0))
    ++ "\n"

screenRows :: Mapping -> Int -> Int -> Int -> Int -> List String
screenRows m base w n y =
  if y >= n then Nil
  else Cons (strJoin " " (screenRow m (base + 2 * y * w) (w / 2) 0 Nil)) (screenRows m base w n (y + 1))

-- the pixels of a row from offset `x`.. (in pixels) of `n`, every other one, in front of `acc`
-- (built from the right)
screenRow :: Mapping -> Int -> Int -> Int -> List String -> List String
screenRow m base n i acc =
  if i >= n then acc
  else screenRow m base n (i + 1) (Cons (rgb (mapReadU32 m (4 * (base + 2 * (n - 1 - i))))) acc)

-- buffer `b`, just shown by client `i` in state `t`: when a surface of the client with a place
-- shows it (a toplevel, or a popup or subsurface of one) and axwl is nested, on a card or has
-- input devices of its own (something can point at the windows), its window brought up
-- to date (a new one raises its toplevel's windows), the client's child windows placed again, and
-- what changed drawn again
present :: Sock -> HostSt -> Int -> St -> List Pool -> Int -> Scene %1 -> Scene
present host hs i t ps b sc = case placeShowing b t of
  Cons sf (Cons root (Cons ox (Cons oy _))) ->
    if sockFd host < 0 && dcard hs < 0 && length (sinput sc) == 0 then sc
    else case bufOf b (bufs t) of
      Nothing -> sc
      Just f -> case sc of
        Scene cd m dm ins vs x y k md g -> do
          -- (a toplevel: the offset that puts its window geometry, not its surface, at its place)
          let gx = if sf == root then 0 - argAt 0 (geoOf sf t) else ox
          let gy = if sf == root then 0 - argAt 1 (geoOf sf t) else oy
          -- a new toplevel the `k`th placed, clear of the panels' bands; a layer surface where
          -- its anchors put it, among the windows by its layer
          let lay = isLayer root t
          let zs = hzones hs
          let vp = viewOf sf t f
          let at = if lay then layerAt root (viewW vp f) (viewH vp f) t
                   else [placeAt k + argAt 2 zs + gx, placeAt k + argAt 0 zs + gy]
          case frameFrom i sf root gx gy f vp (damageShowing b t) ps at (layerRank root t) vs of
            Drawn vs2 rs n -> do
              let vs3 = restack (if n then raiseGroup i root vs2 else vs2)
              -- (a layer surface of a new size, or anchored anew, moved to its place)
              let want = if lay && sf == root then layerAt root (viewW vp f) (viewH vp f) t else Nil
              let moved0 = case want of
                    Cons tx (Cons ty _) ->
                      if posOf i root (positions vs3) == want then Drawn vs3 Nil False
                      else moveWin i root tx ty vs3
                    _ -> Drawn vs3 Nil False
              case moved0 of
               Drawn vs3b rs1 _ -> case relayout i t (positions vs3b) vs3b of
                Drawn vs4 rs2 _ -> do
                  let up = if n then groupRects i root vs4 else Nil
                  redraw host (Scene cd m dm ins vs4 x y (if n && sf == root && not lay then k + 1 else k) md g) hs
                         (rs ++ rs1 ++ rs2 ++ up)
  _ -> do
    -- the drag icon's surface: its window brought up to date (`iconSync` makes and places it)
    let d = dnd hs
    let sf = surfShowing b t
    if not (dndOn hs) || dc d /= i || dicon d == 0 || sf /= dicon d then sc
    else case bufOf b (bufs t) of
      Nothing -> sc
      Just f -> case sc of
        Scene cd m dm ins vs x y k md g ->
          if not (any (\v -> wroot v == iconRoot) vs) then Scene cd m dm ins vs x y k md g
          else case frameFrom i sf iconRoot 0 0 f (viewOf sf t f) (damageShowing b t) ps Nil iconRank vs of
            Drawn vs2 rs _ -> redraw host (Scene cd m dm ins vs2 x y k md g) hs rs

presentAll :: Sock -> HostSt -> Int -> St -> List Pool -> List Int -> Scene %1 -> Scene
presentAll host hs i t ps bs sc = foldl (\s b -> present host hs i t ps b s) sc bs

-- [client, surface, x, y in it, its window's x, y, width, height, its toplevel's surface, and its
-- rank] of the topmost window at (x, y) of the host window; Nil: none there
hit :: Int -> Int -> Int -> List Win -> List Int
hit lk x y vs = case vs of
  Nil -> Nil
  Cons v rest ->
    let above = hit lk x y rest in
    if above /= Nil then above
    else if wroot v /= iconRoot && seenBy lk v && x >= wx v && x < wx v + ww v && y >= wy v
            && y < wy v + wh v then
      [wcid v, wsurf v, x - wx v, y - wy v, wx v, wy v, ww v, wh v, wroot v, wrank v]
    else Nil

-- whether window `v` is seen (drawn, under the pointer) with the session locked by client `lk`
-- (0: not locked; -1: locked by a client that went away): unlocked, everything but lock
-- surfaces; locked, only the locking client's lock surfaces
seenBy :: Int -> Win -> Bool
seenBy lk v = if wrank v == lockRank then lk > 0 && wcid v == lk else lk == 0

-- the toplevel surface in a `hit` (0: none)
hitRoot :: List Int -> Int
hitRoot h = argAt 8 h

-- the windows split: the others, and window (i, sf)
data Split = Split { below :: List Win, picked :: List Win }

split :: Int -> Int -> List Win %1 -> Split
split i sf vs = case vs of
  Nil -> Split Nil Nil
  Cons v rest -> case split i sf rest of
    Split b p ->
      if wcid v == i && wsurf v == sf then Split b (Cons v p) else Split (Cons v b) p

-- the windows split: the others, and those of client `i`'s toplevel `root`
splitGroup :: Int -> Int -> List Win %1 -> Split
splitGroup i root vs = case vs of
  Nil -> Split Nil Nil
  Cons v rest -> case splitGroup i root rest of
    Split b p ->
      if wcid v == i && wroot v == root then Split b (Cons v p) else Split (Cons v b) p

-- client `i`'s toplevel `root` on top of the others, its popups and subsurfaces on top of it
raiseGroup :: Int -> Int -> List Win %1 -> List Win
raiseGroup i root vs = case splitGroup i root vs of
  Split b g -> case split i root g of
    Split kids top -> b ++ top ++ kids

-- client `i`'s windows of toplevel `root` moved by (dx, dy): the windows, and the rectangles
-- they left and now cover
shiftGroup :: Int -> Int -> Int -> Int -> List Win %1 -> Drawn
shiftGroup i root dx dy vs = case vs of
  Nil -> Drawn Nil Nil False
  Cons v rest -> case shiftGroup i root dx dy rest of
    Drawn ws rs n ->
      if wcid v == i && wroot v == root then case v of
        Win c sf r ox oy x y w h m rk ->
          Drawn (Cons (Win c sf r ox oy (x + dx) (y + dy) w h m rk) ws)
                ([x, y, w, h, x + dx, y + dy, w, h] ++ rs) n
      else Drawn (Cons v ws) rs n

-- client `i`'s toplevel `root` moved to (x, y), its popups and subsurfaces with it
moveWin :: Int -> Int -> Int -> Int -> List Win %1 -> Drawn
moveWin i root x y vs = case posOf i root (positions vs) of
  Cons ox (Cons oy _) -> shiftGroup i root (x - ox) (y - oy) vs
  _ -> Drawn vs Nil False

-- whether client `i` (among `cs`) still shows surface `sf` where it has a place
alive :: List Client -> Int -> Int -> Bool
alive cs i sf = any (\c -> cid c == i && drawnAt sf (cst c) /= Nil) cs

-- the windows whose toplevel is still shown; the copies of the others dropped, and the
-- rectangles they covered
prune :: List Client -> List Win %1 -> Drawn
prune cs vs = case vs of
  Nil -> Drawn Nil Nil False
  Cons v rest -> case prune cs rest of
    Drawn ws rs n ->
      if wroot v == iconRoot || alive cs (wcid v) (wsurf v) then Drawn (Cons v ws) rs n
      else case v of
        Win _ _ _ _ _ x y w h m _ -> do
          _ <- mapUnmap m
          Drawn ws ([x, y, w, h] ++ rs) n

dropWins :: List Win %1 -> Int
dropWins vs = case vs of
  Nil -> 0
  Cons v rest -> case v of
    Win _ _ _ _ _ _ _ _ _ m _ -> do
      _ <- mapUnmap m
      dropWins rest

dropScene :: Scene %1 -> Int
dropScene sc = case sc of
  Scene cd m dm ins vs _ _ _ _ _ -> do
    _ <- dropWins vs
    _ <- mapUnmap m
    _ <- fdClose cd
    closeFds ins

-- answer the messages in order; `km` is the keymap memfd (a copy goes with each wl_keyboard);
-- `host` and `hs`: the host window, when nested, whose windows `sc` a frame shown updates (before
-- the client is told its buffer is released, as it may draw into it again then)
-- (`xs`: the pipes clients sent with wl_data_offer.receive, for the selection's owner to write)
data One = One { onec :: Client, onesc :: Scene, onex :: List Xfer }

serveMsgs :: Fd -> Sock -> HostSt -> List Msg -> Client %1 -> Scene %1 -> List Xfer %1 -> One
serveMsgs km host hs ms c sc xs = case ms of
  Nil -> One c sc xs
  Cons m rest -> case c of
    Client s i t p ps -> do
      _ <- if debug 0 then ePutStrLn ("client " ++ showInt i ++ ": " ++ describe t m) else putStr ""
      let iface = ifaceOf (obj m) (objs t)
      _ <- if iface == ifSeat && op m == 1 then netSendFd s (fdDup km) else 0
      -- (a drag's offer is read by the client it was dropped on, focused or not)
      let ofDrag = obj m == dndOffer t && obj m /= 0
      let xs2 = if iface == ifDataOffer && op m == 1
                then takeXfer (ofDrag || focus t /= 0) (if ofDrag then 2 else 0) (argString (args m))
                              (netTakeFd s) xs
                else if iface == ifPrimOffer && op m == 0
                then takeXfer (focus t /= 0) 1 (argString (args m)) (netTakeFd s) xs
                else xs
      let ps1 = poolsAfter s iface m (nextSrv t) ps
      _ <- if debug 0 && iface == ifShm && op m == 0 then ePutStrLn (poolInfo (argAt 0 (args m)) ps1)
           else if debug 0 && iface == ifPool && op m == 2 then ePutStrLn (poolInfo (obj m) ps1)
           else putStr ""
      let r = handle t m
      let ps2 = sweepPools (st r) ps1
      -- each frame shown, when headless (nothing else shows it) or with AXWL_DEBUG; nested, the
      -- window shows it
      _ <- if debug 0 || getEnv "AXWL_HOST" == ""
           then mapM_ (\b -> ePutStrLn ("client " ++ showInt i ++ " " ++ frameInfo (st r) ps2 b)) (shown r)
           else putStr ""
      -- (on a card, $AXWL_SHOT is the screen: `frameOut` writes it)
      _ <- if dcard hs >= 0 then 0
           else sum (map (\b -> shot (st r) ps2 b) (shown r))
      let sc2 = presentAll host hs i (st r) ps2 (shown r) sc
      _ <- sendWords s (events r)
      serveMsgs km host hs rest (Client s i (st r) p ps2) sc2 xs2

-- the clients after serving some: Nil for one that has gone
data Many = Many { manyc :: List Client, manysc :: Scene, manyx :: List Xfer }

-- read what a readable client sent and answer it
serveClient :: Fd -> Sock -> HostSt -> Client %1 -> Scene %1 -> Many
serveClient km host hs c sc = do
  let b = netRecvBuf (sock c) 4096
  let n = bufLen b
  if n == 0 then do
    _ <- closeClient c
    Many Nil sc Nil
  else case c of
    Client s i t p ps -> case parse (p ++ words32 b 0 n) of
      (ms, left) -> case serveMsgs km host hs ms (Client s i t left ps) sc Nil of
        One c2 sc2 xs -> Many [c2] sc2 xs

-- serve the clients whose fd is ready
serveReady :: Fd -> Sock -> HostSt -> List Int -> List Client %1 -> Scene %1 -> Many
serveReady km host hs ready cs sc = case cs of
  Nil -> Many Nil sc Nil
  Cons c rest ->
    if elem (clientFd c) ready then case serveClient km host hs c sc of
      Many c2 sc2 x2 -> case serveReady km host hs ready rest sc2 of
        Many cs3 sc3 x3 -> Many (c2 ++ cs3) sc3 (x2 ++ x3)
    else case serveReady km host hs ready rest sc of
      Many cs3 sc3 x3 -> Many (Cons c cs3) sc3 x3

closeAll :: List Client %1 -> Int
closeAll cs = case cs of
  Nil -> 0
  Cons c rest -> do
    _ <- closeClient c
    closeAll rest

-- ─── the clipboard ──────────────────────────────────────────────────────────────────────────────
-- a pipe a client sent to read selection `xkind` (0: the clipboard, 1: the primary selection) as
-- mime type `xmime`
data Xfer = Xfer { xkind :: Int, xmime :: String, xfd :: Fd }

-- a selection or drag request of client `qc` (with, for a new selection or drag, its source's types
-- and, for a drag, the actions it allows)
data ClipReq = ClipReq { qc :: Int, qclip :: Clip, qm :: List String, qa :: Int }

data Clipped = Clipped { clhs :: HostSt, clcs :: List Client }

-- a pipe sent to read the selection as `mime`: kept when its client has the keyboard focus, else
-- closed (a client in the background does not read the clipboard)
takeXfer :: Bool -> Int -> String -> Fd %1 -> List Xfer %1 -> List Xfer
takeXfer ok kind mime f xs =
  if ok then Cons (Xfer kind mime f) xs
  else do
    _ <- fdClose f
    xs

-- the clients' selection requests, in order
clipReqs :: List Client -> List ClipReq
clipReqs cs = case cs of
  Nil -> Nil
  Cons c rest -> map (\q -> clipReq (cid c) (cst c) q) (clips (cst c)) ++ clipReqs rest

clipReq :: Int -> St -> Clip -> ClipReq
clipReq i t q = case q of
  SetSel _ src -> ClipReq i q (mimesOf src t) 0
  DragStart src _ -> ClipReq i q (mimesOf src t) (actsOf src t)
  _ -> ClipReq i q Nil 0

-- the selection after a request: a client's new source takes it; its owner clearing it or
-- destroying its source leaves none
selAfter :: Sel -> ClipReq -> Sel
selAfter sel q = case qclip q of
  SetSel _ src -> Sel (qc q) src (qm q) 0
  ClearSel _ -> if so sel == qc q then noSel else sel
  SrcGone _ src -> if so sel == qc q && ss sel == src then noSel else sel
  _ -> sel

-- selection `kind` after the requests (one whose client has gone is none); a new one is offered to
-- no one yet
selNext :: Int -> List Int -> List ClipReq -> Sel -> Sel
selNext kind owners reqs old = do
  let sel0 = if so old /= 0 && elem (so old) owners then old else noSel
  let sel = foldl selAfter sel0 (filter (\q -> clipKind (qclip q) == kind) reqs)
  if so sel /= so old || ss sel /= ss old then sel { sshown = 0 } else sel

-- the source a new selection replaced, as [(client, source)]
replaced :: Sel -> Sel -> List (Int, Int)
replaced old new = if ss old /= 0 && (so new /= so old || ss new /= ss old) then [(so old, ss old)] else Nil

-- after serving: the selection requests applied, to the clipboard and to the primary selection;
-- the sources they replaced cancelled; each pipe sent to read one handed to its client. A new
-- selection is offered to no one yet: `turn` offers it to the client with the keyboard focus.
clipboard :: HostSt -> List Xfer %1 -> List Client %1 -> Clipped
clipboard hs xs cs = do
  let owners = map cid cs
  let reqs = clipReqs cs
  let c = selNext 0 owners reqs (csel hs)
  let p = selNext 1 owners reqs (psel hs)
  let olds = replaced (csel hs) c ++ replaced (psel hs) p
  let cs2 = tellSel olds cs
  let d0 = dnd hs
  let cs3 = deliver c p (Sel (dc d0) (dsrc d0) Nil 0) xs cs2
  case dndStep owners reqs d0 cs3 of
    Dragged d cs4 -> Clipped (hs { csel = c, psel = p, dnd = d }) cs4

-- each client's selection requests taken; the replaced sources `olds` (client, source) cancelled
tellSel :: List (Int, Int) -> List Client %1 -> List Client
tellSel olds cs = case cs of
  Nil -> Nil
  Cons c rest -> do
    let c1 = apply clipsTaken c
    let mine = map snd (filter (\o -> fst o == cid c1) olds)
    Cons (cancelEach mine c1) (tellSel olds rest)

cancelEach :: List Int -> Client %1 -> Client
cancelEach srcs c = case srcs of
  Nil -> c
  Cons src rest -> cancelEach rest (apply (cancelSource src) c)

-- both selections offered to client `active` (the one with the keyboard focus): on each of its
-- devices when it was not the last offered one, else on its new ones
offerSel :: HostSt -> Int -> Client %1 -> Client
offerSel hs active c =
  if active /= 0 && cid c == active
  then apply (offerOne 1 (psel hs) active) (apply (offerOne 0 (csel hs) active) c)
  else c

offerOne :: Int -> Sel -> Int -> St -> Out
offerOne kind sel active t = selectionTo kind (sshown sel /= active) (so sel /= 0) (sm sel) t

-- a selection marked as offered to `active`
shownTo :: Int -> Sel -> Sel
shownTo active sel = sel { sshown = active }

-- the pipes handed to the client of the selection each reads (clipboard `c`, primary `p`, the
-- drag's source `g`) as its source's send (closed when there is none)
deliver :: Sel -> Sel -> Sel -> List Xfer %1 -> List Client %1 -> List Client
deliver c p g xs cs = case xs of
  Nil -> cs
  Cons x rest -> do
    let sel = if xkind x == 0 then c else if xkind x == 1 then p else g
    deliver c p g rest (handTo (so sel) (ss sel) x cs)

handTo :: Int -> Int -> Xfer %1 -> List Client %1 -> List Client
handTo owner src x cs = case cs of
  Nil -> case x of
    Xfer k m f -> do
      _ <- fdClose f
      Nil
  Cons c rest ->
    if owner /= 0 && cid c == owner then case c of
      Client s i t p ps -> case x of
        Xfer k m f -> do
          _ <- netSendFd s f
          _ <- sendWords s (sendSource k src m)
          Cons (Client s i t p ps) rest
    else Cons c (handTo owner src x rest)

-- ─── drag and drop ──────────────────────────────────────────────────────────────────────────────
data Dragged = Dragged { dgd :: Dnd, dgcs :: List Client }

-- client `i` after `f` of its state (no client: none)
applyTo :: Int -> (St -> Out) -> List Client %1 -> List Client
applyTo i f cs = case cs of
  Nil -> Nil
  Cons c rest -> if cid c == i then Cons (apply f c) rest else Cons c (applyTo i f rest)

-- the drag after serving: over when its source's client went or destroyed the source (its target
-- told it left, unless dropped on it); over nothing when its target's client went; then the drag
-- requests applied in order
dndStep :: List Int -> List ClipReq -> Dnd -> List Client %1 -> Dragged
dndStep owners reqs d cs = do
  let srcGone = dc d /= 0 && (not (elem (dc d) owners)
                              || any (\q -> qc q == dc d && goneSrc (dsrc d) (qclip q)) reqs)
  if srcGone then Dragged noDnd (if dropped d then cs else applyTo (tc d) dndLeave cs)
  else do
    let d1 = if tc d /= 0 && not (elem (tc d) owners) then overNothing d else d
    dndReqs (filter (\q -> clipKind (qclip q) == 2) reqs) d1 cs

-- request `q` destroys source `src`
goneSrc :: Int -> Clip -> Bool
goneSrc src q = case q of
  SrcGone 0 s -> src /= 0 && s == src
  _ -> False

-- the drag over no surface
overNothing :: Dnd -> Dnd
overNothing d = d { tc = 0, tsf = 0, tmime = "", tact = 0 }

dndReqs :: List ClipReq -> Dnd -> List Client %1 -> Dragged
dndReqs qs d cs = case qs of
  Nil -> Dragged d cs
  Cons q rest -> case dndReq q d cs of
    Dragged d2 cs2 -> dndReqs rest d2 cs2

-- one drag request: a drag started (none other going on: the client's pointer leaves its
-- surface), else its source cancelled; the target accepting a type or choosing actions (the source
-- told; the action told to both); the target done after the drop (the source told), or its offer
-- gone after the drop: the drag over
dndReq :: ClipReq -> Dnd -> List Client %1 -> Dragged
dndReq q d cs = case qclip q of
  DragStart src icon ->
    if dc d /= 0 then Dragged d (applyTo (qc q) (cancelSource src) cs)
    else Dragged (Dnd (qc q) src (qm q) (qa q) 0 0 "" 0 False icon)
                 (applyTo (qc q) (\t -> pointerAt t 0 0 0) cs)
  DragAccept mime ->
    if dc d /= 0 && qc q == tc d then do
      -- (the source told before the type is kept: the call lends it, the drag keeps it)
      let cs2 = applyTo (dc d) (srcTarget (dsrc d) mime) cs
      Dragged (accepted mime d) cs2
    else Dragged d cs
  DragActs acts pref ->
    if dc d /= 0 && qc q == tc d then do
      let act = chooseAct (dacts d) acts pref
      Dragged (acted act d) (applyTo (dc d) (srcAction (dsrc d) act) (applyTo (tc d) (offerAction act) cs))
    else Dragged d cs
  DragDone ->
    if dropped d && qc q == tc d then Dragged noDnd (applyTo (dc d) (srcFinished (dsrc d)) cs)
    else Dragged d cs
  DragGone -> if dropped d && qc q == tc d then Dragged noDnd cs else Dragged d cs
  _ -> Dragged d cs

accepted :: String -> Dnd -> Dnd
accepted mime d = d { tmime = mime }

acted :: Int -> Dnd -> Dnd
acted act d = d { tact = act }

-- a drag going on, not yet dropped: the pointer carries it
dndOn :: HostSt -> Bool
dndOn hs = dc (dnd hs) /= 0 && not (dropped (dnd hs))

-- the pointer at (x, y) during a drag: over the same surface, motion; onto another, leave the old
-- and enter the new (a drag within one client enters only its own surfaces)
dndMove :: Int -> Int -> World %1 -> World
dndMove x y wd = case wd of
  World km kms sc hs cs active stop -> case sc of
    Scene cd m dm ins vs _ _ k md g -> do
      let d = dnd hs
      let h = hit (locker hs) x y vs
      let i = fromMaybe 0 (head h)
      let sf = fromMaybe 0 (head (drop 1 h))
      let lx = fromMaybe 0 (head (drop 2 h))
      let ly = fromMaybe 0 (head (drop 3 h))
      let same = i /= 0 && i == tc d && sf == tsf d
      let ok = i /= 0 && (dsrc d /= 0 || i == dc d)
      let cs2 = dndOver same ok d i sf lx ly cs
      let d2 = if same then d else if ok then over i sf d else overNothing d
      _ <- if debug 0 && not same then
             ePutStrLn ("axwl: drag at " ++ showInt x ++ "," ++ showInt y ++ " over client "
                        ++ showInt (tc d2) ++ " surface " ++ showInt (tsf d2))
           else putStr ""
      World km kms (Scene cd m dm ins vs x y k md g) (hs { dnd = d2 }) cs2 active stop

over :: Int -> Int -> Dnd -> Dnd
over i sf d = d { tc = i, tsf = sf, tmime = "", tact = 0 }

dndOver :: Bool -> Bool -> Dnd -> Int -> Int -> Int -> Int -> List Client %1 -> List Client
dndOver same ok d i sf lx ly cs =
  if same then applyTo i (dndMotion lx ly) cs
  else do
    -- leaving a target that took a type: the source told none is taken now
    let cs1 = if tmime d /= "" then applyTo (dc d) (srcTarget (dsrc d) "") cs else cs
    let cs2 = applyTo (tc d) dndLeave cs1
    if ok then applyTo i (dndEnter sf lx ly (dsrc d /= 0) (dmimes d) (dacts d)) cs2 else cs2

-- the button let go during a drag: dropped on the surface under it when that accepted a type and
-- an action (a drag within one client: when over one of its surfaces), the source told; else
-- the drag cancelled. The pointer then enters the surface under it again.
dndRelease :: World %1 -> World
dndRelease wd = case wd of
  World km kms sc hs cs active stop -> do
    let d = dnd hs
    let src = dsrc d
    let from = dc d
    let to = tc d
    let drops = to /= 0 && (src == 0 || (tmime d /= "" && (tact d /= 0 || dacts d == 0)))
    let d2 = if drops && src /= 0 then droppedNow d else noDnd
    _ <- if debug 0 then ePutStrLn (if drops then "axwl: drag dropped on client " ++ showInt to
                                    else "axwl: drag cancelled")
         else putStr ""
    let cs2 = if drops then applyTo from (srcDropped src) (applyTo to dndDrop cs)
              else applyTo from (cancelSource src) (applyTo to dndLeave cs)
    let h = hit (locker hs) (spx sc) (spy sc) (wins sc)
    let cs3 = case h of
                Cons i (Cons sf (Cons lx (Cons ly _))) -> pointTo i sf lx ly cs2
                _ -> pointTo 0 0 0 0 cs2
    World km kms sc (hs { dnd = d2 }) cs3 active stop

droppedNow :: Dnd -> Dnd
droppedNow d = d { dropped = True }

-- ─── focus and input ─────────────────────────────────────────────────────────────────────────────
-- client `c` after `f` of its state: the events sent, the state kept
apply :: (St -> Out) -> Client %1 -> Client
apply f c = case c of
  Client s i t p ps -> do
    let r = f t
    _ <- sendWords s (events r)
    Client s i (st r) p ps

-- the client a toplevel has just given the focus to (one other than `active` with a focused
-- surface), else `active`
newActive :: Int -> List Client -> Int
newActive active cs = case filter (\c -> cid c /= active && focus (cst c) /= 0) cs of
  Nil -> active
  Cons c _ -> cid c

-- every client but `active` loses the keyboard focus (is sent leave if it had it)
unfocusOthers :: Int -> List Client %1 -> List Client
unfocusOthers active cs = case cs of
  Nil -> Nil
  Cons c rest ->
    if cid c /= active && focus (cst c) /= 0 then
      Cons (apply (\t -> focusSurface t 0) c) (unfocusOthers active rest)
    else Cons c (unfocusOthers active rest)

-- client `i` given the keyboard focus for a click on its surface `sf` of toplevel `root`: the popup
-- clicked, else the toplevel (the others lose it)
giveFocusAt :: Int -> Int -> Int -> List Client %1 -> List Client
giveFocusAt i sf root cs = case cs of
  Nil -> Nil
  Cons c rest ->
    if cid c == i then
      Cons (apply (\t -> focusSurface t (if isPopup sf t then sf else root)) c) (giveFocusAt i sf root rest)
    else Cons c (giveFocusAt i sf root rest)

-- the popups with the grab dismissed in every client but the one whose popup `h` (a `hit`) is on;
-- whether any was
dismissOutside :: List Int -> List Client %1 -> List Client
dismissOutside h cs = case cs of
  Nil -> Nil
  Cons c rest ->
    if hasGrab (cst c) && not (onPopupOf c h) then Cons (apply dismissPopups c) (dismissOutside h rest)
    else Cons c (dismissOutside h rest)

-- whether `hit` `h` is on one of client `c`'s popups
onPopupOf :: Client -> List Int -> Bool
onPopupOf c h = case h of
  Cons i (Cons sf _) -> i == cid c && isPopup sf (cst c)
  _ -> False

-- whether a click with `hit` `h` dismisses some client's popups
dismisses :: List Int -> List Client -> Bool
dismisses h cs = any (\c -> hasGrab (cst c) && not (onPopupOf c h)) cs

-- client `i`'s surface `sf` given the keyboard focus (the others lose it)
giveFocus :: Int -> Int -> List Client %1 -> List Client
giveFocus i sf cs = case cs of
  Nil -> Nil
  Cons c rest ->
    if cid c == i then Cons (apply (\t -> focusSurface t sf) c) (giveFocus i sf rest)
    else Cons c (giveFocus i sf rest)

-- client `i`'s toplevel `sf` asked to take size `w`x`h`
resizeClient :: Int -> Int -> Int -> Int -> List Client %1 -> List Client
resizeClient i sf w h cs = case cs of
  Nil -> Nil
  Cons c rest ->
    if cid c == i then Cons (apply (\t -> resizeTop t sf w h) c) rest
    else Cons c (resizeClient i sf w h rest)

-- input step `xs` played to client `active`
play :: Int -> List Act -> List Client %1 -> List Client
play active xs cs = case cs of
  Nil -> Nil
  Cons c rest ->
    if cid c == active then Cons (apply (\t -> acts t xs) c) rest
    else Cons c (play active xs rest)

-- event `a` given to every client (a button or a scroll: only the one with the pointer has it)
toAll :: Act -> List Client %1 -> List Client
toAll a cs = map (\c -> apply (\t -> act t a) c) cs

-- the pointer over surface `sf` of client `i` at (x, y) (`i` 0: over no window): that client is
-- sent enter or motion, any other that had the pointer leave
pointTo :: Int -> Int -> Int -> Int -> List Client %1 -> List Client
pointTo i sf x y cs = case cs of
  Nil -> Nil
  Cons c rest ->
    if cid c == i then Cons (apply (\t -> pointerAt t sf x y) c) (pointTo i sf x y rest)
    else if pfocus (cst c) /= 0 then Cons (apply (\t -> pointerAt t 0 0 0) c) (pointTo i sf x y rest)
    else Cons c (pointTo i sf x y rest)

-- ─── what the host asks ──────────────────────────────────────────────────────────────────────────
-- what the host's events change: the keymap memfd and its size, the windows, the host window's
-- state, the clients, the client with the keyboard focus, and why to stop ("": go on)
data World = World { wkm :: Fd, wkms :: Int, wsc :: Scene, whs :: HostSt,
                     wcs :: List Client, wact :: Int, wstop :: String }

-- keymap memfd `km` (`n` bytes) sent to each of a client's keyboards `ks`
sendKeymaps :: Sock -> Fd -> Int -> List Int -> Int
sendKeymaps s km n ks = case ks of
  Nil -> 0
  Cons k rest -> do
    _ <- netSendFd s (fdDup km)
    _ <- sendWords s (msg k 0 [1, n])
    sendKeymaps s km n rest

rekey :: Fd -> Int -> List Client %1 -> List Client
rekey km n cs = case cs of
  Nil -> Nil
  Cons c rest -> case c of
    Client s i t p ps -> do
      _ <- sendKeymaps s km n (keyboards t)
      Cons (Client s i (t { kmSize = n }) p ps) (rekey km n rest)

-- a pointer button pressed at (x, y): the window there raised (with its toplevel's others) and
-- given the keyboard focus
clickAt :: Sock -> Int -> Int -> World %1 -> World
clickAt host x y wd = case wd of
  World km kms sc hs cs active stop -> case hit (locker hs) x y (wins sc) of
    Cons i (Cons sf _) -> case sc of
      Scene cd m dm ins vs px py k md g -> do
        let h = hit (locker hs) x y vs
        let root = hitRoot h
        -- (a layer surface keeps its place among the windows; it takes the focus only when it
        -- takes the keyboard, and nothing does while a panel or launcher holds it)
        let win = argAt 9 h == winRank
        let vs2 = if win then restack (raiseGroup i root vs) else vs
        let rs = if win then groupRects i root vs2 else Nil
        let sc2 = redraw host (Scene cd m dm ins vs2 px py k md g) hs rs
        let takes = any (\c -> cid c == i && takesFocus root (cst c)) cs
                    && not (any (\c -> cid c /= i && holdsKeyboard (cst c)) cs)
        if takes then World km kms sc2 hs (unfocusOthers i (giveFocusAt i sf root cs)) i stop
        else World km kms sc2 hs cs active stop
    _ -> World km kms sc hs cs active stop

-- a press with the drag modifier held, on a window: raised and focused as by a click, and a move
-- (left button) or a resize (any other) begins
beginDrag :: Sock -> Int -> World %1 -> World
beginDrag host b wd = case clickAt host (spx (wsc wd)) (spy (wsc wd)) wd of
  World km kms sc hs cs active stop -> case sc of
    Scene cd m dm ins vs px py k md _ -> do
      let h = hit (locker hs) px py vs
      let i = argAt 0 h
      let root = hitRoot h
      -- (a layer surface is not moved nor resized)
      case (if argAt 9 h == winRank then geomOf i root vs else Nil) of
        Cons vx (Cons vy (Cons vw (Cons vh _))) ->
          World km kms (Scene cd m dm ins vs px py k md (Grab (if b == 272 then 1 else 2) i root px py vx vy vw vh vw vh))
                hs cs active stop
        _ -> World km kms (Scene cd m dm ins vs px py k md NoGrab) hs cs active stop

-- the pointer at (x, y) during a drag: the window moved with it, or its client asked for the size
-- the window would have (once per new size: the window takes it with the client's next buffer)
dragTo :: Sock -> Int -> Int -> World %1 -> World
dragTo host x y wd = case wd of
  World km kms sc hs cs active stop -> case sc of
    Scene cd m dm ins vs _ _ k md g -> case g of
      Grab kind i sf px py gx gy gw gh lw lh ->
        if kind == 1 then case moveWin i sf (gx + x - px) (gy + y - py) vs of
          Drawn vs2 rs _ -> do
            let sc2 = redraw host (Scene cd m dm ins vs2 x y k md (Grab kind i sf px py gx gy gw gh lw lh)) hs rs
            World km kms sc2 hs cs active stop
        else do
          let nw = max minW (gw + x - px)
          let nh = max minH (gh + y - py)
          if nw == lw && nh == lh then
            World km kms (Scene cd m dm ins vs x y k md (Grab kind i sf px py gx gy gw gh lw lh)) hs cs active stop
          else World km kms (Scene cd m dm ins vs x y k md (Grab kind i sf px py gx gy gw gh nw nh)) hs
                     (resizeClient i sf nw nh cs) active stop
      NoGrab -> World km kms (Scene cd m dm ins vs x y k md NoGrab) hs cs active stop
      Eaten -> World km kms (Scene cd m dm ins vs x y k md Eaten) hs cs active stop

-- whether a drag is going on
dragging :: Scene -> Bool
dragging sc = case sgrab sc of
  Grab _ _ _ _ _ _ _ _ _ _ _ -> True
  _ -> False

-- whether the press now held dismissed popups
eaten :: Scene -> Bool
eaten sc = case sgrab sc of
  Eaten -> True
  _ -> False

-- input from the host: keys to the client with the keyboard focus, the pointer to the window
-- under it (a press raises that window and gives it the focus). With the drag modifier held, a
-- press on a window starts a drag instead (left button: move it; right: resize it); the clients
-- see neither its press, its motion nor its release. A press outside a client's grabbing popups
-- dismisses them and goes no further.
hostInput :: Sock -> Act -> World %1 -> World
hostInput host a wd = case wd of
  World km kms sc hs cs active stop ->
    hostInput1 host a (World km kms sc (hs { lastIn = uptimeMs }) cs active stop)

-- (input `a`, its time noted for the idle notifications)
hostInput1 :: Sock -> Act -> World %1 -> World
hostInput1 host a wd = case a of
  Move x y ->
    if dndOn (whs wd) then dndMove x y wd
    else if dragging (wsc wd) then dragTo host x y wd
    else case wd of
      World km kms sc hs cs active stop -> case sc of
        Scene cd m dm ins vs _ _ k md g -> case hit (locker hs) x y vs of
          Cons i (Cons sf (Cons lx (Cons ly _))) ->
            World km kms (Scene cd m dm ins vs x y k md g) hs (pointTo i sf lx ly cs) active stop
          _ -> World km kms (Scene cd m dm ins vs x y k md g) hs (pointTo 0 0 0 0 cs) active stop
  Leave -> case wd of
    World km kms sc hs cs active stop -> World km kms sc hs (pointTo 0 0 0 0 cs) active stop
  Button b s ->
    -- (during a drag of data, the press is no one's; the release drops it)
    if dndOn (whs wd) then (if s == 0 then dndRelease wd else wd)
    else if s == 1 && not (dragging (wsc wd)) && smods (wsc wd) .&. dragMod 0 /= 0 && (b == 272 || b == 273)
       && hit (locker (whs wd)) (spx (wsc wd)) (spy (wsc wd)) (wins (wsc wd)) /= Nil
      then beginDrag host b wd
    else if s == 0 && (dragging (wsc wd) || eaten (wsc wd)) then case wd of
      World km kms sc hs cs active stop -> case sc of
        Scene cd m dm ins vs px py k md _ -> World km kms (Scene cd m dm ins vs px py k md NoGrab) hs cs active stop
    else if s == 1 && dismisses (hit (locker (whs wd)) (spx (wsc wd)) (spy (wsc wd)) (wins (wsc wd))) (wcs wd) then
      case wd of
        World km kms sc hs cs active stop -> do
          let h = hit (locker hs) (spx sc) (spy sc) (wins sc)
          case sc of
            Scene cd m dm ins vs px py k md _ ->
              World km kms (Scene cd m dm ins vs px py k md Eaten) hs (dismissOutside h cs) active stop
    else
      let wd2 = if s == 1 then clickAt host (spx (wsc wd)) (spy (wsc wd)) wd else wd in
      case wd2 of
        World km kms sc hs cs active stop -> World km kms sc hs (toAll a cs) active stop
  Axis _ _ -> case wd of
    World km kms sc hs cs active stop -> World km kms sc hs (toAll a cs) active stop
  Mods d _ _ _ -> case wd of
    World km kms sc hs cs active stop -> case sc of
      Scene cd m dm ins vs px py k _ g -> World km kms (Scene cd m dm ins vs px py k d g) hs (play active [a] cs) active stop
  _ -> case wd of
    World km kms sc hs cs active stop -> World km kms sc hs (play active [a] cs) active stop

-- the host's actions done in order: a new host window buffer (a memfd sent to the host, mapped
-- here, every window drawn into it), the host's keymap (copied into a memfd of ours, sent to
-- every keyboard), input, a stop
hostActs :: Sock -> List HAct -> World %1 -> World
hostActs host xs wd = case xs of
  Nil -> wd
  Cons x rest -> case x of
    HBuffer w h -> case wd of
      World km kms sc hs cs active stop -> case sc of
        Scene cd old dm ins vs px py k md g -> do
          _ <- mapUnmap old
          let f = fdMemfd (w * h * 4)
          let m = fdMap (fdDup f) (w * h * 4)
          let hs2 = withBuffer hs w h
          _ <- if mapLen m >= w * h * 4 then compose m 0 hs2 vs [0, 0, w, h] else 0
          _ <- netSendFd host f
          _ <- sendWords host (bufferReqs hs w h)
          hostActs host rest (World km kms (Scene cd m dm ins vs px py k md g) hs2 cs active stop)
    HKeymap n -> case wd of
      World km kms sc hs cs active stop -> do
        let hm = fdMap (netTakeFd host) n
        let f = fdMemfd n
        let m = fdMap (fdDup f) n
        _ <- if mapLen hm >= n && mapLen m >= n then mapCopy m 0 hm 0 n else 0
        _ <- mapUnmap m
        _ <- mapUnmap hm
        _ <- fdClose km
        let cs2 = rekey f n cs
        hostActs host rest (World f n sc hs cs2 active stop)
    HInput a -> hostActs host rest (hostInput host a wd)
    HClose -> case wd of
      World km kms sc hs cs active stop ->
        hostActs host rest (World km kms sc hs cs active "the host closed the window")
    HFail e -> case wd of
      World km kms sc hs cs active stop -> hostActs host rest (World km kms sc hs cs active e)

-- ─── the loop ────────────────────────────────────────────────────────────────────────────────────
-- what the host sent, when its socket is ready (else nothing)
hostRecv :: Sock -> Bool -> Buffer U8
hostRecv host ready = if ready then netRecvBuf host 65536 else newBuffer 0

-- `km`/`kmSize`: the keymap memfd and its size; `next`: the next client number; `idle`: seconds
-- without a client; `active`: the client with the keyboard focus (0: none); `steps`: the input
-- script still to play; `host`, `sc`, `hs`, `hp`: the host connection (a failed one when not
-- nested), the windows and the host window's pixels, its state and the words of a host message
-- not complete yet
loop :: Listener %1 -> Fd %1 -> Int -> List Client %1 -> Int -> Int -> Int -> List (List Act)
     -> Sock %1 -> Scene %1 -> HostSt -> List Int -> IO ()
loop l km kms cs next idle active steps host sc hs0 hp = do
  let playing = length steps > 0 && active /= 0
  let hfd = sockFd host
  -- (nested, clients wait to be let in until the host window has its size: what they are told
  -- of the screen is then the window's, not the headless one's)
  let accepting = hfd < 0 || hw hs0 > 0
  let fds = (if accepting then [listenerFd l] else Nil) ++ clientFds cs ++ (if hfd >= 0 then [hfd] else Nil)
            ++ inputFds (sinput sc) ++ (if dcard hs0 >= 0 then [dcard hs0] else Nil)
            ++ (if hotFd hs0 >= 0 then [hotFd hs0] else Nil)
  let ready = netPoll fds (if playing then 100 else 1000)
  let cs2 = if elem (listenerFd l) ready then do
              _ <- if debug 0 then ePutStrLn ("client " ++ showInt next ++ " connected") else putStr ""
              cs ++ [Client (netAccept l) next
                            (fresh { kmSize = kms, cfgW = newSize (hw hs0), cfgH = newSize (hh hs0),
                                     csd = getEnv "AXWL_CSD" /= "", paced = dcard hs0 >= 0,
                                     outs = screensFor hs0 })
                            Nil Nil]
            else cs
  let next2 = next + (if elem (listenerFd l) ready then 1 else 0)
  case serveReady km host hs0 ready cs2 sc of
    Many cs2s sc2 xs -> case clipboard hs0 xs cs2s of
     Clipped hs cs2b -> do
      let hready = hfd >= 0 && elem hfd ready
      let hb = hostRecv host hready
      let hn = bufLen hb
      if seated hs then case seatParse (hp ++ bufBytes hb 0 hn) of
        (evs, rest) -> do
          let gone = if hready && hn == 0 then "seatd went away" else ""
          let wd = seatActs host evs (World km kms sc2 hs cs2b active gone)
          afterHost l (hotplugIn host ready (evdevIn host ready wd)) next2 idle steps host rest ready
      else do
        let parsed = parse (hp ++ words32 hb 0 hn)
        let ho = hostEvents hs (fst parsed)
        _ <- sendWords host (reqs ho)
        let gone = if hready && hn == 0 then "the host went away" else ""
        let wd = hostActs host (hacts ho) (World km kms sc2 (hst ho) cs2b active gone)
        afterHost l (evdevIn host ready wd) next2 idle steps host (snd parsed) ready

-- ─── the session lock and idle notifications ────────────────────────────────────────────────────
-- A client locks the session (ext_session_lock_v1, swaylock): it is told `locked`, and from then
-- on only its lock surfaces are seen — drawn, under the pointer, given the keyboard — until it
-- unlocks. A second lock while one holds is refused (`finished`). The locker going away (killed)
-- leaves the session locked, showing nothing, until another client locks and unlocks it. Idle
-- notifications (ext_idle_notifier_v1, swayidle) are told `idled` once no input came for their
-- time, and `resumed` at the next input.

-- ─── activation (xdg_activation_v1) ──────────────────────────────────────────────────────────────
-- A client asks for a token (a launcher, before it starts a program: XDG_ACTIVATION_TOKEN); a
-- surface activated with a token the server gave and not yet used is raised and given the
-- keyboard — the client it went to may be another. Unknown or used tokens are ignored, and so is
-- everything while the session is locked. (Not done: a token only for the client that had the
-- focus when it was asked for.)

data Activated = Activated Scene HostSt (List Client) Int

-- the clients' activation requests done: tokens given, surfaces activated; the client with the
-- focus after them
activations :: Sock -> HostSt -> List Client %1 -> Scene %1 -> Int -> Activated
activations host hs cs sc active = do
  let reqs = concatMap (\c -> map (\q -> (cid c, q)) (actq (cst c))) cs
  if length reqs == 0 then Activated sc hs cs active
  else do
    let asked = concatMap (\p -> case snd p of
                                   TokenAsked t -> [(fst p, t)]
                                   _ -> Nil) reqs
    let toks = map (\k -> "axwl-" ++ showInt (ntok hs + k)) (range 0 (length asked - 1))
    let given = zip asked toks
    let known = take 16 (reverse toks ++ htoks hs)
    let wanted = concatMap (\p -> case snd p of
                                    Activate tok sf -> if any (\t -> t == tok) known && locker hs == 0 then [(fst p, sf, tok)] else Nil
                                    _ -> Nil) reqs
    let used = map (\w -> case w of
                            (_, _, tok) -> tok) wanted
    let hs2 = hs { htoks = filter (\t -> not (any (\u -> u == t) used)) known, ntok = ntok hs + length asked }
    let cs2 = map (\c -> do
                         let mine = filter (\g -> fst (fst g) == cid c) given
                         apply (\t -> Out (t { actq = Nil })
                                          (concatMap (\g -> msg (snd (fst g)) 0 (strWords (snd g))) mine) Nil) c) cs
    case last wanted of
      Just w -> case w of
        (i, sf, _) -> do
          _ <- if debug 0 then ePutStrLn ("axwl: client " ++ showInt i ++ " activated") else putStr ""
          case sc of
            Scene cd m dm ins vs px py k md g -> do
              let vs2 = restack (raiseGroup i sf vs)
              let rs = groupRects i sf vs2
              let sc2 = redraw host (Scene cd m dm ins vs2 px py k md g) hs2 rs
              Activated sc2 hs2 (unfocusOthers i (giveFocus i sf cs2)) i
      Nothing -> Activated sc hs2 cs2 active

-- milliseconds since the machine started (/proc/uptime, in hundredths of a second; 0 when it
-- cannot be read), for the idle notifications: read as a file, so it runs on every backend (the
-- card's clock, `nowMs`, is a C call the interpreter cannot make)
uptimeMs :: Int
uptimeMs = do
  let t = readFile "/proc/uptime"
  let d = strIndex '.' t
  if d < 0 then 0
  else fromMaybe 0 (readInt (substr 0 d t)) * 1000 + fromMaybe 0 (readInt (substr (d + 1) 2 t)) * 10

-- a client's locks (lock, state) gone through, the session locked by `lk` (0: not; -1: by a client
-- that went away) before them: one asked for is given when the session is not locked by someone
-- here, else refused; unlocked or let go by the locker, the session is unlocked, or stays locked
-- with no one. The locker after them, the locks kept, the events for the client.
data LockF = LockF Int (List (Int, Int)) (List Int)

lockFold :: Int -> Int -> List (Int, Int) -> LockF
lockFold me lk ps = case ps of
  Nil -> LockF lk Nil Nil
  Cons p rest -> do
    let o = fst p
    let st = snd p
    let free = lk <= 0
    let lk2 = if st == lockAsked && free then me
              else if st == lockUnlocked && lk == me then 0
              else if st == lockDropped && lk == me then -1
              else lk
    let keep = if st == lockAsked && free then [(o, lockGiven)] else if st == lockGiven then [p] else Nil
    let ev = if st == lockAsked then msg o (if free then 0 else 1) Nil else Nil
    case lockFold me lk2 rest of
      LockF lk3 rest2 ev2 -> LockF lk3 (keep ++ rest2) (ev ++ ev2)

data Locks = Locks Int (List Client)

-- every client's locks gone through (`lockFold`)
lockReqs :: Int -> List Client %1 -> Locks
lockReqs lk cs = case cs of
  Nil -> Locks lk Nil
  Cons c rest -> case lockFold (cid c) lk (lks (cst c)) of
    LockF lk2 ps evs -> do
      let same = evs == Nil && length ps == length (lks (cst c))
      let c2 = if same then c else apply (\t -> Out (t { lks = ps }) evs Nil) c
      case lockReqs lk2 rest of
        Locks lk3 rest2 -> Locks lk3 (Cons c2 rest2)

-- client `lk`'s first lock surface (0: none)
lockSurfaceOf :: Int -> List Client -> Int
lockSurfaceOf lk cs = case cs of
  Nil -> 0
  Cons c rest -> if cid c == lk then firstLock (lays (cst c)) else lockSurfaceOf lk rest

firstLock :: List Lay -> Int
firstLock ls = case ls of
  Nil -> 0
  Cons l rest -> if layer l == lockLayer then lsf l else firstLock rest

data Locked = Locked Scene HostSt (List Client) Int

-- the session lock after the clients' requests: the screen drawn again whole when it is locked or
-- unlocked; locked, the keyboard is the locker's lock surface's (no one's before it has one, or
-- with no locker); unlocked, the top window's. The client with the focus after it.
lockTurn :: Sock -> HostSt -> List Client %1 -> Scene %1 -> Int -> Locked
lockTurn host hs cs sc active = do
  let lk0 = locker hs
  let lk1 = if lk0 > 0 && not (any (\c -> cid c == lk0) cs) then -1 else lk0
  case lockReqs lk1 cs of
    Locks lk2 cs2 -> do
      let hs2 = hs { locker = lk2 }
      let sc2 = if (lk2 == 0) /= (lk0 == 0) then redraw host sc hs2 [0, 0, hw hs2, hh hs2] else sc
      let sf = if lk2 > 0 then lockSurfaceOf lk2 cs2 else 0
      let had = sf /= 0 && any (\c -> cid c == lk2 && focus (cst c) == sf) cs2
      if lk2 == 0 && lk0 /= 0 then case topWin (wins sc2) of
        Cons i (Cons root _) -> Locked sc2 hs2 (unfocusOthers i (giveFocus i root cs2)) i
        _ -> Locked sc2 hs2 cs2 0
      else if lk2 == 0 then Locked sc2 hs2 cs2 active
      else if had then Locked sc2 hs2 cs2 lk2
      else if sf == 0 then Locked sc2 hs2 (unfocusOthers 0 cs2) 0
      else Locked sc2 hs2 (unfocusOthers lk2 (giveFocus lk2 sf cs2)) lk2

-- the idle notifications told, `now`, the last input at `last`
idleTurn :: Int -> Int -> List Client %1 -> List Client
idleTurn now last cs =
  map (\c -> if any (\n -> (now - last >= itmo n) /= iidle n) (idles (cst c))
             then apply (\t -> idleStep (now - last) t) c else c) cs

-- a client's idle notifications, no input for `quiet` milliseconds
idleStep :: Int -> St -> Out
idleStep quiet t = do
  let evs = concatMap (\n -> if quiet >= itmo n && not (iidle n) then msg (iid n) 0 Nil
                             else if quiet < itmo n && iidle n then msg (iid n) 1 Nil
                             else Nil) (idles t)
  Out (t { idles = map (\n -> n { iidle = quiet >= itmo n }) (idles t) }) evs Nil

-- ─── on a seat of its own: input from evdev, the seat from seatd ────────────────────────────────

-- the input devices that are ready read, and what they ask done; one ready with nothing to read
-- is gone (unplugged), and closed
evdevIn :: Sock -> List Int -> World %1 -> World
evdevIn host ready wd = case wd of
  World km kms sc hs cs active stop -> case sc of
    Scene cd m dm ins vs px py k md g -> do
      let w = if hw hs > 0 then hw hs else 1920
      let h = if hh hs > 0 then hh hs else 1080
      let r = readInputs ins ready (InSt px py md 0 0 w h noPad (xst hs)) (pads hs)
      -- (a device closed: the pads forgotten, as its fd number may come back as another device;
      -- seatd told, when it opened it)
      let nd = length (rdead r)
      let ps = if nd == 0 then rpads r else Nil
      _ <- if nd > 0 then ePutStrLn ("axwl: " ++ showInt nd ++ " input device"
                                     ++ (if nd == 1 then "" else "s") ++ " gone")
           else putStr ""
      let kept = forgetDevices host (rdead r) (inIds hs)
      inputActs host (iacts (rio r))
                (World km kms (Scene cd m dm (closeDead ins (rdead r)) vs px py k md g)
                       (withIds (hs { pads = ps }) kept) cs active stop)

withIds :: HostSt -> List (Int, Int) -> HostSt
withIds hs ids = hs { inIds = ids }

-- the devices (seatd id, fd number) whose fd is among `dead` closed with seatd too; the others
forgetDevices :: Sock -> List Int -> List (Int, Int) -> List (Int, Int)
forgetDevices host dead ds = case ds of
  Nil -> Nil
  Cons d rest -> case d of
    (i, n) ->
      if elem n dead then do
        _ <- seatSend host (closeDeviceMsg i)
        forgetDevices host dead rest
      else Cons (i, n) (forgetDevices host dead rest)

-- input devices the kernel says were plugged in (the uevent source is ready) asked of the seat,
-- while axwl has it (when it comes back, every device is asked for anyway)
hotplugIn :: Sock -> List Int -> World %1 -> World
hotplugIn host ready wd =
  if hotFd (whs wd) < 0 || not (elem (hotFd (whs wd)) ready) then wd
  else do
    let paths = hotRead (hotFd (whs wd))
    _ <- if away (whs wd) then 0
         else sum (map (\p -> do
                          _ <- ePutStrLn ("axwl: " ++ p ++ " plugged in")
                          seatSend host (openDeviceMsg p)) paths)
    wd

-- what was read, the fds that were ready with nothing to read, and the touchpads' states
data InRead = InRead { rio :: InOut, rdead :: List Int, rpads :: List Pad }

readInputs :: List Fd -> List Int -> InSt -> List Pad -> InRead
readInputs xs ready s ps = case xs of
  Nil -> InRead (InOut Nil s) Nil ps
  Cons f rest ->
    if elem (fdNum f) ready then do
      let b = fdRead f 2400
      let n = bufLen b
      case evdevActs (s { ipad = padOf (fdNum f) ps }) (evdevEvents b 0 n) of
        InOut a s2 -> do
          let ps2 = padSet (ipad s2) ps
          case readInputs rest ready s2 ps2 of
            InRead o dead ps3 -> InRead (prefix a o) (if n == 0 then Cons (fdNum f) dead else dead) ps3
    else readInputs rest ready s ps

-- the devices among `dead` closed, the others kept
closeDead :: List Fd %1 -> List Int -> List Fd
closeDead xs dead = case xs of
  Nil -> Nil
  Cons f rest ->
    if elem (fdNum f) dead then do
      _ <- fdClose f
      closeDead rest dead
    else Cons f (closeDead rest dead)

-- input done: for the clients (the card's pointer following), a session asked of the seat, a stop
inputActs :: Sock -> List InAct -> World %1 -> World
inputActs host xs wd = case xs of
  Nil -> wd
  Cons x rest -> case x of
    Do a -> case a of
      Move px py0 -> do
        -- (on screens of different heights, the pointer kept off the canvas none of them shows)
        let os = houts (whs wd)
        let py = if length os == 0 then py0 else min py0 (bottomAt px os)
        let cls = shapeClass (curShape (whs wd))
        _ <- drmMoveCursor (dcard (whs wd)) os px py (cursorHotX cls) (cursorHotY cls)
        inputActs host rest (hostInput host (Move px py) wd)
      _ -> inputActs host rest (hostInput host a wd)
    Session n -> do
      _ <- if seated (whs wd) then seatSend host (switchSessionMsg n) else 0
      inputActs host rest wd
    Quit -> case wd of
      World km kms sc hs cs active _ ->
        inputActs host rest (World km kms sc hs cs active "stopped (Ctrl+Alt+Backspace)")

-- the evdev nodes to open through the seat
inputPaths :: List String
inputPaths = map (\n -> "/dev/input/" ++ n) (filter (\n -> hasPrefix "event" n) (lines (readDir "/dev/input")))

-- input devices asked of the seat (each answers with a device and its fd, or an error)
askInputs :: Sock -> Int
askInputs host = sum (map (\p -> seatSend host (openDeviceMsg p)) inputPaths)

-- AXWL_EVDEV's nodes (comma-separated) opened here, not through the seat
extraInputs :: List Fd
extraInputs = map fdOpen (filter (\p -> p /= "") (splitOn ',' (getEnv "AXWL_EVDEV")))

-- what seatd said done: a device opened (its fd taken, an input device); the seat taken away for
-- another session (the input devices, revoked by now, closed; agreed to) or given back (the screen
-- set and drawn again, the input devices opened again); the seat closed (a stop)
seatActs :: Sock -> List SeatEv -> World %1 -> World
seatActs host evs wd = case evs of
  Nil -> wd
  Cons e rest -> case e of
    DeviceOpened d -> case wd of
      World km kms sc hs cs active stop -> case sc of
        Scene cd m dm ins vs px py k md g -> do
          let f = netTakeFd host
          let n = fdNum f
          seatActs host rest (World km kms (Scene cd m dm (Cons f ins) vs px py k md g)
                                    (hs { inIds = Cons (d, n) (inIds hs) }) cs active stop)
    Disable -> case wd of
      World km kms sc hs cs active stop -> case sc of
        Scene cd m dm ins vs px py k md g -> do
          _ <- closeFds ins
          _ <- sum (map (\d -> seatSend host (closeDeviceMsg (fst d))) (inIds hs))
          _ <- seatSend host ackDisableMsg
          _ <- ePutStrLn "axwl: the seat went to another session"
          seatActs host rest (World km kms (Scene cd m dm Nil vs px py k md g)
                                    (hs { inIds = Nil, away = True, pads = Nil }) cs active stop)
    Enable -> case wd of
      World km kms sc hs cs active stop -> case sc of
        Scene cd m dm ins vs px py k md g -> do
          let r = if dcard hs >= 0 then drmRestoreAll (dcard hs) (houts hs) (hfront hs) else 0
          _ <- ePutStrLn ("axwl: the seat is back" ++ (if r /= 0 then " (the screen not set: " ++ showInt r ++ ")" else ""))
          -- (a flip asked for before the seat went may never have been answered)
          -- (and the keys held then released in the other session: none held now)
          let hs2 = hs { away = False, flipping = False, hpend = 0, xst = xkbFresh (xkm hs) (xst hs) }
          let sc2 = redraw host (Scene cd m dm (ins ++ extraInputs) vs px py k md g) hs2 [0, 0, hw hs, hh hs]
          _ <- askInputs host
          seatActs host rest (hostInput host (Mods 0 0 0 0) (World km kms sc2 hs2 cs active stop))
    SeatClosed -> case wd of
      World km kms sc hs cs active _ -> seatActs host rest (World km kms sc hs cs active "the seat was closed")
    SeatError c -> do
      _ <- if debug 0 then ePutStrLn ("axwl: seatd: error " ++ showInt c) else putStr ""
      seatActs host rest wd
    _ -> seatActs host rest wd

-- the rest of a turn of the loop: focus, input, whether to stop
afterHost :: Listener %1 -> World %1 -> Int -> Int -> List (List Act) -> Sock %1 -> List Int
     -> List Int -> IO ()
afterHost l wd next2 idle steps host hp ready = case wd of
  World km kms sc hs cs3 active stop ->
    turn l km kms cs3 next2 idle active steps host sc hs hp ready stop

-- the windows of toplevels no longer shown dropped (what they covered drawn again); with no
-- client focused, the top window given the focus
tidy :: Sock -> HostSt -> List Client -> Scene %1 -> Scene
tidy host hs cs sc = case sc of
  Scene cd m dm ins vs px py k md g -> case prune cs vs of
    Drawn vs2 rs _ -> case iconSync hs cs px py k vs2 of
      Drawn vs3 rs2 _ -> redraw host (Scene cd m dm ins vs3 px py k md g) hs (rs ++ rs2)

-- the drag icon's window: while a drag with an icon goes on, made from the icon surface's buffer
-- when missing (a client may commit it before the drag is known), and put at the pointer (`px`,
-- `py`) moved by the icon's offset (`iconHot`), on top of every window; else gone. The windows and
-- the rectangles that changed.
iconSync :: HostSt -> List Client -> Int -> Int -> Int -> List Win %1 -> Drawn
iconSync hs cs px py k vs = do
  let d = dnd hs
  if dndOn hs && dicon d /= 0 then do
    let made = if any (\v -> wroot v == iconRoot) vs then Drawn vs Nil False
               else iconMade (dc d) (dicon d) cs k vs
    case made of
      Drawn vs2 rs _ -> do
        let onTop = topIsIcon vs2
        let hot = iconHot (dc d) (dicon d) cs
        let ix = px + fromMaybe 0 (head hot)
        let iy = py + fromMaybe 0 (head (drop 1 hot))
        case splitIcon vs2 of
         Split others icon -> case icon of
          Cons v Nil ->
            if wx v == ix && wy v == iy && onTop then Drawn (others ++ [v]) rs False
            else case v of
              Win c sf r ox oy x y w h m rk ->
                Drawn (others ++ Cons (Win c sf r ox oy ix iy w h m rk) Nil) (rs ++ [x, y, w, h, ix, iy, w, h])
                      False
          _ -> Drawn (others ++ icon) rs False
  else case splitIcon vs of
    Split others icon -> do
      let rs = winRects icon
      _ <- dropWins icon
      Drawn others rs False

-- the windows' rectangles
winRects :: List Win -> List Int
winRects vs = concatMap (\v -> [wx v, wy v, ww v, wh v]) vs

-- whether the top window is the drag icon's
topIsIcon :: List Win -> Bool
topIsIcon vs = case vs of
  Nil -> False
  Cons v rest -> case rest of
    Nil -> wroot v == iconRoot
    _ -> topIsIcon rest

-- the windows split: the others, and the drag icon's
splitIcon :: List Win %1 -> Split
splitIcon vs = case vs of
  Nil -> Split Nil Nil
  Cons v rest -> case splitIcon rest of
    Split b p -> if wroot v == iconRoot then Split b (Cons v p) else Split (Cons v b) p

-- the icon window made from client `i`'s surface `sf`'s buffer (none shown yet: nothing)
iconMade :: Int -> Int -> List Client -> Int -> List Win %1 -> Drawn
iconMade i sf cs k vs = case find (\c -> cid c == i) cs of
  Nothing -> Drawn vs Nil False
  Just c -> case surfOf sf (surfs (cst c)) of
    Nothing -> Drawn vs Nil False
    Just x -> case bufOf (current x) (bufs (cst c)) of
      Nothing -> Drawn vs Nil False
      Just f -> frameFrom i sf iconRoot 0 0 f (viewOf sf (cst c) f) wholeDamage (pools c) Nil iconRank vs

-- where client `i`'s drag icon `sf` is drawn from the pointer: the offsets its buffers were
-- attached with, added up (GTK centres its icon on the pointer that way)
iconHot :: Int -> Int -> List Client -> List Int
iconHot i sf cs = case find (\c -> cid c == i) cs of
  Nothing -> [0, 0]
  Just c -> case surfOf sf (surfs (cst c)) of
    Nothing -> [0, 0]
    Just x -> [hotX x, hotY x]

-- [client, toplevel surface] of the top window (Nil: none)
topWin :: List Win -> List Int
topWin vs = case filter (\v -> wroot v /= iconRoot && wrank v == winRank) vs of
  Nil -> Nil
  ws -> case last ws of
    Just v -> [wcid v, wroot v]
    Nothing -> Nil

turn :: Listener %1 -> Fd %1 -> Int -> List Client %1 -> Int -> Int -> Int -> List (List Act)
     -> Sock %1 -> Scene %1 -> HostSt -> List Int -> List Int -> String -> IO ()
turn l km kms cs3 next2 idle active steps host sc0 hs0 hp ready stop = do
  let playing = length steps > 0 && active /= 0
  -- the card said a frame was shown: its callbacks fire, and the next may go
  -- (when every screen's flip has come)
  let ce = if dcard hs0 >= 0 && elem (dcard hs0) ready then cardEvent (scard sc0) else CardEv 0 (-1)
  let left = hpend hs0 - cevs ce
  let shown = if cevs ce > 0 && left <= 0 then cms ce else -1
  let hs = if cevs ce == 0 then hs0
           else if shown >= 0 then hs0 { flipping = False, hpend = 0 }
           else hs0 { hpend = left }
  let cs3b = if shown >= 0 then fireAll shown cs3 else cs3
  let active2 = newActive active cs3b
  let cs4 = unfocusOthers active2 cs3b
  let active3 = if elem active2 (map cid cs4) then active2 else 0
  let sc1 = tidy host hs cs4 sc0
  -- the focused window went away: the one on top takes the focus
  let top = if active3 == 0 && locker hs == 0 then topWin (wins sc1) else Nil
  let cs4b = case top of
               Cons i (Cons sf _) -> giveFocus i sf cs4
               _ -> cs4
  let active4o = fromMaybe active3 (head top)
  let quietNow = length ready == 0
  -- (the session lock: who holds it, what is seen, who has the keyboard)
  case activations host hs cs4b sc1 active4o of
   Activated scA hsA cs4a active4a -> case lockTurn host hsA cs4a scA active4a of
   Locked scL hsL cs4c active4 -> do
    let cs5o = if playing && quietNow then play active4 (fromMaybe Nil (head steps)) cs4c else cs4c
    -- (input played counts as input, a wait not; the idle notifications told)
    let now = uptimeMs
    let hsI = if (playing && quietNow && length (fromMaybe Nil (head steps)) > 0) || lastIn hsL == 0
              then hsL { lastIn = now } else hsL
    -- (nested, the screen is the host window: a client that came before the host's first
    -- configure, or one when it resizes, gets its new size; its layer surfaces told theirs)
    let scr = screensFor hsI
    let cs5s = map (\c -> if length (outs (cst c)) == length scr && screenKey (outs (cst c)) /= screenKey scr
                          then apply (resizeOutputs scr) c else c) cs5o
    let cs5r = map (\c -> if staleLayers (cst c) then apply relayer c else c) cs5s
    let cs5i = idleTurn now (lastIn hsI) cs5r
    -- (each surface told of the screens it is on now)
    let cs5a = map (\c -> do
                         let on = screensOf (cid c) (wins scL) (houts hsI)
                         apply (\t -> onScreens t on) c) cs5i
    let steps2 = if playing && quietNow then drop 1 steps else steps
    -- (the focused client offered the selection)
    let cs5b = map (\c -> offerSel hsI active4 c) cs5a
    let hsS0 = if active4 /= 0 then hsI { csel = shownTo active4 (csel hsI), psel = shownTo active4 (psel hsI) }
               else hsI
    let hsS1 = hsS0 { hzones = allZones cs5b }
    -- (the pointer showing the shape of the client under it)
    let hsS = cursorTurn host (spx scL) (spy scL) cs5b hsS1
    -- the next frame to the screen (on a card)
    case frameOut scL hsS cs5b of
      Framed sc2 hs2 cs5 -> finish l km kms cs5 next2 idle active4 steps2 host sc2 hs2 hp quietNow stop

-- the end of a turn: stopped (the clients, the host, the windows let go), or on to the next
finish :: Listener %1 -> Fd %1 -> Int -> List Client %1 -> Int -> Int -> Int -> List (List Act)
     -> Sock %1 -> Scene %1 -> HostSt -> List Int -> Bool -> String -> IO ()
finish l km kms cs5 next2 idle active4 steps2 host sc2 hs hp quietNow stop = do
  let idle2 = if length cs5 == 0 && quietNow then idle + 1 else 0
  let once = getEnv "AXWL_ONCE" /= "" && next2 > 1 && length cs5 == 0
  let limit = fromMaybe 0 (readInt (getEnv "AXWL_IDLE"))
  if once || (limit > 0 && idle2 >= limit) || stop /= "" then do
    _ <- if stop /= "" then ePutStrLn ("axwl: " ++ stop) else putStr ""
    _ <- closeAll cs5
    _ <- netCloseL l
    _ <- fdClose km
    _ <- netClose host
    _ <- dropScene sc2
    _ <- hotClose (hotFd hs)
    _ <- xkbClose (xkm hs) (xst hs)
    putStrLn ("axwl: served " ++ showInt (next2 - 1) ++ " clients")
  else loop l km kms cs5 next2 idle2 active4 steps2 host sc2 hs hp

main :: IO ()
main = do
  let arg = getArg 0
  let path = if arg /= "" then arg else getEnv "XDG_RUNTIME_DIR" ++ "/axwl-0"
  let l = unixListen path
  let err = listenerFd l
  if err < 0 then do
    _ <- netCloseL l
    die ("axwl: cannot listen on " ++ path ++ " (" ++ showInt err ++ ")")
  else do
    let hostName = getEnv "AXWL_HOST"
    let hostPath = if hostName == "" then ""
                   else if hasPrefix "/" hostName then hostName
                   else getEnv "XDG_RUNTIME_DIR" ++ "/" ++ hostName
    let host = unixConnect hostPath
    if hostName /= "" && sockFd host < 0 then do
      _ <- netClose host
      _ <- netCloseL l
      die ("axwl: cannot reach the host display " ++ hostPath)
    else do
      ePutStrLn ("axwl: listening on " ++ path
                 ++ (if hostName /= "" then ", a window on " ++ hostPath else ""))
      _ <- if sockFd host >= 0 then sendWords host hostHello else 0
      let kmFile = getEnv "AXWL_KEYMAP"
      -- (libxkbcommon's keymap, unless a file is named or it cannot compile one)
      let xk = if kmFile == "" then xkbOpen else noXkb
      if xkeymap xk /= 0 then case xkbKeymapFd (xkeymap xk) of
        (km, kms) ->
          if kms > 0 then start l km kms host (getEnv "AXWL_DRM")
                                (hostFresh { xkm = xkeymap xk, xst = xstate xk })
          else do
            _ <- fdClose km
            case keymapFd defaultKeymap of
              (km2, kms2) -> start l km2 kms2 host (getEnv "AXWL_DRM") hostFresh
      else case keymapFd (if kmFile == "" then defaultKeymap else readFile kmFile) of
        (km, kms) -> start l km kms host (getEnv "AXWL_DRM") hostFresh

-- the loop started: on the screen of card `card` when one is named (AXWL_DRM), else headless or
-- in the host window. On a card, or headless with AXWL_SEAT=1, the seat is asked of seatd (it
-- opens the card, makes axwl its master and opens the input devices); without seatd the card is
-- opened here, with no input but AXWL_EVDEV's.
start :: Listener %1 -> Fd %1 -> Int -> Sock %1 -> String -> HostSt -> IO ()
start l km kms host card hs0 =
  if (card /= "" && getEnv "AXWL_SEAT" /= "0") || getEnv "AXWL_SEAT" == "1" then do
    let s = unixConnect seatPath
    if sockFd s >= 0 then do
      _ <- netClose host
      onSeat l km kms s card hs0
    else do
      _ <- netClose s
      _ <- if getEnv "AXWL_SEAT" == "1" then ePutStrLn ("axwl: no seatd at " ++ seatPath) else putStr ""
      unseated l km kms host card hs0
  else unseated l km kms host card hs0

unseated :: Listener %1 -> Fd %1 -> Int -> Sock %1 -> String -> HostSt -> IO ()
unseated l km kms host card hs0 =
  if card == "" then
    loop l km kms Nil 1 0 0 (script (getEnv "AXWL_INPUT")) host
         (Scene (fdOpen "") (fdMap (fdMemfd 0) 0) Nil extraInputs Nil 0 0 0 0 NoGrab) hs0 Nil
  else onCard l km kms host card (fdOpen card) hs0

-- stopped before the loop: everything closed, `why` said
giveUp :: Listener %1 -> Fd %1 -> Sock %1 -> String -> IO ()
giveUp l km host why = do
  _ <- netCloseL l
  _ <- fdClose km
  _ <- netClose host
  die why

-- the seat taken (waited for while another session has it), then the card through it
onSeat :: Listener %1 -> Fd %1 -> Int -> Sock %1 -> String -> HostSt -> IO ()
onSeat l km kms s card hs0 = do
  _ <- seatSend s openSeatMsg
  let opened = seatWait s seatQ0 isOpened 5000
  let name = openedName (sevs opened)
  if name == "" then
    giveUp l km s ("axwl: seatd gave no seat (" ++ showInt (errorIn (sevs opened)) ++ ")")
  else do
    _ <- ePutStrLn ("axwl: on " ++ name ++ " (seatd)")
    let en = seatWait s (sleft opened) isEnable 60000
    if not (sfound en) || errorIn (sevs en) /= 0 then giveUp l km s "axwl: the seat was not given"
    else if card == "" then do
      _ <- askInputs s
      loop l km kms Nil 1 0 0 (script (getEnv "AXWL_INPUT")) s
           (Scene (fdOpen "") (fdMap (fdMemfd 0) 0) Nil extraInputs Nil 0 0 0 0 NoGrab)
           (hs0 { seated = True, hotFd = hotOpen }) (qbytes (sleft en))
    else do
      _ <- seatSend s (openDeviceMsg card)
      let dev = seatWait s (sleft en) isDevice 5000
      if deviceIn (sevs dev) < 0 then
        giveUp l km s ("axwl: seatd would not open " ++ card ++ " (" ++ showInt (errorIn (sevs dev)) ++ ")")
      else do
        _ <- askInputs s
        onCard l km kms s card (netTakeFd s) (hs0 { seated = True, hotFd = hotOpen })

-- the clients shown on the card (open as `cd0`)
onCard :: Listener %1 -> Fd %1 -> Int -> Sock %1 -> String -> Fd %1 -> HostSt -> IO ()
onCard l km kms host card cd0 hs0 = do
  let d = drmOpenFd cd0 card
  let why = "axwl: " ++ derr d
  if derr d /= "" then do
    _ <- drmClose d
    giveUp l km host why
  else case d of
    DrmOut cd m w h _ os _ -> do
      let cfd = fdNum cd
      let cset = drmCursors cd os
      let cur = cerr cset
      let first = head os
      let fb2 = maybe 0 ofb2 first
      -- (the pointer starts in the middle of the first screen)
      let px = maybe 0 (\o -> ox o + ow o / 2) first
      let py = maybe 0 (\o -> oh o / 2) first
      _ <- ePutStrLn ("axwl: showing on " ++ card ++ ", " ++ showInt w ++ "x" ++ showInt h
                      ++ (if length os > 1 then " (" ++ describeOutputs os ++ ")" else "")
                      ++ (if fb2 > 0 then "" else " (one framebuffer: no page flips)")
                      ++ (if cur /= 0 then " (no cursor plane: " ++ showInt cur ++ ")" else ""))
      _ <- drmMoveCursor cfd os px py 0 0
      loop l km kms Nil 1 0 0 (script (getEnv "AXWL_INPUT")) host
           -- (the whole canvas the first frame: the background)
           (Scene cd m [0, 0, w, h] extraInputs Nil px py 0 0 NoGrab)
           (hs0 { hw = w, hh = h, hbuf = maybe 0 ofb first, hfb2 = fb2, dcard = cfd, houts = os,
                  curImgs = cimgs cset }) Nil
