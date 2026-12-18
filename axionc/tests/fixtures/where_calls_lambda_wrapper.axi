-- A `where`-local calling a function whose body applies a lambda to its parameter. The lambda
-- call gets a copy, so the function only borrows; the local used to think it owned the list and
-- freed its caller's argument (AX0910 natively: the list used again after the call).

firstOf :: List a -> Maybe a
firstOf xs = case xs of
  Nil -> Nothing
  Cons y _ -> Just y

pairOf :: List a -> List b -> Maybe (a, b)
pairOf xs ys = case xs of
  Nil -> Nothing
  Cons x _ -> case ys of
    Nil -> Nothing
    Cons y _ -> Just (x, y)

viaLam :: List a -> Maybe a
viaLam xs = (\z -> firstOf z) xs

viaLam2 :: List a -> List b -> Maybe (a, b)
viaLam2 xs ys = (\z w -> pairOf z w) xs ys

viaWhere :: List a -> Maybe a
viaWhere xs = go xs
  where
    go xs = viaLam xs

viaWhere2 :: List a -> List b -> Maybe (a, b)
viaWhere2 xs ys = go xs ys
  where
    go xs ys = viaLam2 xs ys

sumLam :: List Int -> Int
sumLam ns = (\m -> foldl (\a b -> a + b) 0 m) ns

total :: List Int -> Int
total ns = go ns
  where
    go ns = sumLam ns + 1

main :: IO ()
main = do
  let ns = [3, 4, 5]
  putStrLn (show (total ns))
  putStrLn (show (length ns))
  let ws = ["one", "two"]
  putStrLn (case viaWhere ws of
    Nothing -> "-"
    Just w -> w)
  putStrLn (show (length ws))
  let ls = [[1, 2], [10, 11]]
  let ms = ["x"]
  putStrLn (case viaWhere2 ls ms of
    Nothing -> "-"
    Just p -> case p of
      (l, m) -> show l ++ m)
  putStrLn (show (length ls) ++ show (length ms))
  putStrLn (case viaWhere ns of
    Nothing -> "-"
    Just n -> show n)
  putStrLn (show (length ns))
