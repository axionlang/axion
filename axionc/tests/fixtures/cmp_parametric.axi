-- `==`, `<` and `>` over a parametric type (`Box Int`, `List Int`, `Maybe P`) specialize at the
-- type arguments like a named method use: `eq$Box` alone compared the fields with an `eq`
-- nothing fixed (wrong in the interpreter, an unbound symbol natively). Also inside constrained
-- functions, over a type built from their own variable (`sameB`, `lessL`) or the variable itself.
data Box a = Box a deriving (Eq, Ord, Show)
data P = P Int Int deriving (Eq, Ord, Show)

sameB :: Eq a => Box a -> Box a -> Bool
sameB x y = x == y

lessL :: Ord a => List a -> List a -> Bool
lessL x y = x < y

grt :: Ord a => a -> a -> Bool
grt x y = x > y

main :: IO ()
main = do
  putStrLn (show (Box 1 == Box 1) ++ " " ++ show (Box "a" < Box "b") ++ " " ++ show (Box 2 > Box 1))
  putStrLn (show ([1, 2] == [1, 2]) ++ " " ++ show ([1, 2] == [1, 3]) ++ " " ++ show ([1] < [1, 0]) ++ " " ++ show ([2] > [1, 9]))
  putStrLn (show (Just "x" == Just "x") ++ " " ++ show (Nothing < Just 1) ++ " " ++ show ([[1]] == [[1]]))
  putStrLn (show (sameB (Box [1]) (Box [1])) ++ " " ++ show (lessL ["a"] ["b"]) ++ " " ++ show (grt [3] [2, 9]) ++ " " ++ show (grt (Box 1) (Box 1)))
  putStrLn (show (P 1 2 == P 1 2) ++ " " ++ show (P 1 2 < P 1 3) ++ " " ++ show (Just (P 2 0) > Just (P 1 9)))
  putStrLn (show (sameE (Box "q") (Box "q")) ++ " " ++ show (sameE (Box [1]) (Box [2])))

sameE :: Eq a => Box a -> Box a -> Bool
sameE x y = eq x y
