-- Owning clones (core::specialize_owning_calls): `incr` and `total` only read their list, and
-- `rounds` frees each list right after the call that reads it. So those calls go to copies
-- (`incr$own0`, `total$own0`) that own the list and free each cell as they take it apart: one
-- list is alive at a time, not two, and no second walk frees it. Prints 15045000.
build :: Int -> List Int -> List Int
build n acc = if n == 0 then acc else build (n - 1) (Cons n acc)

incr :: List Int -> List Int -> List Int
incr xs acc = case xs of
  Nil -> acc
  Cons y ys -> incr ys (Cons (y + 1) acc)

total :: List Int -> Int -> Int
total xs acc = case xs of
  Nil -> acc
  Cons y ys -> total ys (acc + y)

rounds :: Int -> Int -> Int
rounds k acc = if k == 0 then acc else rounds (k - 1) (acc + total (incr (build 1000 Nil) Nil) 0)

main :: Int
main = rounds 30 0
