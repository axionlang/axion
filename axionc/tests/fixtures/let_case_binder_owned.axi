-- A `case` bound by a `let` (not in tail position) whose arm takes the scrutinee's element over
-- and both hands it to a function and reads a field of it (`wP p + length (pl p)`): the arm frees
-- the Maybe's shell, so `p` is the arm's to free. It was freed nowhere (AX0911); with
-- AXION_NO_LET_CASE_BINDERS=1 the verifier refuses the leak. Fuzz `nested_fields`.
data P = P { pid :: Int, pl :: List Int }
data M = M { ps :: List P, ml :: List Int }

wP :: P -> Int
wP p = pid p + length (pl p)

findP :: Int -> List P -> Maybe P
findP i xs = find (\p -> pid p == i) xs

mkP :: Int -> Maybe P
mkP i = if i > 0 then Just (P i [i, i]) else Nothing

found :: M -> Int -> Int
found m x =
  let n = (case findP x (ps m) of
            Just p -> wP p + length (pl p)
            Nothing -> length (ml m)) in
  n * 10

made :: Int -> Int
made x =
  let n = (case mkP x of
            Just p -> length (pl p) + wP p
            Nothing -> 0) in
  n + 1

main :: IO ()
main = do
  let m = M [P 1 [2], P 2 [3, 4]] [5]
  putStrLn (showInt (found m 2))
  putStrLn (showInt (found m 9))
  putStrLn (showInt (made 3))
  putStrLn (showInt (made 0))
