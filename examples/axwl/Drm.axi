-- axwl Drm — showing axwl's scene on a screen through Linux KMS (libdrm), without another
-- compositor: the card is opened, the first connected connector chosen with its preferred mode
-- and a CRTC that can drive it, and one dumb buffer (xrgb8888, CPU-mapped) set as what that CRTC
-- shows. axwl composes into its mapping as it does into a host window's buffer, and marks what
-- it drew (`drmDirty`).
--
-- The card must not be driven by anything else (a running compositor holds it: axwl then gets no
-- master, and `drmOpen` says so). Native only: the libdrm calls take pointers.
import Wire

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

-- the screen: its card (kept open: closing it takes the picture away), the mapping of the dumb
-- buffer, its width, height and bytes per row, the framebuffers (the top half shown first; the
-- bottom half's, 0 when there is one buffer), the CRTC and connector ids, the CRTC's index (for
-- vertical blank events), and what went wrong ("" when it is showing)
data DrmOut = DrmOut { dcard :: Fd, dmem :: Mapping, dw :: Int, dh :: Int, dpitch :: Int,
                       dfb :: Int, dfb2 :: Int, dcrtc :: Int, dconn :: Int, dpipe :: Int,
                       derr :: String }

-- the u32 at index `i` of the array at address `a`
u32At :: Int -> Int -> Int
u32At a i = peekAddrU32 a (4 * i)

-- the first connector of the `n` ids at `ids` that is connected and has a mode: its address (from
-- drmModeGetConnector, for the caller to free), or 0
connected :: Int -> Int -> Int -> Int -> Int
connected fd ids n i =
  if i >= n then 0
  else do
    let c = drmGetConnector fd (u32At ids i)
    if c == 0 then connected fd ids n (i + 1)
    else if peekAddrI32 c 16 == 1 && peekAddrI32 c 32 > 0 then c
    else do
      _ <- drmFreeConnector c
      connected fd ids n (i + 1)

-- the index of the connector's preferred mode among its `n` at `modes` (68 bytes each), else 0
preferred :: Int -> Int -> Int -> Int
preferred modes n i =
  if i >= n then 0
  else if mod (peekAddrU32 modes (68 * i + 32) / 8) 2 == 1 then i
  else preferred modes n (i + 1)

-- the first CRTC (of the `n` ids at `crtcs`) set in the `possible` mask, else 0
crtcIn :: Int -> Int -> Int -> Int -> Int
crtcIn crtcs n possible i =
  if i >= n then 0
  else if mod (possible / pow2 i) 2 == 1 then u32At crtcs i
  else crtcIn crtcs n possible (i + 1)

pow2 :: Int -> Int
pow2 k = if k <= 0 then 1 else 2 * pow2 (k - 1)

-- a CRTC that can drive connector `c`: the one its encoder drives now, else the first any of its
-- encoders can drive
crtcFor :: Int -> Int -> Int -> Int
crtcFor fd res c = do
  let cur = encoderCrtc fd (peekAddrU32 c 4)
  if cur /= 0 then cur
  else anyCrtc fd res (peekAddrU64 c 80) (peekAddrI32 c 72) 0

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

anyCrtc :: Int -> Int -> Int -> Int -> Int -> Int
anyCrtc fd res encs n i =
  if i >= n then 0
  else do
    let enc = drmGetEncoder fd (u32At encs i)
    if enc == 0 then anyCrtc fd res encs n (i + 1)
    else do
      let possible = peekAddrU32 enc 12
      _ <- drmFreeEncoder enc
      let crtc = crtcIn (peekAddrU64 res 24) (peekAddrI32 res 16) possible 0
      if crtc /= 0 then crtc else anyCrtc fd res encs n (i + 1)

failed :: Fd %1 -> String -> DrmOut
failed card why = DrmOut card (fdMap (fdMemfd 0) 0) 0 0 0 0 0 0 0 0 why

-- the index of CRTC `crtc` among the `n` ids at `crtcs` (0 when not found)
crtcIndex :: Int -> Int -> Int -> Int -> Int
crtcIndex crtcs n crtc i =
  if i >= n then 0 else if u32At crtcs i == crtc then i else crtcIndex crtcs n crtc (i + 1)

-- the card at `path` showing a black dumb buffer at its connector's preferred mode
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
      let c = connected fd (peekAddrU64 res 40) (peekAddrI32 res 32) 0
      if c == 0 then do
        _ <- drmFreeResources res
        failed card ("no connected screen on " ++ path)
      else do
        let crtc = crtcFor fd res c
        let pipe = crtcIndex (peekAddrU64 res 24) (peekAddrI32 res 16) crtc 0
        let conn = peekAddrU32 c 0
        -- the mode, copied out of the connector before it is freed
        let mode = newBuffer 68
        let modes = peekAddrU64 c 40
        let mi = preferred modes (peekAddrI32 c 32) 0
        _ <- memcpy (bufPtrN mode 68) (modes + 68 * mi) 68
        _ <- drmFreeConnector c
        _ <- drmFreeResources res
        let w = peekU16 mode 4
        let h = peekU16 mode 14
        if crtc == 0 then failed card ("no CRTC can drive the screen on " ++ path)
        else showOn card fd crtc conn pipe mode w h

-- a dumb buffer of `w` x `h` made, mapped, cleared and set on `crtc` for connector `conn`: twice
-- as tall when the card takes it (two framebuffers), else of one screen
showOn :: Fd %1 -> Int -> Int -> Int -> Int -> Buffer U8 -> Int -> Int -> DrmOut
showOn card fd crtc conn pipe mode w h = do
  let tall = dumbOf fd w (2 * h)
  let two = derrOf tall == 0 && dpitchOf tall == w * 4
  let b = if two then tall else dumbOf fd w h
  let r1 = derrOf b
  let handle = dhandleOf b
  let pitch = dpitchOf b
  let size = dsizeOf b
  let offset = doffOf b
  let fb = if r1 == 0 then addFB fd w h pitch handle 0 else -1
  let fb2 = if r1 == 0 && two && fb > 0 then max 0 (addFB fd w h pitch handle (pitch * h)) else 0
  if r1 /= 0 then failed card ("cannot make a dumb buffer (" ++ showInt r1 ++ ")")
  else if fb <= 0 then failed card ("cannot make a framebuffer (" ++ showInt fb ++ ")")
  else if pitch /= w * 4 then failed card ("rows of " ++ showInt pitch ++ " bytes, not "
                                           ++ showInt (w * 4))
  else do
    let m = fdMapAt card size offset
    let ml = mapLen m
    if ml < w * h * 4 * (if fb2 > 0 then 2 else 1) then do
      _ <- mapUnmap m
      failed card ("cannot map the screen (" ++ showInt ml ++ ")")
    else do
      _ <- mapFill32 m 0 (w * h * (if fb2 > 0 then 2 else 1)) 0
      let conns = newBuffer 4
      _ <- pokeU32 conns 0 conn
      let r4 = drmSetCrtc fd crtc fb 0 0 (bufPtrN conns 4) 1 (bufPtrN mode 68)
      -- (read back after the call, so neither buffer is freed before C reads it)
      let held = peekU32 conns 0 + peekU16 mode 4
      if r4 /= 0 || held < 0 then do
        _ <- mapUnmap m
        failed card ("cannot show the buffer (" ++ showInt r4
                     ++ (if r4 == -13 then ": another program drives the card" else "") ++ ")")
      else DrmOut card m w h pitch fb fb2 crtc conn pipe ""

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

-- the pointer drawn by the card (its cursor plane) on `crtc`: an arrow, 64x64 ARGB; 0 when it is
cursorRows :: List String
cursorRows = ["X", "XX", "X.X", "X..X", "X...X", "X....X", "X.....X", "X......X", "X.......X",
              "X........X", "X.....XXXXX", "X..X..X", "X.X X..X", "XX  X..X", "X    X..X", "     X..X",
              "      XX"]

drmCursor :: Fd -> Int -> Int
drmCursor card crtc = do
  let fd = fdNum card
  let out = newBuffer 32
  let p = bufPtrN out 32
  let r1 = drmCreateDumb fd 64 64 32 0 p (p + 4) (p + 8)
  let handle = peekU32 out 0
  let size = peekU64 out 8
  let r2 = if r1 == 0 then drmMapDumb fd handle (p + 16) else r1
  let offset = peekU64 out 16
  if r2 /= 0 then r2
  else do
    let m = fdMapAt card size offset
    if mapLen m < 64 * 64 * 4 then do
      _ <- mapUnmap m
      -1
    else do
      _ <- mapFill32 m 0 (64 * 64) 0
      _ <- drawRows m cursorRows 0
      _ <- mapUnmap m
      drmSetCursor fd crtc handle 64 64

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

-- the card's pointer moved to `x`, `y`
drmMoveCursor :: Int -> Int -> Int -> Int -> Int
drmMoveCursor fd crtc x y = if fd < 0 || crtc == 0 then 0 else drmMoveCursorC fd crtc x y

-- what was drawn in framebuffer `fb` shown (for a driver that needs telling)
drmDirty :: Int -> Int -> Int
drmDirty fd fb = if fd < 0 || fb == 0 then 0 else drmDirtyFB fd fb 0 0

-- the screen released: its mapping unmapped and its card closed (the picture goes with it)
drmClose :: DrmOut %1 -> Int
drmClose d = case d of
  DrmOut card m _ _ _ _ _ _ _ _ _ -> do
    _ <- mapUnmap m
    _ <- fdClose card
    0
