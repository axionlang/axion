-- axwl LockClient — a Wayland client in Axión for the server's session lock and idle notification
-- test (ext_session_lock_v1, ext_idle_notifier_v1), on a server whose screen is 800x600 (nested):
--   a red 200x150 toplevel, at (16, 16), with the keyboard;
--   an idle notification of 1.5 s: told `idled` with no input, `resumed` at the next;
--   once idle, the session locked (told `locked`); a second lock, while it holds, refused (told
--   `finished`); a blue lock surface on the screen, told 800x600, given the keyboard (the
--   toplevel losing it): while locked only it is seen, and the test's click over where the
--   toplevel is goes to it;
--   after that click, unlocked: the toplevel shown again, given the keyboard back; the test's
--   second click on it, and it leaves.
-- It prints what it is told: the sizes, the keyboard's enter and leave, where the pointer enters
-- (surface, x, y), the buttons, idled and resumed, locked and refused.
--
--   LockClient SOCKET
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

-- object ids: the globals bound, the pool, the input devices
compositor :: Int
compositor = 4
shm :: Int
shm = 5
wmBase :: Int
wmBase = 6
lockManager :: Int
lockManager = 7
idleNotifier :: Int
idleNotifier = 8
seat :: Int
seat = 9
pool :: Int
pool = 10
pointer :: Int
pointer = 11
keyboard :: Int
keyboard = 12
output :: Int
output = 21

-- the toplevel 13 (xdg_surface 14, xdg_toplevel 15); the lock surface 16 (its role 18); the lock
-- 17, the second lock 19; the idle notification 20; buffers 30, 31
topSurf :: Int
topSurf = 13
lockSurf :: Int
lockSurf = 16
lock :: Int
lock = 17
lockRole :: Int
lockRole = 18
lock2 :: Int
lock2 = 19
idle :: Int
idle = 20

-- what an event says, for the output ("" for the ones not printed)
describe :: Msg -> String
describe m =
  let a = args m in
  if obj m == lockRole && op m == 0 then
    "lock " ++ showInt (argAt 1 a) ++ " " ++ showInt (argAt 2 a)
  else if obj m == pointer && op m == 0 then
    "enter " ++ name (argAt 1 a) ++ " " ++ showInt (signed (argAt 2 a) / 256) ++ " "
      ++ showInt (signed (argAt 3 a) / 256)
  else if obj m == pointer && op m == 3 then
    "button " ++ showInt (argAt 2 a) ++ " " ++ showInt (argAt 3 a)
  else if obj m == keyboard && op m == 1 then "keyboard enter " ++ name (argAt 1 a)
  else if obj m == keyboard && op m == 2 then "keyboard leave " ++ name (argAt 1 a)
  else if obj m == idle then (if op m == 0 then "idled" else "resumed")
  else if obj m == lock then (if op m == 0 then "locked" else "lock finished")
  else if obj m == lock2 then (if op m == 0 then "second locked" else "second refused")
  else ""

-- a surface's name
name :: Int -> String
name o = if o == topSurf then "top" else if o == lockSurf then "lock" else "?"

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

-- the release of a pointer button
released :: Msg -> Bool
released m = obj m == pointer && op m == 3 && argAt 3 (args m) == 0

