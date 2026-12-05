-- A continuation passed down a recursion: each level wraps the one it got in a lambda that
-- captures it and `n`. Specializing `sumK` for that lambda clones a clone, which already has
-- capture parameters of its own; they used to share names with the new ones, so the lambda read
-- the inner `n` twice (`digits 3` printed 113).
sumK :: Int -> (Int -> Int) -> Int
sumK n k = if n == 0 then k 0 else sumK (n - 1) (\r -> k (r + n))

digits :: Int -> (Int -> Int) -> Int
digits n k = if n == 0 then k 0 else digits (n - 1) (\r -> k (r * 10 + n))

-- A lambda capturing two closure parameters: specializing for `k0` changes the lambda's body,
-- which was lifted under a new name each round and asked for a clone of the clone, without end
-- (the compiler hung). Cloning stops a few levels deep and the call keeps its closure.
chainK :: (Int -> Int) -> Int -> Int -> (Int -> Int) -> Int
chainK k0 n a k = if n == 0 then k a else chainK k0 (n - 1) a (\r -> k (k0 r))

main :: IO ()
main = do
  putStrLn (showInt (sumK 10 (\r -> r)))
  putStrLn (showInt (digits 5 (\r -> r)))
  putStrLn (showInt (chainK (\x -> x * 2 + 1) 9 0 (\x -> x)))
