-- A record that dies in a let-bound `case`: one arm reads a field of it (`od r`) and frees the rest
-- (`drop r : O skip{1}`), the other reads none. With the owning clone of `wP` that arm got the
-- same skip, freeing `od` nowhere (LSan); the verifier now sees a skipped field nobody took and
-- refuses that version. The arm-path skips now keep the skip out of that arm at the source; with
-- them off (AXION_NO_ARM_PATH_SKIPS=1) and the refused version kept (AXION_OWNING_KEEP_REFUSED=1)
-- it reports the leak; without the check (AXION_NO_SKIP_UNTAKEN_LEAK=1) it did not. Fuzz
-- `nested_fields`.
data P = P { pid :: Int, pl :: List Int }
data M = M { ps :: List P, ml :: List Int }
data O = O { om :: M, od :: List Int }

mkO :: Int -> O
mkO k = O (M [P k [k], P (k + 1) [k, 2]] [k, 1]) [k, 3, 4]

wP :: P -> Int
wP p = pid p + length (pl p)

sumL :: List Int -> Int
sumL xs = foldl (\a x -> a + x) 0 xs

findP :: Int -> List P -> Maybe P
findP i xs = find (\p -> pid p == i) xs

f1 :: M -> Int -> Int
f1 m x =
  let r = mkO x in
  let n = (case findP x (ps (om r)) of
            Just p -> wP p + sumL (pl p)
            Nothing -> sumL (od r)) in
  n + length (ml m)

main :: IO ()
main = do
  let m = M [] [1, 2]
  putStrLn (showInt (f1 m 3))
  putStrLn (showInt (f1 m 0))
