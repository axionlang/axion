-- prefix_negation.axi — `-e` negates any operand, at the precedence of binary minus (`-x * y` is
-- `-(x * y)`, `-x + y` is `(-x) + y`), over Int, Float (`-(0.0)` is `-0.0`) and Integer; `a - b`
-- is still subtraction and a negative argument is `f (-x)`. The prelude's `strIndex`/`strFind`.
negI :: Int -> Int
negI p = -p

absI :: Int -> Int
absI x = if x < 0 then -x else x

negF :: Float -> Float
negF x = -x

main :: IO ()
main = do
  let p = 7
  let z = 0.0
  let b = bignumFromStr "123456789012345678901234567890"
  putStrLn (show (negI p))
  putStrLn (show (-p * 3 + 1))
  putStrLn (show (-(p + 1)))
  putStrLn (show (absI (-4)))
  putStrLn (show (negF 2.5))
  putStrLn (show (-z))
  putStrLn (show (-b))
  putStrLn (show (10 - -p))
  putStrLn (show (negI (-p)))
  putStrLn (show (p - 1))
  putStrLn (strJoin " " [show (strIndex 61 "key=value"), show (strIndex 61 "none"), show (strFind "lue" "key=value"), show (strFind "abcd" "abc")])
