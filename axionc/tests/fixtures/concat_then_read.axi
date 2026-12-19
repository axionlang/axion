-- A list read after `++` took it: `++` gets a copy of a side used again later (it reuses the
-- left list's cells and makes the right one its tail). A side's last use still moves it.
mk :: Int -> List Int
mk n = if n <= 0 then Nil else Cons n (mk (n - 1))

-- a parameter read after it is joined (the caller keeps its list)
joinThenSum :: List Int -> List Int -> Int
joinThenSum xs ys = do
  let both = xs ++ ys
  length both * 100 + sum xs + sum ys

-- on one path only
pick :: Bool -> List Int -> Int
pick c xs = if c then length (xs ++ [9]) + length xs else length xs

-- strings are copied by `++` already
greet :: String -> String
greet s = do
  let t = s ++ "!"
  t ++ " " ++ s

main :: IO ()
main = do
  let first = mk 3
  let evs = first ++ mk 2
  putStrLn (if any (\m -> m == 2) first then "left read" else "no")
  let more = mk 2
  let tail = more ++ first
  putStrLn (showInt (length evs) ++ " " ++ showInt (length tail) ++ " " ++ showInt (sum first + sum more))
  let a = mk 4
  putStrLn (showInt (joinThenSum a (mk 1)) ++ " " ++ showInt (length a))
  putStrLn (showInt (pick True (mk 2)) ++ " " ++ showInt (pick False (mk 2)))
  putStrLn (greet "hi")
