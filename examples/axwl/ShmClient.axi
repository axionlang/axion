-- axwl ShmClient — a tiny Wayland client in Axión, for the server's tests: it lists the globals,
-- binds wl_shm, shares a memory pool (a memfd sent with wl_shm.create_pool), resizes it, destroys
-- it, and leaves. It prints what the server told it.
--
--   ShmClient SOCKET
import Wire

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

sendWords :: Sock -> List Int -> Int
sendWords s ws = netSendBuf s (packed ws) 0 (4 * length ws)

-- the events up to wl_callback.done on `cb` (what came before it in `got`)
untilDone :: Sock -> Int -> List Int -> List Msg -> List Msg
untilDone s cb pend got = do
  let ready = netPoll [sockFd s] 5000
  if length ready == 0 then got
  else do
    let b = netRecvBuf s 4096
    let n = bufLen b
    if n == 0 then got
    else case parse (pend ++ words32 b 0 n) of
      (ms, left) ->
        if any (\m -> obj m == cb) ms then got ++ filter (\m -> not (ofCallback cb m)) ms
        else untilDone s cb left (got ++ ms)

-- the callback's done, and the delete_id that frees its id
ofCallback :: Int -> Msg -> Bool
ofCallback cb m = obj m == cb || (obj m == 1 && op m == 1 && argAt 0 (args m) == cb)

describe :: Msg -> String
describe m =
  if obj m == 2 && op m == 0 then
    "global " ++ showInt (argAt 0 (args m)) ++ " " ++ argString (drop 1 (args m)) ++ " v"
      ++ showInt (argAt 0 (afterString (drop 1 (args m))))
  else if obj m == 4 && op m == 0 then "wl_shm format " ++ showInt (argAt 0 (args m))
  else if obj m == 1 && op m == 1 then "delete_id " ++ showInt (argAt 0 (args m))
  else "event " ++ showInt (obj m) ++ "." ++ showInt (op m)

main :: IO ()
main = do
  let s = unixConnect (getArg 0)
  -- get_registry(2), sync(3)
  _ <- sendWords s (msg 1 1 [2] ++ msg 1 0 [3])
  mapM_ (\m -> putStrLn (describe m)) (untilDone s 3 Nil Nil)
  -- bind wl_shm (name 2) as 4, then a 16-byte pool 5 whose fd goes with create_pool
  _ <- sendWords s (msg 2 0 (Cons 2 (strWords "wl_shm" ++ [1, 4])) ++ msg 1 0 [6])
  mapM_ (\m -> putStrLn (describe m)) (untilDone s 6 Nil Nil)
  _ <- netSendFd s (fdFromBuffer (packed [3735928559, 2, 3, 4]))
  _ <- sendWords s (msg 4 0 [5, 16] ++ msg 5 2 [16] ++ msg 5 1 [] ++ msg 1 0 [7])
  -- the pool's destroy is acknowledged with delete_id(5)
  mapM_ (\m -> putStrLn (describe m)) (untilDone s 7 Nil Nil)
  _ <- netClose s
  putStrLn "bye"
