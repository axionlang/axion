-- axwl Drm — showing axwl's scene on the screens of a card through Linux KMS (libdrm), without
-- another compositor. The card is opened and every connected connector given its preferred mode
-- and a CRTC of its own; the screens are laid side by side from the left (Output.axi), on one
-- canvas as wide as all of them and as tall as the tallest. The canvas is a dumb buffer
-- (xrgb8888, CPU-mapped) twice that height: two framebuffers per screen, its rectangle of the top
-- half and of the bottom half. axwl composes into the half not shown, as into a host window's
-- buffer, and every screen flips to it at its next vertical blank (`drmFlip`): no screen ever
-- shows a frame half drawn. The card tells when each flip has happened (`drmEvents`, read from its
-- fd), and when all have, clients are told to draw their next frame. A card that refuses the
-- second half gets one (`ofb2` 0): axwl draws into the one shown, and waits for vertical blanks
-- (`drmVblank`) only to pace the clients. `AXWL_SCREENS=N` uses only the first N screens.
--
-- The card must not be driven by anything else (a running compositor holds it: axwl then gets no
-- master, and `drmOpen` says so). Native only: the libdrm calls take pointers.
import Wire
import Output
import Cursor

foreign "libdrm.so.2" drmGetResources = "drmModeGetResources" :: I32 -> Int
foreign "libdrm.so.2" drmFreeResources = "drmModeFreeResources" :: Int -> ()
foreign "libdrm.so.2" drmGetConnector = "drmModeGetConnector" :: I32 -> U32 -> Int
foreign "libdrm.so.2" drmFreeConnector = "drmModeFreeConnector" :: Int -> ()
foreign "libdrm.so.2" drmGetEncoder = "drmModeGetEncoder" :: I32 -> U32 -> Int
foreign "libdrm.so.2" drmFreeEncoder = "drmModeFreeEncoder" :: Int -> ()
foreign "libdrm.so.2" drmCreateDumb = "drmModeCreateDumbBuffer"
  :: I32 -> U32 -> U32 -> U32 -> U32 -> Int -> Int -> Int -> I32
foreign "libdrm.so.2" drmMapDumb = "drmModeMapDumbBuffer" :: I32 -> U32 -> Int -> I32
foreign "libdrm.so.2" drmAddFB = "drmModeAddFB"
  :: I32 -> U32 -> U32 -> U8 -> U8 -> U32 -> U32 -> Int -> I32
foreign "libdrm.so.2" drmSetCrtc = "drmModeSetCrtc"
  :: I32 -> U32 -> U32 -> U32 -> U32 -> Int -> I32 -> Int -> I32
foreign "libdrm.so.2" drmDirtyFB = "drmModeDirtyFB" :: I32 -> U32 -> Int -> U32 -> I32
foreign "libdrm.so.2" drmSetCursor = "drmModeSetCursor" :: I32 -> U32 -> U32 -> U32 -> U32 -> I32
foreign "libdrm.so.2" drmMoveCursorC = "drmModeMoveCursor" :: I32 -> U32 -> I32 -> I32 -> I32
foreign "libdrm.so.2" drmAddFB2 = "drmModeAddFB2"
  :: I32 -> U32 -> U32 -> U32 -> Int -> Int -> Int -> Int -> U32 -> I32
foreign "libdrm.so.2" drmPageFlip = "drmModePageFlip" :: I32 -> U32 -> U32 -> U32 -> Int -> I32
foreign "libdrm.so.2" drmWaitVBlank = "drmWaitVBlank" :: I32 -> Int -> I32
foreign "libc.so.6" clockGettime = "clock_gettime" :: I32 -> Int -> I32
foreign "libc.so.6" memcpy = "memcpy" :: Int -> Int -> Int -> Int

-- the screens: their card (kept open: closing it takes the picture away), the mapping of the
-- canvas, its width, height and bytes per row, the screens on it, and what went wrong ("" when
-- they are showing)
data DrmOut = DrmOut { dcard :: Fd, dmem :: Mapping, dw :: Int, dh :: Int, dpitch :: Int,
                       douts :: List Output, derr :: String }

-- the u32 at index `i` of the array at address `a`
u32At :: Int -> Int -> Int
u32At a i = peekAddrU32 a (4 * i)

