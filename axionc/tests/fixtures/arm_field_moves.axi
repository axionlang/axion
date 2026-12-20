-- A field of an owned record moved out inside one branch of a let-bound `if`, the record used
-- after the join (fuzz `nested_fields`):
--   pathArm: `r` dies inside the branches; the `else` arm's drop of it got the `then` arm's skip
--     of `od` (AXION_NO_ARM_PATH_SKIPS: that, a leak);
--   evenArm: `ot` consumed in the `then` arm only, `r` dropped after the join skipping it: the
--     `else` arm now frees `ot` first thing (AXION_NO_EVEN_ARMS: `ot` leaked on that path), and
--     the verifier sees the move complete at the join (AXION_NO_JOIN_MOVEOUT: DropOfAlias);
--   nestedArm: `ms (om r)` consumed in a branch while `om r` is read after the join: the read is
--     copied, as on a straight path (AXION_NO_JOIN_REREAD_COPY: a double free, DropOfAlias).
data M = M { ml :: List Int, ms :: String }
data O = O { om :: M, od :: List Int, ot :: String }

mkO :: Int -> O
mkO k = O (M [k, 1] "mm") [k, 3, 4] "tt"

sumL :: List Int -> Int
sumL xs = foldl (\a x -> a + x) 0 xs

eatL :: List Int %1 -> Int
eatL xs = case xs of
  Nil -> 0
  Cons x rest -> x + 2 * eatL rest

eatS :: String %1 -> Int
eatS s = 11 * strLen s

keepL :: List Int %1 -> List Int -> List Int
keepL a b = a ++ b

pathArm :: Int -> Int
pathArm x =
  let r = mkO (x + 1) in
  let n = if x > 6 then eatL (keepL [x] (od r)) else length (ml (om r)) in
  n

evenArm :: Int -> Int
evenArm x =
  let r = mkO (x + 2) in
  let n = if x > 1 then eatS (ot r) else 0 in
  let a = ml (om r) in
  n + sumL a

nestedArm :: Int -> Int
nestedArm x =
  let r = mkO (x + 2) in
  let n = if x > 1 then eatS (ms (om r)) else 0 in
  let a = ml (om r) in
  n + sumL a + length (od r)

main :: IO ()
main = do
  putStrLn (showInt (pathArm 7))
  putStrLn (showInt (pathArm 1))
  putStrLn (showInt (evenArm 3))
  putStrLn (showInt (evenArm 0))
  putStrLn (showInt (nestedArm 3))
  putStrLn (showInt (nestedArm 0))
