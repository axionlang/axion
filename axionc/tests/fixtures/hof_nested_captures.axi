-- A continuation passed down a recursion: each level wraps the one it got in a lambda that
-- captures it and `n`. Specializing `sumK` for that lambda clones a clone, which already has
-- capture parameters of its own; they used to share names with the new ones, so the lambda read
-- the inner `n` twice (`digits 3` printed 113).
sumK :: Int -> (Int -> Int) -> Int
sumK n k = if n == 0 then k 0 else sumK (n - 1) (\r -> k (r + n))

digits :: Int -> (Int -> Int) -> Int
digits n k = if n == 0 then k 0 else digits (n - 1) (\r -> k (r * 10 + n))

main :: IO ()
main = do
  putStrLn (showInt (sumK 10 (\r -> r)))
  putStrLn (showInt (digits 5 (\r -> r)))
