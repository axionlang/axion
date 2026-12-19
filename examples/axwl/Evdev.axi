-- axwl Evdev — keyboards and mice read straight from the kernel (evdev), for axwl on a screen of
-- its own: the bytes read from /dev/input/eventN are `struct input_event`s (24 bytes: a timeval,
-- then u16 type, u16 code, s32 value), turned here into axwl's input (`Act`, as the host's would
-- be). The keyboard's modifiers are worked out from its keys, the pointer moved by the mouse's
-- relative motion and kept on the screen.
--
-- Touchpads (absolute: the kernel's single-touch ABS_X/ABS_Y and the finger count) move the
-- pointer by the finger's motion, scaled by the pad's resolution (units per mm, asked of the
-- kernel) with a little acceleration; two fingers scroll; a tap clicks (one finger the left
-- button, two the right, three the middle), and a clickpad's press with two fingers down is the
-- right button. AXWL_TOUCHPAD_SPEED: pixels per mm of finger motion before acceleration (8).
--
-- A few key chords are axwl's own and reach no client: Ctrl+Alt+F1 … F12 asks for that session
-- (a VT switch, through the seat), Ctrl+Alt+Backspace stops axwl.
import Input
import Xkb

foreign "libc.so.6" ioctlC = "ioctl" :: Int -> Int -> Int -> Int

-- an input event: type, code, value, and when (in milliseconds)
data Ev = Ev Int Int Int Int

-- what input asks of axwl: input for the clients, session `n`, or to stop
data InAct = Do Act | Session Int | Quit

-- the events in the `n` bytes of `b` from byte `i` on (whole ones only)
evdevEvents :: Buffer U8 -> Int -> Int -> List Ev
evdevEvents b i n =
  if i + 24 > n then Nil
  else do
    let v = peekU32 b (i + 20)
    Cons (Ev (peekU16 b (i + 16)) (peekU16 b (i + 18)) (s32 v) (peekU64 b i * 1000 + peekU64 b (i + 8) / 1000))
         (evdevEvents b (i + 24) n)

s32 :: Int -> Int
s32 v = if v >= 2147483648 then v - 4294967296 else v

-- ─── touchpads ───────────────────────────────────────────────────────────────────────────────────

-- a touchpad's state (`tpFd`: its fd): units per mm (0: unknown), pixels per mm, where the finger
-- was at the last report (-1: no reference yet) and is now, whether it touches, how many fingers
-- (most since the touch began), when the touch began, how far it went (units), whether the pad was
-- pressed (no tap then), and the motion left over below a pixel
data Pad = Pad { tpFd :: Int, tpRes :: Int, tpSpeed :: Int, tpLx :: Int, tpLy :: Int, tpCx :: Int,
                 tpCy :: Int, tpDown :: Bool, tpFing :: Int, tpMax :: Int, tpT0 :: Int,
                 tpTravel :: Int, tpClick :: Bool, tpRx :: Int, tpRy :: Int }

-- the units per mm of device `fd`'s ABS_X (EVIOCGABS: struct input_absinfo, the resolution at
-- byte 20, else the range taken as 100 mm); 0 when it has no such axis
absRes :: Int -> Int
absRes fd = do
  let m = fdMap (fdMemfd 24) 24
  let r = if mapLen m >= 24 then ioctlC fd 2149074240 (mapAddr m) else -1
  let lo = s32 (mapReadU32 m 4)
  let hi = s32 (mapReadU32 m 8)
  let res = s32 (mapReadU32 m 20)
  _ <- mapUnmap m
  if r /= 0 then 0 else if res > 0 then res else if hi > lo then max 1 ((hi - lo) / 100) else 0

newPad :: Int -> Pad
newPad fd = Pad fd (absRes fd) (fromMaybe 8 (readInt (getEnv "AXWL_TOUCHPAD_SPEED"))) (-1) (-1) 0 0
                False 1 1 0 0 False 0 0

