-- Endpoint names reused: each session step consumes the endpoint it is given and returns the one
-- for the rest of the protocol, and that one may take the same name (`c <- send c m`) — a `do`
-- step's pattern starts a new binding, as a `let` does. The looping client/server of
-- by-example §12a written that way, and a worker that receives twice into the same names.
-- 2 clients x 1000 rounds: 1003000; the worker: 7 * 10 + 5 = 75. Total 1003075.
data Cmd = More (Ep End) | Closed (Ep End)

server :: Ep (Rec (Offer (More (Recv Int (Send Int Loop))) (Closed End))) %1 -> IO ()
server d = case offer d of
  More d -> do
    (n, d) <- recv d
    d <- send d (n + 1)
    server d
  Closed d -> close d

drive :: Ep (Rec (Select (More (Send Int (Recv Int Loop))) (Closed End))) %1 -> Int -> Int -> Ep (Send Int End) %1 -> IO ()
drive c m acc back =
  if m == 0
  then do
    c <- select Closed c
    close c
    back <- send back acc
    close back
  else do
    c <- select More c
    c <- send c m
    (r, c) <- recv c
    drive c (m - 1) (acc + r) back

client :: Ep (Recv Int (Send Int End)) %1 -> IO ()
client d = do
  (m, d) <- recv d
  s <- spawn server
  drive s m 0 d

pair :: Ep (Recv Int (Recv Int (Send Int End))) %1 -> IO ()
pair d = do
  (a, d) <- recv d
  (b, d) <- recv d
  d <- send d (a * 10 + b)
  close d

main :: Int
main = bound $ do
  a <- spawn client
  b <- spawn client
  p <- spawn pair
  a <- send a 1000
  b <- send b 1000
  p <- send p 7
  p <- send p 5
  (ra, a) <- recv a
  (rb, b) <- recv b
  (rp, p) <- recv p
  close a
  close b
  close p
  ra + rb + rp
