-- A user `Integral` instance: `div`/`mod` at the type, also through a constrained function.
data Clock = Clock Int

instance Integral Clock where
  div a b = case a of
    Clock x -> case b of
      Clock y -> Clock (div x y)
  mod a b = case a of
    Clock x -> case b of
      Clock y -> Clock (mod x y)

val :: Clock -> Int
val c = case c of
  Clock n -> n

wrap :: Integral a => a -> a -> a
wrap x n = mod x n

main :: IO ()
main = do
  putStrLn (show (val (mod (Clock 27) (Clock 12))))
  putStrLn (show (val (Clock 27 `div` Clock 12)))
  putStrLn (show (val (wrap (Clock 30) (Clock 12))))
  putStrLn (show (wrap 30 12))
