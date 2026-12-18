-- axwl Evdev — keyboards and mice read straight from the kernel (evdev), for axwl on a screen of
-- its own: the bytes read from /dev/input/eventN are `struct input_event`s (24 bytes: a timeval,
-- then u16 type, u16 code, s32 value), turned here into axwl's input (`Act`, as the host's would
-- be). The keyboard's modifiers are worked out from its keys, the pointer moved by the mouse's
-- relative motion and kept on the screen.
--
-- A few key chords are axwl's own and reach no client: Ctrl+Alt+F1 … F12 asks for that session
-- (a VT switch, through the seat), Ctrl+Alt+Backspace stops axwl.
import Input

-- an input event: type, code, value
data Ev = Ev Int Int Int

-- what input asks of axwl: input for the clients, session `n`, or to stop
data InAct = Do Act | Session Int | Quit

-- the events in the `n` bytes of `b` from byte `i` on (whole ones only)
evdevEvents :: Buffer U8 -> Int -> Int -> List Ev
evdevEvents b i n =
  if i + 24 > n then Nil
  else do
    let v = peekU32 b (i + 20)
    Cons (Ev (peekU16 b (i + 16)) (peekU16 b (i + 18)) (if v >= 2147483648 then v - 4294967296 else v))
         (evdevEvents b (i + 24) n)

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
-- is `w` x `h`)
data InSt = InSt { ipx :: Int, ipy :: Int, imods :: Int, idx :: Int, idy :: Int, iw :: Int, ih :: Int }

clampTo :: Int -> Int -> Int
clampTo hi v = if v < 0 then 0 else if v > hi then hi else v

-- what the events ask, in order, and where the reading ends
data InOut = InOut { iacts :: List InAct, ist :: InSt }

evdevActs :: InSt -> List Ev -> InOut
evdevActs s evs = case evs of
  Nil -> flush s Nil
  Cons e rest -> case e of
    Ev t code v ->
      if t == 0 && code == 0 then case flush s Nil of
        InOut a s2 -> prefix a (evdevActs s2 rest)
      else if t == 2 then
        if code == 0 then evdevActs (s { idx = idx s + v }) rest
        else if code == 1 then evdevActs (s { idy = idy s + v }) rest
        else if code == 8 then prefix [Do (Axis 0 (0 - v * 2560))] (evdevActs s rest)
        else if code == 6 then prefix [Do (Axis 1 (v * 2560))] (evdevActs s rest)
        else evdevActs s rest
      else if t == 1 && v /= 2 then
        if code >= 272 && code <= 279 then prefix [Do (Button code v)] (evdevActs s rest)
        else keyActs s code v rest
      else evdevActs s rest

-- a key pressed (v 1) or released (0)
keyActs :: InSt -> Int -> Int -> List Ev -> InOut
keyActs s code v rest = do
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