-- the screens of the card: each connected connector with a mode (of the `n` ids at `ids`, from the
-- `i`th), given a CRTC none before it took (`used`), laid out from canvas column `x` on, at most
-- `left` of them; a connector no CRTC is left for stays dark. Framebuffers 0 for now.
screens :: Int -> Int -> Int -> Int -> Int -> List Int -> Int -> Int -> List Output
screens fd res ids n i used x left =
  if i >= n || left <= 0 then Nil
  else do
    let c = drmGetConnector fd (u32At ids i)
    if c == 0 then screens fd res ids n (i + 1) used x left
    else if peekAddrI32 c 16 == 1 && peekAddrI32 c 32 > 0 then do
      let crtc = crtcFor fd res c used
      let modes = peekAddrU64 c 40
      let mi = preferred modes (peekAddrI32 c 32) 0
      let w = peekAddrU16 (modes + 68 * mi) 4
      let h = peekAddrU16 (modes + 68 * mi) 14
      let hz = peekAddrU32 (modes + 68 * mi) 24
      let conn = peekAddrU32 c 0
      -- (drmModeConnector: type, type id, mm width, mm height at 8, 12, 20, 24)
      let name = connectorType (peekAddrU32 c 8) ++ "-" ++ showInt (peekAddrU32 c 12)
      let mw = peekAddrU32 c 20
      let mh = peekAddrU32 c 24
      _ <- drmFreeConnector c
      if crtc == 0 then screens fd res ids n (i + 1) used x left
      else Cons (Output crtc conn (crtcIndex (peekAddrU64 res 24) (peekAddrI32 res 16) crtc 0) x w h 0 0
                        mw mh (hz * 1000) name)
                (screens fd res ids n (i + 1) (Cons crtc used) (x + w) (left - 1))
    else do
      _ <- drmFreeConnector c
      screens fd res ids n (i + 1) used x left

-- the index of the connector's preferred mode among its `n` at `modes` (68 bytes each), else 0
preferred :: Int -> Int -> Int -> Int
preferred modes n i =
  if i >= n then 0
  else if mod (peekAddrU32 modes (68 * i + 32) / 8) 2 == 1 then i
  else preferred modes n (i + 1)

-- the first CRTC (of the `n` ids at `crtcs`) set in the `possible` mask and not in `used`, else 0
crtcIn :: Int -> Int -> Int -> List Int -> Int -> Int
crtcIn crtcs n possible used i =
  if i >= n then 0
  else if mod (possible / pow2 i) 2 == 1 && not (elem (u32At crtcs i) used) then u32At crtcs i
  else crtcIn crtcs n possible used (i + 1)

pow2 :: Int -> Int
pow2 k = if k <= 0 then 1 else 2 * pow2 (k - 1)

-- a CRTC not in `used` that can drive connector `c`: the one its encoder drives now, else the
-- first any of its encoders can drive
crtcFor :: Int -> Int -> Int -> List Int -> Int
crtcFor fd res c used = do
  let cur = encoderCrtc fd (peekAddrU32 c 4)
  if cur /= 0 && not (elem cur used) then cur
  else anyCrtc fd res (peekAddrU64 c 80) (peekAddrI32 c 72) used 0

encoderCrtc :: Int -> Int -> Int
encoderCrtc fd e =
  if e == 0 then 0
  else do
    let enc = drmGetEncoder fd e
    if enc == 0 then 0
    else do
      let crtc = peekAddrU32 enc 8
      _ <- drmFreeEncoder enc
      crtc

anyCrtc :: Int -> Int -> Int -> Int -> List Int -> Int -> Int
anyCrtc fd res encs n used i =
  if i >= n then 0
  else do
    let enc = drmGetEncoder fd (u32At encs i)
    if enc == 0 then anyCrtc fd res encs n used (i + 1)
    else do
      let possible = peekAddrU32 enc 12
      _ <- drmFreeEncoder enc
      let crtc = crtcIn (peekAddrU64 res 24) (peekAddrI32 res 16) possible used 0
      if crtc /= 0 then crtc else anyCrtc fd res encs n used (i + 1)

failed :: Fd %1 -> String -> DrmOut
failed card why = DrmOut card (fdMap (fdMemfd 0) 0) 0 0 0 Nil why

-- the index of CRTC `crtc` among the `n` ids at `crtcs` (0 when not found)
crtcIndex :: Int -> Int -> Int -> Int -> Int
crtcIndex crtcs n crtc i =
  if i >= n then 0 else if u32At crtcs i == crtc then i else crtcIndex crtcs n crtc (i + 1)

-- the card at `path` showing black on every screen at its preferred mode
drmOpen :: String -> DrmOut
drmOpen path = drmOpenFd (fdOpen path) path

