-- Owned values through conditionals and field reads (each was refused natively, or freed too
-- early, before 2026-12-13):
--   a list bound to `drop 1 xs` or `xs` itself (was AX0910 Unbalanced: owned on one path only)
--   a record every branch hands on, itself or updated in place (was AX0911: never freed)
--   a fresh Buffer or poll result from either branch (was AX0911)
--   an update of a field read out of a record read twice (freed with the record while the
--   update still shared its fields: a use after free under Cranelift)
data St = St { objs :: List (Int, Int), v :: Int }
data Out = Out { st :: St, ev :: List Int }

-- a list that may lose its head at each step
go :: Int -> List (List Int) -> Int
go k steps = do
  let steps2 = if k > 0 then drop 1 steps else steps
  if k > 3 then length steps2 else go (k + 1) steps2

added :: Int -> St -> St
added o s = s { objs = Cons (o, 1) (objs s) }

-- `s` is consumed on one branch, so it is owned: the other hands it on whole or updated
h :: St -> Int -> Out
h s c =
  if c == 0 then Out s Nil else
  let rest = drop 1 (objs s) in
  let s2 = if c == 3 then s { v = length rest } else s in
  Out (added c s2) [c]

-- a fresh Buffer from either branch
size :: Sock -> Bool -> Int
size s c = do
  let b = if c then netRecvBuf s 64 else newBuffer 3
  bufLen b + 1

-- a fresh poll result or a literal
ready :: Bool -> List Int
ready c = if c then netPoll [0] 0 else [5, 6]

data B = B { bid :: Int, bw :: Int }
data St2 = St2 { items :: List Int, bs :: List B, n :: Int, ks :: List Int }
data Out2 = Out2 { st2 :: St2, ev2 :: List Int }

mk :: Int -> Out2
mk k = Out2 (St2 [k, 2] [B 1 2] 0 [3]) [k]

main :: IO ()
main = do
  putStrLn (showInt (go 0 [[1], [2, 3], [4], [5], [6], [7]]))
  let o = h (St [(1, 1), (2, 2)] 0) 3
  let p = h (St [(1, 1)] 0) 4
  let q = h (St [(1, 1)] 9) 0
  putStrLn (showInt (length (objs (st o))) ++ " " ++ showInt (v (st o)) ++ " "
            ++ showInt (length (objs (st p))) ++ " " ++ showInt (v (st q)))
  let sk = unixConnect ""
  let sizes = size sk True + size sk False
  _ <- netClose sk
  let xs = if length (ready False) > 9 then netPoll [0] 0 else [7]
  putStrLn (showInt sizes ++ " " ++ showInt (length xs + length (ready False)))
  let c = mk 7
  putStrLn (showInt (length (ev2 c)) ++ " " ++ showInt (length (items (st2 c))))
  let k0 = (st2 c) { n = 100 }
  putStrLn ("k0 " ++ showInt (n k0) ++ " " ++ showInt (length (items k0)) ++ " " ++ showInt (length (bs k0)))
