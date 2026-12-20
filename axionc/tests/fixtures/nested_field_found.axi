-- A record found with `find`, read twice through a nested field (`bufs (cst c)`, `surfs (cst c)`),
-- with a linear list threaded through every arm: the record used to leak (AX0911), the nested
-- read of it making it look aliased. Now the pieces move out of it.
data Pool = Pool { poolId :: Int, mem :: Mapping }
data Surf = Surf { sid :: Int, current :: Int, frames :: List Int }
data Buf = Buf { bid :: Int, bw :: Int }
data St = St { surfs :: List Surf, bufs :: List Buf, serial :: Int }
data C = C { sock :: Sock, cid :: Int, cst :: St, pending :: List Int, pools :: List Pool }
data D = D (List Int) (List Int) Int

surfOf :: Int -> List Surf -> Maybe Surf
surfOf i ss = find (\s -> sid s == i) ss

bufOf :: Int -> List Buf -> Maybe Buf
bufOf i bs = find (\b -> bid b == i) bs

frameFrom :: Int -> Buf -> List Pool -> List Int %1 -> D
frameFrom i f ps vs = D (vs ++ [i, bw f] ++ map poolId ps) Nil 1

made :: Int -> Int -> List C -> List Int %1 -> D
made i sf cs vs = case find (\c -> cid c == i) cs of
  Nothing -> D vs Nil 0
  Just c -> case surfOf sf (surfs (cst c)) of
    Nothing -> D vs Nil 0
    Just x -> case bufOf (current x) (bufs (cst c)) of
      Nothing -> D vs Nil 0
      Just f -> frameFrom i f (pools c) vs

shown :: D -> List Int
shown d = case d of
  D a _ _ -> a

closeAll :: List C %1 -> Int
closeAll cs = case cs of
  Nil -> 0
  Cons c rest -> case c of
    C s _ _ _ ps -> do
      _ <- netClose s
      _ <- dropPools ps
      closeAll rest

dropPools :: List Pool %1 -> Int
dropPools ps = case ps of
  Nil -> 0
  Cons p rest -> case p of
    Pool _ m -> do
      _ <- mapUnmap m
      dropPools rest

made2 :: Int -> List C -> List Int %1 -> List Int
made2 i cs vs = case find (\c -> cid c == i) cs of
  Nothing -> vs
  Just c -> vs ++ pending c ++ map sid (surfs (cst c)) ++ map bid (bufs (cst c))

main :: IO ()
main = do
  let st = St [Surf 3 9 [1]] [Buf 9 640] 0
  let cs = [C (unixConnect "/nonexistent") 1 st [2] [Pool 7 (fdMap (fdMemfd 64) 64)]]
  putStrLn (show (shown (made 1 3 cs [0])))
  putStrLn (show (shown (made 2 3 cs [0])))
  putStrLn (show (made2 1 cs [0]))
  _ <- closeAll cs
  putStrLn "ok"
