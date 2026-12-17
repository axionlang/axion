-- Lists and other values holding resources with no Drop, dropped: each function here is an
-- AX0002 (accepted before, leaking every descriptor inside). See resource_lists.axi for the
-- shapes that compile.
data Pool = Pool { pid :: Int, fd :: Fd }

mkFds :: Int -> List Fd
mkFds k = [fdMemfd k, fdMemfd (k + 1)]

maybeFd :: Int -> Maybe Fd
maybeFd k = if k > 0 then Just (fdMemfd k) else Nothing

closeAll :: List Fd %1 -> Int
closeAll fs = case fs of
  Nil -> 0
  Cons f rest -> do
    _ <- fdClose f
    closeAll rest

literal :: Int -> Int
literal k = do
  let fs = [fdMemfd 16, fdMemfd 8]
  k

pools :: Int -> Int
pools k = do
  let ps = [Pool 1 (fdMemfd 16)]
  k

param :: List Pool %1 -> Int
param ps = length ps

returned :: Int -> Int
returned k = do
  let fs = mkFds k
  length fs

dropsSome :: Int -> Int
dropsSome k = closeAll (drop 1 (mkFds k))

dropsBound :: Int -> Int
dropsBound k = do
  let fs = mkFds k
  closeAll (drop 1 fs)

wildElem :: List Fd %1 -> Int
wildElem fs = case fs of
  Nil -> 0
  Cons _ rest -> closeAll rest

maybeDropped :: Int -> Int
maybeDropped k = do
  let m = maybeFd k
  k

tupleHalf :: (Int, Fd) %1 -> Int
tupleHalf t = case t of
  (n, f) -> n

main :: IO ()
main = putStrLn "x"
