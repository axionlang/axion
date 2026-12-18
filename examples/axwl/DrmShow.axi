-- axwl DrmShow — Drm.axi on its own: the card named shows a test picture (four coloured
-- quarters) for a moment, and the mode, framebuffer and CRTC are printed.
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
    DrmOut card m w h pitch fb crtc conn e -> do
      let half = w / 2
      _ <- quarters m w h half 0
      _ <- putStrLn ("mode " ++ showInt w ++ "x" ++ showInt h ++ " fb " ++ showInt fb ++ " crtc "
                     ++ showInt crtc ++ " connector " ++ showInt conn)
      _ <- drmDirty (fdNum card) fb
      _ <- netPoll Nil (fromMaybe 500 (readInt (getArg 1)))
      _ <- drmClose (DrmOut card m w h pitch fb crtc conn e)
      putStrLn "closed"

-- rows `y`.. painted: red | green above the middle, blue | white below
quarters :: Mapping -> Int -> Int -> Int -> Int -> Int
quarters m w h half y =
  if y >= h then 0
  else do
    let top = y < h / 2
    _ <- mapFill32 m (4 * w * y) half (if top then 16711680 else 255)
    _ <- mapFill32 m (4 * (w * y + half)) (w - half) (if top then 65280 else 16777215)
    quarters m w h half (y + 1)
