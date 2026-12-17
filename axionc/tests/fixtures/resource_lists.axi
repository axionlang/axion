-- Lists (and Maybes, tuples, records) holding resources with no Drop: each is must-use like the
-- resource itself, taken apart with `case` to consume what it holds. All of these compile; a list
-- of descriptors dropped, passed to `drop`/`take`/`head`, or a `_` over an element of one is
-- AX0002 (tests/run.rs resource_lists_must_be_consumed).
data Pool = Pool { pid :: Int, mem :: Mapping }

mkFds :: Int -> List Fd
mkFds k = [fdMemfd k, fdMemfd (k + 1)]

maybeFd :: Int -> Maybe Fd
maybeFd k = if k > 0 then Just (fdMemfd k) else Nothing

closeAll :: List Fd %1 -> Int
closeAll fs = case fs of
  Nil -> 0
  Cons f rest -> do
    _ <- fdClose f
    1 + closeAll rest

unmapAll :: List Pool %1 -> Int
unmapAll ps = case ps of
  Nil -> 0
  Cons p rest -> case p of
    Pool i m -> do
      let n = mapLen m
      _ <- mapUnmap m
      i + n + unmapAll rest

-- read only: the caller keeps the list
total :: List Pool -> Int
total ps = sum (map (\p -> mapLen (mem p)) ps)

closeMaybe :: Maybe Fd %1 -> Int
closeMaybe m = case m of
  Nothing -> 0
  Just f -> do
    _ <- fdClose f
    1

closePair :: (Int, Fd) %1 -> Int
closePair t = case t of
  (n, f) -> do
    _ <- fdClose f
    n

main :: IO ()
main = do
  let fs = mkFds 4 ++ [fdMemfd 8]
  putStrLn (showInt (closeAll fs))
  let ps = [Pool 1 (fdMap (fdMemfd 16) 16), Pool 2 (fdMap (fdMemfd 32) 32)]
  putStrLn (showInt (total ps))
  putStrLn (showInt (unmapAll ps))
  putStrLn (showInt (closeMaybe (maybeFd 3) + closeMaybe (maybeFd 0)))
  putStrLn (showInt (closePair (7, fdMemfd 2)))
