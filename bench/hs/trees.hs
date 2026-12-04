{-# LANGUAGE BangPatterns #-}
-- Binary-trees allocation kernel: the Haskell tier for bench/trees.axi (garbage-collected).
data Tree = Leaf | Node !Tree !Tree

make :: Int -> Tree
make 0 = Node Leaf Leaf
make d = Node (make (d - 1)) (make (d - 1))

check :: Tree -> Int
check Leaf = 0
check (Node l r) = 1 + check l + check r

main :: IO ()
main = do
  let long = make 18
  long `seq` return ()
  let sumChecks !acc _ 0 = acc
      sumChecks !acc d i = sumChecks (acc + check (make d)) d (i - 1 :: Int)
      s = sum [sumChecks 0 d (2 ^ (18 - d + 4)) | d <- [4, 6 .. 18]]
  print (s + check long)
