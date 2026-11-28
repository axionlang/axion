-- An owned list a non-tail `if`/`case` gives away on one branch and only reads on the other
-- (found by fuzzing move-or-copy): nothing freed it on the reading branch, so the function was
-- refused natively (AX0910 Unbalanced). Each branch now frees it after its last read there.
-- (`consume` keeps its list, so `h`/`k` own theirs.)
-- stores its list in a new cell, so it OWNS it (a prelude call would copy a parameter)
consume :: List String -> Int
consume xs = length (Cons "" xs) - 1

h :: List String -> Int
h xs = 1 + (if length xs > 1 then consume xs else length xs)

k :: Int -> List String -> Int
k n xs = 10 * (case n of
  0 -> length xs
  1 -> consume xs
  _ -> strLen (unwords xs)) + n

main :: IO ()
main = do
  putStrLn (show (h ["a", "b"] + h ["c"]))
  putStrLn (show (k 0 ["a", "b"] + k 1 ["c", "d", "e"] + k 2 ["xy", "z"]))
