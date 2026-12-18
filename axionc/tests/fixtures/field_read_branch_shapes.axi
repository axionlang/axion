-- A record read (one of its fields, then a field of that) in a condition or before a branch, and
-- the record updated by copy in the arms, or two different updates of it in two arms: each was
-- refused natively before (AX0910: the read took the record out of the owned set, and the arm
-- updating it left it unfreed; two arms' updates shared different fields, and one base drop
-- skipped the other arm's). Run natively, under ASan/LSan in sanitize.sh.
data P = P { pa :: Int, pb :: Int, pn :: String }
data S = S { sx :: Int, sq :: P, sn :: String }

showS :: S -> String
showS r = case r of
  S x p n -> showInt x ++ " " ++ showInt (pa p) ++ " " ++ pn p ++ " " ++ n

-- a field of a field in the condition, the record updated in one arm and returned in the other
bumped :: S %1 -> S
bumped s = if pa (sq s) > 0 then s { sx = 7 } else s

-- the same with a new record in the other arm
fresh :: S %1 -> S
fresh s = if pa (sq s) > 0 then s { sx = 7 } else S 0 (P 0 0 "z") "z"

-- the read bound first, its fresh copy put back in one arm
recopied :: S %1 -> S
recopied s = do
  let p = sq s
  if pa p > 0 then s { sq = p { pa = 1, pn = "c" } } else s

-- the read used in an arm that never names the record again
summed :: S %1 -> Int
summed s = do
  let p = sq s
  if sx s > 0 then pa p + pb p else 0

-- the read's fresh copy in a new record in one arm, the record itself in the other
moved :: S %1 -> S
moved s = do
  let p = sq s
  if pa p > 1 then S 0 (p { pn = "d" }) "e" else s

-- two arms, two different updates (each result shares different fields with the record)
either2 :: S %1 -> S
either2 s = if pa (sq s) > 0 then s { sn = "new" } else s { sq = P 9 9 "q" }

-- the same on an update's result
chained :: S %1 -> S
chained s = do
  let t = s { sn = "a" }
  if pa (sq t) > 1 then t { sq = P 7 7 "q" } else t { sn = "c" }

-- three arms of a case on the read
cased :: S %1 -> S
cased s = do
  let p = sq s
  case pa p of
    0 -> s
    2 -> s { sq = p { pn = "two" } }
    _ -> S (pb p) (P 1 1 "x") (sn s)

mk :: Int -> S
mk k = S k (P k 3 "p") "s"

main :: IO ()
main = do
  putStrLn (showS (bumped (mk 2)) ++ " | " ++ showS (bumped (mk 0)))
  putStrLn (showS (fresh (mk 2)) ++ " | " ++ showS (fresh (mk 0)))
  putStrLn (showS (recopied (mk 2)) ++ " | " ++ showS (recopied (mk 0)))
  putStrLn (showInt (summed (mk 2)) ++ " | " ++ showInt (summed (mk 0)))
  putStrLn (showS (moved (mk 2)) ++ " | " ++ showS (moved (mk 0)))
  putStrLn (showS (either2 (mk 2)) ++ " | " ++ showS (either2 (mk 0)))
  putStrLn (showS (chained (mk 2)) ++ " | " ++ showS (chained (mk 0)))
  putStrLn (showS (cased (mk 0)) ++ " | " ++ showS (cased (mk 2)) ++ " | " ++ showS (cased (mk 5)))
