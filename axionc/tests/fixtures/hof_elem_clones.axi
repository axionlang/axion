-- hof_elem_clones.axi — a higher-order function that BORROWS its lists and hands their elements to
-- a closure the higher-order specialization could not compile in (a lambda keeping its arguments,
-- a lambda inside a generic function): the generic body gave the closure the caller's elements,
-- which it kept or freed (the closure owns what it is given), and the caller freed them again.
-- `zip` over Strings or tuples, `zipWith (\a b -> (a, b))`, `mapMaybe (\s -> Just s)`, `any` with a
-- lambda freeing its argument in a generic function: all freed twice natively, unseen by the
-- verifier. Now each such function is cloned at its elements' types (where the element is copied
-- for the closure), and so is a generic function calling one; the verifier refuses a call that
-- still reaches the generic body at a heap element type. ASan/LSan in sanitize.sh.
pairs :: List a -> List b -> List (a, b)
pairs xs ys = zipWith (\a b -> (a, b)) xs ys

anyOf :: List a -> Bool
anyOf xs = any (\s -> length (Cons s Nil) > 5) xs

sizes :: List a -> List Int
sizes xs = mapMaybe (\s -> Just 1) xs

pairUp :: List a -> List b -> Int
pairUp xs ys = length (zip xs ys)

-- axwl's tokens: requests numbered, then zipped with fresh names
given :: Int -> List (Int, Int) -> List ((Int, Int), String)
given n asked = do
  let toks = map (\k -> "t-" ++ showInt (n + k)) (range 0 (length asked - 1))
  zip asked toks

main :: IO ()
main = do
  let ss = [strAppend "a" "x", strAppend "b" "y"]
  let ts = [(1, 20), (2, 21)]
  let z1 = zip ts ss
  _ <- mapM_ (\p -> putStrLn (showInt (fst (fst p)) ++ " " ++ snd p)) z1
  let z2 = zipWith (\a b -> (a, b)) ss ss
  _ <- mapM_ (\p -> putStrLn (fst p ++ snd p)) z2
  let m = mapMaybe (\s -> if strLen s > 1 then Just (s, 1) else Nothing) ss
  putStrLn (showInt (length m + length (pairs ts ss) + length (sizes ss)))
  putStrLn (if anyOf ss then "any" else "none")
  putStrLn (showInt (pairUp ss ts + length ss + length ts))
  _ <- mapM_ (\p -> putStrLn (showInt (snd (fst p)) ++ " " ++ snd p)) (given 0 ts)
  putStrLn "end"
