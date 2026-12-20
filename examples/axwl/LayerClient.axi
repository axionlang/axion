-- axwl LayerClient — a Wayland client in Axión for the server's layer shell test
-- (zwlr_layer_shell_v1). It shows, on a server whose screen is 800x600 (nested):
--   a grey background layer surface, anchored to all four edges with no size: told 800x600;
--   a green bar in the top layer, anchored top, left and right, 30 high, with an exclusive zone
--   of 30: told 800x30, at (0, 0);
--   a blue 100x50 overlay, anchored top and left with margins 40 (top) and 100 (left): at
--   (100, 40), over the window below;
--   a red 200x150 toplevel: the first window placed, at (16, 16) moved down by the bar's zone,
--   (16, 46).
-- None takes the keyboard. It prints the sizes it is told, where the pointer enters (surface, x,
-- y), the buttons it gets, the keyboard's enter and leave, and "mapped" once all four are shown;
-- after two presses (the test's: on the window, then on the bar) it leaves.
--
--   LayerClient SOCKET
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

-- object ids: the globals bound, the pool, the surfaces and their roles
compositor :: Int
compositor = 4
shm :: Int
shm = 5
wmBase :: Int
wmBase = 6
layerShell :: Int
layerShell = 7
pool :: Int
pool = 8
seat :: Int
seat = 9
pointer :: Int
pointer = 10
keyboard :: Int
keyboard = 11

-- the surfaces (wl_surface, role object): background 12/13, bar 14/15, overlay 16/17, the
-- toplevel 18 (xdg_surface 19, xdg_toplevel 20); buffers 30…33
bgSurf :: Int
bgSurf = 12
barSurf :: Int
barSurf = 14
overSurf :: Int
overSurf = 16
topSurf :: Int
topSurf = 18

-- what an event says, for the output ("" for the ones not printed)
describe :: Msg -> String
describe m =
  let a = args m in
  if (obj m == 13 || obj m == 15 || obj m == 17) && op m == 0 then
    name (obj m - 1) ++ " " ++ showInt (argAt 1 a) ++ " " ++ showInt (argAt 2 a)
  else if obj m == pointer && op m == 0 then
    "enter " ++ name (argAt 1 a) ++ " " ++ showInt (signed (argAt 2 a) / 256) ++ " "
      ++ showInt (signed (argAt 3 a) / 256)
  else if obj m == pointer && op m == 3 then
    "button " ++ showInt (argAt 2 a) ++ " " ++ showInt (argAt 3 a)
  else if obj m == keyboard && op m == 1 then "keyboard enter " ++ name (argAt 1 a)
  else if obj m == keyboard && op m == 2 then "keyboard leave " ++ name (argAt 1 a)
  else ""

-- a surface's name
name :: Int -> String
name o = if o == bgSurf then "bg" else if o == barSurf then "bar" else if o == overSurf then "over"
         else if o == topSurf then "top" else "?"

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

-- argument `k` of the event found (0: none)
argOf :: Int -> Got -> Int
argOf k g = case found g of
  Just m -> argAt k (args m)
  Nothing -> 0

-- a press of a pointer button
pressed :: Msg -> Bool
pressed m = obj m == pointer && op m == 3 && argAt 3 (args m) == 1

-- a layer surface `lid` of surface `sf` in layer `layer`, anchored `anchor`, `w`x`h`, exclusive
-- zone `zone`, margins `ms`, committed with no buffer
layerSurface :: Int -> Int -> Int -> Int -> Int -> Int -> Int -> List Int -> String -> List Int
layerSurface sf lid layer anchor w h zone ms ns =
  msg compositor 0 [sf] ++ msg layerShell 0 ([lid, sf, 0, layer] ++ strWords ns)
    ++ msg lid 0 [w, h] ++ msg lid 1 [anchor] ++ msg lid 2 [zone] ++ msg lid 3 ms ++ msg sf 6 Nil

-- buffer `b` of `w`x`h` from byte `off` of the pool, attached to `sf` and committed (after the
-- configure `serial` of role `lid`, acknowledged)
showOn :: Int -> Int -> Int -> Int -> Int -> Int -> Int -> List Int
showOn sf lid serial b off w h =
  msg pool 0 [b, off, w, h, 4 * w, 1] ++ msg lid 6 [serial] ++ msg sf 1 [b, 0, 0]
    ++ msg sf 9 [0, 0, w, h] ++ msg sf 6 Nil

main :: IO ()
main = do
  let s = unixConnect (getArg 0)
  -- the registry (1 wl_compositor, 2 wl_shm, 3 xdg_wm_base, 4 wl_seat, 10 zwlr_layer_shell_v1)
  _ <- sendWords s (msg 1 1 [2] ++ msg 1 0 [3])
  let g0 = waitFor s Nil (is 3 0) 5000
  _ <- sendWords s (msg 2 0 (Cons 1 (strWords "wl_compositor" ++ [4, compositor]))
                    ++ msg 2 0 (Cons 2 (strWords "wl_shm" ++ [1, shm]))
                    ++ msg 2 0 (Cons 3 (strWords "xdg_wm_base" ++ [1, wmBase]))
                    ++ msg 2 0 (Cons 4 (strWords "wl_seat" ++ [1, seat]))
                    ++ msg 2 0 (Cons 10 (strWords "zwlr_layer_shell_v1" ++ [4, layerShell])))
  -- one pool: the background (up to 800x600), the bar (up to 800x30), the overlay, the toplevel
  let size = 2160000
  let f = fdMemfd size
  let mp = fdMap (fdDup f) size
  _ <- mapFill32 mp 0 480000 4210752
  _ <- mapFill32 mp 1920000 24000 65280
  _ <- mapFill32 mp 2016000 5000 255
  _ <- mapFill32 mp 2036000 30000 16711680
  _ <- mapUnmap mp
  _ <- netSendFd s f
  _ <- sendWords s (msg shm 0 [pool, size] ++ msg seat 0 [pointer] ++ msg seat 1 [keyboard])
  -- the layer surfaces, each configured before its buffer
  _ <- sendWords s (layerSurface bgSurf 13 0 15 0 0 0 [0, 0, 0, 0] "background")
  let g1 = waitFor s (left g0) (is 13 0) 5000
  _ <- sendWords s (showOn bgSurf 13 (argOf 0 g1) 30 0 (argOf 1 g1) (argOf 2 g1))
  _ <- sendWords s (layerSurface barSurf 15 2 13 0 30 30 [0, 0, 0, 0] "bar")
  let g2 = waitFor s (left g1) (is 15 0) 5000
  _ <- sendWords s (showOn barSurf 15 (argOf 0 g2) 31 1920000 (argOf 1 g2) (argOf 2 g2))
  _ <- sendWords s (layerSurface overSurf 17 3 5 100 50 0 [40, 0, 0, 100] "overlay")
  let g3 = waitFor s (left g2) (is 17 0) 5000
  _ <- sendWords s (showOn overSurf 17 (argOf 0 g3) 32 2016000 100 50)
  -- the toplevel: its first commit asks for a configure, acknowledged before its buffer
  _ <- sendWords s (msg compositor 0 [topSurf] ++ msg wmBase 2 [19, topSurf] ++ msg 19 1 [20]
                    ++ msg topSurf 6 Nil)
  let g4 = waitFor s (left g3) (is 19 0) 5000
  _ <- sendWords s (msg pool 0 [33, 2036000, 200, 150, 800, 1] ++ msg 19 4 [argOf 0 g4]
                    ++ msg topSurf 1 [33, 0, 0] ++ msg topSurf 9 [0, 0, 200, 150] ++ msg topSurf 6 Nil
                    ++ msg 1 0 [40])
  let g5 = waitFor s (left g4) (is 40 0) 5000
  _ <- putStrLn "mapped"
  -- two presses (a minute at most each), then the release of the second
  let g6 = waitFor s (left g5) pressed 60000
  let g7 = waitFor s (left g6) pressed 60000
  let g8 = waitFor s (left g7) (is pointer 3) 5000
  _ <- netClose s
  putStrLn (case found g7 of
    Just _ -> "bye"
    Nothing -> "not pressed twice")
