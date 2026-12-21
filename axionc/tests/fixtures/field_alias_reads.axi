-- field_alias_reads.axi — a field read twice (`om r`), a piece taken through the first read
-- (`a1 = ms (om r)`), the field moved out through the second (`ps (om r)` at `r`'s last mention):
-- the moved-out `om` was freed with its `ms` while `a1` was still read, natively a use after
-- free printing garbage, which the verifier passed (fuzz `nested_fields`, seeds 20261224 i1672
-- and 20261227 i1150). AXION_NO_ALIAS_PIECES: the old code, refused by the verifier; with
-- AXION_NO_ALIAS_HEIR_KILL too it passes again.
data P = P { pid :: Int, pw :: String, pl :: List Int }
data M = M { ps :: List P, mn :: Int, ml :: List Int, ms :: String }
data O = O { om :: M, od :: List Int, ot :: String, oc :: Int }

mkP :: Int -> P
mkP k = P k ("p" ++ showInt k) [k, k * 3]

mkM :: Int -> M
mkM k = M [mkP k, mkP (k + 1)] k [k + 2, k] ("m" ++ showInt k)

mkO :: Int -> O
mkO k = O (mkM k) [k, 2 * k, 7] ("o" ++ showInt k) k

sumL :: List Int -> Int
sumL xs = foldl (\a x -> a + x) 0 xs

wP :: P -> Int
wP p = pid p + strLen (pw p) + sumL (pl p)

keepL :: List Int -> List Int -> List Int
keepL a b = a ++ b

go :: List Int -> List Int -> Int
go xs ins = sumL xs + 13 * length ins

aliased :: Int -> Int
aliased x =
  let r = mkO (x + 7) in
  let a1 = ms (om r) in
  let n2 = go [x] (keepL [1] (od r)) in
  let a3 = ps (om r) in
  n2 + sumL (map wP a3) + strLen a1

main :: IO ()
main = do
  putStrLn (showInt (aliased 8))
  putStrLn (showInt (aliased 1))
