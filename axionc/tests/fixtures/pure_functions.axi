-- `{-# PURE f #-}`: these functions reach no effect, so the pragma is accepted. A function
-- given as an argument is the caller's (`twice`), a `foreign pure` import is pure (`area`), a
-- parameter named like a built-in is a parameter (`closeAt`'s `close`), a prelude function is
-- followed (`sumSq`), and an instance method is checked (`size`).
{-# PURE area twice bump sumSq closeAt size #-}
foreign pure "libc.so.6" abs :: I32 -> I32

data Box = Box Int

class Measure a where
  measure :: a -> Int

instance Measure Box where
  measure b = case b of
    Box n -> n * 2

area :: Int -> Int -> Int
area w h = abs (w * h)

twice :: (Int -> Int) -> Int -> Int
twice f x = f (f x)

bump :: Int -> Int
bump x = twice (\y -> y + 1) x

sumSq :: List Int -> Int
sumSq xs = foldl (\a b -> a + b * b) 0 xs

closeAt :: String -> Int -> Int -> Int -> Int
closeAt t i n close = if i >= n then n else if charAt i t == close then i else closeAt t (i + 1) n close

size :: Box -> Int
size b = measure b + 1

-- not declared pure: an effect, and a pure function given an effectful one
say :: Int -> Int
say n = do
  ePutStrLn (showInt n)
  n

main :: IO ()
main = do
  putStrLn (showInt (area 0 0 - area 6 7))
  putStrLn (showInt (bump 40))
  putStrLn (showInt (sumSq [1, 2, 3]))
  putStrLn (showInt (closeAt "a<b>c" 0 5 '>'))
  putStrLn (showInt (size (Box 20)))
  putStrLn (showInt (twice say 5))
