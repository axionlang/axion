-- axwl PopupClient — a Wayland client in Axión for the server's popup and subsurface test. It
-- shows a 200x150 red toplevel, a 40x30 blue subsurface at (150, 100) of it, and an 80x60 green
-- popup with the grab, put by its positioner from the bottom right corner of the rectangle
-- (20, 20, 10, 10), extending down and right, 5 more each way: at (35, 35). It prints what the
-- server tells it — the popup's place, where the pointer enters (surface, x, y), the buttons it
-- gets — and "mapped" once all three are shown; when the popup is dismissed (popup_done) it
-- destroys it and leaves.
--
--   PopupClient SOCKET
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

-- object ids: the globals bound, the pool and buffers, the surfaces and their roles
compositor :: Int
compositor = 4
shm :: Int
shm = 5
wmBase :: Int
wmBase = 6
subcomp :: Int
subcomp = 7
pool :: Int
pool = 8
seat :: Int
seat = 21
pointer :: Int
pointer = 22

-- what an event says, for the output ("" for the ones not printed)
describe :: Msg -> String
describe m =
  let a = args m in
  if obj m == 20 && op m == 0 then
    "popup at " ++ unwords (map (\k -> showInt (signed (argAt k a))) [0, 1, 2, 3])
  else if obj m == 20 && op m == 1 then "popup done"
  else if obj m == pointer && op m == 0 then
    "enter " ++ showInt (argAt 1 a) ++ " " ++ showInt (signed (argAt 2 a) / 256) ++ " "
      ++ showInt (signed (argAt 3 a) / 256)
  else if obj m == pointer && op m == 3 then
    "button " ++ showInt (argAt 2 a) ++ " " ++ showInt (argAt 3 a)
  else ""

-- the events up to the first that `want` picks (printed as they come); the words of an event not
-- complete yet; Nothing when the server goes quiet for `ms` milliseconds or away
data Got = Got { found :: Maybe Msg, left :: List Int }

waitFor :: Sock -> List Int -> (Msg -> Bool) -> Int -> Got
waitFor s pend want ms = do
  let ready = netPoll [sockFd s] ms
  if length ready == 0 then Got Nothing pend
  else do
    let b = netRecvBuf s 4096
    let n = bufLen b
    if n == 0 then Got Nothing pend
    else case parse (pend ++ words32 b 0 n) of
      (msgs, rest) -> do
        _ <- mapM_ (\m -> if describe m /= "" then putStrLn (describe m) else putStr "") msgs
        case find want msgs of
          Just m -> Got (Just m) rest
          Nothing -> waitFor s rest want ms

is :: Int -> Int -> Msg -> Bool
is o opc m = obj m == o && op m == opc

serialOf :: Got -> Int
serialOf g = case found g of
  Just m -> argAt 0 (args m)
  Nothing -> 0

main :: IO ()
main = do
  let s = unixConnect (getArg 0)
  -- the registry (the server's globals: 1 wl_compositor, 2 wl_shm, 3 xdg_wm_base, 4 wl_seat,
  -- 5 wl_subcompositor), then each bound
  _ <- sendWords s (msg 1 1 [2] ++ msg 1 0 [3])
  let g0 = waitFor s Nil (is 3 0) 5000
  _ <- sendWords s (msg 2 0 (Cons 1 (strWords "wl_compositor" ++ [4, compositor]))
                    ++ msg 2 0 (Cons 2 (strWords "wl_shm" ++ [1, shm]))
                    ++ msg 2 0 (Cons 3 (strWords "xdg_wm_base" ++ [1, wmBase]))
                    ++ msg 2 0 (Cons 4 (strWords "wl_seat" ++ [1, seat]))
                    ++ msg 2 0 (Cons 5 (strWords "wl_subcompositor" ++ [1, subcomp])))
  -- one pool for the three buffers: red 200x150, green 80x60, blue 40x30 (xrgb8888)
  let size = 144000
  let f = fdMemfd size
  let mp = fdMap (fdDup f) size
  _ <- mapFill32 mp 0 30000 16711680
  _ <- mapFill32 mp 120000 4800 65280
  _ <- mapFill32 mp 139200 1200 255
  _ <- mapUnmap mp
  _ <- netSendFd s f
  _ <- sendWords s (msg shm 0 [pool, size] ++ msg pool 0 [9, 0, 200, 150, 800, 1]
                    ++ msg pool 0 [10, 120000, 80, 60, 320, 1] ++ msg pool 0 [11, 139200, 40, 30, 160, 1]
                    ++ msg seat 0 [pointer])
  -- the toplevel: surface 12, xdg_surface 13, xdg_toplevel 14; its first commit asks for a
  -- configure, acknowledged before its buffer
  _ <- sendWords s (msg compositor 0 [12] ++ msg wmBase 2 [13, 12] ++ msg 13 1 [14] ++ msg 12 6 Nil)
  let g1 = waitFor s (left g0) (is 13 0) 5000
  _ <- sendWords s (msg 13 4 [serialOf g1] ++ msg 12 1 [9, 0, 0] ++ msg 12 9 [0, 0, 200, 150]
                    ++ msg 12 6 Nil)
  -- the subsurface: surface 15 under 12 at (150, 100)
  _ <- sendWords s (msg compositor 0 [15] ++ msg subcomp 1 [16, 15, 12] ++ msg 16 1 [150, 100]
                    ++ msg 15 1 [11, 0, 0] ++ msg 15 6 Nil ++ msg 12 6 Nil)
  -- the popup: surface 17, xdg_surface 18, positioner 19, xdg_popup 20 with the grab
  _ <- sendWords s (msg compositor 0 [17] ++ msg wmBase 2 [18, 17] ++ msg wmBase 1 [19]
                    ++ msg 19 1 [80, 60] ++ msg 19 2 [20, 20, 10, 10] ++ msg 19 3 [8] ++ msg 19 4 [8]
                    ++ msg 19 6 [5, 5] ++ msg 18 2 [20, 13, 19] ++ msg 19 0 Nil ++ msg 20 1 [seat, 0]
                    ++ msg 17 6 Nil)
  let g2 = waitFor s (left g1) (is 18 0) 5000
  _ <- sendWords s (msg 18 4 [serialOf g2] ++ msg 17 1 [10, 0, 0] ++ msg 17 9 [0, 0, 80, 60]
                    ++ msg 17 6 Nil ++ msg 1 0 [23])
  let g3 = waitFor s (left g2) (is 23 0) 5000
  _ <- putStrLn "mapped"
  -- until the popup is dismissed (a minute at most): then it goes, and so does the client
  let g4 = waitFor s (left g3) (is 20 1) 60000
  _ <- sendWords s (msg 20 0 Nil ++ msg 18 0 Nil ++ msg 17 0 Nil ++ msg 1 0 [24])
  let g5 = waitFor s (left g4) (is 24 0) 5000
  _ <- netClose s
  putStrLn (case found g4 of
    Just _ -> "bye"
    Nothing -> "no popup_done")
