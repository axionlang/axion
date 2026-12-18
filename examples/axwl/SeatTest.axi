-- axwl SeatTest — Seat.axi against a seatd ($SEATD_SOCK), for axwl's tests. It prints what seatd
-- answers.
--
--   SeatTest open DEVICE OTHER   the seat taken, DEVICE opened (its fd received) and closed, OTHER
--                                tried (an evdev node seatd may not open), the seat closed
--   SeatTest first MS            the seat taken; after MS ms handed to session 2 (disable, agreed),
--                                then back when session 2 leaves
--   SeatTest second              the seat waited for (session 2), and left once it is given
import Seat

main :: IO ()
main = do
  let s = unixConnect seatPath
  if sockFd s < 0 then do
    _ <- netClose s
    die ("SeatTest: no seatd at " ++ seatPath)
  else do
    _ <- seatSend s openSeatMsg
    let opened = seatWait s seatQ0 isOpened 5000
    _ <- putStrLn (if openedName (sevs opened) /= "" then "seat " ++ openedName (sevs opened)
                   else "no seat (error " ++ showInt (errorIn (sevs opened)) ++ ")")
    let mode = getArg 0
    if mode == "open" then openDevices s (sleft opened) False
    else if mode == "first" then first s (sleft opened) False
    else second s (sleft opened) False

-- the events of a wait printed
printEvs :: List SeatEv -> Int
printEvs evs = case evs of
  Nil -> 0
  Cons e rest -> do
    _ <- putStrLn (showEv e)
    printEvs rest

-- the seat enabled (now, or within 5 s): whether it is
awaitEnable :: Sock -> SeatQ -> Bool -> SeatGot
awaitEnable s pend already =
  if already then SeatGot [Enable] True pend else seatWait s pend isEnable 5000

openDevices :: Sock %1 -> SeatQ -> Bool -> IO ()
openDevices s pend already = do
  let en = awaitEnable s pend already
  _ <- putStrLn (if sfound en && errorIn (sevs en) == 0 then "enabled" else "not enabled")
  _ <- seatSend s (openDeviceMsg (getArg 1))
  let dev = seatWait s (sleft en) isDevice 5000
  let id = deviceIn (sevs dev)
  let fd = netTakeFd s
  _ <- putStrLn (if id >= 0 then "device " ++ showInt id ++ (if fdNum fd >= 0 then " with its fd" else " without an fd")
                 else "error " ++ showInt (errorIn (sevs dev)))
  _ <- fdClose fd
  _ <- if id >= 0 then seatSend s (closeDeviceMsg id) else 0
  let closed = closeWait s id (sleft dev)
  _ <- printEvs (sevs closed)
  _ <- seatSend s (openDeviceMsg (getArg 2))
  let other = seatWait s (sleft closed) isDevice 5000
  let fd2 = netTakeFd s
  let id2 = deviceIn (sevs other)
  _ <- putStrLn (if id2 >= 0 then "device " ++ showInt id2 else "error " ++ showInt (errorIn (sevs other)))
  _ <- fdClose fd2
  leave s (sleft other)

-- device `id` closed (its answer waited for); nothing when none opened
closeWait :: Sock -> Int -> SeatQ -> SeatGot
closeWait s id q = if id >= 0 then seatWait s q isDevClosed 5000 else SeatGot Nil True q

isDevClosed :: SeatEv -> Bool
isDevClosed e = case e of
  DeviceClosed -> True
  SeatError _ -> True
  _ -> False

-- the seat closed and the socket with it
leave :: Sock %1 -> SeatQ -> IO ()
leave s pend = do
  _ <- seatSend s closeSeatMsg
  let c = seatWait s pend isClosed 5000
  _ <- printEvs (sevs c)
  netClose s

first :: Sock %1 -> SeatQ -> Bool -> IO ()
first s pend already = do
  let en = awaitEnable s pend already
  _ <- putStrLn (if sfound en then "first enabled" else "first not enabled")
  -- (session 2 connects meanwhile; it waits, as the seat is this client's)
  _ <- netPoll Nil (fromMaybe 1000 (readInt (getArg 1)))
  _ <- seatSend s (switchSessionMsg 2)
  let dis = seatWait s (sleft en) isDisable 5000
  _ <- printEvs (sevs dis)
  _ <- seatSend s ackDisableMsg
  let acked = seatWait s (sleft dis) isDisabled 5000
  _ <- printEvs (sevs acked)
  -- session 2 leaves: the seat comes back
  let back = seatWait s (sleft acked) isEnable 10000
  _ <- printEvs (sevs back)
  leave s (sleft back)

second :: Sock %1 -> SeatQ -> Bool -> IO ()
second s pend already = do
  let en = awaitEnable s pend already
  let en2 = if sfound en then en else seatWait s (sleft en) isEnable 10000
  _ <- putStrLn (if sfound en2 then "second enabled" else "second not enabled")
  leave s (sleft en2)
