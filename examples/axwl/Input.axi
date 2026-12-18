-- axwl Input — input as events, pure. Text becomes key presses on a US layout (evdev key codes,
-- shift held for capitals and symbols), and an input script (AXWL_INPUT) becomes steps the server
-- plays one at a time, each when its clients have gone quiet:
--
--   type TEXT      the keys that type TEXT (printable ASCII)
--   key NAME       press and release a key: enter, tab, esc, backspace, space, up, down, left,
--                  right, or an evdev code
--   move X Y       the pointer to (X, Y) on the focused window
--   click [right | middle]    press and release a button (left by default)
--   down [right | middle], up [right | middle]    press, release a button (a drag between them)
--   press MOD, release MOD    hold a modifier key down, let it go: alt, super, shift or ctrl
--                  (the modifiers are then that one alone, then none)
--   wait [N]       nothing, for one quiet moment (or N of them)
--
-- One step a line: "type echo hi\nkey enter\nmove 10 10\nclick".
{-# PURE module #-}

import Wire
import Proto

-- one input event: a key pressed (1) or released (0), the modifiers now (xkb masks depressed,
-- latched, locked, and the layout group), the pointer moved or gone, a button pressed or released,
-- a scroll (axis 0 vertical, 1 horizontal; a 24.8 fixed-point amount)
data Act = Key Int Int | Mods Int Int Int Int | Move Int Int | Leave | Button Int Int | Axis Int Int

-- ─── keys ────────────────────────────────────────────────────────────────────────────────────────
-- the US layout, unshifted and shifted, as the evdev codes from 2 (1 … =), 16 (q … ]), 30 (a … `)
-- and 43 (\ … /)
row1 :: String
row1 = "1234567890-="
row1s :: String
row1s = "!@#$%^&*()_+"
row2 :: String
row2 = "qwertyuiop[]"
row2s :: String
row2s = "QWERTYUIOP{}"
row3 :: String
row3 = "asdfghjkl;'`"
row3s :: String
row3s = "ASDFGHJKL:\"~"
row4 :: String
row4 = "\\zxcvbnm,./"
row4s :: String
row4s = "|ZXCVBNM<>?"

-- the key for character `c` in a row starting at code `base` (-1 when it is not in the row)
inRow :: Int -> String -> Int -> Int
inRow c row base = let i = strIndex c row in if i < 0 then -1 else base + i

-- (evdev code, shift held) for character `c`; code 0 when the layout has no key for it
charKey :: Int -> (Int, Bool)
charKey c =
  case c of
    32 -> (57, False)
    10 -> (28, False)
    9 -> (15, False)
    _ -> firstKey [(inRow c row1 2, False), (inRow c row1s 2, True), (inRow c row2 16, False),
                   (inRow c row2s 16, True), (inRow c row3 30, False), (inRow c row3s 30, True),
                   (inRow c row4 43, False), (inRow c row4s 43, True)]

firstKey :: List (Int, Bool) -> (Int, Bool)
firstKey ks = case ks of
  Nil -> (0, False)
  Cons k rest -> if fst k >= 0 then k else firstKey rest

shiftKey :: Int
shiftKey = 42

-- the events that type character `c`
typeChar :: Int -> List Act
typeChar c = case charKey c of
  (k, shift) ->
    if k == 0 then Nil
    else if shift then [Key shiftKey 1, Mods 1 0 0 0, Key k 1, Key k 0, Key shiftKey 0, Mods 0 0 0 0]
    else [Key k 1, Key k 0]

typeText :: String -> List Act
typeText t = concatMap typeChar (map (\i -> charAt i t) (range 0 (strLen t - 1)))

-- the evdev code of a key name (0: unknown)
keyCode :: String -> Int
keyCode n = case n of
  "enter" -> 28
  "tab" -> 15
  "esc" -> 1
  "backspace" -> 14
  "space" -> 57
  "up" -> 103
  "down" -> 108
  "left" -> 105
  "right" -> 106
  _ -> fromMaybe 0 (readInt n)

-- ─── scripts ─────────────────────────────────────────────────────────────────────────────────────
-- the events of one step
step :: String -> List Act
step s =
  let t = trim s in
  if hasPrefix "type " t then typeText (substr 5 (strLen t - 5) t)
  else
    let ws = words t in
    let num = \k -> fromMaybe 0 (readInt (fromMaybe "" (head (drop k ws)))) in
    let arg = fromMaybe "" (head (drop 1 ws)) in
    case fromMaybe "" (head ws) of
      "key" -> let k = keyCode arg in if k == 0 then Nil else [Key k 1, Key k 0]
      "move" -> [Move (num 1) (num 2)]
      "click" -> [Button (buttonCode arg) 1, Button (buttonCode arg) 0]
      "down" -> [Button (buttonCode arg) 1]
      "up" -> [Button (buttonCode arg) 0]
      "press" -> let k = modKey arg in if k == 0 then Nil else [Key k 1, Mods (modMask arg) 0 0 0]
      "release" -> let k = modKey arg in if k == 0 then Nil else [Key k 0, Mods 0 0 0 0]
      _ -> Nil

-- a button's evdev code: right, middle, else left
buttonCode :: String -> Int
buttonCode n = if n == "right" then 273 else if n == "middle" then 274 else 272

-- a modifier key's evdev code (0: not one) and its xkb mask in the US keymap
modKey :: String -> Int
modKey n = case n of
  "alt" -> 56
  "super" -> 125
  "shift" -> 42
  "ctrl" -> 29
  _ -> 0

modMask :: String -> Int
modMask n = case n of
  "alt" -> 8
  "super" -> 64
  "shift" -> 1
  "ctrl" -> 4
  _ -> 0

-- a script as its steps (a `wait` or an unknown step is an empty one)
script :: String -> List (List Act)
script s = concatMap steps (filter (\l -> trim l /= "") (lines s))

-- a line as its steps: `wait N` is N empty ones
steps :: String -> List (List Act)
steps l = case words l of
  Cons w (Cons n Nil) ->
    if w == "wait" then map (\i -> Nil) (range 1 (fromMaybe 1 (readInt n))) else [step l]
  _ -> [step l]

-- ─── events ──────────────────────────────────────────────────────────────────────────────────────
-- event `a` given to a client: keys and modifiers to its focused surface, the pointer to its
-- focused surface
act :: St -> Act -> Out
act s a = case a of
  Key k st -> keyEvent s k st
  Mods d l k g -> modifiersEvent s d l k g
  Move x y -> let f = focus s in pointerAt s f x y
  Leave -> pointerAt s 0 0 0
  Button b st -> pointerButton s b st
  Axis ax v -> pointerAxis s ax v

-- the events of a list of acts, in order
acts :: St -> List Act -> Out
acts s xs = case xs of
  Nil -> quiet s
  Cons a rest -> case act s a of
    Out s2 ev _ -> case acts s2 rest of
      Out s3 ev2 _ -> Out s3 (ev ++ ev2) Nil
