-- axwl Seat — a seatd client in Axión: the seat (the screen and input devices of a VT) is asked of
-- seatd over its socket, rather than through libseat, whose events come as C callbacks. seatd
-- opens the devices (a DRM card, evdev nodes) and hands their fds over the socket, so axwl needs
-- no root and no `input` group; when the seat goes to another session (a VT switch) it pauses
-- them, says `Disable` and waits for the client to agree, and `Enable` gives them back.
--
-- Messages are a header (u16 opcode, u16 size) and a payload, little-endian; the server's opcodes
-- are the client's + 0x8000 (seatd's include/protocol.h).
import Wire

-- what seatd tells: the seat opened (its name) or closed, a device opened (its id; its fd waits
-- on the socket, `netTakeFd`) or closed, the seat to be disabled (answer `seatAckDisable`) or
-- enabled, a ping answered, a session switch queued, the disable done, an error (its errno), or
-- bytes that are no message
data SeatEv = SeatOpened String | SeatClosed | DeviceOpened Int | DeviceClosed | Disable | Enable
            | Pong | Switched | Disabled | SeatError Int | Garbled Int

-- the seat's socket: from $SEATD_SOCK, else seatd's own
seatPath :: String
seatPath = if getEnv "SEATD_SOCK" == "" then "/run/seatd.sock" else getEnv "SEATD_SOCK"

-- ─── the client's messages ───────────────────────────────────────────────────────────────────────

-- the bytes as a Buffer (from `off` on)
fill :: Buffer U8 -> Int -> List Int -> Int
fill b off xs = case xs of
  Nil -> 0
  Cons x rest -> do
    _ <- pokeU8 b off x
    fill b (off + 1) rest

bytesBuf :: List Int -> Buffer U8
bytesBuf xs = do
  let b = newBuffer (length xs)
  _ <- fill b 0 xs
  b

u16 :: Int -> List Int
u16 v = [v .&. 255, shiftR v 8 .&. 255]

i32 :: Int -> List Int
i32 v = [v .&. 255, shiftR v 8 .&. 255, shiftR v 16 .&. 255, shiftR v 24 .&. 255]

header :: Int -> Int -> List Int
header op size = u16 op ++ u16 size

-- the bytes of a String, then a NUL
cBytes :: String -> List Int
cBytes s = map (\i -> charAt i s) (range 0 (strLen s - 1)) ++ [0]

openSeatMsg :: List Int
openSeatMsg = header 1 0

closeSeatMsg :: List Int
closeSeatMsg = header 2 0

openDeviceMsg :: String -> List Int
openDeviceMsg path =
  let p = cBytes path in
  header 3 (2 + length p) ++ u16 (length p) ++ p

closeDeviceMsg :: Int -> List Int
closeDeviceMsg dev = header 4 4 ++ i32 dev

ackDisableMsg :: List Int
ackDisableMsg = header 5 0

switchSessionMsg :: Int -> List Int
switchSessionMsg n = header 6 4 ++ i32 n

pingMsg :: List Int
pingMsg = header 7 0

-- the message sent (its bytes); the count sent
seatSend :: Sock -> List Int -> Int
seatSend s msg = netSendBuf s (bytesBuf msg) 0 (length msg)

-- ─── the server's messages ───────────────────────────────────────────────────────────────────────

-- the bytes of a Buffer
bufBytes :: Buffer U8 -> Int -> Int -> List Int
bufBytes b i n = if i >= n then Nil else Cons (peekU8 b i) (bufBytes b (i + 1) n)

le16 :: List Int -> Int -> Int
le16 bs i = argAt i bs + 256 * argAt (i + 1) bs

le32s :: List Int -> Int -> Int
le32s bs i =
  let v = le16 bs i + 65536 * le16 bs (i + 2) in
  if v >= 2147483648 then v - 4294967296 else v

-- the text of NUL-terminated bytes
cString :: List Int -> String
cString bs = strConcat (map chr (takeWhile (\b -> b /= 0) bs))

-- an event from its opcode and payload
event :: Int -> List Int -> SeatEv
event op p =
  if op == 32769 then SeatOpened (cString (drop 2 p))
  else if op == 32770 then SeatClosed
  else if op == 32771 then DeviceOpened (le32s p 0)
  else if op == 32772 then DeviceClosed
  else if op == 32773 then Disable
  else if op == 32774 then Enable
  else if op == 32775 then Pong
  else if op == 32776 then Switched
  else if op == 32777 then Disabled
  else if op == 65535 then SeatError (le32s p 0)
  else Garbled op

