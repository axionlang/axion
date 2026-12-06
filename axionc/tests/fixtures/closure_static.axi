-- Closures over functions that capture nothing are one constant cell per function in the
-- program's data, not a heap cell made at each use (`map inc`, `F down`, `pick b`): stored in a
-- list, a Maybe, a tuple and a data value, copied, returned from a branch, called, and dropped
-- (as an owning closure and as a borrowing one, which a plain free used to release). The
-- constant cell has a zero size-header, so no free touches it. `down` goes 100 000 levels
-- through a closure made at every level: only its `F` boxes are allocated.
inc :: Int -> Int
inc x = x + 1

dbl :: Int -> Int
dbl x = x * 2

data F = F (Int -> Int)

apply :: F -> Int -> Int
apply f n = case f of
  F k -> k n

pick :: Bool -> (Int -> Int)
pick b = if b then inc else dbl

both :: (Int -> Int) -> (Int -> Int, Int -> Int)
both f = (f, f)

useBoth :: (Int -> Int) -> Int
useBoth f = case both f of
  (g, h) -> g 1 + h 2

callMaybe :: Maybe (Int -> Int) -> Int -> Int
callMaybe m x = case m of
  Just f -> f x
  Nothing -> 0

callAll :: List (Int -> Int) -> Int -> Int
callAll fs x = case fs of
  Nil -> 0
  Cons f r -> f x + callAll r x

down :: Int -> Int
down n = if n == 0 then 0 else 1 + apply (F down) (n - 1)

main :: IO ()
main = do
  putStrLn (show (sum (map inc [1, 2, 3])))
  putStrLn (show (apply (F dbl) 21))
  putStrLn (show (pick True 1 + pick False 5))
  putStrLn (show (useBoth dbl))
  putStrLn (show (callMaybe (Just inc) 9))
  putStrLn (show (callAll [inc, dbl, inc] 10))
  let g = pick True
  putStrLn (show (g 41))
  putStrLn (show (down 100000))
