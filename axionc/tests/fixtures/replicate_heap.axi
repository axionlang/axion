-- `replicate` at a heap element (a list, a String, a record, a Maybe) copies it into every cell.
-- It used to share one: the call at `List Int`/`Maybe String` stayed on the generic body (its
-- element type was read only at the head, so the owning specialization was never made), and the
-- result freed the shared element once per cell, a double free the verifier could not see there.
data Box = Box String
unbox :: Box -> String
unbox b = case b of
  Box s -> s
main :: IO ()
main = do
  putStrLn (show (replicate 2 (replicate 3 1)))
  putStrLn (unwords (replicate 3 (showInt 42)))
  putStrLn (strConcat (map unbox (replicate 2 (Box "q"))))
  putStrLn (show (replicate 2 (Just "s")))
  putStrLn (showInt (sum (replicate 4 5)))
  putStrLn (show (replicate 0 "z"))
