-- axwl ViewClient — a Wayland client in Axión for the server's viewport and fractional scale test
-- (wp_viewporter, wp_fractional_scale_manager_v1), on a server whose screen is 800x600 (nested): a
-- toplevel with a 100x50 buffer, its left half red and its right half blue (at (16, 16)), shown
--   1. through a viewport: the blue half (source 50, 0, 50x50) at 200x100;
--   2. the whole buffer at 300x150 (source unset);
--   3. the viewport destroyed: the buffer at its own size.
-- It prints the scale it is told (120ths) and each step once the server has it; after each it
-- waits a second and a half (the test takes a picture) and at the end it leaves. Between steps 1
-- and 2, once the pointer is over it (wp_cursor_shape_v1), it asks for the text shape, then a
-- second later hides the pointer (wl_pointer.set_cursor with no surface).
--
--   ViewClient SOCKET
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

-- object ids: the globals bound, the pool; the surface 13 (xdg_surface 14, xdg_toplevel 15), its
-- fractional scale 20 and viewport 21; the buffer 30
compositor :: Int
compositor = 4
shm :: Int
shm = 5
wmBase :: Int
wmBase = 6
viewporter :: Int
viewporter = 7
fractions :: Int
fractions = 8
seat :: Int
seat = 9
pool :: Int
pool = 10
pointer :: Int
pointer = 11
shapes :: Int
shapes = 12
device :: Int
device = 22
surf :: Int
surf = 13
scale :: Int
scale = 20
viewport :: Int
viewport = 21
buffer :: Int
buffer = 30

-- the events up to the first that `want` picks; the words of an event not complete yet; Nothing
-- when the server goes quiet for `ms` milliseconds or away; the serial of the pointer's last enter
-- seen (0: none yet; `entered` the one before)
data Got = Got { found :: Maybe Msg, left :: List Int, entered :: Int }

waitFor :: Sock -> Got -> (Msg -> Bool) -> Int -> Got
waitFor s g want ms = do
  let ready = netPoll [sockFd s] ms
  if length ready == 0 then Got Nothing (left g) (entered g)
  else do
    let b = netRecvBuf s 4096
    let n = bufLen b
    if n == 0 then Got Nothing (left g) (entered g)
    else case parse (left g ++ words32 b 0 n) of
      (msgs, rest) -> do
        let en = foldl (\e m -> if is pointer 0 m then argAt 0 (args m) else e) (entered g) msgs
        case find want msgs of
          Just m -> Got (Just m) rest en
          Nothing -> waitFor s (Got Nothing rest en) want ms

is :: Int -> Int -> Msg -> Bool
is o opc m = obj m == o && op m == opc

argOf :: Int -> Got -> Int
argOf k g = case found g of
  Just m -> argAt k (args m)
  Nothing -> 0

-- rows y … 49 of the buffer: 50 red pixels, then 50 blue
halves :: Mapping -> Int -> Int
halves mp y =
  if y >= 50 then 0
  else do
    _ <- mapFill32 mp (y * 400) 50 16711680
    _ <- mapFill32 mp (y * 400 + 200) 50 255
    halves mp (y + 1)

-- the buffer attached and the surface committed, then a sync (`cb`) to know the server has it
shown :: Int -> List Int
shown cb = msg surf 1 [buffer, 0, 0] ++ msg surf 9 [0, 0, 100, 50] ++ msg surf 6 Nil ++ msg 1 0 [cb]

-- a step taken: the sync waited for, the step printed, a pause for the picture
step :: Sock -> Got -> Int -> String -> Got
step s g cb what = do
  let g1 = waitFor s g (is cb 0) 5000
  _ <- putStrLn (case found g1 of
    Just _ -> what
    Nothing -> "no answer: " ++ what)
  waitFor s g1 (is 99 0) 1500

main :: IO ()
main = do
  let s = unixConnect (getArg 0)
  -- the registry (1 wl_compositor, 2 wl_shm, 3 xdg_wm_base, 15 wp_viewporter, 16
  -- wp_fractional_scale_manager_v1)
  _ <- sendWords s (msg 1 1 [2] ++ msg 1 0 [3])
  let g0 = waitFor s (Got Nothing Nil 0) (is 3 0) 5000
  _ <- sendWords s (msg 2 0 (Cons 1 (strWords "wl_compositor" ++ [4, compositor]))
                    ++ msg 2 0 (Cons 2 (strWords "wl_shm" ++ [1, shm]))
                    ++ msg 2 0 (Cons 3 (strWords "xdg_wm_base" ++ [1, wmBase]))
                    ++ msg 2 0 (Cons 15 (strWords "wp_viewporter" ++ [1, viewporter]))
                    ++ msg 2 0 (Cons 16 (strWords "wp_fractional_scale_manager_v1" ++ [1, fractions]))
                    ++ msg 2 0 (Cons 4 (strWords "wl_seat" ++ [1, seat]))
                    ++ msg 2 0 (Cons 17 (strWords "wp_cursor_shape_manager_v1" ++ [1, shapes]))
                    ++ msg seat 0 [pointer] ++ msg shapes 1 [device, pointer])
  -- the pool and its one buffer: 100x50, 400 bytes a row
  let size = 20000
  let f = fdMemfd size
  let mp = fdMap (fdDup f) size
  _ <- halves mp 0
  _ <- mapUnmap mp
  _ <- netSendFd s f
  _ <- sendWords s (msg shm 0 [pool, size] ++ msg pool 0 [buffer, 0, 100, 50, 400, 1])
  -- the surface, its scale asked for
  _ <- sendWords s (msg compositor 0 [surf] ++ msg fractions 1 [scale, surf])
  let g1 = waitFor s g0 (is scale 0) 5000
  _ <- putStrLn ("scale " ++ showInt (argOf 0 g1))
  -- a toplevel, shown through a viewport after its configure: the blue half at 200x100
  _ <- sendWords s (msg wmBase 2 [surf + 1, surf] ++ msg (surf + 1) 1 [surf + 2] ++ msg surf 6 Nil)
  let g2 = waitFor s g1 (is (surf + 1) 0) 5000
  _ <- sendWords s (msg (surf + 1) 4 [argOf 0 g2] ++ msg viewporter 1 [viewport, surf]
                    ++ msg viewport 1 [50 * 256, 0, 50 * 256, 50 * 256] ++ msg viewport 2 [200, 100]
                    ++ shown 40)
  let g3a = step s g2 40 "blue half at 200x100"
  -- the pointer over it: the text shape, then none
  let g3b = if entered g3a /= 0 then g3a else waitFor s g3a (is pointer 0) 10000
  _ <- sendWords s (msg device 1 [entered g3b, 9] ++ msg 1 0 [43])
  let g3c = step s g3b 43 "text shape"
  _ <- sendWords s (msg pointer 0 [entered g3c, 0, 0, 0] ++ msg 1 0 [44])
  let g3 = step s g3c 44 "pointer hidden"
  -- the whole buffer at 300x150
  _ <- sendWords s (msg viewport 1 [0 - 256, 0 - 256, 0 - 256, 0 - 256] ++ msg viewport 2 [300, 150]
                    ++ shown 41)
  let g4 = step s g3 41 "whole at 300x150"
  -- no viewport: the buffer at its own size
  _ <- sendWords s (msg viewport 0 Nil ++ shown 42)
  let g5 = step s g4 42 "own size"
  let done = length (left g5) >= 0
  _ <- netClose s
  putStrLn (if done then "bye" else "?")
