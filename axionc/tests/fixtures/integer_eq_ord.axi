-- `Integer` has `Eq` and `Ord` instances, so the prelude's class-based functions (elemBy, nub,
-- sort, sortArray, maxOr/minOr, `/=`, `<=`, `>=`) and derived Eq/Ord over Integer fields work.
-- They used to fail at run time ("no instance for method 'eq' over a Integer").
data Acct = Acct String Integer deriving (Eq, Ord, Show)

big :: Integer
big = 100000000000000000000

main :: IO ()
main = do
  let xs = Cons (big * 3) (Cons big (Cons (big * 2) Nil))
  putStrLn (show (elemBy big xs))
  putStrLn (show (big /= big * 2))
  putStrLn (show (big >= big * 2))
  putStrLn (show (maxOr big xs))
  putStrLn (show (minOr big xs))
  putStrLn (show (nub (Cons big (Cons big (Cons (big + 1) Nil)))))
  putStrLn (show (sort xs))
  let a = sortArray (newArray 3 big)
  let b = sortArray (setArray (setArray a 0 (big * 5)) 2 (big - 7))
  putStrLn (show (getArray b 0))
  putStrLn (show (getArray b 2))
  putStrLn (show (Acct "a" big <= Acct "a" (big * 2)))
  putStrLn (show (Acct "a" big == Acct "a" big))
  putStrLn (show (sort (Cons (Acct "b" big) (Cons (Acct "a" (big * 9)) (Cons (Acct "a" big) Nil)))))
  putStrLn (show (Cons big Nil < Cons (big + 1) Nil))
  putStrLn (show (Just big == Just big))
