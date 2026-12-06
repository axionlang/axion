-- A hand-off tail call whose second endpoint argument is at the wrong state (`d3` has sent
-- already, so it is at End where `drive` expects Send Int End): AX0300.
data Cmd = More (Ep End) | Closed (Ep End)

server :: Ep (Rec (Offer (More (Recv Int (Send Int Loop))) (Closed End))) %1 -> IO ()
server d = case offer d of
  More d2 -> do
    (n, d3) <- recv d2
    d4 <- send d3 (n + 1)
    server d4
  Closed d2 -> close d2

drive :: Ep (Rec (Select (More (Send Int (Recv Int Loop))) (Closed End))) %1 -> Int -> Int -> Ep (Send Int End) %1 -> IO ()
drive c m acc back =
  if m == 0
  then do
    c2 <- select Closed c
    close c2
    b2 <- send back acc
    close b2
  else do
    c2 <- select More c
    c3 <- send c2 m
    (r, c4) <- recv c3
    drive c4 (m - 1) (acc + r) back

client :: Ep (Recv Int (Send Int End)) %1 -> IO ()
client d = do
  (m, d2) <- recv d
  s <- spawn server
  d3 <- send d2 0
  drive s m 0 d3

main :: Int
main = bound $ do
  a <- spawn client
  b <- spawn client
  a2 <- send a 1000
  b2 <- send b 1000
  (ra, a3) <- recv a2
  (rb, b3) <- recv b2
  close a3
  close b3
  ra + rb
