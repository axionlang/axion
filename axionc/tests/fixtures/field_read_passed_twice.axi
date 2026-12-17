-- A field read handed to a function that keeps what it is given (`step` puts its state into the
-- `Out` it returns; `keepName` returns its String), and the SAME field read again afterwards:
-- `step (st o1)` twice builds two results that would both hold `o1`'s record. The first read
-- must hand out a copy, as the field still belongs to `o1`. Refused natively until such a
-- read counted as a reuse of the field (the verifier caught it: DropOfAlias); the interpreter
-- always ran it.
data St = St { xs :: List Int, n :: Int, nm :: String }

data Out = Out { st :: St, ws :: List Int }

step :: St -> List Int -> Out
step s ks = case ks of
  Nil -> Out s Nil
  Cons k rest -> step (s { n = n s + k, xs = Cons k (xs s) }) rest

keepName :: String -> Int -> String
keepName s k = if k > 0 then s else s ++ "!"

main :: IO ()
main = do
  let o1 = step (St [1, 2] 0 "one") [1]
  let a = step (st o1) [2]
  let b = step (st o1) [3, 4]
  putStrLn (showInt (n (st a) + n (st b) + length (xs (st b)) + length (xs (st o1))))
  let s1 = st b
  let p = keepName (nm s1) 1
  let q = keepName (nm s1) 0
  putStrLn (p ++ " " ++ q ++ " " ++ nm (st b))
