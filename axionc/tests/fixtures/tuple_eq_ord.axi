-- Tuples have `Eq` and `Ord` when their components do: `==`, `/=`, `<`, `<=`, `>`, `>=`
-- (lexicographic), and the class-based prelude functions (elemBy, sort, nub, maxOr) over pairs,
-- with nested tuples and String/Integer components. Natively `(n, "a") == (n, "a")` used to compare
-- the two tuples' addresses (False); the interpreter stopped ("does not apply to tuple and
-- tuple"). Each tuple type gets its own `eq$(…)` / `le$(…)`, `lt$(…)`, `gt$(…)`.
mk :: Int -> (Int, String)
mk n = (n, "a")

big :: Integer
big = 100000000000000000000

pairs :: List (Int, String)
pairs = Cons (3, "c") (Cons (1, "b") (Cons (1, "a") (Cons (3, "c") Nil)))

main :: IO ()
main = do
  putStrLn (show (mk 1 == mk 1))
  putStrLn (show (mk 1 < mk 2))
  putStrLn (show (elemBy (1, "a") pairs))
  putStrLn (show (elemBy (2, "a") pairs))
  putStrLn (show (sort pairs))
  putStrLn (show (nub pairs))
  putStrLn (show (maxOr (0, "") pairs))
  putStrLn (show ((1, (2, "x")) == (1, (2, "x"))))
  putStrLn (show ((1, (2, "x")) < (1, (2, "y"))))
  putStrLn (show ((big, "k") > (big - 1, "z")))
  putStrLn (show ((1, "a") /= (1, "b")))
  putStrLn (show ((2, "a") <= (1, "b")))
  putStrLn (show ((2, "a") >= (1, "b")))
  putStrLn (show (Cons (1, "a") Nil == Cons (1, "a") Nil))
