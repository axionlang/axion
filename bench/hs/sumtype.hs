{-# LANGUAGE BangPatterns #-}
data Dir = North | East | South | West

turn :: Dir -> Dir
turn North = East
turn East = South
turn South = West
turn West = North

val :: Dir -> Int
val North = 0
val East = 1
val South = 2
val West = 3

fromInt :: Int -> Dir
fromInt n = case n `rem` 4 of
  0 -> North
  1 -> East
  2 -> South
  _ -> West

inner :: Dir -> Int -> Int -> Int
inner !_ !acc 0 = acc
inner d acc n = inner (turn d) ((acc + val d) `rem` 1000000) (n - 1)

outer :: Int -> Int -> Int
outer !acc 0 = acc
outer !acc k = outer ((acc + inner (fromInt k) 0 50000) `rem` 2147483647) (k - 1)

main :: IO ()
main = print (outer 0 4000)
