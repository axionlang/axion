-- Updates of a record read out of another record (the shapes gen_fieldupd fuzzes). The update
-- shares every heap field it does not set with the record it copies, which belongs to the outer
-- record: the lowering gives it its own copies, and the verifier rejects output that does not.
--   `(st o) { n = 1 }` with `o` used again, and `(st c) { n = 100 }` of a local `c` read before
--     (axwl's shape: a use after free under Cranelift that the verifier let through)
--   a where-local returning `(st q) { … }` (its caller freed the result whole, and `q`'s fields
--     with it)
--   `if c then <fresh> else st o`: the field read is copied (was AX0911, never freed)
--   `if c then (mkIn 1) { n = 1 } else st o`: an update of a temp of the same arm is fresh
data B = B { bid :: Int, bw :: String }
data In = In { items :: List Int, bs :: List B, n :: Int, nm :: String }
data Out = Out { st :: In, ev :: List Int, tag :: String }

mkB :: Int -> B
mkB k = B k ("b" ++ showInt k)

mkIn :: Int -> In
mkIn k = In [k, k + 1] [mkB k, mkB (k + 2)] k ("in" ++ showInt k)

mkOut :: Int -> Out
mkOut k = Out (mkIn k) [k, 2 * k] ("o" ++ showInt k)

sumL :: List Int -> Int
sumL xs = foldl (\a x -> a + x) 0 xs

mIn :: In -> Int
mIn i = sumL (items i) + n i + strLen (nm i) + sumL (map (\b -> bid b + strLen (bw b)) (bs i))

mOut :: Out -> Int
mOut o = mIn (st o) + sumL (ev o) + strLen (tag o)

twice :: Out -> Int -> Int
twice o x = let a = mOut o in let r = (st o) { n = x } in a + mIn r + mOut o

viaLocal :: Out -> Int
viaLocal o = mIn (f2 o) + mOut o
  where
    f2 q = (st q) { items = Nil }

freshOrRead :: Out -> Int -> Int
freshOrRead o x = let r = if x > 1 then mkIn 1 else st o in mIn r + mOut o

updOrRead :: Out -> Int -> Int
updOrRead o x =
  let r = if x > 1 then (mkIn 1) { n = 1 } else if x > 0 then st o else (st o) { nm = "z" } in
  mIn r + mOut o + mIn r

chain :: Out -> Int
chain o = let r = ((st o) { bs = [mkB 9] }) { n = 1 } in mIn r + mOut o

main :: IO ()
main = do
  let o = mkOut 3
  putStrLn (showInt (twice o 5) ++ " " ++ showInt (mOut o))
  putStrLn (showInt (viaLocal (mkOut 2)))
  putStrLn (showInt (freshOrRead o 2) ++ " " ++ showInt (freshOrRead o 0))
  putStrLn (showInt (updOrRead o 2) ++ " " ++ showInt (updOrRead o 1) ++ " " ++ showInt (updOrRead o 0))
  putStrLn (showInt (chain o))
  let c = mkOut 7
  putStrLn (showInt (length (ev c)) ++ " " ++ showInt (length (items (st c))))
  let k0 = (st c) { n = 100 }
  putStrLn (showInt (n k0) ++ " " ++ showInt (sumL (items k0)) ++ " " ++ showInt (length (bs k0)))
