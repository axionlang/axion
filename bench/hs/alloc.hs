{-# LANGUAGE BangPatterns #-}
-- 40M short-lived 16-byte cells; GHC's nursery plays the role of Axion's arena.
import Data.IORef

allocN :: IORef [Int] -> Int -> IO Int
allocN sink = go 0
  where
    go !s 0 = return s
    go !s n = do
      writeIORef sink [n, n]   -- a fresh heap cell the optimizer cannot remove
      go (s + 1) (n - 1)

main :: IO ()
main = do
  sink <- newIORef []
  let loop !acc 0 = return acc
      loop !acc k = do s <- allocN sink 20000; loop (acc + s) (k - 1 :: Int)
  loop 0 2000 >>= print
