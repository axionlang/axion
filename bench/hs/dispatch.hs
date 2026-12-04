{-# LANGUAGE BangPatterns #-}
class Stepper a where
  step :: a -> a

instance Stepper Int where
  step x = (x + 7) `rem` 1000000

inner :: Stepper a => a -> Int -> a
inner !x 0 = x
inner !x n = inner (step x) (n - 1)
{-# SPECIALIZE inner :: Int -> Int -> Int #-}

outer :: Int -> Int -> Int
outer !acc 0 = acc
outer !acc k = outer ((acc + inner k 50000) `rem` 2147483647) (k - 1)

main :: IO ()
main = print (outer 0 4000)