-- the same with the card already open (by the seat), `path` naming it in messages
drmOpenFd :: Fd %1 -> String -> DrmOut
drmOpenFd card path = do
  let fd = fdNum card
  if fd < 0 then failed card ("cannot open " ++ path ++ " (" ++ showInt fd ++ ")")
  else do
    let res = drmGetResources fd
    if res == 0 then failed card (path ++ " is no KMS device")
    else do
      let limit = fromMaybe 16 (readInt (getEnv "AXWL_SCREENS"))
      let os = screens fd res (peekAddrU64 res 40) (peekAddrI32 res 32) 0 Nil 0 limit
      _ <- drmFreeResources res
      if length os == 0 then failed card ("no connected screen with a free CRTC on " ++ path)
      else case showOn card fd os of
        DrmOut c m w h p os2 e ->
          -- (the screens together refused: the first alone, at the canvas's left edge)
          if e /= "" && length os > 1 && strFind "another program" e < 0 then do
            _ <- mapUnmap m
            _ <- ePutStrLn ("axwl: " ++ showInt (length os) ++ " screens on " ++ path ++ ": " ++ e
                            ++ "; the first alone")
            showOn c fd (take 1 os)
          else DrmOut c m w h p os2 e

-- the canvas made (twice as tall when the card takes it), mapped, cleared, and each screen set to
-- show its rectangle of the top half
showOn :: Fd %1 -> Int -> List Output -> DrmOut
showOn card fd os0 = do
  let w = canvasW os0
  let h = canvasH os0
  let tall = dumbOf fd w (2 * h)
  let twoOk = derrOf tall == 0 && dpitchOf tall == w * 4
  let b = if twoOk then tall else dumbOf fd w h
  let r1 = derrOf b
  let pitch = dpitchOf b
  let os1 = if r1 == 0 then withFbs fd (dhandleOf b) pitch h twoOk os0 else Nil
  -- (two framebuffers on every screen, or one on all)
  let two = twoOk && all (\o -> ofb2 o > 0) os1
  let os = if two then os1 else map (\o -> o { ofb2 = 0 }) os1
  if r1 /= 0 then failed card ("cannot make a dumb buffer of " ++ showInt w ++ "x" ++ showInt h
                               ++ " (" ++ showInt r1 ++ ")")
  else if any (\o -> ofb o <= 0) os then failed card "cannot make a framebuffer"
  else if pitch /= w * 4 then failed card ("rows of " ++ showInt pitch ++ " bytes, not "
                                           ++ showInt (w * 4))
  else do
    let m = fdMapAt card (dsizeOf b) (doffOf b)
    let ml = mapLen m
    if ml < w * h * 4 * (if two then 2 else 1) then do
      _ <- mapUnmap m
      failed card ("cannot map the screen (" ++ showInt ml ++ ")")
    else do
      _ <- mapFill32 m 0 (w * h * (if two then 2 else 1)) 0
      let r4 = setAll fd os
      if r4 /= 0 then do
        _ <- mapUnmap m
        failed card ("cannot show the buffer (" ++ showInt r4
                     ++ (if r4 == -13 then ": another program drives the card" else "") ++ ")")
      else DrmOut card m w h pitch os ""

-- the screens with their framebuffers: rectangles of dumb buffer `handle` (rows of `pitch`
-- bytes) at their column, in the top half and (`two`) in the bottom half, `h` rows down
withFbs :: Int -> Int -> Int -> Int -> Bool -> List Output -> List Output
withFbs fd handle pitch h two os = case os of
  Nil -> Nil
  Cons o rest -> do
    let fb = addFB fd (ow o) (oh o) pitch handle (ox o * 4)
    let fb2 = if two && fb > 0 then max 0 (addFB fd (ow o) (oh o) pitch handle (pitch * h + ox o * 4))
              else 0
    Cons (o { ofb = fb, ofb2 = fb2 }) (withFbs fd handle pitch h two rest)

-- every screen set to show its first framebuffer: 0, else the first error
setAll :: Int -> List Output -> Int
setAll fd os = case os of
  Nil -> 0
  Cons o rest -> do
    let r = drmRestore fd (ocrtc o) (oconn o) (ofb o)
    if r /= 0 then r else setAll fd rest

-- a dumb buffer made and its map offset asked for: the error (0: none), handle, pitch, size and
-- map offset
data Dumb = Dumb { derrOf :: Int, dhandleOf :: Int, dpitchOf :: Int, dsizeOf :: Int, doffOf :: Int }

dumbOf :: Int -> Int -> Int -> Dumb
dumbOf fd w h = do
  -- handle (u32), pitch (u32), size (u64); then the map offset (u64)
  let out = newBuffer 24
  let p = bufPtrN out 24
  let r1 = drmCreateDumb fd w h 32 0 p (p + 4) (p + 8)
  let r2 = if r1 == 0 then drmMapDumb fd (peekU32 out 0) (p + 16) else r1
  Dumb r2 (peekU32 out 0) (peekU32 out 4) (peekU64 out 8) (peekU64 out 16)

-- a framebuffer of `w` x `h` xrgb8888 pixels from `off` bytes into dumb buffer `handle`: its id,
-- else the error (< 0)
addFB :: Int -> Int -> Int -> Int -> Int -> Int -> Int
addFB fd w h pitch handle off = do
  -- the handles, pitches and offsets of the four planes (one used), then the id
  let a = newBuffer 52
  let p = bufPtrN a 52
  _ <- pokeU32 a 0 handle
  _ <- pokeU32 a 16 pitch
  _ <- pokeU32 a 32 off
  let r = drmAddFB2 fd w h 875713112 p (p + 16) (p + 32) (p + 48) 0
  if r /= 0 then (if r < 0 then r else -1) else peekU32 a 48

-- framebuffer `fb` shown on `crtc` from the next vertical blank, the card to say when (an event
-- on its fd); 0 when asked
drmFlip :: Int -> Int -> Int -> Int
drmFlip fd crtc fb = drmPageFlip fd crtc fb 1 0

-- the card to say when the next vertical blank of CRTC index `pipe` comes (an event on its fd);
-- 0 when asked
drmVblank :: Int -> Int -> Int
drmVblank fd pipe = do
  -- drmVBlank: type (relative, with an event, and the CRTC), sequence 1, signal 0
  let v = newBuffer 24
  let pipeBits = if pipe == 0 then 0 else if pipe == 1 then 536870912 else (pipe * 2) .&. 62
  _ <- pokeU32 v 0 (1 + 67108864 + pipeBits)
  _ <- pokeU32 v 4 1
  let r = drmWaitVBlank fd (bufPtrN v 24)
  if peekU32 v 4 < 0 then -1 else r

-- the times (ms, u32) of the vertical blanks and flips done among the card's events in `b` (`n`
-- bytes read from its fd): each a type (1 vblank, 2 flip done), a length, user data (u64), and the
-- time in seconds and microseconds
drmEvents :: Buffer U8 -> Int -> Int -> List Int
drmEvents b i n =
  if i + 8 > n then Nil
  else do
    let t = peekU32 b i
    let len = peekU32 b (i + 4)
    if len < 8 then Nil
    else if (t == 1 || t == 2) && i + 24 <= n then
      Cons ((peekU32 b (i + 16) * 1000 + peekU32 b (i + 20) / 1000) .&. 4294967295)
           (drmEvents b (i + len) n)
    else drmEvents b (i + len) n

