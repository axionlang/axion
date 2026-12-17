-- AX0206: a construction or update naming a field the record does not have. `c { x = 5 }` was
-- accepted and wrote 5 into the slot `x` has in `A`.
data A = A { x :: Int, s :: String }
data C = C { y :: Int, t :: String }

f :: C -> C
f c = c { x = 5 }

g :: Int -> C
g k = C { y = k, s = "no" }

main :: IO ()
main = putStrLn (t (f (g 1)))
