-- An owned local record that dies inside a `let`-bound conditional: a field of it (one or two
-- levels down) consumed on one branch and only read on the other. The record must be taken apart
-- on each branch as in a tail conditional (`drop r : O skip{0}`, then the inner record), not freed
-- whole after its last mention: two levels down that freed the list `eatL` was then handed (a use
-- after free, AX0910), one level down the list read on the other branch leaked (AX0911). With
-- AXION_NO_LET_COND_DYING=1 the verifier refuses both. Fuzz `nested_fields`.
data P = P { pid :: Int, pl :: List Int }
data M = M { ps :: List P, ml :: List Int }
data O = O { om :: M, od :: List Int }

mkO :: Int -> O
mkO k = O (M [P k [k]] [k, 1, 2]) [k, 4]

eatL :: List Int %1 -> Int
eatL xs = case xs of
  Nil -> 0
  Cons x rest -> x + 2 * eatL rest

nested :: Int -> Int
nested x =
  let r = mkO x in
  let n = if x > 2 then eatL (ml (om r)) else length (ps (om r)) in
  n + 100

flat :: Int -> Int
flat x =
  let r = mkO x in
  let n = if x > 2 then eatL (od r) else length (od r) in
  n + 200

main :: IO ()
main = do
  putStrLn (showInt (nested 1))
  putStrLn (showInt (nested 5))
  putStrLn (showInt (flat 1))
  putStrLn (showInt (flat 5))
