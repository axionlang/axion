-- A prelude call that owns its list argument (`reverse`, `takeWhile`, `dropWhile`, `filter`,
-- `span`, `head`, `drop`, `map`) gets a COPY of a variable that is used again after it (spec R12):
-- each function below reads its list after (or around) such a call, which used to be AX0001 /
-- AX0004. A PARAMETER handed to such a call on its last use is copied too, so the function only
-- reads it and its caller keeps the list (`startsAt`, `lastLen`, `branchy`) — except in a loop
-- handing the list on to itself (`total`: it moves, no copy per step) and where the function
-- owns the parameter anyway (`revAcc` stores `acc`'s cells: its `reverse acc` copies nothing).
data T = A Int | B String

isBlank :: String -> Bool
isBlank s = strLen s == 0

tsize :: T -> Int
tsize t = case t of
  A n -> n
  B s -> strLen s

revBoth :: List String -> Int
revBoth xs = length (reverse xs) + length xs

-- skip the blank lines, then look at the next one — and at the whole list
nextLong :: List String -> Bool
nextLong ls = case dropWhile isBlank ls of
  Nil -> False
  Cons m _ -> strLen m > 1 && length ls > 2

prefixAndAll :: List String -> Int
prefixAndAll ls = length (takeWhile isBlank ls) * 10 + length ls

-- the other occurrence is on the other branch: the `reverse` call is `xs`'s last use there,
-- copied because `xs` is a parameter
branchy :: Bool -> List String -> Int
branchy b xs = if b then length (reverse xs) else length xs

-- the call runs inside a lambda, which may run many times
inLambda :: List String -> List Int -> Int
inLambda xs ns = sum (map (\n -> n + length (reverse xs)) ns)

big :: T -> Bool
big t = tsize t > 1

-- a `where` binding reads the list after the call
viaWhere :: List T -> Int
viaWhere ts = length (filter big ts) + extra
  where
    extra = sum (map tsize ts)

spanBoth :: List Int -> Int
spanBoth xs = case span (\x -> x < 3) xs of
  (a, b) -> length a * 100 + length b * 10 + length xs

headThenAll :: List String -> Int
headThenAll xs = case head xs of
  Nothing -> 0
  Just h -> strLen h + length xs

nested :: List T -> Int
nested ts = sum (map tsize (reverse (reverse ts))) + length ts

-- skip the blank lines, then look at the next one: `startsAt` only reads `ls`
startsAt :: Int -> List String -> Bool
startsAt col ls = case dropWhile isBlank ls of
  Nil -> False
  Cons l _ -> strLen l >= col

lastLen :: List String -> Int
lastLen xs = case reverse xs of
  Nil -> 0
  Cons l _ -> strLen l

revAcc :: List String -> List String -> List String
revAcc acc xs = case xs of
  Nil -> reverse acc
  Cons y ys -> revAcc (Cons y acc) ys

-- last use each step: `drop` takes the list itself
total :: Int -> List Int -> Int
total acc xs = case xs of
  Nil -> acc
  Cons y _ -> total (acc + y) (drop 1 xs)

main :: IO ()
main = do
  let ls = ["", "", "abc", "d"]
  let ts = [A 1, B "xyz", A 4, B ""]
  putStrLn (show (revBoth ls))
  putStrLn (show (nextLong ls))
  putStrLn (show (prefixAndAll ls))
  putStrLn (show (branchy True ls + branchy False ls + lastLen ls + length ls))
  putStrLn (show (startsAt 3 ls) ++ " " ++ show (startsAt 4 ls) ++ " " ++ show (length ls))
  putStrLn (show (length (revAcc Nil ["p", "q", "r"])))
  putStrLn (show (inLambda ls [1, 2, 3]))
  putStrLn (show (viaWhere ts))
  putStrLn (show (spanBoth [1, 2, 3, 4]))
  putStrLn (show (headThenAll ["hey", "you"]))
  putStrLn (show (nested ts))
  putStrLn (show (total 0 [1, 2, 3, 4]))
  putStrLn (show (length (reverse ls) + length (dropWhile isBlank ls) + length ls))
