{-# LANGUAGE BangPatterns #-}
import Data.Array.Unboxed
import Data.Word

sumBuf :: UArray Int Word8 -> Int
sumBuf b = go 0 0
  where
    (_, hi) = bounds b
    go !s i | i > hi = s
            | otherwise = go (s + fromIntegral (b ! i)) (i + 1)

main :: IO ()
main = do
  let n = 40000
      b = listArray (0, n - 1) [fromIntegral (i `mod` 256) | i <- [0 .. n - 1]] :: UArray Int Word8
      rep !acc 0 = acc
      rep !acc k = rep (acc + sumBuf b) (k - 1 :: Int)
  print (rep 0 5000)
