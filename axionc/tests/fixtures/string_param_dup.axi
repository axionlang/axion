-- A String or Integer parameter placed twice in one value (`strConcat [s, "-", s]`) is copied for
-- each field but the last, as a String `let` is (spec R12): with a signature (it was AX0001) and
-- without one, when a list literal shows the parameter is a String (it was refused natively).
twice :: String -> String
twice s = strConcat [s, "-", s]

joined :: String -> String
joined s = strJoin "," [s, s, s]

pairUp :: String -> String
pairUp s = fst (s, s) ++ snd (s, s)

bigPair :: Integer -> String
bigPair n = case (n, n) of
  (a, b) -> showInteger (a + b)

bang s = strConcat [s, "!", s]

commas s = strJoin "," [s, s]

main = do
  putStrLn (twice ("ab" ++ "cd"))
  putStrLn (joined ("x" ++ "y"))
  putStrLn (pairUp ("p" ++ "q"))
  putStrLn (bigPair (fromInt 1234567 * fromInt 7654321))
  putStrLn (bang ("h" ++ "i"))
  putStrLn (commas ("u" ++ "v"))
