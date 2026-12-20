-- axwl Cursor — the pointer's pictures, pure: the shapes a client names (wp_cursor_shape_v1) drawn
-- by axwl itself, a few pictures standing for them all. A picture is rows of `X` (black), `.`
-- (white) and spaces (clear), its hotspot the pixel that is the pointer's point. The arrow is
-- drawn whole; the others are written in black only and given a white edge (`outlined`, a pixel
-- wider each way: their hotspots count it).
{-# PURE module #-}

-- the picture a shape is drawn with (wp_cursor_shape_device_v1.shape): 0 none (the cursor hidden:
-- wl_pointer.set_cursor with no surface), 1 the arrow (default, and any shape not below), 2 text
-- (text, vertical text), 3 the hand (pointer), 4 the cross (cell, crosshair), 5 four arrows
-- (move, grab, grabbing, all scroll), 6 left-right (e, w, ew, col resize), 7 up-down (n, s, ns,
-- row resize), 8 the NE-SW diagonal (ne, sw, nesw), 9 the NW-SE diagonal (nw, se, nwse), 10 the
-- hourglass (progress, wait), 11 forbidden (no drop, not allowed)
shapeClass :: Int -> Int
shapeClass s =
  if s == 0 then 0
  else if s == 9 || s == 10 then 2
  else if s == 4 then 3
  else if s == 7 || s == 8 then 4
  else if s == 13 || s == 16 || s == 17 || s == 32 then 5
  else if s == 18 || s == 25 || s == 26 || s == 30 then 6
  else if s == 19 || s == 22 || s == 27 || s == 31 then 7
  else if s == 20 || s == 24 || s == 28 then 8
  else if s == 21 || s == 23 || s == 29 then 9
  else if s == 5 || s == 6 then 10
  else if s == 14 || s == 15 then 11
  else 1

-- the pictures there are (1 …)
cursorClasses :: Int
cursorClasses = 11

-- a picture's name (for the log)
className :: Int -> String
className c = case c of
  0 -> "hidden"
  1 -> "arrow"
  2 -> "text"
  3 -> "hand"
  4 -> "cross"
  5 -> "move"
  6 -> "left-right"
  7 -> "up-down"
  8 -> "ne-sw"
  9 -> "nw-se"
  10 -> "wait"
  11 -> "forbidden"
  _ -> "arrow"

-- the arrow, drawn whole (hotspot its tip)
arrowRows :: List String
arrowRows = ["X", "XX", "X.X", "X..X", "X...X", "X....X", "X.....X", "X......X", "X.......X",
             "X........X", "X.....XXXXX", "X..X..X", "X.X X..X", "XX  X..X", "X    X..X", "     X..X",
             "      XX"]

-- picture `c`'s rows
cursorRows :: Int -> List String
cursorRows c = if c <= 1 || c > cursorClasses then arrowRows else outlined (glyph c)

-- where picture `c`'s point is in it (x, y)
cursorHotX :: Int -> Int
cursorHotX c = if c <= 1 || c > cursorClasses then 0 else 1 + nth 0 (glyphHot c)

cursorHotY :: Int -> Int
cursorHotY c = if c <= 1 || c > cursorClasses then 0 else 1 + nth 1 (glyphHot c)

nth :: Int -> List Int -> Int
nth k xs = case drop k xs of
  Cons x _ -> x
  Nil -> 0

-- the black part of picture `c` and its point, before the edge
glyphHot :: Int -> List Int
glyphHot c = case c of
  2 -> [3, 8]
  3 -> [4, 0]
  4 -> [7, 7]
  5 -> [8, 8]
  6 -> [8, 2]
  7 -> [2, 8]
  8 -> [6, 6]
  9 -> [6, 6]
  10 -> [5, 7]
  _ -> [7, 7]

glyph :: Int -> List String
glyph c = case c of
  2 -> ["XXX XXX", "   X   ", "   X   ", "   X   ", "   X   ", "   X   ", "   X   ", "   X   ",
        "   X   ", "   X   ", "   X   ", "   X   ", "   X   ", "   X   ", "   X   ", "   X   ",
        "XXX XXX"]
  3 -> ["   XX     ", "   XX     ", "   XX     ", "   XX     ", "   XXXXXXX", "XX XXXXXXX",
        "XXXXXXXXXX", " XXXXXXXXX", "  XXXXXXXX", "  XXXXXXXX", "   XXXXXX ", "   XXXXXX "]
  4 -> ["       X       ", "       X       ", "       X       ", "       X       ",
        "       X       ", "       X       ", "               ", "XXXXXX   XXXXXX",
        "               ", "       X       ", "       X       ", "       X       ",
        "       X       ", "       X       ", "       X       "]
  5 -> ["        X        ", "       XXX       ", "      XXXXX      ", "        X        ",
        "        X        ", "        X        ", "  X     X     X  ", " XX     X     XX ",
        "XXXXXXXXXXXXXXXXX", " XX     X     XX ", "  X     X     X  ", "        X        ",
        "        X        ", "        X        ", "      XXXXX      ", "       XXX       ",
        "        X        "]
  6 -> ["  X           X  ", " XX           XX ", "XXXXXXXXXXXXXXXXX", " XX           XX ",
        "  X           X  "]
  7 -> ["  X  ", " XXX ", "XXXXX", "  X  ", "  X  ", "  X  ", "  X  ", "  X  ", "  X  ", "  X  ",
        "  X  ", "  X  ", "  X  ", "  X  ", "XXXXX", " XXX ", "  X  "]
  8 -> ["        XXXXX", "         XXXX", "          XXX", "         X XX", "        X   X",
        "       X     ", "      X      ", "     X       ", "X   X        ", "XX X         ",
        "XXX          ", "XXXX         ", "XXXXX        "]
  9 -> ["XXXXX        ", "XXXX         ", "XXX          ", "XX X         ", "X   X        ",
        "     X       ", "      X      ", "       X     ", "        X   X", "         X XX",
        "          XXX", "         XXXX", "        XXXXX"]
  10 -> ["XXXXXXXXXXX", " X       X ", " X       X ", "  X     X  ", "   XXXXX   ", "    XXX    ",
         "     X     ", "     X     ", "    X X    ", "   X   X   ", "  X  X  X  ", " X  XXX  X ",
         " X XXXXX X ", "XXXXXXXXXXX"]
  _ -> ["     XXXXX     ", "   XXXXXXXXX   ", "  XXXX    XXX  ", " XXXXX     XXX ",
        " XX XXX     XX ", "XX   XXX     XX", "XX    XXX    XX", "XX     XXX   XX",
        "XX      XXX  XX", "XX       XXX XX", " XX       XXXX ", " XXX       XXX ",
        "  XXX    XXXX  ", "   XXXXXXXXX   ", "     XXXXX     "]

-- whether the pixel at (x, y) of `rows` is black
ink :: List String -> Int -> Int -> Bool
ink rows x y =
  if x < 0 || y < 0 then False
  else case drop y rows of
    Cons r _ -> x < strLen r && charAt x r == 'X'
    Nil -> False

-- the pixel at (x, y): black, white next to black, else clear
edged :: List String -> Int -> Int -> String
edged rows x y =
  if ink rows x y then "X"
  else if ink rows (x - 1) (y - 1) || ink rows x (y - 1) || ink rows (x + 1) (y - 1)
          || ink rows (x - 1) y || ink rows (x + 1) y
          || ink rows (x - 1) (y + 1) || ink rows x (y + 1) || ink rows (x + 1) (y + 1) then "."
  else " "

-- `rows` with a white edge, a pixel wider each way
outlined :: List String -> List String
outlined rows = do
  let w = foldl (\m r -> max m (strLen r)) 0 rows
  let h = length rows
  map (\y -> strConcat (map (\x -> edged rows (x - 1) (y - 1)) (range 0 (w + 1)))) (range 0 (h + 1))