-- no touchpad (before a device's own is known)
noPad :: Pad
noPad = Pad (-1) 0 8 (-1) (-1) 0 0 False 1 1 0 0 False 0 0

-- the state of device `fd` among `pads` (a new one the first time)
padOf :: Int -> List Pad -> Pad
padOf fd pads = case pads of
  Nil -> newPad fd
  Cons p rest -> if tpFd p == fd then p else padOf fd rest

-- `p` in place of the state of its device
padSet :: Pad -> List Pad -> List Pad
padSet p pads = Cons p (filter (\q -> tpFd q /= tpFd p) pads)

-- units per mm, 10 when the pad does not say
resOf :: Pad -> Int
resOf p = if tpRes p > 0 then tpRes p else 10

absV :: Int -> Int
absV v = if v < 0 then 0 - v else v

-- the finger's motion since the last report: pixels for the pointer (accelerated, what is left
-- below a pixel kept), or a scroll with two fingers
padFrame :: InSt -> Pad -> InOut
padFrame s p =
  if not (tpDown p) then InOut Nil s
  else if tpLx p < 0 then InOut Nil (s { ipad = p { tpLx = tpCx p, tpLy = tpCy p } })
  else do
    let dx = tpCx p - tpLx p
    let dy = tpCy p - tpLy p
    let res = resOf p
    let p2 = p { tpLx = tpCx p, tpLy = tpCy p, tpTravel = tpTravel p + absV dx + absV dy }
    if tpFing p >= 2 then do
      let ax = if dx /= 0 then [Do (Axis 1 (dx * tpSpeed p * 256 / res))] else Nil
      let ay = if dy /= 0 then [Do (Axis 0 (dy * tpSpeed p * 256 / res))] else Nil
      InOut (ay ++ ax) (s { ipad = p2 })
    else do
      let f = 256 + min (absV (dx + dy) * 128 / res) 512
      let den = 256 * res
      let nx = dx * tpSpeed p * f + tpRx p
      let ny = dy * tpSpeed p * f + tpRy p
      let mx = nx / den
      let my = ny / den
      InOut Nil (s { ipad = p2 { tpRx = nx - mx * den, tpRy = ny - my * den },
                     idx = idx s + mx, idy = idy s + my })

-- a touchpad key: the finger touching or lifted (a short touch that hardly moved is a tap), or
-- how many fingers are down
padKey :: InSt -> Pad -> Int -> Int -> Int -> InOut
padKey s p code v ms =
  if code == 330 then
    if v == 1 then
      InOut Nil (s { ipad = p { tpDown = True, tpT0 = ms, tpTravel = 0, tpClick = False, tpLx = -1,
                                tpMax = tpFing p } })
    else do
      let tap = ms - tpT0 p < 200 && tpTravel p < 3 * resOf p && not (tpClick p) && tpDown p
      let b = if tpMax p >= 3 then 274 else if tpMax p == 2 then 273 else 272
      InOut (if tap then [Do (Button b 1), Do (Button b 0)] else Nil)
            (s { ipad = p { tpDown = False, tpLx = -1 } })
  else do
    let n = if code == 325 then 1 else if code == 333 then 2 else if code == 334 then 3
            else if code == 335 then 4 else 0
    if v == 1 && n > 0 then
      InOut Nil (s { ipad = p { tpFing = n, tpMax = max (tpMax p) n, tpLx = -1 } })
    else InOut Nil s


-- the modifier bit of a key (Shift 1, Ctrl 4, Alt 8, Super 64; 0 for other keys)
modBit :: Int -> Int
modBit code =
  if code == 42 || code == 54 then 1
  else if code == 29 || code == 97 then 4
  else if code == 56 || code == 100 then 8
  else if code == 125 || code == 126 then 64
  else 0

-- the session a function key asks for with Ctrl+Alt (F1 … F10 are 59 … 68, F11 87, F12 88; 0: none)
fnSession :: Int -> Int
fnSession code =
  if code >= 59 && code <= 68 then code - 58
  else if code == 87 then 11
  else if code == 88 then 12
  else 0

-- where the reading is: the pointer, the modifiers held, the motion not yet reported (the screen
-- is `w` x `h`), the device's touchpad state, and the keymap's state (Xkb.axi; 0: the US table)
data InSt = InSt { ipx :: Int, ipy :: Int, imods :: Int, idx :: Int, idy :: Int, iw :: Int, ih :: Int,
                   ipad :: Pad, ixkb :: Int }

clampTo :: Int -> Int -> Int
clampTo hi v = if v < 0 then 0 else if v > hi then hi else v

-- what the events ask, in order, and where the reading ends
data InOut = InOut { iacts :: List InAct, ist :: InSt }

