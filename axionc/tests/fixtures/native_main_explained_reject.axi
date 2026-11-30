-- A native build of a `main` that depends on something outside the native subset says why
-- (AX0916): the chain of calls from `main` (main → report → isEmptyList → countNone), the reason
-- (`countNone` has no signature, and its only use, on `Nil`, fixes no element type, so it stays
-- generic), at the function to fix. It used to say only "'main' must be a native
-- function with no parameters". The interpreter runs it.
countNone xs = case xs of
  Nil -> 0
  Cons _ r -> 1 + countNone r

isEmptyList :: Int -> Bool
isEmptyList k = countNone Nil == k

report :: Int -> String
report k = if isEmptyList k then "yes" else "no"

main :: IO ()
main = putStrLn (report 0)
