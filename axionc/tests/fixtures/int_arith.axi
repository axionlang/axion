-- Int arithmetic (docs/spec.md §9, R24–R27), the same on every backend: + - * and negation wrap
-- (two's complement, 64 bits); div/mod truncate toward zero, and `div minInt (-1)` is minInt (mod 0); a
-- shift's amount is taken mod 64; truncate saturates (NaN is 0). Each case twice: on constants,
-- and on values read at run time (so no backend can fold them away).
p :: Int -> IO ()
p n = putStrLn (showInt n)

rd :: String -> Int
rd s = case readInt s of
  Just n -> n
  Nothing -> 0 - 1

row :: Int -> Int -> Int -> IO ()
row big small k = do
  p (big + 1)
  p (small - 1)
  p (big * 2)
  p (small * (0 - k))
  p (0 - small)
  p (- small)
  p (div small (0 - k))
  p (mod small (0 - k))
  p (div 7 (0 - 2 * k))
  p (mod 7 (0 - 2 * k))
  p (div (0 - 7) (2 * k))
  p (mod (0 - 7) (2 * k))
  p (shiftL k 63)
  p (shiftL k 64)
  p (shiftL k 65)
  p (shiftR small 63)
  p (shiftR k 64)
  p (shiftL k (0 - k))
  p (truncate (toFloat big *. 2.0))
  p (truncate (toFloat small *. 2.0))
  p (truncate (sqrt (0.0 -. toFloat k)))

main :: IO ()
main = do
  row 9223372036854775807 (0 - 9223372036854775807 - 1) 1
  putStrLn "--"
  row (rd "9223372036854775807") (0 - rd "9223372036854775807" - 1) (rd "1")
  putStrLn "--"
  p (rd "9223372036854775807")
  p (rd "9223372036854775808")
  p (rd "99999999999999999999")
  p (rd "922337203685477580")
