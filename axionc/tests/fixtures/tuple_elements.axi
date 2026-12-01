-- Lists of TUPLE elements through hand-written functions over a borrowed list, which is used
-- again afterwards: a concrete filter-shaped rebuild (`Cons (k, v) (keepBig rest)`, the String
-- copied, the Int field sharing nothing), and generic ones cloned per element type, at heap types
-- and at `(Int, Int)` too (a tuple of Ints is still a cell the generic body could hand back).

keepBig :: List (String, Int) -> List (String, Int)
keepBig ps = case ps of
  Nil -> Nil
  Cons p rest -> case p of
    (k, v) -> if v > 1 then Cons (k, v) (keepBig rest) else keepBig rest

firstEl :: List (a, b) -> Maybe (a, b)
firstEl ps = case ps of
  Nil -> Nothing
  Cons p _ -> Just p

swapAll :: List (a, b) -> List (b, a)
swapAll ps = case ps of
  Nil -> Nil
  Cons p rest -> case p of
    (k, v) -> Cons (v, k) (swapAll rest)

render :: List (String, Int) -> String
render ps = strJoin "," (map (\p -> case p of
  (k, v) -> k ++ ":" ++ show v) ps)

main :: IO ()
main = do
  let ps = [("a" ++ "", 1), ("b" ++ "", 2), ("c" ++ "", 3)]
  putStrLn (render (keepBig ps))
  putStrLn (case firstEl ps of
    Nothing -> "-"
    Just p -> case p of
      (k, v) -> k ++ "=" ++ show v)
  putStrLn (strJoin "," (map (\p -> case p of
    (v, k) -> show v ++ k) (swapAll ps)))
  let ns = [(1, 10), (2, 20)]
  putStrLn (case firstEl ns of
    Nothing -> "-"
    Just p -> case p of
      (x, y) -> show (x + y))
  putStrLn (show (length (swapAll ns)) ++ " " ++ show (length ns))
  putStrLn (render ps)
