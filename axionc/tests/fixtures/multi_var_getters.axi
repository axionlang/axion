-- Generic getters over SEVERAL type variables, called at heap types: each call gets one clone
-- per type combination (`pairOf$String$List$Int`) that copies the pieces out, so the containers
-- stay usable afterwards. Also through a `where`-local wrapper (its clone calls the clone).

pairOf :: List a -> List b -> Maybe (a, b)
pairOf xs ys = case xs of
  Nil -> Nothing
  Cons x _ -> case ys of
    Nil -> Nothing
    Cons y _ -> Just (x, y)

firstPair :: List a -> List b -> Maybe (a, b)
firstPair xs ys = go xs ys
  where
    go p q = pairOf p q

data Both a b = Both a b

bothOf :: List a -> List b -> Maybe (Both a b)
bothOf xs ys = case xs of
  Nil -> Nothing
  Cons x _ -> case ys of
    Nil -> Nothing
    Cons y _ -> Just (Both x y)

entry :: List (k, v) -> Maybe (k, v)
entry ps = case ps of
  Nil -> Nothing
  Cons p _ -> case p of
    (k, v) -> Just (k, v)

main :: IO ()
main = do
  let names = [("ana" ++ ""), ("bo" ++ "")]
  let nums = [[1, 2], [3]]
  putStrLn (case pairOf names nums of
    Nothing -> "-"
    Just p -> case p of
      (x, y) -> x ++ show y)
  putStrLn (case firstPair nums names of
    Nothing -> "-"
    Just p -> case p of
      (x, y) -> show x ++ y)
  putStrLn (case bothOf names names of
    Nothing -> "-"
    Just b -> case b of
      Both x y -> x ++ "/" ++ y)
  let table = [("a" ++ "", [7]), ("b" ++ "", [8])]
  putStrLn (case entry table of
    Nothing -> "-"
    Just p -> case p of
      (k, v) -> k ++ show v)
  putStrLn (show (length names) ++ " " ++ show (length nums) ++ " " ++ show (length table))
  putStrLn (strJoin "," names)
