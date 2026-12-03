-- User-written GENERIC list functions that keep some of their input's elements, with a signature
-- and no `%1`, called at heap element types with the input used again afterwards. Each call
-- compiles to a clone per element type (`myTake$String`, `bigOnes$String`, `keep$$longS`) that
-- BORROWS its list and copies the elements it keeps, as the interpreter's value semantics say.
-- They used to be refused natively: AX0912 (the heap-alias guard, which did not know the clones
-- copy) and, for the predicate filter, AX0910 (its clone owned the list its callers lend, so
-- `keep longS ws` then `ws` freed `ws` twice).
data R = R String Int
  deriving (Eq, Ord)

showR :: R -> String
showR r = case r of
  R s n -> s ++ showInt n

myTake :: Int -> List a -> List a
myTake n xs = if n == 0 then Nil else case xs of
  Nil -> Nil
  Cons y ys -> Cons y (myTake (n - 1) ys)

everyOther :: List a -> List a
everyOther (Cons x (Cons _ rest)) = Cons x (everyOther rest)
everyOther (Cons x Nil) = Cons x Nil
everyOther Nil = Nil

pairs :: List a -> List (a, a)
pairs (Cons x (Cons y rest)) = Cons (x, y) (pairs rest)
pairs _ = Nil

bigOnes :: Ord a => a -> List a -> List a
bigOnes _ Nil = Nil
bigOnes k (Cons y ys) = if k < y then Cons y (bigOnes k ys) else bigOnes k ys

keep :: (a -> Bool) -> List a -> List a
keep p xs = case xs of
  Nil -> Nil
  Cons y ys -> if p y then Cons y (keep p ys) else keep p ys

longS :: String -> Bool
longS s = strLen s > 1

okR :: R -> Bool
okR r = case r of
  R _ n -> n > 1

main :: IO ()
main = do
  let ws = ["a", showInt 22, "c", "dd"]
  putStrLn (strJoin "," (myTake 2 ws))
  putStrLn (strJoin "," (everyOther ws))
  putStrLn (strJoin "," (map (\p -> case p of
      (a, b) -> a ++ "/" ++ b) (pairs ws)))
  putStrLn (strJoin "," (bigOnes "b" ws))
  putStrLn (strJoin "," (keep longS ws))
  putStrLn (strJoin "," (keep longS (myTake 3 ws)))
  putStrLn (showInt (length ws) ++ ":" ++ strJoin "," ws)
  let ns = [fromInt 5, fromInt 1, fromInt 9]
  putStrLn (strJoin "," (map showInteger (bigOnes (fromInt 2) ns)))
  putStrLn (strJoin "," (map showInteger ns))
  let rs = [R "x" 1, R (showInt 7) 2, R "z" 3]
  putStrLn (strJoin "," (map showR (keep okR rs)))
  putStrLn (strJoin "," (map showR (everyOther rs)))
  putStrLn (strJoin "," (map showR rs))