-- framebuffer `fb` set on `crtc` again for connector `conn` at its preferred mode (after another
-- session had the card); 0 when it shows
drmRestore :: Int -> Int -> Int -> Int -> Int
drmRestore fd crtc conn fb = do
  let c = drmGetConnector fd conn
  if c == 0 then -1
  else do
    let mode = newBuffer 68
    let mi = preferred (peekAddrU64 c 40) (peekAddrI32 c 32) 0
    _ <- memcpy (bufPtrN mode 68) (peekAddrU64 c 40 + 68 * mi) 68
    _ <- drmFreeConnector c
    let conns = newBuffer 4
    _ <- pokeU32 conns 0 conn
    let r = drmSetCrtc fd crtc fb 0 0 (bufPtrN conns 4) 1 (bufPtrN mode 68)
    if peekU32 conns 0 + peekU16 mode 4 < 0 then -1 else r

-- picture `rows` (Cursor.axi) in a new 64x64 ARGB buffer of the card, for its cursor plane: the
-- buffer's handle, -1 when it could not be made
drmCursorImage :: Fd -> List String -> Int
drmCursorImage card rows = do
  let fd = fdNum card
  let out = newBuffer 32
  let p = bufPtrN out 32
  let r1 = drmCreateDumb fd 64 64 32 0 p (p + 4) (p + 8)
  let handle = peekU32 out 0
  let size = peekU64 out 8
  let r2 = if r1 == 0 then drmMapDumb fd handle (p + 16) else r1
  let offset = peekU64 out 16
  if r2 /= 0 then -1
  else do
    let m = fdMapAt card size offset
    if mapLen m < 64 * 64 * 4 then do
      _ <- mapUnmap m
      -1
    else do
      _ <- mapFill32 m 0 (64 * 64) 0
      _ <- drawRows m rows 0
      _ <- mapUnmap m
      handle

