-- axwl Hotplug — input devices plugged in while axwl runs. The kernel announces every device it
-- adds or removes on a netlink socket (NETLINK_KOBJECT_UEVENT, its own multicast group, which any
-- user may read): a message is a header (`add@/devices/…`) and `KEY=VALUE` fields, each ended by
-- a NUL. An input device's event node (`SUBSYSTEM=input`, `DEVNAME=input/eventN`) added is a node
-- for axwl to ask seatd for. No udev is needed: the kernel's devtmpfs has made the node by the
-- time it says so, and seatd opens it whatever its permissions. A device removed needs nothing
-- from here: its fd stops reading, and axwl closes it (axwl.axi).
--
-- `AXWL_UEVENTS=PATH` reads the messages from a FIFO instead (the test writes them there).
-- Native only: the socket is libc's, through the FFI, and kept as a plain fd number.

foreign "libc.so.6" socketC = "socket" :: I32 -> I32 -> I32 -> I32
foreign "libc.so.6" bindC = "bind" :: I32 -> Int -> U32 -> I32
foreign "libc.so.6" openC = "open" :: Int -> I32 -> I32
foreign "libc.so.6" readC = "read" :: I32 -> Int -> Int -> Int
foreign "libc.so.6" closeC = "close" :: I32 -> I32

-- the source of uevents: the kernel's netlink socket, or AXWL_UEVENTS's FIFO; its fd, or < 0
hotOpen :: Int
hotOpen = do
  let path = getEnv "AXWL_UEVENTS"
  if path /= "" then openRw path else netlinkOpen

-- a socket bound to the kernel's uevent group: AF_NETLINK (16), SOCK_DGRAM | SOCK_NONBLOCK |
-- SOCK_CLOEXEC, NETLINK_KOBJECT_UEVENT (15); sockaddr_nl: family, pad, pid 0, groups 1
netlinkOpen :: Int
netlinkOpen = do
  let fd = socketC 16 (2 + 2048 + 524288) 15
  if fd < 0 then fd
  else do
    let a = newBuffer 12
    _ <- pokeU16 a 0 16
    _ <- pokeU32 a 8 1
    let r = bindC fd (bufPtrN a 12) 12
    if r /= 0 || peekU16 a 0 /= 16 then do
      _ <- closeC fd
      -1
    else fd

-- `path` opened read-write (a FIFO opened so never reads as ended), non-blocking, close-on-exec
openRw :: String -> Int
openRw path = do
  let n = strLen path
  let b = newBuffer (n + 1)
  _ <- pokeChars b path 0 n
  _ <- pokeU8 b n 0
  let fd = openC (bufPtrN b (n + 1)) (2 + 2048 + 524288)
  if peekU8 b n /= 0 then -1 else fd

pokeChars :: Buffer U8 -> String -> Int -> Int -> Int
pokeChars b s i n =
  if i >= n then 0
  else do
    _ <- pokeU8 b i (charAt i s)
    pokeChars b s (i + 1) n

-- the source closed (fd < 0: none)
hotClose :: Int -> Int
hotClose fd = if fd < 0 then 0 else closeC fd

-- what is waiting read (the source is ready): the input event nodes it says were added
hotRead :: Int -> List String
hotRead fd = do
  let b = newBuffer 8192
  let n = readC fd (bufPtrN b 8192) 8192
  if n <= 0 then Nil
  else addedInputs (lines (strConcat (map (\x -> chr (if x == 0 then 10 else x)) (bytesOf b 0 n))))

bytesOf :: Buffer U8 -> Int -> Int -> List Int
bytesOf b i n = if i >= n then Nil else Cons (peekU8 b i) (bytesOf b (i + 1) n)

-- the event nodes added, from uevent messages as lines (each field a line)
addedInputs :: List String -> List String
addedInputs ls = uevents ls "" "" ""

-- (`act`, `sub`, `dev`: the ACTION, SUBSYSTEM and DEVNAME of the message read so far)
uevents :: List String -> String -> String -> String -> List String
uevents ls act sub dev = case ls of
  Nil -> inputAdded act sub dev
  Cons l rest ->
    if strIndex '@' l >= 0 && strIndex '=' l < 0 then inputAdded act sub dev ++ uevents rest "" "" ""
    else if hasPrefix "ACTION=" l then uevents rest (dropChars 7 l) sub dev
    else if hasPrefix "SUBSYSTEM=" l then uevents rest act (dropChars 10 l) dev
    else if hasPrefix "DEVNAME=" l then uevents rest act sub (dropChars 8 l)
    else uevents rest act sub dev

inputAdded :: String -> String -> String -> List String
inputAdded act sub dev =
  if act == "add" && sub == "input" && hasPrefix "input/event" dev then ["/dev/" ++ dev] else Nil

-- `l` past its first `k` characters
dropChars :: Int -> String -> String
dropChars k l = substr k (strLen l - k) l
