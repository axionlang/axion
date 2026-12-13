-- A record holding a Sock: a Buffer received on it before a branch that closes the record on one
-- side and takes it apart on the other. Natively this was refused (AX0910: the record unbalanced
-- between the branches), the received Buffer counted as a possible alias of the record.
data Conn = Conn { sk :: Sock, seen :: Int }

closeConn :: Conn %1 -> Int
closeConn c = case c of
  Conn s n -> do
    _ <- netClose s
    n

-- read once: Nil when the peer has gone, else the connection with the bytes counted
step :: Conn %1 -> List Conn
step c = do
  let b = netRecvBuf (sk c) 64
  let n = bufLen b
  if n == 0 then do
    _ <- closeConn c
    _ <- putStrLn "closed"
    Nil
  else case c of
    Conn s k -> do
      _ <- putStrLn ("got " ++ showInt n ++ " bytes")
      [Conn s (k + n)]

finish :: List Conn %1 -> Int
finish cs = case cs of
  Nil -> 0
  Cons c rest -> closeConn c + finish rest

main :: IO ()
main = do
  let path = "/tmp/axion-recsock-" ++ randHex 8 ++ ".sock"
  let l = unixListen path
  let c = unixConnect path
  let s = netAccept l
  _ <- netSend c "abc"
  let after1 = step (Conn s 0)
  _ <- netClose c
  let after2 = concatMap step after1
  _ <- finish after2
  _ <- netCloseL l
  _ <- removeFile path
  putStrLn "done"
