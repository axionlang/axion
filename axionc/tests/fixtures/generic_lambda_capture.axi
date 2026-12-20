-- Generic functions whose lambda returns what it captured. Natively these were refused: the
-- generic original (left in the program though every use is cloned) cannot copy the capture it
-- returns — code that never runs — and with two type variables the clone substituted only one,
-- calling `copy~$String` on a `List Int`.
konst :: a -> List b -> List a
konst v xs = map (\x -> v) xs

-- one type variable
fill :: a -> List a -> List a
fill v xs = map (\x -> v) xs

-- three variables, the lambda returning a pair of captures
pairUp :: a -> b -> List c -> List (a, b)
pairUp u w xs = map (\x -> (u, w)) xs

-- a captured list, through a where-local
tagAll :: List c -> List c -> List (List c)
tagAll t xs = go xs
  where
    go ys = map (\y -> t) ys

main :: IO ()
main = do
  putStrLn (show (konst ("a" ++ "b") [1, 2, 3]))
  putStrLn (show (konst 7 ["x", "y"]))
  putStrLn (show (konst [1, 2] [True, False]))
  putStrLn (show (fill ("z" ++ "") ["p", "q"]))
  putStrLn (show (pairUp ("k" ++ "") [3] [0, 0]))
  putStrLn (show (tagAll ["t"] ["a", "b"]))
