-- AX0914: a native `Array` copies each element in and out, and a closure cannot be copied, so
-- an array of closures is refused natively, here made through a generic function. The
-- interpreter runs it (prints 42).
fill :: Int -> a -> Array a
fill n x = newArray n x

main :: Int
main =
  let a = fill 2 (\x -> x + 1)
  in (getArray a 0) 41
