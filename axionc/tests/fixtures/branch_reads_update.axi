-- A field read out of a record, read again inside an `if`/`case`, then the record updated: the
-- record is freed after the update (its shared fields skipped) when nothing of it moves in the
-- branch. It was never freed (refused natively, a leak) as soon as the branch named the read.
data D = D { xs :: List Int, n :: Int, m :: Int, done :: Bool, tag :: String }

data H = H { a :: Int, d :: D, names :: List String }

data W = W { wf :: Fd, wh :: H, wn :: Int }

doneIf :: Bool -> D -> D
doneIf k x = if k then x { done = True } else x

marked :: D -> D
marked x = x { tag = tag x ++ "!" }

-- scalar fields of the read, read in a branch
scalars :: W %1 -> W
scalars w = case w of
  W fd h c -> do
    let x = d h
    let k = n x /= 0 || m x == 0
    W fd (h { d = doneIf k x }) c

-- the read itself handed back by one arm, a value made from it by the other
mixed :: Bool -> H -> H
mixed k h = do
  let x = d h
  let x2 = if k && n x > 0 then marked x else x
  h { d = x2 }

-- a `case` on a heap field of the read, its binder only read
cased :: H -> H
cased h = do
  let x = d h
  let s = case xs x of
            Cons y _ -> y + n x
            Nil -> 0
  h { a = s, d = x { m = s } }

-- a branch that takes a heap field of the read into the result
takes :: Bool -> H -> H
takes k h = do
  let x = d h
  let ys = if k then xs x else [0]
  h { d = D ys 1 2 False "t" }

show1 :: H -> String
show1 h = showInt (a h) ++ " " ++ showInt (length (xs (d h))) ++ " " ++ showInt (m (d h)) ++ " "
          ++ (if done (d h) then "done" else "-") ++ " " ++ tag (d h) ++ " " ++ showInt (length (names h))

mk :: Int -> H
mk k = H k (D [k, 2, 3] k 0 False "t") ["a", "b"]

main :: IO ()
main = do
  case scalars (W (fdMemfd 8) (mk 0) 0) of
    W fd h c -> do
      _ <- fdClose fd
      putStrLn (show1 h)
  putStrLn (show1 (mixed True (mk 1)))
  putStrLn (show1 (mixed False (mk 1)))
  putStrLn (show1 (cased (mk 4)))
  putStrLn (show1 (takes True (mk 5)))
  putStrLn (show1 (takes False (mk 5)))
