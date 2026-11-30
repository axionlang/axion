-- Arithmetic `refine` proves safe is emitted `nsw` (no overflow) and `udiv`/`urem` (a dividend
-- >= 0 over a constant divisor > 0) by the LLVM backend; the results are those of every backend.
-- Refined functions, a guard as the only fact, and values at the edge of Int.
step :: {x:Int | 0 <= x && x < 1000000} -> {r:Int | 0 <= r && r < 1000000}
step x = (x + 7) `mod` 1000000

inner :: {x:Int | 0 <= x && x < 1000000} -> {n:Int | 0 <= n} -> {r:Int | 0 <= r && r < 1000000}
inner x n = if n <= 0 then x else inner (step x) (n - 1)

-- only a guard: `n - 1` cannot wrap below it, `n div 2` has a dividend >= 0
halves :: Int -> Int
halves n = if n > 0 then 1 + halves (n `div` 2) else 0

-- near the largest Int: proven inside the range, wrapping outside it
nearTop :: {x:Int | 9223372036854775000 <= x && x <= 9223372036854775800} -> Int
nearTop x = (x + 7) - 9223372036854775000

wrapsTop :: Int -> Int
wrapsTop x = x + 7

main :: IO ()
main = do
  putStrLn (showInt (inner 3 1000))
  putStrLn (showInt (halves 1000000))
  putStrLn (showInt (halves 9223372036854775807))
  putStrLn (showInt (nearTop 9223372036854775800))
  putStrLn (showInt (wrapsTop 9223372036854775807))
  putStrLn (showInt ((0 - 7) `mod` 3))
