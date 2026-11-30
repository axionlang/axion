-- `let n = 5` is one value with one type: using it as an `Int` and as an `Integer` is a type
-- error. It used to type-check with `n` generic, then ran with the wrong representation (the
-- interpreter stopped with "operator '*#I' does not apply to Int and Integer", the native
-- build exited 1 without a message).
main :: IO ()
main = do
  let n = 5
  putStrLn (showInt (n + 1))
  putStrLn (showInteger (n * 100000000000000000000))
