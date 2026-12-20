-- axwl ActClient — a Wayland client in Axión for the server's activation test (xdg_activation_v1),
-- on a server whose screen is 800x600 (nested): two 200x150 toplevels, red then blue (blue on top
-- of red where they overlap; red, the client's first, keeps the keyboard). Activating blue with a
-- token nobody gave ("bogus") changes nothing; with a token the server gave
-- (get_activation_token, commit: told `done`) blue is given the keyboard; with a second token red
-- is raised over blue and given the keyboard back; the first token again changes nothing. It
-- prints the keyboard's enter and leave, the tokens and each step, and pauses after the bogus
-- activation and before it leaves (the test takes its pictures).
--
--   ActClient SOCKET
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

-- object ids: the globals bound, the pool, the keyboard; the toplevels red 13 (xdg_surface 14,
-- xdg_toplevel 15) and blue 16 (17, 18); the tokens 20, 21; buffers 30, 31
compositor :: Int
compositor = 4
shm :: Int
shm = 5
wmBase :: Int
wmBase = 6
activation :: Int
activation = 7
seat :: Int
seat = 9
pool :: Int
pool = 10
keyboard :: Int
keyboard = 12
red :: Int
red = 13
blue :: Int
blue = 16
token :: Int
token = 20

-- what an event says, for the output ("" for the ones not printed)
describe :: Msg -> String
describe m =
  let a = args m in
  if obj m == keyboard && op m == 1 then "keyboard enter " ++ name (argAt 1 a)
  else if obj m == keyboard && op m == 2 then "keyboard leave " ++ name (argAt 1 a)
  else if (obj m == token || obj m == token + 1) && op m == 0 then "token " ++ argString a
  else ""

name :: Int -> String
name o = if o == red then "red" else if o == blue then "blue" else "?"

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

argOf :: Int -> Got -> Int
argOf k g = case found g of
  Just m -> argAt k (args m)
  Nothing -> 0

-- the token the server gave (the string of `done`)
tokenOf :: Got -> String
tokenOf g = case found g of
  Just m -> argString (args m)
  Nothing -> ""

-- a toplevel `sf` (xdg_surface sf+1, xdg_toplevel sf+2) mapped with buffer `b` from byte `off`
-- of the pool, after its configure (`g` waits for it)
toplevel :: Int -> List Int
toplevel sf = msg compositor 0 [sf] ++ msg wmBase 2 [sf + 1, sf] ++ msg (sf + 1) 1 [sf + 2] ++ msg sf 6 Nil

showBuf :: Int -> Int -> Int -> Int -> List Int
showBuf sf serial b off =
  msg pool 0 [b, off, 200, 150, 800, 1] ++ msg (sf + 1) 4 [serial] ++ msg sf 1 [b, 0, 0]
    ++ msg sf 9 [0, 0, 200, 150] ++ msg sf 6 Nil

main :: IO ()
main = do
  let s = unixConnect (getArg 0)
  -- the registry (1 wl_compositor, 2 wl_shm, 3 xdg_wm_base, 4 wl_seat, 14 xdg_activation_v1)
  _ <- sendWords s (msg 1 1 [2] ++ msg 1 0 [3])
  let g0 = waitFor s Nil (is 3 0) 5000
  _ <- sendWords s (msg 2 0 (Cons 1 (strWords "wl_compositor" ++ [4, compositor]))
                    ++ msg 2 0 (Cons 2 (strWords "wl_shm" ++ [1, shm]))
                    ++ msg 2 0 (Cons 3 (strWords "xdg_wm_base" ++ [1, wmBase]))
                    ++ msg 2 0 (Cons 4 (strWords "wl_seat" ++ [1, seat]))
                    ++ msg 2 0 (Cons 14 (strWords "xdg_activation_v1" ++ [1, activation])))
  -- one pool: red, then blue (200x150 each)
  let size = 240000
  let f = fdMemfd size
  let mp = fdMap (fdDup f) size
  _ <- mapFill32 mp 0 30000 16711680
  _ <- mapFill32 mp 120000 30000 255
  _ <- mapUnmap mp
  _ <- netSendFd s f
  _ <- sendWords s (msg shm 0 [pool, size] ++ msg seat 1 [keyboard])
  -- red, then blue, each mapped after its configure
  _ <- sendWords s (toplevel red)
  let g1 = waitFor s (left g0) (is (red + 1) 0) 5000
  _ <- sendWords s (showBuf red (argOf 0 g1) 30 0)
  let g2 = waitFor s (left g1) (is keyboard 1) 5000
  _ <- sendWords s (toplevel blue)
  let g3 = waitFor s (left g2) (is (blue + 1) 0) 5000
  _ <- sendWords s (showBuf blue (argOf 0 g3) 31 120000 ++ msg 1 0 [40])
  let g4 = waitFor s (left g3) (is 40 0) 5000
  -- a token nobody gave: nothing happens (a sync to be sure it was read)
  _ <- sendWords s (msg activation 2 (strWords "bogus" ++ [blue]) ++ msg 1 0 [41])
  let g6 = waitFor s (left g4) (is 41 0) 5000
  _ <- putStrLn "bogus ignored"
  -- (a pause: the test takes the picture, blue over red)
  let g6b = waitFor s (left g6) (is 99 0) 3000
  -- a token asked for, then blue activated with it: given the keyboard
  _ <- sendWords s (msg activation 1 [token] ++ msg token 3 Nil)
  let g7 = waitFor s (left g6b) (is token 0) 5000
  _ <- sendWords s (msg activation 2 (strWords (tokenOf g7) ++ [blue]))
  let g8 = waitFor s (left g7) (\m -> is keyboard 1 m && argAt 1 (args m) == blue) 5000
  _ <- putStrLn (case found g8 of
    Just _ -> "blue activated"
    Nothing -> "blue not activated")
  -- another token, red activated with it: raised over blue, given the keyboard
  _ <- sendWords s (msg activation 1 [token + 1] ++ msg (token + 1) 3 Nil)
  let g9 = waitFor s (left g8) (is (token + 1) 0) 5000
  _ <- sendWords s (msg activation 2 (strWords (tokenOf g9) ++ [red]))
  let g9b = waitFor s (left g9) (\m -> is keyboard 1 m && argAt 1 (args m) == red) 5000
  _ <- putStrLn (case found g9b of
    Just _ -> "red activated"
    Nothing -> "red not activated")
  -- the first token again: used, nothing happens
  _ <- sendWords s (msg activation 2 (strWords (tokenOf g7) ++ [blue]) ++ msg 1 0 [42])
  let g9c = waitFor s (left g9b) (is 42 0) 5000
  _ <- putStrLn "used token ignored"
  let g10 = waitFor s (left g9c) (is 99 0) 3000
  let done = length (left g10) >= 0
  _ <- netClose s
  putStrLn (if done then "bye" else "?")
