-- A value both captured by a lambda handed to a call and given to that call (`foldr`'s
-- accumulator): the lambda frees the accumulator, then reads its capture — freed. The verifier
-- reports it (UseAfterFree); it missed it while the clone was mis-typed (and so refused anyway).
keepLast :: a -> List b -> a
keepLast v xs = foldr (\x acc -> v) v xs

main :: IO ()
main = putStrLn (keepLast ("last" ++ "!") [1, 2, 3])
