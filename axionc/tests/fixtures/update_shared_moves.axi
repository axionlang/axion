-- Fields moved out of by-copy updates and the records they share fields with (fuzz
-- `nested_fields`, all refused before):
--   scalarSkip: `ml (om u)` consumed, `u`'s drop skipping only the `Int` it did not set
--     (AXION_NO_SCALAR_SKIP_MOVEOUT);
--   aheadBase: `u5` sharing `od`/`ot` with `u2`, which is still read before its drop hands them
--     over (AXION_NO_HANDED_OVER_AHEAD);
--   resultLeaves: `u2` outliving `u5`, which drops leaving them to it (AXION_NO_SKIP_DROP_MOVEOUT);
--   baseCopy: `od u3` consumed while `r`, sharing it, is still read: copied
--     (AXION_NO_UPDATE_BASE_COPY);
--   deadShares: `od r` moved out after `u3`, which shared it, is gone (AXION_NO_DEAD_SHARES);
--   freshUpdate: `om r` only the base of an update setting every heap field: `r` keeps its
--     fields (AXION_NO_FRESH_UPDATE_READ).
data P = P { pid :: Int, pl :: List Int }
data M = M { ps :: List P, mn :: Int, ml :: List Int, ms :: String }
data O = O { om :: M, od :: List Int, ot :: String, oc :: Int }

mkP :: Int -> P
mkP k = P k [k, k * 3]

mkM :: Int -> M
mkM k = M [mkP k, mkP (k + 1)] k [k + 2, k] ("m" ++ showInt k)

mkO :: Int -> O
mkO k = O (mkM k) [k, 2 * k, 7] ("o" ++ showInt k) k

sumL :: List Int -> Int
sumL xs = foldl (\a x -> a + x) 0 xs

wO :: O -> Int
wO o = mn (om o) + sumL (ml (om o)) + length (ps (om o)) + sumL (od o) + strLen (ot o) + oc o

go :: List Int -> List Int %1 -> Int
go xs ins = sumL xs + 13 * length ins

scalarSkip :: O -> Int
scalarSkip o =
  let u = o { om = mkM 1 } in
  go [1] (ml (om u))

aheadBase :: O -> Int
aheadBase o =
  let u2 = o { oc = 0 } in
  let u5 = u2 { om = (om u2) { ps = [mkP 4] } } in
  (wO u2) + (go [1] ((ml (om u5))))

resultLeaves :: O -> Int
resultLeaves o =
  let u2 = o { oc = 0 } in
  let u5 = u2 { om = (om u2) { ps = [mkP 4] } } in
  (wO u5) + (go [1] ((ml (om u5)))) + (wO u2)

baseCopy :: Int -> Int
baseCopy x =
  let r = mkO (x + 5) in
  let u3 = r { oc = 8 } in
  (go [1] (od u3)) + (wO r)

deadShares :: Int -> Int
deadShares x =
  let r = mkO (x + 5) in
  let u3 = r { oc = 8 } in
  (go [1] (ml (om u3))) + (go [2] (od r))

freshUpdate :: Int -> Int
freshUpdate x =
  let r = mkO x in
  let a3 = od r in
  let u5 = r { om = (om r) { ml = [2, x] } } in
  (wO u5) + (go a3 (od r))

main :: IO ()
main = do
  let o = mkO 5
  putStrLn (showInt (scalarSkip o))
  putStrLn (showInt (aheadBase o))
  putStrLn (showInt (resultLeaves o))
  putStrLn (showInt (baseCopy 1))
  putStrLn (showInt (deadShares 1))
  putStrLn (showInt (freshUpdate 2))
  putStrLn (showInt (wO o))