evdevActs :: InSt -> List Ev -> InOut
evdevActs s evs = case evs of
  Nil -> flush s Nil
  Cons e rest -> case e of
    Ev t code v ms ->
      if t == 0 && code == 0 then case padFrame s (ipad s) of
        InOut pa s1 -> case flush s1 Nil of
          InOut a s2 -> prefix (pa ++ a) (evdevActs s2 rest)
      else if t == 3 then
        if code == 0 then evdevActs (s { ipad = (ipad s) { tpCx = v } }) rest
        else if code == 1 then evdevActs (s { ipad = (ipad s) { tpCy = v } }) rest
        else evdevActs s rest
      else if t == 2 then
        if code == 0 then evdevActs (s { idx = idx s + v }) rest
        else if code == 1 then evdevActs (s { idy = idy s + v }) rest
        else if code == 8 then prefix [Do (Axis 0 (0 - v * 2560))] (evdevActs s rest)
        else if code == 6 then prefix [Do (Axis 1 (v * 2560))] (evdevActs s rest)
        else evdevActs s rest
      else if t == 1 && v /= 2 then
        if code >= 320 && code <= 335 then case padKey s (ipad s) code v ms of
          InOut a s2 -> prefix a (evdevActs s2 rest)
        else if code >= 272 && code <= 279 then padButton s (ipad s) code v rest
        else keyActs s code v rest
      else evdevActs s rest

-- a button (a clickpad pressed with two fingers down: the right button; no tap then)
padButton :: InSt -> Pad -> Int -> Int -> List Ev -> InOut
padButton s p code v rest =
  if tpDown p then
    prefix [Do (Button (if code == 272 && tpFing p >= 2 then 273 else code) v)]
           (evdevActs (s { ipad = p { tpClick = True } }) rest)
  else prefix [Do (Button code v)] (evdevActs s rest)

-- a key pressed (v 1) or released (0): through the keymap's state when there is one
keyActs :: InSt -> Int -> Int -> List Ev -> InOut
keyActs s code v rest = if ixkb s /= 0 then xkbActs s code v rest else usActs s code v rest

-- (Ctrl+Alt+F1…F12 and Ctrl+Alt+Backspace are axwl's, with Control and Mod1 held, as the keymap
-- says: they never reach the keymap's state nor a client)
xkbActs :: InSt -> Int -> Int -> List Ev -> InOut
xkbActs s code v rest = do
  let st = ixkb s
  let held = xkbSerializeMods st 1 .&. 12 == 12
  if held && v == 1 && fnSession code /= 0 then
    prefix [Session (fnSession code)] (evdevActs s rest)
  else if held && v == 1 && code == 14 then prefix [Quit] (evdevActs s rest)
  else if held && (fnSession code /= 0 || code == 14) then evdevActs s rest
  else do
    let before = xkbNow st
    let after = xkbKey st code v
    let mods = if after == before then Nil
               else [Do (Mods (argAt 0 after) (argAt 1 after) (argAt 2 after) (argAt 3 after))]
    prefix (Cons (Do (Key code v)) mods) (evdevActs (s { imods = argAt 0 after }) rest)

-- the modifiers by the US table (no keymap state)
usActs :: InSt -> Int -> Int -> List Ev -> InOut
usActs s code v rest = do
  let bit = modBit code
  let held = imods s .&. 12 == 12
  if bit /= 0 then do
    let m = if v == 1 then imods s .|. bit else imods s .&. (255 - bit)
    prefix [Do (Key code v), Do (Mods m 0 0 0)] (evdevActs (s { imods = m }) rest)
  else if held && v == 1 && fnSession code /= 0 then
    prefix [Session (fnSession code)] (evdevActs s rest)
  else if held && v == 1 && code == 14 then prefix [Quit] (evdevActs s rest)
  else if held && (fnSession code /= 0 || code == 14) then evdevActs s rest
  else prefix [Do (Key code v)] (evdevActs s rest)

-- the motion gathered reported as a move to the new place on the screen
flush :: InSt -> List InAct -> InOut
flush s acc =
  if idx s == 0 && idy s == 0 then InOut acc s
  else do
    let x = clampTo (iw s - 1) (ipx s + idx s)
    let y = clampTo (ih s - 1) (ipy s + idy s)
    InOut (acc ++ [Do (Move x y)]) (s { ipx = x, ipy = y, idx = 0, idy = 0 })

prefix :: List InAct -> InOut -> InOut
prefix a o = case o of
  InOut b s -> InOut (a ++ b) s
