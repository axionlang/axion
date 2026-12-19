-- axwl DrmShow — Drm.axi on its own: the card named shows a test picture (four coloured
-- quarters) for a moment, and the mode, framebuffer and CRTC are printed. With two framebuffers
-- the picture is drawn into the second and flipped to, and the card's word that the flip happened
-- is waited for ("flipped"); then a vertical blank event is asked for and waited for ("vblank").
--
--   DrmShow /dev/dri/cardN [MS]
import Drm

main :: IO ()
main = do
  let d = drmOpen (getArg 0)
  if derr d /= "" then do
    _ <- ePutStrLn ("DrmShow: " ++ derr d)
    _ <- drmClose d
    exitWith 1
  else case d of
    DrmOut card m w h pitch fb fb2 crtc conn pipe e -> do
      let half = w / 2
      let fd = fdNum card
      _ <- quarters m (if fb2 > 0 then w * h else 0) w h half 0
      _ <- putStrLn ("mode " ++ showInt w ++ "x" ++ showInt h ++ " fb " ++ showInt fb ++ " crtc "
                     ++ showInt crtc ++ " connector " ++ showInt conn
                     ++ (if fb2 > 0 then " (two buffers)" else " (one buffer)"))
      _ <- if fb2 > 0 then do
             let r = drmFlip fd crtc fb2
             putStrLn (if r /= 0 then "flip refused (" ++ showInt r ++ ")"
                       else if waitEvent card 1000 then "flipped" else "no flip event")
           else do
             _ <- drmDirty fd fb
             putStr ""
      let v = drmVblank fd pipe
      _ <- putStrLn (if v /= 0 then "vblank refused (" ++ showInt v ++ ")"
                     else if waitEvent card 1000 then "vblank" else "no vblank event")
      _ <- netPoll Nil (fromMaybe 500 (readInt (getArg 1)))
      _ <- drmClose (DrmOut card m w h pitch fb fb2 crtc conn pipe e)
      putStrLn "closed"

-- whether the card sends a vertical blank or flip event within `ms`
waitEvent :: Fd -> Int -> Bool
waitEvent card ms =
  if length (netPoll [fdNum card] ms) == 0 then False
  else do
    let b = fdRead card 1024
    length (drmEvents b 0 (bufLen b)) > 0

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