main :: IO ()
main = do
  let s = unixConnect (getArg 0)
  -- the registry (1 wl_compositor, 2 wl_shm, 3 xdg_wm_base, 4 wl_seat, 7 wl_output,
  -- 12 ext_session_lock_manager_v1, 13 ext_idle_notifier_v1)
  _ <- sendWords s (msg 1 1 [2] ++ msg 1 0 [3])
  let g0 = waitFor s Nil (is 3 0) 5000
  _ <- sendWords s (msg 2 0 (Cons 1 (strWords "wl_compositor" ++ [4, compositor]))
                    ++ msg 2 0 (Cons 2 (strWords "wl_shm" ++ [1, shm]))
                    ++ msg 2 0 (Cons 3 (strWords "xdg_wm_base" ++ [1, wmBase]))
                    ++ msg 2 0 (Cons 4 (strWords "wl_seat" ++ [1, seat]))
                    ++ msg 2 0 (Cons 7 (strWords "wl_output" ++ [1, output]))
                    ++ msg 2 0 (Cons 12 (strWords "ext_session_lock_manager_v1" ++ [1, lockManager]))
                    ++ msg 2 0 (Cons 13 (strWords "ext_idle_notifier_v1" ++ [1, idleNotifier])))
  -- one pool: the toplevel (200x150, red), the lock surface (800x600, blue)
  let size = 2040000
  let f = fdMemfd size
  let mp = fdMap (fdDup f) size
  _ <- mapFill32 mp 0 30000 16711680
  _ <- mapFill32 mp 120000 480000 255
  _ <- mapUnmap mp
  _ <- netSendFd s f
  _ <- sendWords s (msg shm 0 [pool, size] ++ msg seat 0 [pointer] ++ msg seat 1 [keyboard]
                    ++ msg idleNotifier 1 [idle, 1500, seat])
  -- the toplevel: its first commit asks for a configure, acknowledged before its buffer
  _ <- sendWords s (msg compositor 0 [topSurf] ++ msg wmBase 2 [14, topSurf] ++ msg 14 1 [15]
                    ++ msg topSurf 6 Nil)
  let g1 = waitFor s (left g0) (is 14 0) 5000
  _ <- sendWords s (msg pool 0 [30, 0, 200, 150, 800, 1] ++ msg 14 4 [argOf 0 g1]
                    ++ msg topSurf 1 [30, 0, 0] ++ msg topSurf 9 [0, 0, 200, 150] ++ msg topSurf 6 Nil)
  -- idle (no input for 1.5 s), then the lock; once it holds, a second one
  let g2 = waitFor s (left g1) (is idle 0) 10000
  _ <- sendWords s (msg lockManager 1 [lock])
  let g3 = waitFor s (left g2) (is lock 0) 5000
  _ <- sendWords s (msg lockManager 1 [lock2])
  let g4 = waitFor s (left g3) (\m -> obj m == lock2) 5000
  _ <- sendWords s (msg lock2 0 Nil)
  -- the lock surface: told its size at once, shown with a buffer of that size
  _ <- sendWords s (msg compositor 0 [lockSurf] ++ msg lock 1 [lockRole, lockSurf, output])
  let g5 = waitFor s (left g4) (is lockRole 0) 5000
  let w = argOf 1 g5
  let h = argOf 2 g5
  _ <- sendWords s (msg pool 0 [31, 120000, w, h, 4 * w, 1] ++ msg lockRole 1 [argOf 0 g5]
                    ++ msg lockSurf 1 [31, 0, 0] ++ msg lockSurf 9 [0, 0, w, h] ++ msg lockSurf 6 Nil
                    ++ msg 1 0 [40])
  let g6 = waitFor s (left g5) (is 40 0) 5000
  _ <- putStrLn "lock shown"
  -- the test's click (on the lock surface), then unlocked: the lock surface and the lock gone
  let g7 = waitFor s (left g6) released 60000
  _ <- sendWords s (msg lock 2 Nil ++ msg lockRole 0 Nil ++ msg lockSurf 0 Nil)
  _ <- putStrLn "unlocking"
  let g8 = waitFor s (left g7) (is keyboard 1) 5000
  -- the test's second click (on the toplevel), and its release (already printed when it came with
  -- the press; else awaited a moment)
  let g9 = waitFor s (left g8) pressed 60000
  let g10 = waitFor s (left g9) released 1000
  let done = length (left g10) >= 0
  _ <- netClose s
  putStrLn (case found g9 of
    Just _ -> if done then "bye" else "?"
    Nothing -> "not pressed twice")
