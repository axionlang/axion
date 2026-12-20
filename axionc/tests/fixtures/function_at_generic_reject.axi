-- A function kept in a variable, handed to generic code that calls it with fewer arguments than
-- it takes (`map` calls `g` with one; `g` takes two): native code built `g` to take two, and
-- nothing at the call says otherwise, so a native build refuses it (AX0916) rather than crash.
-- The interpreter runs it.

max3 :: Int -> Int -> Int
max3 a b = if a > b then a else b

main :: IO ()
main = do
  let g = max3
  putStrLn (show (map (\h -> h 1) (map g [5, 0])))
