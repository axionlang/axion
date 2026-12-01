-- A USER-DEFINED element-aliasing borrower over heap element types. `grabHeads` does NOT mark its
-- list params `%1`, so the lists are BORROWED: it returns their heads embedded in an owned
-- `Just (x, y)`. It is cloned per type pair (`grabHeads$String$String`) and the clone copies both
-- heads out, so the caller frees the inputs and the result separately. Without the copies
-- (`AXION_NO_ALIAS_COPY`) the heads would alias elements of the still-owned inputs, a double free
-- the drop-balance verifier reports (`FAIL:`). Prints `ac` on every backend.
grabHeads :: List a -> List b -> Maybe (a, b)
grabHeads xs ys = case xs of
  Nil -> Nothing
  Cons x _ -> case ys of
    Nil -> Nothing
    Cons y _ -> Just (x, y)

main :: IO ()
main = case grabHeads (Cons "a" (Cons "b" Nil)) (Cons "c" Nil) of
  Nothing -> putStrLn "none"
  Just p -> case p of
    (x, y) -> putStrLn (x ++ y)
