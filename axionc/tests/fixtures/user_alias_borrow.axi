-- A USER-DEFINED element-aliasing borrower over heap element types. `grabHeads` does NOT mark its
-- list params `%1`, so the lists are BORROWED: it returns their heads embedded in an owned
-- `Just (x, y)`. With one such type variable the function is cloned per heap type and the clone
-- copies the element (`borrowed_interior_return.axi`); with two (`a` and `b`) it is not cloned,
-- so the heads alias elements of the still-owned inputs and the caller would free the inputs AND
-- the result, a double free. Both nets fire: AX0912 REJECTS native compilation, and the
-- drop-balance verifier independently reports the corruption (`FAIL:`). Interp runs it (Rust
-- Drop, no aliasing hazard) → prints `ac`.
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
