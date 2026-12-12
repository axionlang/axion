-- A function that owns two nested tuples and hands their inner fields to a consuming call on
-- one path: both outer drops skip that slot, and the other path frees the fields. The outer
-- drop placement used to rebuild the inner tuple's drop without its skip (a double free of `b1`,
-- refused natively once the verifier tied tuple fields to their slots).
eqIS :: (Int, String) %1 -> (Int, String) %1 -> Int
eqIS x y = case x of
  (a0, a1) -> case y of
    (b0, b1) -> if a0 == b0 then strCmp a1 b1 + 1 else 0

eqN :: (Int, (Int, String)) %1 -> (Int, (Int, String)) %1 -> Int
eqN x y = case x of
  (a0, a1) -> case y of
    (b0, b1) -> if a0 == b0 then eqIS a1 b1 else 0

mk :: Int -> (Int, (Int, String))
mk n = (n, (n, strAppend "s" ""))

loop :: Int -> Int -> Int
loop i acc = if i == 0 then acc else loop (i - 1) (acc + eqN (mk i) (mk i))

main :: IO ()
main = putStrLn (show (loop 100 0))
