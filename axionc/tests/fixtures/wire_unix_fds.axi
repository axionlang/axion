-- Unix sockets, poll, file descriptors sent with messages, shared memory (docs/wire.md): one
-- process plays a client and a server. The client sends a message with a memfd; the server polls,
-- accepts, reads the message, takes the fd and maps it; it answers with text and an fd of its own,
-- which the client maps and resizes. Every `Fd` and `Mapping` is consumed once (the checker sees
-- to it), and the open descriptors are back to where they started at the end.
-- the numbers written as little-endian u32s from `off` (in place)
pokeAll :: Buffer U8 -> Int -> List Int -> Int
pokeAll b off xs = case xs of
  Nil -> 0
  Cons x rest -> do
    _ <- pokeU32 b off x
    pokeAll b (off + 4) rest

-- a buffer holding the numbers
packed :: List Int -> Buffer U8
packed xs = do
  let b = newBuffer (4 * length xs)
  _ <- pokeAll b 0 xs
  b

words32 :: Buffer U8 -> Int -> Int -> List Int
words32 b off n = if off + 4 > n then Nil else Cons (peekU32 b off) (words32 b (off + 4) n)

showInts :: List Int -> String
showInts xs = strJoin " " (map showInt xs)

-- open descriptors (the listing itself opens one, the same each time)
openFds :: Int -> Int
openFds d = length (lines (readDir "/proc/self/fd"))

main :: IO ()
main = do
  let before = openFds 0
  let path = "/tmp/axion-wire-" ++ randHex 8 ++ ".sock"
  let l = unixListen path
  putStrLn ("listening: " ++ showInt (if listenerFd l >= 0 then 1 else listenerFd l))
  let c = unixConnect path
  let ready = netPoll [listenerFd l] 1000
  putStrLn ("ready: " ++ showInt (length ready))
  let s = netAccept l
  -- the client: a message, and an fd holding four numbers
  let shm = fdFromBuffer (packed [7, 11, 13, 4294967295])
  _ <- netSendFd c shm
  let sent = netSendBuf c (packed [1, 2]) 0 8
  putStrLn ("sent: " ++ showInt sent)
  -- the server: the message, then the fd that came with it, mapped
  let msg = netRecvBuf s 64
  putStrLn ("got: " ++ showInts (words32 msg 0 (bufLen msg)))
  let f = netTakeFd s
  putStrLn ("an fd came: " ++ showInt (if fdNum f >= 0 then 1 else 0))
  let m = fdMap f 16
  putStrLn ("mapped: " ++ showInt (mapLen m) ++ " bytes: " ++ showInts [mapReadU32 m 0, mapReadU32 m 4, mapReadU32 m 8, mapReadU32 m 12] ++ " first byte " ++ showInt (mapReadU8 m 0))
  _ <- mapUnmap m
  let none = netTakeFd s
  putStrLn ("no more fds: " ++ showInt (fdNum none))
  _ <- fdClose none
  -- a failed map: the fd number is gone
  let bad = fdMap (netTakeFd s) 16
  putStrLn ("failed map: " ++ showInt (mapLen bad))
  _ <- mapUnmap bad
  -- the server answers with text and an fd of its own; a mapping grown and shrunk
  let keymap = fdFromBuffer (packed [42, 43])
  _ <- netSendFd s keymap
  _ <- netSend s "keymap"
  let quiet = netPoll [sockFd s] 0
  putStrLn ("server quiet: " ++ showInt (length quiet))
  let ready2 = netPoll [sockFd s, sockFd c] 1000
  putStrLn ("client ready: " ++ showInt (length ready2) ++ " " ++ showInt (if sockFd c == fromMaybe 0 (head ready2) then 1 else 0))
  putStrLn ("client got: " ++ netRecv c)
  let k = fdMap (netTakeFd c) 8
  let k2 = mapResize k 4
  putStrLn ("keymap: " ++ showInt (mapReadU32 k2 0) ++ " len " ++ showInt (mapLen k2))
  _ <- mapUnmap k2
  -- an fd queued but never sent is closed with its socket
  _ <- netSendFd c (fdFromBuffer (packed [1]))
  _ <- netClose c
  _ <- netClose s
  _ <- netCloseL l
  _ <- removeFile path
  putStrLn ("fds back to the start: " ++ showInt (if openFds 0 == before then 1 else 0))
  putStrLn "done"