-- the whole messages in the bytes, and the bytes of one not complete yet
seatParse :: List Int -> (List SeatEv, List Int)
seatParse bs =
  if length bs < 4 then (Nil, bs)
  else do
    let size = le16 bs 2
    if length bs < 4 + size then (Nil, bs)
    else case seatParse (drop (4 + size) bs) of
      (evs, rest) -> (Cons (event (le16 bs 0) (take size (drop 4 bs))) evs, rest)

-- ─── waiting for an answer ───────────────────────────────────────────────────────────────────────

-- what came from seatd and was not yet looked at: whole events, then the bytes of one not complete
data SeatQ = SeatQ { qevs :: List SeatEv, qbytes :: List Int }

seatQ0 :: SeatQ
seatQ0 = SeatQ Nil Nil

-- the events up to and including the first that `want` picks (`found`: whether one came), and
-- what is left after it; it gives up after `ms` milliseconds of quiet, or when seatd goes away
data SeatGot = SeatGot { sevs :: List SeatEv, sfound :: Bool, sleft :: SeatQ }

seatWait :: Sock -> SeatQ -> (SeatEv -> Bool) -> Int -> SeatGot
seatWait s q want ms = case upTo want (qevs q) of
  (got, rest, True) -> SeatGot got True (SeatQ rest (qbytes q))
  (got, _, False) -> seatWaitIn s (qbytes q) want ms got

seatWaitIn :: Sock -> List Int -> (SeatEv -> Bool) -> Int -> List SeatEv -> SeatGot
seatWaitIn s pend want ms seen = do
  let ready = netPoll [sockFd s] ms
  if length ready == 0 then SeatGot seen False (SeatQ Nil pend)
  else do
    let b = netRecvBuf s 4096
    let n = bufLen b
    if n == 0 then SeatGot seen False (SeatQ Nil pend)
    else case seatParse (pend ++ bufBytes b 0 n) of
      (evs, bytes) -> case upTo want evs of
        (got, rest, True) -> SeatGot (seen ++ got) True (SeatQ rest bytes)
        (got, _, False) -> seatWaitIn s bytes want ms (seen ++ got)

-- the events up to and including the first that `want` picks, those after it, and whether one did
upTo :: (SeatEv -> Bool) -> List SeatEv -> (List SeatEv, List SeatEv, Bool)
upTo want evs = case evs of
  Nil -> (Nil, Nil, False)
  Cons e rest -> if want e then ([e], rest, True) else case upTo want rest of
    (got, after, f) -> (Cons e got, after, f)

isOpened :: SeatEv -> Bool
isOpened e = case e of
  SeatOpened _ -> True
  SeatError _ -> True
  _ -> False

isEnable :: SeatEv -> Bool
isEnable e = case e of
  Enable -> True
  SeatError _ -> True
  _ -> False

isDevice :: SeatEv -> Bool
isDevice e = case e of
  DeviceOpened _ -> True
  SeatError _ -> True
  _ -> False

isDisable :: SeatEv -> Bool
isDisable e = case e of
  Disable -> True
  _ -> False

isDisabled :: SeatEv -> Bool
isDisabled e = case e of
  Disabled -> True
  SeatError _ -> True
  _ -> False

isClosed :: SeatEv -> Bool
isClosed e = case e of
  SeatClosed -> True
  SeatError _ -> True
  _ -> False

-- the name of the seat opened among the events ("" when none was)
openedName :: List SeatEv -> String
openedName evs = case evs of
  Nil -> ""
  Cons e rest -> case e of
    SeatOpened n -> n
    _ -> openedName rest

-- the errno of the first error among the events (0 when none)
errorIn :: List SeatEv -> Int
errorIn evs = case evs of
  Nil -> 0
  Cons e rest -> case e of
    SeatError c -> c
    _ -> errorIn rest

-- the device id among the events (-1 when none opened)
deviceIn :: List SeatEv -> Int
deviceIn evs = case evs of
  Nil -> -1
  Cons e rest -> case e of
    DeviceOpened d -> d
    _ -> deviceIn rest

-- whether `Enable` is among the events
enabledIn :: List SeatEv -> Bool
enabledIn evs = case evs of
  Nil -> False
  Cons e rest -> case e of
    Enable -> True
    _ -> enabledIn rest

showEv :: SeatEv -> String
showEv e = case e of
  SeatOpened n -> "seat opened " ++ n
  SeatClosed -> "seat closed"
  DeviceOpened d -> "device opened " ++ showInt d
  DeviceClosed -> "device closed"
  Disable -> "disable"
  Enable -> "enable"
  Pong -> "pong"
  Switched -> "session switched"
  Disabled -> "seat disabled"
  SeatError c -> "error " ++ showInt c
  Garbled op -> "unknown message " ++ showInt op
