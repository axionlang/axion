-- axwl DragClient — a Wayland client in Axión for the server's drag-and-drop test. It shows a
-- 200x150 window and, as
--
--   DragClient SOCKET source TEXT [icon]
--                                   starts a drag of TEXT (text/plain;charset=utf-8, to copy) at
--                                   the first button press on it (with `icon`, a 16x16 green icon
--                                   surface attached at -8, -8: centred on the pointer), writes TEXT
--                                   into each pipe it is asked to fill, and
--                                   leaves when the drag finishes or is cancelled
--   DragClient SOCKET target [SECS] accepts that type and copying when a drag enters it, reads what
--                                   is dropped through a pipe, says it is done, and leaves (or
--                                   gives up after SECS seconds, 30 by default)
--
-- It prints what the server tells it ("mapped" once its window is shown). Native only: the pipe
-- and the writes into it are libc's, through the FFI.
import Wire

foreign "libc.so.6" pipeC = "pipe" :: Int -> I32
foreign "libc.so.6" readC = "read" :: I32 -> Int -> Int -> Int
foreign "libc.so.6" writeC = "write" :: I32 -> Int -> Int -> Int
foreign "libc.so.6" closeC = "close" :: I32 -> I32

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

-- object ids
compositor :: Int
compositor = 4
shm :: Int
shm = 5
wmBase :: Int
wmBase = 6
seat :: Int
seat = 7
ddm :: Int
ddm = 8
pool :: Int
pool = 9
surface :: Int
surface = 11
pointer :: Int
pointer = 14
device :: Int
device = 15
source :: Int
source = 16
icon :: Int
icon = 19

-- the icon's colour (xrgb)
green :: Int
green = 65280

mime :: String
mime = "text/plain;charset=utf-8"

-- the events up to the first that `want` picks; the words of one not complete yet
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
      (msgs, rest) -> case find want msgs of
        Just m -> Got (Just m) rest
        Nothing -> waitFor s rest want ms

is :: Int -> Int -> Msg -> Bool
is o opc m = obj m == o && op m == opc

serialOf :: Got -> Int
serialOf g = case found g of
  Just m -> argAt 0 (args m)
  Nothing -> 0

-- the globals bound by name (wl_compositor 1, wl_shm 2, xdg_wm_base 3, wl_seat 4,
-- wl_data_device_manager 6), a window of colour `rgb` mapped
setUp :: Sock -> Int -> Got
setUp s rgb = do
  _ <- sendWords s (msg 1 1 [2] ++ msg 1 0 [3])
  let g0 = waitFor s Nil (is 3 0) 5000
  _ <- sendWords s (msg 2 0 (Cons 1 (strWords "wl_compositor" ++ [4, compositor]))
                    ++ msg 2 0 (Cons 2 (strWords "wl_shm" ++ [1, shm]))
                    ++ msg 2 0 (Cons 3 (strWords "xdg_wm_base" ++ [1, wmBase]))
                    ++ msg 2 0 (Cons 4 (strWords "wl_seat" ++ [5, seat]))
                    ++ msg 2 0 (Cons 6 (strWords "wl_data_device_manager" ++ [3, ddm])))
  -- (the window's 200x150 pixels, then the icon's 16x16)
  let size = 121024
  let f = fdMemfd size
  let mp = fdMap (fdDup f) size
  _ <- mapFill32 mp 0 30000 rgb
  _ <- mapFill32 mp 120000 256 green
  _ <- mapUnmap mp
  _ <- netSendFd s f
  -- pool 9, buffer 10; the pointer, the data device; surface 11, xdg_surface 12, toplevel 13
  _ <- sendWords s (msg shm 0 [pool, size] ++ msg pool 0 [10, 0, 200, 150, 800, 1]
                    ++ msg seat 0 [pointer] ++ msg ddm 1 [device, seat]
                    ++ msg compositor 0 [surface] ++ msg wmBase 2 [12, surface] ++ msg 12 1 [13]
                    ++ msg surface 6 Nil)
  let g1 = waitFor s (left g0) (is 12 0) 5000
  _ <- sendWords s (msg 12 4 [serialOf g1] ++ msg surface 1 [10, 0, 0] ++ msg surface 9 [0, 0, 200, 150]
                    ++ msg surface 6 Nil ++ msg 1 0 [17])
  waitFor s (left g1) (is 17 0) 5000

-- `s`'s events for up to `n` tenths of a second, each handled by `f` (which says whether to stop
-- and the state on); the final state
data Run = Run { rstop :: Bool, rstate :: Int }

loop :: Sock -> List Int -> Int -> (Int -> Msg -> Run) -> Int -> Int
loop s pend n f state =
  if n <= 0 then do
    _ <- putStrLn "timed out"
    state
  else do
    let ready = netPoll [sockFd s] 100
    if length ready == 0 then loop s pend (n - 1) f state
    else do
      let b = netRecvBuf s 4096
      let k = bufLen b
      if k == 0 then do
        _ <- putStrLn "server gone"
        state
      else case parse (pend ++ words32 b 0 k) of
        (ms, rest) -> case each f state ms of
          Run stop st -> if stop then st else loop s rest (n - 1) f st

each :: (Int -> Msg -> Run) -> Int -> List Msg -> Run
each f state ms = case ms of
  Nil -> Run False state
  Cons m rest -> case f state m of
    Run stop st -> if stop then Run True st else each f st rest

