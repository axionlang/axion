-- An endpoint used again after a step consumed it, which the checker silently ignored before
-- (`AX0300` now, pointing at both uses): with a reused name, the new `d` sent on twice; with
-- distinct names, the same mistake on `d2`.
twiceReused :: Ep (Send Int (Send Int End)) %1 -> IO ()
twiceReused d = do
  d <- send d 1
  e <- send d 2
  f <- send d 3
  close e
  close f

twiceNamed :: Ep (Send Int (Send Int End)) %1 -> IO ()
twiceNamed d = do
  d2 <- send d 1
  e <- send d2 2
  f <- send d2 3
  close e
  close f

main :: IO ()
main = putStrLn "unreachable"
