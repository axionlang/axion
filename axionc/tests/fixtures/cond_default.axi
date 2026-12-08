-- An owned value handed out by one branch of a let-bound conditional and replaced by a fresh one
-- on the other — a default for an empty list, `let ks = reverse l in if length ks == 0 then [9]
-- else ks` — and a record rebuilt from such pieces, its every heap field set anew, the
-- conditionals in between reading a scalar field of it (`if … then keyTable (modk wm) else ks`,
-- the end of a config fold). Both were refused natively (AX0910 Unbalanced; found porting rwl's
-- config reader): the branch that does not hand the value out now frees it, for any heap type
-- (it was String and Integer only), and the record is freed whole after its update. Interp,
-- cranelift, --release and ASan/LSan agree.
data W = W { xs :: List Int, ys :: List Int, n :: Int }

orDefault :: List Int -> List Int
orDefault l = let ks = reverse l in let y = if length ks == 0 then [9] else ks in y

consed :: List Int -> List Int
consed l = let ks = reverse l in Cons 1 (if length ks == 0 then [9] else ks)

inRecord :: W -> W
inRecord w = let ks = reverse (xs w) in w { xs = if length ks == 0 then [9] else ks }

-- every heap field set anew; the conditionals read `n w`
finish :: W -> W
finish w =
  let a = reverse (xs w) in
  let b = reverse (ys w) in
  w { xs = if length a == 0 then [n w] else a, ys = if length b == 0 then [n w + 1] else b }

-- a fold over a list, finished as above at its end
build :: W -> List Int -> W
build w l = case l of
  Nil -> finish w
  Cons h t -> build (w { xs = Cons h (xs w) }) t

sumL :: List Int -> Int
sumL l = case l of
  Nil -> 0
  Cons h t -> h + 10 * sumL t

main :: IO ()
main = do
  putStrLn (showInt (sumL (orDefault [3, 4])) ++ " " ++ showInt (sumL (orDefault [])))
  putStrLn (showInt (sumL (consed [3, 4])) ++ " " ++ showInt (sumL (consed [])))
  let w = inRecord (W { xs = [1, 2], ys = [], n = 5 })
  let v = inRecord (W { xs = [], ys = [7], n = 5 })
  putStrLn (showInt (sumL (xs w)) ++ " " ++ showInt (sumL (xs v)) ++ " " ++ showInt (sumL (ys v)))
  let f = build (W { xs = [], ys = [2, 3], n = 6 }) [1, 2]
  let g = build (W { xs = [], ys = [], n = 6 }) []
  putStrLn (showInt (sumL (xs f)) ++ " " ++ showInt (sumL (ys f)) ++ " " ++ showInt (sumL (xs g))
    ++ " " ++ showInt (sumL (ys g)))
