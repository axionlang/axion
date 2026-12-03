-- A higher-order function written with clause patterns is specialized per closure like one
-- written with a `case`: `sumWith myLen ss` twice compiles natively (it was AX0910, although the
-- editor and the interpreter accepted it: only a single clause of plain parameters was cloned).
-- Covers a named function, a built-in, a lambda, a capturing lambda, a partial application, a
-- clause ignoring the closure (`_`), guards, and a `where`-local calling the closure.
myLen :: String -> Int
myLen s = strLen s

plus :: Int -> String -> Int
plus n s = strLen s + n

sumWith :: (String -> Int) -> List String -> Int
sumWith f Nil = 0
sumWith f (Cons x xs) = f x + sumWith f xs

countIf :: (String -> Bool) -> List String -> Int
countIf _ Nil = 0
countIf p (Cons x xs)
  | p x = 1 + countIf p xs
  | otherwise = countIf p xs

weigh :: (String -> Int) -> Int -> List String -> Int
weigh f k Nil = k
weigh f k (Cons x xs) = go x + weigh f k xs
  where
    go y = f y * 2

firstLen :: (String -> Int) -> List String -> Int
firstLen f (Cons x _) = f x
firstLen _ Nil = 0

main :: IO ()
main = do
  let ss = ["ab", showInt 123, ""]
  let k = 10
  putStrLn (showInt (sumWith myLen ss + sumWith myLen ss))
  putStrLn (showInt (sumWith strLen ss + sumWith strLen ss))
  putStrLn (showInt (sumWith (\s -> strLen s * 3) ss))
  putStrLn (showInt (sumWith (\s -> strLen s + k) ss))
  putStrLn (showInt (sumWith (plus 1) ss + sumWith (plus 2) ss))
  putStrLn (showInt (countIf (\s -> strLen s > 1) ss + countIf (\s -> strLen s > 1) ss))
  putStrLn (showInt (weigh myLen 4 ss + weigh strLen 1 ss))
  putStrLn (showInt (firstLen myLen ss + firstLen strLen ss))
  putStrLn (showInt (length ss))
