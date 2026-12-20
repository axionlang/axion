-- field_piece_moves.axi — fields moved out of a record while another piece of it is still in
-- use (fuzz `nested_fields`, seed 20261220): each shape was refused natively (AX0910) where the
-- interpreter ran it. The compiler now copies, waits or hands the field over instead:
--   earlier   the field read twice, the second read consumed while the first is still used:
--             the consumed one is a copy (AXION_NO_EARLIER_READ_COPY)
--   moved     a field consumed out of a record before a by-copy update of it, the update's
--             result read after the record's drop: the result frees the fields they share
--             (AXION_NO_SWAP_KEEPS_MOVED), also when it is freed in an `if`'s arms
--             (AXION_NO_SWAP_ARM_DROPS)
--   sibling   a field moved out of a record at its last mention while another of its fields,
--             read before, is still used: the record is freed after that use
--             (AXION_NO_PIECE_LIVE_DROP)
--   shared    …and while a by-copy update of it sharing a heap field is still used; the
--             verifier lets the read that took the field own it after it is freed
--             (AXION_NO_DEAD_HEIR)
--   inArm     a field read before an `if` and used after it, read again and given away in
--             an arm: the arm's is a copy (AXION_NO_EARLIER_READ_COPY)
--   liveRoot  a part of a piece given away while the piece's record is still used: a copy
--             (AXION_NO_LIVE_ROOT_PIECE)
--   sharedPart a part of a field the base of a by-copy update shares with it, given away
--             while the update is used on: natively it was freed twice, and the verifier passed
--             it (AXION_NO_SHARER_COPY: copied no more; AXION_NO_SHARED_NESTED_KILL: unseen)
--   sharedField the field itself (AXION_NO_SHARER_COPY: refused)
--   armPiece  a part of a piece given away in an arm, its record read after the join
--             (AXION_NO_LIVE_ROOT_PIECE)
data M2 = M2 { qs :: List Int, ql :: List Int }
data O2 = O2 { qm :: M2, qd :: List Int }
data M = M { ps :: List Int, ms :: String }
data O = O { om :: M, od :: List Int, ot :: String }

sumL :: List Int -> Int
sumL xs = foldl (\a x -> a + x) 0 xs

keepL :: List Int -> List Int -> List Int
keepL a b = a ++ b

eatL :: List Int %1 -> Int
eatL xs = case xs of
  Nil -> 0
  Cons x rest -> x + 2 * eatL rest

wO :: O -> Int
wO o = sumL (ps (om o)) + strLen (ms (om o)) + sumL (od o) + strLen (ot o)

mk :: Int -> O
mk k = O (M [k, 1] "m") [k, 3] "t"

earlier :: Int -> Int
earlier x =
  let r = mk x in
  let a1 = od r in
  let n3 = sumL (keepL [1] (od r)) in
  sumL a1 + n3

moved :: Int -> Int
moved x =
  let r = mk x in
  let n1 = eatL (od r) in
  let u2 = r { od = [0] } in
  length (ps (om u2)) + length (od u2) + n1

movedArms :: Int -> Int
movedArms x =
  let r = mk x in
  let n1 = eatL (od r) in
  let u2 = r { od = [0] } in
  let n4 = if x > 3 then length (od u2) else length (ps (om u2)) in
  n4 + n1

sibling :: Int -> Int
sibling x =
  let r = mk x in
  let a1 = od r in
  let n2 = length (od r) in
  let n3 = sumL (keepL [1] (ps (om r))) in
  n3 + n2 + sumL a1

shared :: Int -> Int
shared x =
  let r = mk x in
  let u1 = r { om = (om r) { ps = [6] } } in
  let n2 = wO u1 in
  let a5 = ps (om r) in
  n2 + wO u1 + length a5

inArm :: Int -> Int
inArm x =
  let r = mk x in
  let a1 = om r in
  let n5 = if x > 6 then sumL (keepL [x] (ps (om r))) else length (ps (om r)) in
  n5 + sumL (ps a1)

liveRoot :: Int -> Int
liveRoot x =
  let r = O2 (M2 [1, 2] [x, 4]) [5] in
  let n2 = (case find (\p -> p == x) (qs (qm r)) of
          Just p -> p
          Nothing -> length (ql (qm r))) in
  let n3 = eatL (ql (qm r)) in
  length (qd r) + n3 + n2

eatS :: String %1 -> Int
eatS s = 11 * strLen s

goL :: List Int -> List Int %1 -> Int
goL xs ins = sumL xs + 13 * length ins

sharedPart :: Int -> Int
sharedPart x =
  let r = mk x in
  let u1 = r { ot = "u6" } in
  let n4 = goL [x] (ps (om r)) in
  n4 + wO u1

sharedField :: Int -> Int
sharedField x =
  let r = mk x in
  let u1 = r { ot = "u6" } in
  let n4 = goL [x] (od r) in
  n4 + wO u1

armPiece :: Int -> Int
armPiece x =
  let r = mk x in
  let n5 = if x > 5 then eatS (ms (om r)) else length (ps (om r)) in
  n5 + sumL (od r)

main :: IO ()
main = do
  putStrLn (showInt (earlier 4))
  putStrLn (showInt (moved 8))
  putStrLn (showInt (movedArms 8) ++ " " ++ showInt (movedArms 1))
  putStrLn (showInt (sibling 5))
  putStrLn (showInt (shared 1))
  putStrLn (showInt (inArm 8) ++ " " ++ showInt (inArm 2))
  putStrLn (showInt (liveRoot 9) ++ " " ++ showInt (liveRoot 2))
  putStrLn (showInt (sharedPart 3) ++ " " ++ showInt (sharedField 3))
  putStrLn (showInt (armPiece 8) ++ " " ++ showInt (armPiece 1))
