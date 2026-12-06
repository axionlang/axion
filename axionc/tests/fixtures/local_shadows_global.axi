-- A local named like a top-level function, in a function that also calls that function: the
-- natively compiled call went to the local (`variable 'say' not bound in the Core`). Each binder
-- kind: a lambda parameter, a `case` binder, a `let`, and a parameter of one clause while
-- another clause calls the function.
say :: Int -> Int
say n = n * 10

byLambda :: Int -> Int
byLambda x = (\say -> say + 9) x + say x

byCase :: Int -> Int
byCase x = say x + (case Just x of
  Just say -> say + 1
  Nothing -> 0)

byLet :: Int -> Int
byLet x = say (let say = x + 2 in say * 3)

byClause :: Int -> Int -> Int
byClause 0 say = say + 1
byClause k x = say x + k

main :: IO ()
main = do
  putStrLn (showInt (byLambda 1))
  putStrLn (showInt (byCase 2))
  putStrLn (showInt (byLet 1))
  putStrLn (showInt (byClause 0 5))
  putStrLn (showInt (byClause 2 3))