drawRows :: Mapping -> List String -> Int -> Int
drawRows m rows y = case rows of
  Nil -> 0
  Cons r rest -> do
    _ <- drawRow m r y 0
    drawRows m rest (y + 1)

drawRow :: Mapping -> String -> Int -> Int -> Int
drawRow m r y x =
  if x >= strLen r then 0
  else do
    let c = charAt x r
    _ <- if c == 'X' then mapWriteU32 m (4 * (64 * y + x)) 4278190080
         else if c == '.' then mapWriteU32 m (4 * (64 * y + x)) 4294967295
         else 0
    drawRow m r y (x + 1)

-- the monotonic clock in milliseconds (u32, as a frame callback's time), the clock vertical
-- blank and flip events are timed by
nowMs :: Int
nowMs = do
  let t = newBuffer 16
  let r = clockGettime 1 (bufPtrN t 16)
  if r /= 0 then 0 else (peekU64 t 0 * 1000 + peekU64 t 8 / 1000000) .&. 4294967295

-- the card's pointer moved to canvas point `x`, `y` (its picture's point `hx`, `hy` there): shown
-- by the screen under it, moved off the others
drmMoveCursor :: Int -> List Output -> Int -> Int -> Int -> Int -> Int
drmMoveCursor fd os x y hx hy =
  if fd < 0 then 0
  else sum (map (\o -> if x >= ox o && x < ox o + ow o then drmMoveCursorC fd (ocrtc o) (x - ox o - hx) (y - hy)
                       else drmMoveCursorC fd (ocrtc o) (-64) (-64)) os)

-- every screen showing framebuffer half `front` (0 top, 1 bottom) again, at its preferred mode
-- (after another session had the card); 0, else the first error
drmRestoreAll :: Int -> List Output -> Int -> Int
drmRestoreAll fd os front = case os of
  Nil -> 0
  Cons o rest -> do
    let r = drmRestore fd (ocrtc o) (oconn o) (if front == 1 && ofb2 o > 0 then ofb2 o else ofb o)
    if r /= 0 then r else drmRestoreAll fd rest front

-- every screen flipped to half `front`: how many flips were asked for, and the first error (0:
-- none)
data Flips = Flips { fasked :: Int, ferr :: Int }

drmFlipAll :: Int -> List Output -> Int -> Flips
drmFlipAll fd os front = case os of
  Nil -> Flips 0 0
  Cons o rest -> do
    let r = drmFlip fd (ocrtc o) (if front == 1 then ofb2 o else ofb o)
    case drmFlipAll fd rest front of
      Flips n e -> Flips (if r == 0 then n + 1 else n) (if r /= 0 then r else e)

-- the pointer's pictures made (Cursor.axi's 1 …: their handles, -1 for one not made), and the
-- arrow shown by every screen (its cursor plane): `cerr` 0, else the first error
data CurSet = CurSet { cerr :: Int, cimgs :: List Int }

drmCursors :: Fd -> List Output -> CurSet
drmCursors card os = do
  let imgs = map (\c -> drmCursorImage card (cursorRows c)) (range 1 cursorClasses)
  let arrow = fromMaybe (-1) (head imgs)
  CurSet (if arrow < 0 then -1 else drmShowCursor (fdNum card) os arrow) imgs

-- every screen showing cursor image `handle` (0: none, the pointer hidden): 0, else the first error
drmShowCursor :: Int -> List Output -> Int -> Int
drmShowCursor fd os handle = case os of
  Nil -> 0
  Cons o rest -> do
    let r = drmSetCursor fd (ocrtc o) handle (if handle == 0 then 0 else 64) (if handle == 0 then 0 else 64)
    let r2 = drmShowCursor fd rest handle
    if r /= 0 then r else r2

-- what was drawn in framebuffer `fb` shown (for a driver that needs telling)
drmDirty :: Int -> Int -> Int
drmDirty fd fb = if fd < 0 || fb == 0 then 0 else drmDirtyFB fd fb 0 0

-- the screen released: its mapping unmapped and its card closed (the picture goes with it)
drmClose :: DrmOut %1 -> Int
drmClose d = case d of
  DrmOut card m _ _ _ _ _ -> do
    _ <- mapUnmap m
    _ <- fdClose card
    0
