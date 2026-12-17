-- AX0101: a backtick name with no definition is unbound like any other (`quot` is not a
-- builtin). It used to pass --check and fail only at run time ("name not found at runtime").
main :: IO ()
main = putStrLn (showInt (7 `quot` 2 + 7 `mod` 2))
