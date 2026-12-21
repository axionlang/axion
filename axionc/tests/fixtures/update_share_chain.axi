-- update_share_chain.axi — a chain of by-copy updates, every record read after
-- (`b1 = b0 { … }; b2 = b1 { … }`): the field `xs` is shared by all three and `b0` frees it.
-- `b1`, freed with a skip of what `b2` shares, cannot hand `xs` over to `b2`; `b2` took it as
-- its own and `xs b2` moved out was freed twice natively, the verifier passing it (fuzz
-- `sharing` seed 20261222). AXION_NO_HANDED_OVER_CHAIN: the old code, refused by the verifier;
-- with AXION_NO_SHARE_CHAIN too it passes again.
data P = P { n :: Int, s :: String, xs :: List Int, t :: String }

sumL :: List Int -> Int
sumL l = case l of
  Nil -> 0
  Cons y r -> y + sumL r

m :: P -> Int
m p = n p + strLen (s p) + sumL (xs p) + strLen (t p)

mk :: Int -> P
mk k = P { n = k, s = "s" ++ showInt k, xs = [k, k + 1], t = "t" }

two :: Int -> Int
two k =
  let b0 = mk k in
  let b1 = b0 { t = "", s = "w" } in
  let b2 = b1 { n = 2 } in
  m b2 + m b1 + sumL (xs b2) + m b0

shellFirst :: Int -> Int
shellFirst k =
  let b0 = mk k in
  let b1 = b0 { t = "" } in
  let b2 = b1 { n = 0, s = "x" ++ "y" } in
  m b2 + m b1 + sumL (xs b2) + m b0

-- a field moved out of the middle record, the last update of the chain still used: `b1`'s
-- skip-drop stays before `b2`'s (it waited for `b2` once, a refused leak; fuzz `sharing` seed
-- 20261232 i697)
readThenShare :: Int -> Int
readThenShare k =
  let b0 = mk k in
  let b1 = b0 { n = 0, xs = [1, 2] } in
  let b2 = b1 { s = showInt 0 } in
  m b1 + strLen (s b1) + m b2

-- the same with the field read out of the last update, not the middle one: `xs b2` does not hold
-- `b1`'s drop back either (fuzz `sharing` seed 20261236 i955)
readLast :: Int -> Int
readLast k =
  let b0 = mk k in
  let b1 = b0 { xs = [] } in
  let b2 = b1 { s = "w" } in
  strLen (s b1) + sumL (xs b2)

main :: IO ()
main = do
  putStrLn (showInt (two 2))
  putStrLn (showInt (shellFirst 3))
  putStrLn (showInt (readThenShare 4))
  putStrLn (showInt (readLast 4))
