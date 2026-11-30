-- Functions with several constraints (`(Eq a, Show a) =>`, `(Show a, Show b) =>`) are specialized
-- per call (`describe$Int$Int`), also when they call another constrained function at one of their
-- type variables (`largest` calls `maxOr` at its `Ord a`). They used to stay generic: not
-- compiled natively, and the interpreter failed ("no instance of method 'show' for type Int",
-- the instances having been removed as unused).
data Color = Red | Green | Blue deriving (Eq, Ord, Show)
data P = P String Int deriving (Eq, Ord, Show)
describe :: (Eq a, Show a) => a -> a -> String
describe x y = if x == y then show x ++ " twice" else show x ++ " and " ++ show y
largest :: (Ord a, Show a) => a -> List a -> String
largest d xs = show (maxOr d xs)
sortShow :: (Ord a, Show a) => List a -> String
sortShow xs = show (sort xs)
big :: Integer
big = 100000000000000000000

pairUp :: (Show a, Show b) => a -> b -> String
pairUp x y = show x ++ "/" ++ show y

main :: IO ()
main = do
  putStrLn (describe Red Red)
  putStrLn (describe (P "a" 1) (P "a" 2))
  putStrLn (describe big (big + 1))
  putStrLn (largest Red (Cons Blue (Cons Green Nil)))
  putStrLn (largest (P "" 0) (Cons (P "z" 1) (Cons (P "a" 9) Nil)))
  putStrLn (sortShow (Cons "b" (Cons "a" Nil)))
  putStrLn (pairUp 1 "x")
