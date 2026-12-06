-- Protocol errors inside branches of the session spine, which the checker did not follow (it
-- stopped at the first `if` or multi-arm `case`): each function has one, and each is reported.
data Mode = Fast | Slow

-- the `else` branch sends where the protocol receives: AX0300
wrongOp :: Ep (Recv Int End) %1 -> Int -> IO ()
wrongOp d n =
  if n > 0
  then do
    (x, d2) <- recv d
    close d2
  else do
    d2 <- send d 1
    close d2

-- the `then` branch never closes its endpoint: AX0301
leftOpen :: Ep (Send Int End) %1 -> Int -> IO ()
leftOpen d n =
  if n > 0
  then do
    d2 <- send d n
    putStrLn "sent"
  else do
    d2 <- send d 0
    close d2

-- a `case` on data whose `Slow` arm recurses before receiving the reply: AX0300
loopBad :: Ep (Rec (Send Int (Recv Int Loop))) %1 -> Mode -> IO ()
loopBad d m = case m of
  Fast -> do
    d2 <- send d 1
    (r, d3) <- recv d2
    loopBad d3 Slow
  Slow -> do
    d2 <- send d 1
    loopBad d2 Fast

main :: IO ()
main = putStrLn "unreachable"