-- ─── the source ──────────────────────────────────────────────────────────────────────────────────
-- (state: 0 before the press, 1 dragging)
sourceEvent :: Sock -> String -> Bool -> Int -> Msg -> Run
sourceEvent s text withIcon state m =
  let a = args m in
  if state == 0 && is pointer 3 m && argAt 3 a == 1 then do
    -- the press: a source of the type, allowing copy, and the drag from the window (with an icon:
    -- surface 19 showing buffer 20, the pool's last 16x16 pixels)
    let iconMsgs = if withIcon then msg compositor 0 [icon] ++ msg pool 0 [20, 120000, 16, 16, 64, 1]
                                    ++ msg icon 1 [20, -8, -8] ++ msg icon 9 [0, 0, 16, 16]
                                    ++ msg icon 6 Nil
                   else Nil
    _ <- sendWords s (iconMsgs ++ msg ddm 0 [source] ++ msg source 0 (strWords mime) ++ msg source 2 [1]
                      ++ msg device 0 [source, surface, if withIcon then icon else 0, argAt 0 a])
    _ <- putStrLn "pressed"
    Run False 1
  else if is source 0 m then do
    _ <- putStrLn ("target " ++ (if argAt 0 a == 0 then "none" else argString a))
    Run False state
  else if is source 1 m then do
    let f = netTakeFd s
    let n = strLen text
    let b = newBuffer (n + 1)
    _ <- pokeChars b text 0 n
    let w = writeC (fdNum f) (bufPtrN b (n + 1)) n
    -- (freed only now: its last use in Axión is taking its address)
    _ <- free b
    _ <- fdClose f
    _ <- putStrLn ("sent " ++ argString a ++ (if w == n then "" else " (short)"))
    Run False state
  else if is source 5 m then do
    _ <- putStrLn ("action " ++ showInt (argAt 0 a))
    Run False state
  else if is source 3 m then do
    _ <- putStrLn "drop performed"
    Run False state
  else if is source 4 m then do
    _ <- putStrLn "finished"
    Run True state
  else if is source 2 m then do
    _ <- putStrLn "cancelled"
    Run True state
  else Run False state

pokeChars :: Buffer U8 -> String -> Int -> Int -> Int
pokeChars b str i n =
  if i >= n then 0
  else do
    _ <- pokeU8 b i (charAt i str)
    pokeChars b str (i + 1) n

-- ─── the target ──────────────────────────────────────────────────────────────────────────────────
-- (state: the offer of the drag over it, 0 none)
targetEvent :: Sock -> Int -> Msg -> Run
targetEvent s offer m =
  let a = args m in
  if obj m >= 4278190080 && op m == 0 then do
    _ <- putStrLn ("offer " ++ argString a)
    Run False offer
  else if is device 1 m then do
    -- enter(serial, surface, x, y, offer): the type accepted, copying chosen
    let k = argAt 4 a
    _ <- sendWords s (msg k 0 (Cons (argAt 0 a) (strWords mime)) ++ msg k 4 [1, 1])
    _ <- putStrLn "enter"
    Run False k
  else if is device 2 m then do
    _ <- putStrLn "leave"
    Run False 0
  else if is device 4 m && offer /= 0 then do
    let text = receive s offer
    _ <- putStrLn ("dropped: " ++ text)
    -- finish, destroy
    _ <- sendWords s (msg offer 3 Nil ++ msg offer 2 Nil ++ msg 1 0 [18])
    Run True offer
  else if is offer 2 m then do
    _ <- putStrLn ("action " ++ showInt (argAt 0 a))
    Run False offer
  else Run False offer

-- what the drag's source writes for the type, read through a pipe: its write end sent with
-- receive (reopened through /proc to be one of the runtime's fds), ours closed, read to the end
receive :: Sock -> Int -> String
receive s offer = do
  let fds = newBuffer 8
  let r = pipeC (bufPtrN fds 8)
  if r /= 0 then "no pipe"
  else do
    let rd = peekU32 fds 0
    let wr = peekU32 fds 4
    let wf = fdOpen ("/proc/self/fd/" ++ showInt wr)
    _ <- closeC wr
    _ <- netSendFd s wf
    _ <- sendWords s (msg offer 1 (strWords mime))
    let text = strConcat (reverse (readAll rd Nil))
    _ <- closeC rd
    text

-- the chunks read, the last first
readAll :: Int -> List String -> List String
readAll fd acc = do
  let b = newBuffer 256
  let n = readC fd (bufPtrN b 256) 256
  if n <= 0 then acc
  else readAll fd (Cons (strConcat (map (\i -> chr (peekU8 b i)) (range 0 (n - 1)))) acc)

main :: IO ()
main = do
  let s = unixConnect (getArg 0)
  let role = getArg 1
  let g = setUp s (if role == "source" then 16711680 else 255)
  _ <- putStrLn (case found g of
    Just _ -> "mapped"
    Nothing -> "not mapped")
  let st = if role == "source" then loop s (left g) 300 (\st0 m -> sourceEvent s (getArg 2) (getArg 3 == "icon") st0 m) 0
           else loop s (left g) (10 * fromMaybe 30 (readInt (getArg 2))) (\st0 m -> targetEvent s st0 m) 0
  _ <- netClose s
  putStrLn (if st == 0 then "nothing happened" else "bye")
