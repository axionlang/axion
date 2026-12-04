{-# LANGUAGE BangPatterns #-}
-- Dense Gaussian elimination with partial pivoting over an unboxed mutable array (ST),
-- the Haskell tier for bench/gauss.axi: same matrix, same solutions, same checksum.
import Control.Monad
import Control.Monad.ST
import Data.Array.ST
import Data.Array.Base (unsafeRead, unsafeWrite)

aEntry :: Int -> Int -> Int -> Double
aEntry n i j = if i == j then fromIntegral (4 * n) else fromIntegral (((i * 7 + j * 13) `rem` 3) + 1)

xTrue :: Int -> Int -> Double
xTrue iter j = fromIntegral (((iter + j) `rem` 7) + 1)

solveOne :: Int -> Int -> Int
solveOne n iter = runST $ do
  let w = n + 1
  m <- newArray (0, n * w - 1) 0 :: ST s (STUArray s Int Double)
  x <- newArray (0, n - 1) 0 :: ST s (STUArray s Int Double)
  forM_ [0 .. n - 1] $ \i -> do
    forM_ [0 .. n - 1] $ \j -> unsafeWrite m (i * w + j) (aEntry n i j)
    let b = sum [aEntry n i j * xTrue iter j | j <- [0 .. n - 1]]
    unsafeWrite m (i * w + n) b
  forM_ [0 .. n - 1] $ \k -> do
    let pick !p i | i >= n = return p
                  | otherwise = do
                      a <- unsafeRead m (i * w + k)
                      b <- unsafeRead m (p * w + k)
                      pick (if abs a > abs b then i else p) (i + 1)
    p <- pick k k
    forM_ [0 .. n] $ \j -> do
      t <- unsafeRead m (k * w + j)
      u <- unsafeRead m (p * w + j)
      unsafeWrite m (k * w + j) u
      unsafeWrite m (p * w + j) t
    forM_ [k + 1 .. n - 1] $ \i -> do
      mik <- unsafeRead m (i * w + k)
      mkk <- unsafeRead m (k * w + k)
      let factor = mik / mkk
      forM_ [k .. n] $ \j -> do
        mij <- unsafeRead m (i * w + j)
        mkj <- unsafeRead m (k * w + j)
        unsafeWrite m (i * w + j) (mij - factor * mkj)
  forM_ [n - 1, n - 2 .. 0] $ \i -> do
    let row !s j | j >= n = return s
                 | otherwise = do
                     a <- unsafeRead m (i * w + j)
                     xj <- unsafeRead x j
                     row (s - a * xj) (j + 1)
    s0 <- unsafeRead m (i * w + n)
    s <- row s0 (i + 1)
    d <- unsafeRead m (i * w + i)
    unsafeWrite x i (s / d)
  let chk !acc i | i >= n = return acc
                 | otherwise = do v <- unsafeRead x i; chk (acc + truncate (v + 0.5)) (i + 1)
  chk 0 0

main :: IO ()
main = print (go 0 0)
  where
    go !acc iter | iter >= 1500 = acc :: Int
                 | otherwise = go (acc + solveOne 64 iter) (iter + 1)
