-- A tuple compares its components, so each needs the instance: `T` has no `Eq`, so comparing
-- `(1, T 2)` is AX0404 at the comparison, also through a class-based function (`elemBy`).
data T = T Int

main :: IO ()
main = do
  putStrLn (show ((1, T 2) == (1, T 2)))
  putStrLn (show (elemBy (1, T 2) (Cons (1, T 2) Nil)))
