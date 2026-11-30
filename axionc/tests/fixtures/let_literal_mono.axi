-- A binding with no parameters is not generalized over the type of its number literals (the
-- monomorphism restriction): its uses decide the type. `n` is an `Integer` because its use is;
-- `a` is one array whose element type its uses fix (it used to be generic over the literal, so
-- nothing fixed it and native builds refused it with AX0914). A `where` value works the same.
big :: Integer -> Integer
big k = k * scale
  where scale = 1000000000000

main :: IO ()
main = do
  let n = 5
  putStrLn (showInteger (n * 100000000000000000000))
  putStrLn (showInteger (big 7))
  let m = 3
  let xs = Cons m (Cons 4 Nil)
  putStrLn (showInt (length xs))
  let ys = Cons 9 Nil
  putStrLn (showInt (length ys))
  let a = newArray 2 (Cons 1 (Cons 2 Nil))
  let b = setArray a 1 (Cons 7 Nil)
  putStrLn (showInt (sum (getArray b 0) + sum (getArray b 1)))
