-- A list `++` whose elements own heap values (records with a list, Strings), handed to a
-- function that only reads it: the caller frees the result. `++` lowers to the prelude's
-- `append :: List a -> List a -> List a`, whose result was keyed `List`, the bare
-- constructor, so that free released the cells and none of the elements (a leak natively, the
-- verifier silent: a bare key agreed with any `List$…`). The result is now keyed at its
-- inferred type, and the verifier gives a call returning a parameter's type that argument's
-- key, refusing a drop at the bare one.
data M = M { obj :: Int, ags :: List Int }

size :: List M -> Int
size ms = foldl (\a m -> a + obj m + length (ags m)) 0 ms

main :: IO ()
main = do
  putStrLn (showInt (size (map (\k -> M k [k, k]) [1, 2, 3] ++ [M 9 []])))
  let names = ["a" ++ showInt 1, "b"] ++ map (\k -> showInt k) [2, 3]
  putStrLn (showInt (length names))
