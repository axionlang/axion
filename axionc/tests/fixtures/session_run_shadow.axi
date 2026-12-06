-- A session task binding a name that is still in scope (`(a, d3) <- recv d2` after `(a, d2) <- …`,
-- `(x, v4) <- recv v3` after `(x, w4) <- …`): the step function defined one Core variable twice on a
-- path and neither native backend accepted it; now renamed like every function's locals.
-- worker: a*10 + second a → main sees 34 (the second x).
worker :: Ep (Recv Int (Recv Int (Send Int End))) %1 -> IO ()
worker d = do
  (a, d2) <- recv d
  let b = a * 10
  (a, d3) <- recv d2
  d4 <- send d3 (b + a)
  close d4

main :: Int
main = bound $ do
  w <- spawn worker
  v <- spawn worker
  w2 <- send w 1
  v2 <- send v 3
  w3 <- send w2 2
  v3 <- send v2 4
  (x, w4) <- recv w3
  (x, v4) <- recv v3
  close w4
  close v4
  x
