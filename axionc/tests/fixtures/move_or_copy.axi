-- A prelude call that owns its list argument (`reverse`, `takeWhile`, `dropWhile`, `filter`,
-- `span`, `head`, `drop`, `map`) gets a COPY of a variable that is used again after it (spec R12):
-- each function below reads its list after (or around) such a call, which used to be AX0001 /
-- AX0004. On the variable's last use the list moves instead (`total`: no copy per step).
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

-- the other occurrence is on the other branch: nothing to copy (so `branchy` owns `xs`, and
-- its caller gives the list up, as with any function of the program that keeps its argument)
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
  putStrLn (show (branchy True ["a", "b"] + branchy False ["c"]))
  putStrLn (show (inLambda ls [1, 2, 3]))
  putStrLn (show (viaWhere ts))
  putStrLn (show (spanBoth [1, 2, 3, 4]))
  putStrLn (show (headThenAll ["hey", "you"]))
  putStrLn (show (nested ts))
  putStrLn (show (total 0 [1, 2, 3, 4]))
  putStrLn (show (length (reverse ls) + length (dropWhile isBlank ls) + length ls))
