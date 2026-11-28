-- An owned `case` scrutinee used again whole in one arm, found by the Markdown flagship. Two shapes
-- were refused natively (AX0910) although the interpreter runs them:
--   · `pass`/`passIf`: an arm hands the whole list on (moved), the other arm binds nothing heap
--     (`Nil`). The scrutinee is moved on one path only, so it was never freed on the other.
--     The view arm now keeps it owned (freed where it dies), and the other arms free its cell.
--   · `keepB`: a list element `t` is the scrutinee of an inner `case` whose wildcard arm moves it
--     on (`Cons t acc`). It was made droppable as if the inner case consumed it, and then freed
--     after the move (use after free).
-- 2 + 5 + 2 + 0 + 2 - 2 = 9, then 2.
data T = A Int | B String

-- stores its list in a new cell, so it OWNS it (a prelude call would copy a parameter)
consume :: List String -> Int
consume xs = length (Cons "" xs) - 1

pass :: List String -> Int
pass ls = case ls of
  Nil -> 0
  Cons l rest -> consume ls

passIf :: List String -> Int
passIf ls = case ls of
  Nil -> 0
  Cons l rest -> if strLen l > 1 then consume ls else 5

keepB :: List T -> List T -> List T
keepB acc xs = case xs of
  Nil -> acc
  Cons t rest -> case t of
    A n -> keepB acc rest
    _ -> keepB (Cons t acc) rest

main :: IO ()
main = do
  putStrLn (show (pass ["a", "b"] + passIf ["c"] + passIf ["ab", "c"] + pass Nil + pass ["x", "y"] - 2))
  putStrLn (show (length (keepB Nil [A 1, B "x", A 2, B "y"])))
