-- Functions whose result is a function, handed to generic higher-order code. Each was a type
-- error (the higher-order specializer counted `max3` in `map max3 xs` as applied to one argument
-- first), garbage natively, or a use after free.

max3 :: Int -> Int -> Int
max3 a b = if a > b then a else b

-- a closure returned from a `case` arm keeps a piece of a borrowed list (`ys`): it holds a copy
-- of it (it read the caller's list after the caller freed it), and the other arm returns the
-- function parameter, copied
mk :: (Int -> Int) -> List Int -> (Int -> Int)
mk z xs = case xs of
  Nil -> z
  Cons y ys -> \v -> y + length ys + z v

main :: IO ()
main = do
  -- `map max3`: each element a function
  let hs = map max3 [1, 20]
  putStrLn (show (map (\h -> h 5) hs))
  -- a list of two-argument functions, each applied to one argument
  let ops = [(\a b -> a + b), (\a -> \b -> a * b), max3]
  let halves = map (\f -> f 10) ops
  putStrLn (show (map (\g -> g 3) halves))
  -- `foldr` building a function
  let r = foldr (\x acc -> \y -> x + acc y) (\y -> y) [1, 2, 3]
  putStrLn (show (r 10))
  -- partly applied `map`, then applied
  let m = map max3
  putStrLn (show (map (\h -> h 1) (m [5, 0])))
  let k = mk (\y -> y * 2) [1, 2, 3]
  let k0 = mk (\y -> y * 2) []
  putStrLn (show (k 10 + k0 4))
