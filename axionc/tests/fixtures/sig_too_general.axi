-- sig_too_general.axi — AX0205: a signature's type variable fixed by the body. `inc :: a -> a`
-- promises any type, but `x + 1` makes `a` an `Int` (no overloaded literals); accepted before,
-- `inc 2.5` was compiled as Int addition on a Float's bits (2.5000000000000004). And two
-- variables the body makes one (`pick :: a -> b -> a` returning the `b`).
inc :: a -> a
inc x = x + 1

pick :: a -> b -> a
pick x y = y

main :: IO ()
main = putStrLn (show (inc 2))
