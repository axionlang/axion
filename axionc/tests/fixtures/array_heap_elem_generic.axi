-- An `Array` of heap values made through a generic function (`fill :: Int -> a -> Array a`,
-- whose element type is fixed only at the call). The native backends clone `fill` at
-- `List Int` (`fill$arr$List$Int`), so `newArray` stores a copy in each slot and each
-- `getArray` reads its own copy: two consuming reads free two different lists. It used to be
-- refused (AX0914); every backend prints 4.
mk :: Int -> List Int
mk n = Cons n (Cons (n + 1) Nil)

fill :: Int -> a -> Array a
fill n x = newArray n x

main :: Int
main =
  let a = fill 3 (mk 1)
  in length (reverse (getArray a 0)) + length (reverse (getArray a 1))
