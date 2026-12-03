-- A `where`-local that does the borrowing itself: it takes pieces out of its parameters and
-- returns them wrapped (`Just y`, a pair from two lists). Like a top-level getter it borrows and
-- copies the pieces out, so the caller keeps its lists (it used to own them: AX0910 natively).
-- A local that REBUILDS (`Cons y acc`) still owns, and a local handing an element to its own
-- returned accumulator only reads it.
findJ :: (a -> Bool) -> List a -> Maybe a
findJ p xs = go xs
  where go ys = case ys of
          Nil -> Nothing
          Cons y rest -> if p y then Just y else go rest

heads :: List a -> List b -> Maybe (a, b)
heads xs ys = go xs ys
  where go us bs = case us of
          Nil -> Nothing
          Cons a _ -> case bs of
            Nil -> Nothing
            Cons b _ -> Just (a, b)

lastOr :: a -> List a -> a
lastOr d xs = go d xs
  where go acc ys = case ys of
          Nil -> acc
          Cons y rest -> go y rest

findKey :: String -> List (String, String) -> Maybe String
findKey k env = go env
  where go xs = case xs of
          Nil -> Nothing
          Cons p rest -> case p of
            (a, b) -> if a == k then Just b else go rest

rev :: List a -> List a
rev xs = go Nil xs
  where go acc ys = case ys of
          Nil -> acc
          Cons y rest -> go (Cons y acc) rest

long :: String -> Bool
long s = strLen s > 1

main :: IO ()
main = do
  let ws = ["a", "bc", "def"]
  let ns = [1, 2]
  putStrLn (fromMaybe "none" (findJ long ws))
  putStrLn (fromMaybe "none" (findJ long ws))
  putStrLn (case heads ws ns of
    Nothing -> "-"
    Just (s, n) -> s ++ showInt n)
  putStrLn (case heads ws ns of
    Nothing -> "-"
    Just (s, n) -> s ++ showInt n)
  putStrLn (lastOr "none" ws ++ lastOr "none" ws)
  let env = [("x", "1"), ("y", "22")]
  putStrLn (fromMaybe "?" (findKey "y" env) ++ fromMaybe "?" (findKey "z" env))
  putStrLn (fromMaybe "?" (findKey "x" env))
  putStrLn (strConcat ws ++ strConcat (rev ws))
