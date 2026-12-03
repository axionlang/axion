-- A built-in passed as the closure of a higher-order function lends like a named function that
-- consumes nothing: `sumWith strLen ss` and `map strLen ss` only read `ss`, so it can be used
-- again (it was AX0001 in the editor and the batch build, although the specialized clone
-- `sumWith$$strLen$fn` only reads the list). A partial application (`strCmp "b"`) lends too.
sumWith :: (String -> Int) -> List String -> Int
sumWith f xs = case xs of
  Nil -> 0
  Cons x rest -> f x + sumWith f rest

main :: IO ()
main = do
  let ss = ["ab", showInt 123, ""]
  putStrLn (showInt (sumWith strLen ss))
  putStrLn (showInt (sumWith strLen ss))
  putStrLn (showInt (sumWith (strCmp "b") ss))
  putStrLn (showInt (sumWith (strCmp "b") ss))
  putStrLn (showInt (length (map strLen ss)))
  putStrLn (showInt (sum (map strLen ss)))
  putStrLn (showInt (length ss))
