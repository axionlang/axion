-- Allocation-heavy kernel (after the Benchmarks Game's binary-trees): build and walk ~68M tree
-- nodes, each an individual heap allocation, while one long-lived tree of depth 18 stays alive.
-- Axion frees every tree as `check` consumes it (no GC, no arena); C uses malloc/free, Rust Box,
-- Haskell its garbage collector.
data Tree = Leaf | Node Tree Tree

make :: Int -> Tree
make d = if d == 0 then Node Leaf Leaf else Node (make (d - 1)) (make (d - 1))

check :: Tree -> Int
check t = case t of
  Leaf -> 0
  Node l r -> 1 + check l + check r

pow2 :: Int -> Int
pow2 k = if k == 0 then 1 else 2 * pow2 (k - 1)

sumChecks :: Int -> Int -> Int -> Int
sumChecks d i acc = if i == 0 then acc else sumChecks d (i - 1) (acc + check (make d))

depths :: Int -> Int -> Int -> Int
depths d maxD acc =
  if d > maxD then acc else depths (d + 2) maxD (acc + sumChecks d (pow2 (maxD - d + 4)) 0)

main :: Int
main =
  let long = make 18 in
  let s = depths 4 18 0 in
  s + check long
