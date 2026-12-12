-- A lambda that builds a capture into the values it makes lends it (spec R15): each run builds in
-- a copy, the capture stays usable afterwards and its owner frees it. The generic tuple case
-- double-freed natively; the others leaked (AX0911) or were AX0001.
data Box = Box String
data P = P { nm :: String, k :: Int }

unb :: Box -> String
unb b = case b of
  Box t -> t

boxes :: String -> List Box
boxes s = map (\_ -> Box s) [1, 2]

folded :: String -> List Box
folded s = foldr (\n acc -> Cons (Box s) acc) Nil [1, 2]

prepend :: List String -> List (List String)
prepend ys = map (\x -> Cons x ys) ["a", "b"] ++ [ys]

recs :: String -> List P
recs s = map (\i -> P { nm = s, k = i }) [1, 2]

pairs :: a -> List Int -> List (a, Int)
pairs s ns = map (\n -> (s, n)) ns

main :: IO ()
main = do
  let s = "x" ++ "y"
  putStrLn (strJoin "," (map unb (boxes s)))
  putStrLn (strJoin "," (map unb (folded s)))
  putStrLn (show (length (prepend [s, "z"])))
  putStrLn (strJoin "," (map nm (recs s)))
  putStrLn (show (length (pairs [1, 2] [1, 2, 3])))
  putStrLn s
