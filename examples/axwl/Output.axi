-- axwl Output — the screens of a card, as axwl lays them out: side by side from the left, in the
-- card's connector order, on one canvas as wide as all of them and as tall as the tallest. axwl
-- composes the canvas; each screen shows its own rectangle of it (Drm.axi). Pure.
{-# PURE module #-}

-- a screen: its CRTC, connector and CRTC index (for vertical blank events), where it starts on the
-- canvas (`ox`), its size, and its framebuffers (the canvas's top half and bottom half; the second
-- 0 when there is one buffer)
data Output = Output { ocrtc :: Int, oconn :: Int, opipe :: Int, ox :: Int, ow :: Int, oh :: Int,
                       ofb :: Int, ofb2 :: Int }

-- the screen under canvas column `x` (Nothing: past the right edge)
outAt :: Int -> List Output -> Maybe Output
outAt x os = find (\o -> x >= ox o && x < ox o + ow o) os

-- the lowest row the pointer may take at column `x`: the bottom of the screen there (a shorter
-- screen beside a taller one leaves canvas no screen shows)
bottomAt :: Int -> List Output -> Int
bottomAt x os = case outAt x os of
  Just o -> oh o - 1
  Nothing -> 0

-- the canvas's width and height
canvasW :: List Output -> Int
canvasW os = sum (map ow os)

canvasH :: List Output -> Int
canvasH os = foldl (\m o -> max m (oh o)) 0 os

-- a description: "1920x1080 at 0, 2560x1440 at 1920"
describeOutputs :: List Output -> String
describeOutputs os =
  strJoin ", " (map (\o -> showInt (ow o) ++ "x" ++ showInt (oh o) ++ " at " ++ showInt (ox o)) os)
