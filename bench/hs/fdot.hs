{-# LANGUAGE BangPatterns #-}
import Data.Array.Unboxed

dot :: UArray Int Double -> UArray Int Double -> Int -> Double
dot x y n = go 0 0
  where
    go !s i | i >= n = s
            | otherwise = go (s + x ! i * y ! i) (i + 1)

main :: IO ()
main = do
  let n = 4096
      x = listArray (0, n - 1) [fromIntegral (i `mod` 7) | i <- [0 .. n - 1]] :: UArray Int Double
      y = listArray (0, n - 1) [fromIntegral (i `mod` 5) | i <- [0 .. n - 1]] :: UArray Int Double
      rep !acc 0 = acc
      rep !acc k = rep (acc + dot x y n) (k - 1 :: Int)
  print (truncate (rep 0 20000) :: Int)
