-- Lists and Maybe have Eq and Ord (derived: `Nil < Cons`, `Nothing < Just`, so lists compare
-- lexicographically, as in Haskell): `sort` orders lists of lists and of Maybe, natively too.
main :: IO ()
main = do
  putStrLn (show (sort [[3, 1], [2], [], [2, 0], [2]]))
  putStrLn (show (sort [Just "b", Nothing, Just "a"]))
  putStrLn (show (sort [Just [2, 1], Just [1], Nothing, Just []]))
  putStrLn (show (sort [["b", "a"], ["a"], ["a", "c"]]))
  putStrLn (show (le [1, 2] [1, 2, 3]) ++ " " ++ show (le [1, 3] [1, 2, 3]) ++ " " ++ show (eq [1, 2] [1, 2]) ++ " " ++ show (eq (Just "x") (Just "y")))
  putStrLn (show ([1, 2] <= [1, 2]) ++ " " ++ show (Just 3 >= Nothing) ++ " " ++ show ([[1]] /= [[1]]))
  putStrLn (show (maxOr [] [[1, 2], [3], [1, 9]]))
