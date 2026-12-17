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
--   AXWL_SHOT=FILE       write each window-sized frame shown to FILE (a text PPM image)
--   AXWL_KEYMAP=FILE     the xkb keymap sent to keyboards (default: the system's US layout)
--   AXWL_INPUT=SCRIPT    input to play to the focused window (see Input.axi), a step each time
--                        the clients have gone quiet
--   AXWL_HOST=DISPLAY    nested: open a window on that Wayland display (a socket path, or a name
--                        in $XDG_RUNTIME_DIR like wayland-1) and show the focused client in it,
--                        with the host's keyboard and pointer as its input (Host.axi)
--
-- Keyboard focus: a toplevel takes it with its first buffer, and the client that had it is sent
-- leave. Keys, modifiers and the pointer go to the focused surface.
import Wire
import Proto
import Input
import Host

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

-- the pools without pool `o` (unmapped)
dropPool :: Int -> List Pool %1 -> List Pool
dropPool o ps = case ps of
  Nil -> Nil
  Cons p rest -> case p of
    Pool i m -> if i == o then do
                  _ <- mapUnmap m
                  rest
                else Cons (Pool i m) (dropPool o rest)

-- pool `o` grown to `n` bytes
resizePool :: Int -> Int -> List Pool %1 -> List Pool
resizePool o n ps = case ps of
  Nil -> Nil
  Cons p rest -> case p of
    Pool i m -> if i == o then Cons (Pool i (mapResize m n)) rest
                else Cons (Pool i m) (resizePool o n rest)

-- the pools after request `m`, on object `i` of interface `iface`: wl_shm.create_pool takes the
-- fd that came with it and maps it, wl_shm_pool.destroy unmaps, wl_shm_pool.resize remaps
poolsAfter :: Sock -> Int -> Msg -> List Pool %1 -> List Pool
poolsAfter s iface m ps =
  if iface == ifShm && op m == 0 then
    Cons (Pool (argAt 0 (args m)) (fdMap (netTakeFd s) (argAt 1 (args m)))) ps
  else if iface == ifPool && op m == 1 then dropPool (obj m) ps
  else if iface == ifPool && op m == 2 then resizePool (obj m) (argAt 0 (args m)) ps
  else ps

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

-- write buffer `b` to $AXWL_SHOT when it is window-sized (at least 200x100)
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

closeClient :: Client %1 -> Int
closeClient c = case c of
  Client s i t p ps -> do
    _ <- unmapAll ps
    _ <- if debug 0 then ePutStrLn ("client " ++ showInt i ++ " gone") else putStr ""
    _ <- netClose s
    0

-- ─── the host window (nested) ────────────────────────────────────────────────────────────────────
background :: Int
background = 4280295456

-- rows `y` … `rows - 1` of client buffer `f` (in pool mapping `src`) copied into the window's
-- buffer `dst`, `cols` pixels each from column `x`
copyRows :: Mapping -> HostSt -> Buf -> Mapping -> Int -> Int -> Int -> Int -> Int
copyRows dst hs f src x y rows cols =
  if y >= rows then 0
  else do
    _ <- mapCopy dst ((y * hw hs + x) * 4) src (boff f + y * bstride f + x * 4) (cols * 4)
    copyRows dst hs f src x (y + 1) rows cols

-- the part of client buffer `f` the window shows: its width and height
shownW :: HostSt -> Buf -> Int
shownW hs f = min (bw f) (hw hs)
shownH :: HostSt -> Buf -> Int
shownH hs f = min (bh f) (hh hs)

-- whether that part lies inside pool mapping `src`
fitsIn :: HostSt -> Buf -> Mapping -> Bool
fitsIn hs f src =
  let rows = shownH hs f in
  let cols = shownW hs f in
  rows > 0 && cols > 0 && boff f >= 0 && bstride f >= cols * 4
    && boff f + (rows - 1) * bstride f + cols * 4 <= mapLen src

-- rectangles `ds` (x, y, w, h quads) clipped to what the window shows of `f`; empty ones dropped
clipDamage :: HostSt -> Buf -> List Int -> List Int
clipDamage hs f ds = case ds of
  Cons x (Cons y (Cons w (Cons h rest))) ->
    let x0 = max 0 x in
    let y0 = max 0 y in
    let x1 = min (shownW hs f) (if w > shownW hs f then shownW hs f else x + w) in
    let y1 = min (shownH hs f) (if h > shownH hs f then shownH hs f else y + h) in
    if x1 > x0 && y1 > y0 then [x0, y0, x1 - x0, y1 - y0] ++ clipDamage hs f rest
    else clipDamage hs f rest
  _ -> Nil

-- the rectangles `rs` (clipped) of client buffer `f` copied into the window's buffer
copyRects :: Mapping -> HostSt -> Buf -> Mapping -> List Int -> Int
copyRects dst hs f src rs = case rs of
  Cons x (Cons y (Cons w (Cons h rest))) -> do
    _ <- copyRows dst hs f src x y (y + h) w
    copyRects dst hs f src rest
  _ -> 0

-- The window's buffer keeps, in the 16 bytes after its pixels (outside what the host shows), whose
-- frame the pixels hold: client, surface, width, height; all 0 in a new buffer. A frame of that
-- same surface and size needs only its damage copied; any other frame is copied whole.
drawnAt :: HostSt -> Int
drawnAt hs = hw hs * hh hs * 4

-- the window's buffer when it has room for its pixels and that record
hasRecord :: Mapping -> HostSt -> Bool
hasRecord dst hs = hw hs > 0 && mapLen dst >= drawnAt hs + 16

holds :: Mapping -> HostSt -> Int -> Int -> Buf -> Bool
holds dst hs i sf f =
  let a = drawnAt hs in
  mapReadU32 dst a == i && mapReadU32 dst (a + 4) == sf && mapReadU32 dst (a + 8) == bw f
    && mapReadU32 dst (a + 12) == bh f

record :: Mapping -> HostSt -> Int -> Int -> Int -> Int -> Int
record dst hs i sf w h = do
  let a = drawnAt hs
  _ <- mapWriteU32 dst a i
  _ <- mapWriteU32 dst (a + 4) sf
  _ <- mapWriteU32 dst (a + 8) w
  mapWriteU32 dst (a + 12) h

-- client `i`'s buffer `f` (in pool mapping `src`), the frame of its surface `sf` with damage `ds`,
-- drawn at the window's top left: only the damage when the window holds that surface's previous
-- frame, else all of it with the rest of the window cleared. The rectangles to show again (none
-- when nothing was drawn: the record is cleared, so the next frame is drawn whole).
drawFrame :: Mapping -> HostSt -> Int -> Int -> Buf -> List Int -> Mapping -> List Int
drawFrame dst hs i sf f ds src =
  if not (hasRecord dst hs) then Nil
  else if not (fitsIn hs f src) then do
    _ <- record dst hs 0 0 0 0
    Nil
  else if holds dst hs i sf f then do
    let rs = clipDamage hs f ds
    _ <- copyRects dst hs f src rs
    rs
  else do
    let rows = shownH hs f
    let cols = shownW hs f
    _ <- if cols < hw hs || rows < hh hs then mapFill32 dst 0 (hw hs * hh hs) background else 0
    _ <- copyRows dst hs f src 0 0 rows cols
    _ <- record dst hs i sf (bw f) (bh f)
    [0, 0, hw hs, hh hs]

drawFrom :: Mapping -> HostSt -> Int -> Int -> Buf -> List Int -> List Pool -> List Int
drawFrom dst hs i sf f ds ps = case ps of
  Nil -> Nil
  Cons p rest ->
    if poolId p == bpool f then drawFrame dst hs i sf f ds (mem p) else drawFrom dst hs i sf f ds rest

-- buffer `b`, just shown by client `i` in state `t`, drawn in the host window when it is the
-- client's focused surface; the host is told only the rectangles that changed
present :: Sock -> Mapping -> HostSt -> Int -> St -> List Pool -> Int -> Int
present host hmem hs i t ps b =
  if hbuf hs == 0 || focus t == 0 || surfShowing b t /= focus t then 0
  else case bufOf b (bufs t) of
    Nothing -> 0
    Just f -> do
      let rs = drawFrom hmem hs i (focus t) f (damageShowing b t) ps
      if rs == Nil then 0 else sendWords host (presentRects (hbuf hs) rs)

presentAll :: Sock -> Mapping -> HostSt -> Int -> St -> List Pool -> List Int -> Int
presentAll host hmem hs i t ps bs = case bs of
  Nil -> 0
  Cons b rest -> do
    _ <- present host hmem hs i t ps b
    presentAll host hmem hs i t ps rest

-- answer the messages in order; `km` is the keymap memfd (a copy goes with each wl_keyboard);
-- `host`, `hmem`, `hs`: the host window, when nested
serveMsgs :: Fd -> Sock -> Mapping -> HostSt -> List Msg -> Client %1 -> Client
serveMsgs km host hmem hs ms c = case ms of
  Nil -> c
  Cons m rest -> case c of
    Client s i t p ps -> do
      _ <- if debug 0 then ePutStrLn ("client " ++ showInt i ++ ": " ++ describe t m) else putStr ""
      let iface = ifaceOf (obj m) (objs t)
      _ <- if iface == ifSeat && op m == 1 then netSendFd s (fdDup km) else 0
      let ps2 = poolsAfter s iface m ps
      _ <- if debug 0 && iface == ifShm && op m == 0 then ePutStrLn (poolInfo (argAt 0 (args m)) ps2)
           else if debug 0 && iface == ifPool && op m == 2 then ePutStrLn (poolInfo (obj m) ps2)
           else putStr ""
      let r = handle t m
      _ <- sendWords s (events r)
      -- each frame shown, when headless (nothing else shows it) or with AXWL_DEBUG; nested, the
      -- window shows it
      _ <- if debug 0 || getEnv "AXWL_HOST" == ""
           then mapM_ (\b -> ePutStrLn ("client " ++ showInt i ++ " " ++ frameInfo (st r) ps2 b)) (shown r)
           else putStr ""
      _ <- mapM_ (\b -> do
                   _ <- shot (st r) ps2 b
                   putStr "") (shown r)
      _ <- presentAll host hmem hs i (st r) ps2 (shown r)
      serveMsgs km host hmem hs rest (Client s i (st r) p ps2)

-- read what a readable client sent and answer it; Nil when it has gone
serveClient :: Fd -> Sock -> Mapping -> HostSt -> Client %1 -> List Client
serveClient km host hmem hs c = do
  let b = netRecvBuf (sock c) 4096
  let n = bufLen b
  if n == 0 then do
    _ <- closeClient c
    Nil
  else case c of
    Client s i t p ps -> case parse (p ++ words32 b 0 n) of
      (ms, left) -> [serveMsgs km host hmem hs ms (Client s i t left ps)]

-- serve the clients whose fd is ready
serveReady :: Fd -> Sock -> Mapping -> HostSt -> List Int -> List Client %1 -> List Client
serveReady km host hmem hs ready cs = case cs of
  Nil -> Nil
  Cons c rest ->
    if elem (clientFd c) ready then
      serveClient km host hmem hs c ++ serveReady km host hmem hs ready rest
    else Cons c (serveReady km host hmem hs ready rest)

closeAll :: List Client %1 -> Int
closeAll cs = case cs of
  Nil -> 0
  Cons c rest -> do
    _ <- closeClient c
    closeAll rest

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

-- input step `xs` played to client `active`
play :: Int -> List Act -> List Client %1 -> List Client
play active xs cs = case cs of
  Nil -> Nil
  Cons c rest ->
    if cid c == active then Cons (apply (\t -> acts t xs) c) rest
    else Cons c (play active xs rest)

-- ─── what the host asks ──────────────────────────────────────────────────────────────────────────
-- what the host's events change: the keymap memfd and its size, the window's buffer, its state,
-- the clients, and why to stop ("": go on)
data World = World { wkm :: Fd, wkms :: Int, wmem :: Mapping, whs :: HostSt,
                     wcs :: List Client, wstop :: String }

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

resizeAll :: Int -> Int -> List Client %1 -> List Client
resizeAll w h cs = case cs of
  Nil -> Nil
  Cons c rest -> Cons (apply (\t -> reconfigure t w h) c) (resizeAll w h rest)

-- the host's actions done in order: a new window buffer (a memfd sent to the host, mapped here,
-- the clients told the new size), the host's keymap (copied into a memfd of ours, sent to every
-- keyboard), input for the client with the focus, a stop
hostActs :: Sock -> Int -> List HAct -> World %1 -> World
hostActs host active xs wd = case xs of
  Nil -> wd
  Cons x rest -> case wd of
    World km kms hmem hs cs stop -> case x of
      HBuffer w h -> do
        _ <- mapUnmap hmem
        -- the pixels, then 16 bytes recording whose frame they hold (`drawnAt`), zero: none
        let f = fdMemfd (w * h * 4 + 16)
        let m = fdMap (fdDup f) (w * h * 4 + 16)
        _ <- if mapLen m > 0 then mapFill32 m 0 (w * h) background else 0
        _ <- netSendFd host f
        _ <- sendWords host (bufferReqs hs w h)
        hostActs host active rest (World km kms m (withBuffer hs w h) (resizeAll w h cs) stop)
      HKeymap n -> do
        let hm = fdMap (netTakeFd host) n
        let f = fdMemfd n
        let m = fdMap (fdDup f) n
        _ <- if mapLen hm >= n && mapLen m >= n then mapCopy m 0 hm 0 n else 0
        _ <- mapUnmap m
        _ <- mapUnmap hm
        _ <- fdClose km
        let cs2 = rekey f n cs
        hostActs host active rest (World f n hmem hs cs2 stop)
      HInput a -> hostActs host active rest (World km kms hmem hs (play active [a] cs) stop)
      HClose -> hostActs host active rest (World km kms hmem hs cs "the host closed the window")
      HFail e -> hostActs host active rest (World km kms hmem hs cs e)

