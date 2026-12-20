-- An update of a getter's result (`(getSt o) { items = … }`): the result shares the record's other
-- heap fields with `o`, which only lends them, so whoever frees the result must skip them. The
-- base was taken for an owned parameter dying at its update, the result was made their owner and
-- handed to an owning copy of `mIn`, which freed them under `o` (a use after free, found by the
-- fuzzer: seed 2029). The verifier now refuses such a result handed on whole.
data B = B { bid :: Int, bw :: String }

data In = In { items :: List Int, bs :: List B, n :: Int, nm :: String, more :: List Int }

data Out = Out { st :: In, ev :: List Int, tag :: String }

mkB :: Int -> B
mkB k = B k ("b" ++ showInt k)

mkIn :: Int -> In
mkIn k = In [k, k + 1] [mkB k, mkB (k + 2)] k ("in" ++ showInt k) [3 * k]

mkOut :: Int -> Out
mkOut k = Out (mkIn k) [k, 2 * k] ("o" ++ showInt k)

sumL :: List Int -> Int
sumL xs = foldl (\a x -> a + x) 0 xs

mIn :: In -> Int
mIn i = sumL (items i) + n i + strLen (nm i) + sumL (map (\b -> bid b + strLen (bw b)) (bs i))

mOut :: Out -> Int
mOut o = mIn (st o) + sumL (ev o) + strLen (tag o)

getSt :: Out -> In
getSt o = st o

f1 :: Out -> Int
f1 o = mIn ((getSt o) { items = [9] }) + mOut o

main :: IO ()
main = do
  let o = mkOut 9
  putStrLn (showInt (f1 o))
  putStrLn (showInt (mOut o))
