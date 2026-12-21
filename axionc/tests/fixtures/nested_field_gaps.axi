-- nested_field_gaps.axi — the nested-field shapes the overnight fuzz (seeds 20261222–31,
-- `nested_fields`) found refused natively, one function each. Every one was safe (refused by the
-- verifier, AX0910/AX0911) and now compiles: the knob named above a function brings its refusal
-- back (tests/run.rs `nested_field_gaps_compile`; ASan/LSan in sanitize.sh).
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

wM :: M -> Int
wM m = length (ps m) + mn m + sumL (ml m) + strLen (ms m)

wO :: O -> Int
wO o = wM (om o) + sumL (od o) + strLen (ot o) + oc o

eatL :: List Int %1 -> Int
eatL xs = case xs of
  Nil -> 0
  Cons x rest -> x + 2 * eatL rest

eatS :: String %1 -> Int
eatS s = 11 * strLen s

keepL :: List Int -> List Int -> List Int
keepL a b = a ++ b

findP :: Int -> List P -> Maybe P
findP i xs = find (\p -> pid p == i) xs

go :: List Int -> List Int %1 -> Int
go xs ins = sumL xs + 13 * eatL ins

lend :: List Int -> List Int -> Int
lend xs ins = sumL xs + 13 * length ins

mP :: Maybe P -> Int
mP m = case m of
  Just p -> wP p
  Nothing -> 0 - 1

-- AXION_NO_EARLIER_PIECE_COPY (i552): `ml (om r)` given away, a piece of the other `om r` used
earlierPiece :: Int -> Int
earlierPiece x =
  let r = mkO (x + 7) in
  let a2 = ms (om r) in
  let n3 = sumL (keepL [x] (ml (om r))) in
  n3 + strLen a2

-- AXION_NO_ALIAS_SELF_PIECE (i554): `ml` moved out of the second `om r` while the first is used
selfPiece :: Int -> Int
selfPiece x =
  let r = mkO (x + 5) in
  let a2 = om r in
  let a3 = ml (om r) in
  wM a2 + length a3

-- AXION_NO_MOVEOUT_ARM_READS (i1838, verifier): an arm reading other fields between a field's
-- early move-out and its record's skip-drop
armReads :: Int -> Int
armReads x =
  let r = mkO (x + 8) in
  let n1 = eatL (od r) in
  let n3 = if x > 1 then length (ml (om r)) else 0 in
  n3 + n1 + strLen (ot r)

-- AXION_NO_ALIAS_SHARER (i792): `om r` moved out while an update sharing `om` is used on
aliasSharer :: Int -> Int
aliasSharer x =
  let r = mkO (x + 9) in
  let u2 = r { od = [7] } in
  let a3 = om r in
  let a5 = ps (om r) in
  wM a3 + wO u2 + sumL (map wP a5)

-- AXION_NO_JOIN_PIECE_ROOT (i710): a part given away in an arm, a piece of its record used after
joinRoot :: Int -> Int
joinRoot x =
  let r = mkO (x + 5) in
  let a1 = od r in
  let n3 = if x > 0 then eatL (keepL [x] (ml (om r))) else length (ps (om r)) in
  n3 + sumL a1

-- AXION_NO_SKIP_MOVEOUT_PIECES (i465): a second field moved out of a record already skip-dropped,
-- a nested piece still used
skipPieces :: Int -> Int
skipPieces x =
  let r = mkO (x + 4) in
  let a3 = ml (om r) in
  let n5 = eatS (ot r) in
  n5 + length (od r) + sumL a3

-- AXION_NO_SHARE_DESC (i392, verifier): the update of a freed update still shares a slot
shareDesc :: Int -> Int
shareDesc x =
  let r = mkO (x + 9) in
  let u1 = r { ot = "u8" } in
  let a3 = ps (om r) in
  let u4 = u1 { ot = "u1" } in
  let n5 = if x > 4 then strLen (ms (om u1)) else mP (findP x (ps (om u1))) in
  wO u1 + mP (findP x a3) + wO u4 + n5

-- AXION_NO_HANDED_OVER_ARMS (i463): a base freed in every arm of a `case` hands its shared
-- fields to the update
armsHanded :: Int -> Int
armsHanded x =
  let r = mkO (x + 9) in
  let u3 = r { om = (om r) { ml = [8, x] } } in
  let n5 = (case findP (x + 3) (ps (om r)) of
          Just p -> wP p + sumL (pl p)
          Nothing -> sumL (ml (om r))) in
  wO u3 + n5 + eatL (ml (om u3))

-- AXION_NO_SWAP_MOVED_SHARED (i1895): a shared field moved out of the update dropped last
movedShared :: Int -> Int
movedShared x =
  let r = mkO (x + 0) in
  let u1 = r { oc = 3 } in
  let a3 = ml (om u1) in
  wO u1 + go a3 (od u1)

-- AXION_NO_SHARER_PIECE_COPY (i2443): a part of a shared field given away beside a piece of the
-- update sharing it
sharerPiece :: Int -> Int
sharerPiece x =
  let r = mkO (x + 8) in
  let u1 = r { od = [4] } in
  let a2 = ml (om u1) in
  wO u1 + go a2 (ml (om r))

-- AXION_NO_EARLIER_BASE_READ (i2163): a field of an update given away while a read of it from
-- the base it shares it with is used
baseRead :: Int -> Int
baseRead x =
  let r = mkO (x + 3) in
  let n1 = wO r in
  let a3 = od r in
  let u4 = r { om = (om r) { ml = [9, x] } } in
  let n5 = eatS (ms (om r)) in
  wO u4 + n1 + n5 + go a3 (od u4)

-- AXION_NO_EARLY_HEIR (i2207, verifier): the read that took a slot early, freed since, is still
-- its owner at the record's skip-drop
earlyHeir :: Int -> Int
earlyHeir x =
  let r = mkO (x + 9) in
  let u1 = r { om = (om r) { ml = [6, x] } } in
  let n2 = (case findP (x + 1) (ps (om r)) of
          Just p -> wP p + sumL (pl p)
          Nothing -> sumL (od r)) in
  let a3 = ms (om r) in
  let n4 = if x > 1 then length (od u1) else sumL (map wP (ps (om u1))) in
  n4 + n2 + wO u1 + strLen a3

-- a field of the base read before its update and lent after it: `r` frees what its update
-- leaves it, the read borrows it (no knob: a shape the fixes above must keep compiling)
sharerFreed :: Int -> Int
sharerFreed x =
  let r = mkO (x + 3) in
  let n1 = wO r in
  let n2 = eatL (keepL [x] (od r)) in
  let a3 = od r in
  let u4 = r { om = (om r) { ml = [9, x] } } in
  let n5 = eatS (ms (om r)) in
  wO u4 + n1 + n2 + n5 + lend a3 (od u4)

main :: IO ()
main = do
  putStrLn (showInt (earlierPiece 8))
  putStrLn (showInt (selfPiece 8))
  putStrLn (showInt (armReads 8 + armReads 0))
  putStrLn (showInt (aliasSharer 2))
  putStrLn (showInt (joinRoot 3 + joinRoot 0))
  putStrLn (showInt (skipPieces 2))
  putStrLn (showInt (shareDesc 8 + shareDesc 1))
  putStrLn (showInt (armsHanded 2 + armsHanded 5))
  putStrLn (showInt (movedShared 2 + movedShared 5))
  putStrLn (showInt (sharerPiece 2))
  putStrLn (showInt (baseRead 2))
  putStrLn (showInt (earlyHeir 2 + earlyHeir 0))
  putStrLn (showInt (sharerFreed 2))
