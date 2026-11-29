-- A constrained function called at a parametric type (`sort` / `firstLe` at `Box Int`) is
-- specialized at the whole type (`firstLe$Box$Int`), so the methods inside reach the argument's own
-- instance; keyed by the head alone it found no `le` at `Int`. Generic functions that copy a heap
-- argument (`twice`, `dupBoth`, `replicate`) give every cell its own copy, natively.
data Box a = Box a deriving (Eq, Ord, Show)

dupBoth :: a -> (a, a)
dupBoth x = (copyP x, x)

copyP :: a -> a
copyP x = x

twice :: a -> List a
twice x = Cons (copyP x) (Cons x Nil)

maxOf :: Ord a => a -> a -> a
maxOf x y = if le x y then y else x

dupOrd :: Ord a => a -> List a
dupOrd x = replicate 2 x

firstLe :: Ord a => List a -> Bool
firstLe xs = case xs of
  Cons x (Cons y _) -> le x y
  _ -> False

main :: IO ()
main = do
  putStrLn (show (sort [Box (Box "b"), Box (Box "a"), Box (Box "c")]))
  putStrLn (show (sort [Box "z", Box "y"]))
  putStrLn (show (sortBy (\a b -> strLen a <= strLen b) ["ccc", "a", "bb"]))
  putStrLn (show (twice [Just "x"]))
  putStrLn (show (twice (Just [1, 2])))
  putStrLn (show (dupOrd (Box (Box "o"))))
  putStrLn (show (dupOrd "s"))
  putStrLn (show (replicate 2 [Just [1]]))
  putStrLn (show (maxOf (Box (Box "a")) (Box (Box "b"))))
  case dupBoth [Just "t"] of
    (a, b) -> putStrLn (show a ++ show b)
  putStrLn (show (firstLe [Box 2, Box 1]) ++ " " ++ show (sort [Box 2, Box 1]))