-- ─── the loop ────────────────────────────────────────────────────────────────────────────────────
-- what the host sent, when its socket is ready (else nothing)
hostRecv :: Sock -> Bool -> Buffer U8
hostRecv host ready = if ready then netRecvBuf host 65536 else newBuffer 0

-- `km`/`kmSize`: the keymap memfd and its size; `next`: the next client number; `idle`: seconds
-- without a client; `active`: the client with the keyboard focus (0: none); `steps`: the input
-- script still to play; `host`, `hmem`, `hs`, `hp`: the host connection (a failed one when not
-- nested), the window's pixels, its state and the words of a host message not complete yet
loop :: Listener %1 -> Fd %1 -> Int -> List Client %1 -> Int -> Int -> Int -> List (List Act)
     -> Sock %1 -> Mapping %1 -> HostSt -> List Int -> IO ()
loop l km kms cs next idle active steps host hmem hs hp = do
  let playing = length steps > 0 && active /= 0
  let hfd = sockFd host
  let fds = Cons (listenerFd l) (clientFds cs) ++ (if hfd >= 0 then [hfd] else Nil)
  let ready = netPoll fds (if playing then 100 else 1000)
  let cs2 = if elem (listenerFd l) ready then do
              _ <- if debug 0 then ePutStrLn ("client " ++ showInt next ++ " connected") else putStr ""
              cs ++ [Client (netAccept l) next (fresh { kmSize = kms, cfgW = hw hs, cfgH = hh hs })
                            Nil Nil]
            else cs
  let next2 = next + (if elem (listenerFd l) ready then 1 else 0)
  let cs2b = serveReady km host hmem hs ready cs2
  let hready = hfd >= 0 && elem hfd ready
  let hb = hostRecv host hready
  let hn = bufLen hb
  let parsed = parse (hp ++ words32 hb 0 hn)
  let ho = hostEvents hs (fst parsed)
  _ <- sendWords host (reqs ho)
  let gone = if hready && hn == 0 then "the host went away" else ""
  let wd = hostActs host active (hacts ho) (World km kms hmem (hst ho) cs2b gone)
  afterHost l wd next2 idle active steps host (snd parsed) ready

