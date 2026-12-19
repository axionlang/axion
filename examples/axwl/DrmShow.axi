-- axwl DrmShow — Drm.axi on its own: the card named shows a test picture (four coloured
-- quarters of the canvas, across its screens) for a moment, and the canvas and the screens on it
-- are printed. With two framebuffers the picture is drawn into the second half and every screen
-- flipped to it, and the card's word that each flip happened is waited for ("flipped"); then a
-- vertical blank event is asked for and waited for ("vblank").
--
--   DrmShow /dev/dri/cardN [MS]
import Drm
import Output

main :: IO ()
main = do
  let d = drmOpen (getArg 0)
  if derr d /= "" then do
    _ <- ePutStrLn ("DrmShow: " ++ derr d)
    _ <- drmClose d
    exitWith 1
  else case d of
    DrmOut card m w h pitch os e -> do
      let half = w / 2
      let fd = fdNum card
      let two = all (\o -> ofb2 o > 0) os
      _ <- quarters m (if two then w * h else 0) w h half 0
      _ <- putStrLn ("canvas " ++ showInt w ++ "x" ++ showInt h ++ ": " ++ describeOutputs os
                     ++ (if two then " (two buffers)" else " (one buffer)"))
      _ <- if two then do
             let fl = drmFlipAll fd os 1
             putStrLn (if fasked fl == 0 then "flip refused (" ++ showInt (ferr fl) ++ ")"
                       else if waitEvents card (fasked fl) 1000 then "flipped" else "no flip event")
           else do
             _ <- sum (map (\o -> drmDirty fd (ofb o)) os)
             putStr ""
      let v = drmVblank fd (maybe 0 opipe (head os))
      _ <- putStrLn (if v /= 0 then "vblank refused (" ++ showInt v ++ ")"
                     else if waitEvents card 1 1000 then "vblank" else "no vblank event")
      _ <- netPoll Nil (fromMaybe 500 (readInt (getArg 1)))
      _ <- drmClose (DrmOut card m w h pitch os e)
      putStrLn "closed"

-- whether the card sends `n` vertical blank or flip events, each within `ms`
waitEvents :: Fd -> Int -> Int -> Bool
waitEvents card n ms =
  if n <= 0 then True
  else if length (netPoll [fdNum card] ms) == 0 then False
  else do
    let b = fdRead card 1024
    waitEvents card (n - length (drmEvents b 0 (bufLen b))) ms

-- rows `y`.. painted: red | green above the middle, blue | white below
-- (`base`: the first pixel of the framebuffer drawn into)
quarters :: Mapping -> Int -> Int -> Int -> Int -> Int -> Int
quarters m base w h half y =
  if y >= h then 0
  else do
    let top = y < h / 2
    _ <- mapFill32 m (4 * (base + w * y)) half (if top then 16711680 else 255)
    _ <- mapFill32 m (4 * (base + w * y + half)) (w - half) (if top then 65280 else 16777215)
    quarters m base w h half (y + 1)
