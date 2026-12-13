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
import Wire
import Proto

data Pool = Pool { poolId :: Int, mem :: Mapping }

data Client = Client { sock :: Sock, cid :: Int, objs :: List (Int, Int), pending :: List Int,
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

-- answer the messages in order
serveMsgs :: List Msg -> Client %1 -> Client
serveMsgs ms c = case ms of
  Nil -> c
  Cons m rest -> case c of
    Client s i t p ps -> do
      _ <- if debug 0 then ePutStrLn ("client " ++ showInt i ++ ": " ++ describe t m) else putStr ""
      let iface = ifaceOf (obj m) t
      let ps2 = poolsAfter s iface m ps
      _ <- if debug 0 && iface == ifShm && op m == 0 then ePutStrLn (poolInfo (argAt 0 (args m)) ps2)
           else if debug 0 && iface == ifPool && op m == 2 then ePutStrLn (poolInfo (obj m) ps2)
           else putStr ""
      case handle t m of
        (t2, out) -> do
          _ <- sendWords s out
          serveMsgs rest (Client s i t2 p ps2)

-- read what a readable client sent and answer it; Nil when it has gone
serveClient :: Client %1 -> List Client
serveClient c = do
  let b = netRecvBuf (sock c) 4096
  let n = bufLen b
  if n == 0 then do
    _ <- closeClient c
    Nil
  else case c of
    Client s i t p ps -> case parse (p ++ words32 b 0 n) of
      (ms, left) -> [serveMsgs ms (Client s i t left ps)]

-- serve the clients whose fd is ready
serveReady :: List Int -> List Client %1 -> List Client
serveReady ready cs = case cs of
  Nil -> Nil
  Cons c rest ->
    if elem (clientFd c) ready then serveClient c ++ serveReady ready rest
    else Cons c (serveReady ready rest)

-- ─── the loop ────────────────────────────────────────────────────────────────────────────────────
-- `next`: the next client number; `idle`: seconds without a client
loop :: Listener %1 -> List Client %1 -> Int -> Int -> IO ()
loop l cs next idle = do
  let ready = netPoll (Cons (listenerFd l) (clientFds cs)) 1000
  let cs2 = if elem (listenerFd l) ready then do
              _ <- if debug 0 then ePutStrLn ("client " ++ showInt next ++ " connected") else putStr ""
              cs ++ [Client (netAccept l) next [(1, ifDisplay)] Nil Nil]
            else cs
  let next2 = next + (if elem (listenerFd l) ready then 1 else 0)
  let cs3 = serveReady ready cs2
  let idle2 = if length cs3 == 0 && length ready == 0 then idle + 1 else 0
  let once = getEnv "AXWL_ONCE" /= "" && next2 > 1 && length cs3 == 0
  let limit = fromMaybe 0 (readInt (getEnv "AXWL_IDLE"))
  if once || (limit > 0 && idle2 >= limit) then do
    _ <- netCloseL l
    putStrLn ("axwl: served " ++ showInt (next2 - 1) ++ " clients")
  else loop l cs3 next2 idle2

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
    ePutStrLn ("axwl: listening on " ++ path)
    loop l Nil 1 0
