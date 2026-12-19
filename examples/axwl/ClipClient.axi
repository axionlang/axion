-- axwl ClipClient — a Wayland client with no surface, for the server's clipboard tests: never
-- given the keyboard focus, it must neither set the selection nor be offered it. It takes a data
-- device and a primary selection device, tries to make a source of its own the selection
-- (refused: the source is cancelled), then listens for SECONDS while other clients copy, and
-- prints what it was told.
--
--   ClipClient SOCKET SECONDS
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

-- the events up to wl_callback.done on `cb`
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
        if any (\m -> obj m == cb) ms then got ++ ms
        else untilDone s cb left (got ++ ms)

-- the events for `ms` milliseconds
listen :: Sock -> Int -> List Int -> List Msg -> List Msg
listen s ms pend got =
  if ms <= 0 then got
  else do
    let ready = netPoll [sockFd s] 100
    if length ready == 0 then listen s (ms - 100) pend got
    else do
      let b = netRecvBuf s 4096
      let n = bufLen b
      if n == 0 then got
      else case parse (pend ++ words32 b 0 n) of
        (evs, left) -> listen s (ms - 100) left (got ++ evs)

-- the name of global `iface` in the registry's events (0: not there)
globalName :: String -> List Msg -> Int
globalName iface ms = case filter (\m -> obj m == 2 && op m == 0 && argString (drop 1 (args m)) == iface) ms of
  Nil -> 0
  Cons m _ -> argAt 0 (args m)

-- bind global `name` of interface `iface` (version `v`) as `id`
bind :: Int -> String -> Int -> Int -> List Int
bind name iface v id = msg 2 0 (Cons name (strWords iface ++ [v, id]))

main :: IO ()
main = do
  let s = unixConnect (getArg 0)
  let secs = fromMaybe 3 (readInt (getArg 1))
  -- get_registry(2), sync(3)
  _ <- sendWords s (msg 1 1 [2] ++ msg 1 0 [3])
  let globals = untilDone s 3 Nil Nil
  let seatN = globalName "wl_seat" globals
  let ddmN = globalName "wl_data_device_manager" globals
  let psmN = globalName "zwp_primary_selection_device_manager_v1" globals
  if seatN == 0 || ddmN == 0 || psmN == 0 then do
    _ <- netClose s
    putStrLn "no wl_seat, wl_data_device_manager or primary selection"
  else do
    -- wl_seat 4, wl_data_device_manager 5; get_data_device(6, seat); create_data_source(7),
    -- offer("text/plain"), set_selection(7, serial 1); get_keyboard(9); the primary selection
    -- manager 10, get_device(11, seat); sync(8)
    _ <- sendWords s (bind seatN "wl_seat" 5 4 ++ bind ddmN "wl_data_device_manager" 3 5
                      ++ msg 5 1 [6, 4] ++ msg 5 0 [7] ++ msg 7 0 (strWords "text/plain")
                      ++ msg 6 1 [7, 1] ++ msg 4 0 [9]
                      ++ bind psmN "zwp_primary_selection_device_manager_v1" 1 10
                      ++ msg 10 1 [11, 4] ++ msg 1 0 [8])
    let first = untilDone s 8 Nil Nil
    -- (refused at once: cancelled before the sync is done, not replaced by a later copy)
    let refused = any (\m -> obj m == 7 && op m == 2) first
    let evs = first ++ listen s (1000 * secs) Nil Nil
    putStrLn (if refused then "source refused" else "source taken")
    putStrLn ("offers " ++ showInt (length (filter (\m -> obj m == 6 && op m == 0) evs)))
    putStrLn ("selections " ++ showInt (length (filter (\m -> obj m == 6 && op m == 5) evs)))
    putStrLn ("primary offers " ++ showInt (length (filter (\m -> obj m == 11) evs)))
    putStrLn ("keyboard enters " ++ showInt (length (filter (\m -> obj m == 9 && op m == 1) evs)))
    _ <- netClose s
    putStrLn "bye"
