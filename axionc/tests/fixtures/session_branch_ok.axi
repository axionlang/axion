-- Branches in the session spine that follow their protocols: an `if` whose two branches each
-- finish the endpoint, a `case` on data whose arms both recurse at the loop's state. Accepted.
data Mode = Fast | Slow

twoWays :: Ep (Send Int End) %1 -> Int -> IO ()
twoWays d n =
  if n > 0
  then do
    d2 <- send d n
    close d2
  else do
    d2 <- send d 0
    close d2

pump :: Ep (Rec (Send Int Loop)) %1 -> Mode -> IO ()
pump d m = case m of
  Fast -> do
    d2 <- send d 1
    pump d2 Slow
  Slow -> do
    d2 <- send d 2
    pump d2 Fast

main :: IO ()
main = putStrLn "ok"
