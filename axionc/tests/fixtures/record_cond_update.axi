-- A record bound by `let`, updated on one path and returned whole on another — the shape of every
-- state machine's step (`if … then wm { focus = w } else wm`). The update shares the record's
-- unchanged heap fields, so on its path the record frees only its shell (`drop r : T skip{…}`);
-- it was left unfreed there and moved on the other path, which the native backends refused
-- (AX0910 Unbalanced; found porting rwl). Several branches, a case on data, an effect before the
-- update, a let of a let, a scalar-only update. Also the window manager's own shapes: an update
-- whose new field is built by a call that only reads the record (`zoom`: `without` reads the list
-- and builds a new one), and an update handed on to another function while a number read out of
-- the record is still in use (`closed`: the record frees its shell only after `headOr`, whose
-- `Int` result is a value, not a pointer into the list). Interp, cranelift, --release and
-- ASan/LSan agree.
-- (Two updates in one expression reading the record again, `(s3 { n = 2 }) { xs = Cons 3 (xs s3) }`,
-- is still refused natively — safe, and written as one update here.)
foreign "libc.so.6" getpid :: I32

data S = S { xs :: List Int, label :: String, n :: Int }
data Op = Inc | Dec | Push Int | Rename String | Keep

sumL :: List Int -> Int
sumL l = case l of
  Nil -> 0
  Cons h t -> h + sumL t

score :: S -> Int
score s = sumL (xs s) * 100 + strLen (label s) * 10 + n s

oneBranch :: S -> Bool -> S
oneBranch s c =
  let s2 = s { xs = Cons 9 (xs s) } in
  if c then s2 { n = 1 } else s2

manyBranches :: S -> Int -> S
manyBranches s k =
  let s2 = s { n = n s + 1 } in
  if k == 0 then s2
  else if k == 1 then s2 { n = 100 }
  else if k == 2 then s2 { label = "two" }
  else s2 { xs = Cons k (xs s2) }

step :: S -> Op -> S
step s op =
  let s2 = s { n = n s + 0 } in
  case op of
    Inc -> s2 { n = n s2 + 1 }
    Dec -> s2 { n = n s2 - 1 }
    Push v -> s2 { xs = Cons v (xs s2) }
    Rename t -> s2 { label = t }
    Keep -> s2

withEffect :: S -> Bool -> S
withEffect s c =
  let s2 = s { label = "e" } in
  if c then do
    _ <- getpid
    s2 { n = 7 }
  else s2

chained :: S -> Bool -> S
chained s c =
  let s2 = s { n = 1 } in
  let s3 = s2 { label = "c" } in
  if c then s3 { n = 2, xs = Cons 3 (xs s3) } else s3

without :: Int -> List Int -> List Int
without x l = filter (\y -> y /= x) l

headOr :: Int -> List Int -> Int
headOr d l = case l of
  Nil -> d
  Cons y _ -> y

mk :: Int -> S
mk k = S { xs = [1, 2], label = "ab", n = k }

zoom :: S -> S
zoom s = if n s == 0 then s else s { xs = Cons (n s) (without (n s) (xs s)) }

setN :: S -> Int -> S
setN s k = if k == n s then s else s { n = k }

closed :: S -> Int -> S
closed s w =
  let s2 = s { xs = without w (xs s) } in
  if n s2 == w then setN (s2 { n = 0 }) (headOr 0 (xs s2)) else s2

run :: S -> List Op -> S
run s ops = case ops of
  Nil -> s
  Cons o rest -> run (step s o) rest

main :: IO ()
main = do
  let s = S { xs = [1, 2], label = "ab", n = 0 }
  putStrLn (showInt (score (oneBranch s True)) ++ " " ++ showInt (score (oneBranch s False)))
  putStrLn (showInt (score (manyBranches s 0)) ++ " " ++ showInt (score (manyBranches s 1)) ++ " "
    ++ showInt (score (manyBranches s 2)) ++ " " ++ showInt (score (manyBranches s 5)))
  putStrLn (showInt (score (run s [Inc, Push 4, Rename "xyz", Keep, Dec, Inc, Push 5])))
  putStrLn (showInt (score (withEffect s True)) ++ " " ++ showInt (score (withEffect s False)))
  putStrLn (showInt (score (chained s True)) ++ " " ++ showInt (score (chained s False)))
  putStrLn (showInt (score (zoom (mk 2))) ++ " " ++ showInt (score (zoom (mk 0))))
  putStrLn (showInt (score (closed (s { n = 2 }) 2)) ++ " " ++ showInt (score (closed s 2)))
  putStrLn (showInt (score s))