-- the rest of a turn of the loop: focus, input, whether to stop
afterHost :: Listener %1 -> World %1 -> Int -> Int -> Int -> List (List Act) -> Sock %1 -> List Int
     -> List Int -> IO ()
afterHost l wd next2 idle active steps host hp ready = case wd of
  World km kms hmem hs cs3 stop -> turn l km kms cs3 next2 idle active steps host hmem hs hp ready stop

turn :: Listener %1 -> Fd %1 -> Int -> List Client %1 -> Int -> Int -> Int -> List (List Act)
     -> Sock %1 -> Mapping %1 -> HostSt -> List Int -> List Int -> String -> IO ()
turn l km kms cs3 next2 idle active steps host hmem hs hp ready stop = do
  let playing = length steps > 0 && active /= 0
  let active2 = newActive active cs3
  let cs4 = unfocusOthers active2 cs3
  let active3 = if elem active2 (map cid cs4) then active2 else 0
  let quietNow = length ready == 0
  let cs5 = if playing && quietNow then play active3 (fromMaybe Nil (head steps)) cs4 else cs4
  let steps2 = if playing && quietNow then drop 1 steps else steps
  let idle2 = if length cs5 == 0 && quietNow then idle + 1 else 0
  let once = getEnv "AXWL_ONCE" /= "" && next2 > 1 && length cs5 == 0
  let limit = fromMaybe 0 (readInt (getEnv "AXWL_IDLE"))
  if once || (limit > 0 && idle2 >= limit) || stop /= "" then do
    _ <- if stop /= "" then ePutStrLn ("axwl: " ++ stop) else putStr ""
    _ <- closeAll cs5
    _ <- netCloseL l
    _ <- fdClose km
    _ <- netClose host
    _ <- mapUnmap hmem
    putStrLn ("axwl: served " ++ showInt (next2 - 1) ++ " clients")
  else loop l km kms cs5 next2 idle2 active3 steps2 host hmem hs hp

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
      case keymapFd (if kmFile == "" then defaultKeymap else readFile kmFile) of
        (km, kms) -> loop l km kms Nil 1 0 0 (script (getEnv "AXWL_INPUT")) host
                          (fdMap (fdMemfd 0) 0) hostFresh Nil
