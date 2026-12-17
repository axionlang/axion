-- A zero divisor stops the program (docs/spec.md R25): `axion: division by zero` on stderr, exit
-- status 1, on every backend; what ran before it ran. The divisor is read at run time.
main :: IO ()
main = do
  let z = case readInt "0" of
        Just n -> n
        Nothing -> 1
  putStrLn "before"
  putStrLn (showInt (mod 7 z))
  putStrLn "after"
