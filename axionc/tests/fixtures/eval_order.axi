-- Evaluation order (docs/spec.md §8): `say n` writes n to stderr and returns it, so stderr is
-- the order in which the program evaluated things. The same on every executor.
data P = P Int Int

data R = R { ra :: Int, rb :: Int }

say :: Int -> Int
say n = do
  ePutStrLn (showInt n)
  n

f3 :: Int -> Int -> Int -> Int
f3 a b c = a + b * 2 - c

sub :: P -> Int
sub p = case p of
  P a b -> a - b

-- a value with no parameters at the top level: evaluated at each use
seven :: Int
seven = say 7

-- a `where` value is evaluated at its first use and kept; a value only one branch uses is
-- evaluated only there
pick :: Int -> Int
pick x = if x > 0 then say 40 + h + h else 0
  where
    h = say (x + 40)

-- shared, a `where` value keeps a recursion linear: 2^62 additions would never finish
doubling :: Int -> Int
doubling n = if n < 1 then 1 else h + h
  where
    h = doubling (n - 1)

main :: IO ()
main = do
  putStrLn (showInt (f3 (say 1) (say 2) (say 3)))
  putStrLn (showInt (say 4 - say 5 * say 6))
  putStrLn (showInt (seven + seven))
  putStrLn (showInt (if say 8 > 0 then say 9 else say 99))
  putStrLn (showInt (case say 10 of
    10 -> say 11
    _ -> say 99))
  putStrLn (showInt (let a = say 12 in say 13 + a + a))
  putStrLn (showInt ((\y -> say 15 + y) (say 14)))
  putStrLn (showInt (sub (P (say 16) (say 17))))
  putStrLn (showInt (case (say 18, say 19) of
    (a, b) -> a * b))
  putStrLn (showInt (rb (R { ra = say 20, rb = say 21 })))
  putStrLn (showInt (let g = f3 (say 22) in g (say 23) (say 24) + g (say 25) (say 26)))
  putStrLn (showInt (pick 1 + pick 0))
  putStrLn (showInt (doubling 62))
