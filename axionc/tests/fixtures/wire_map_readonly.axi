-- Writing into a read-only mapping (a sealed memfd) stops the program.
main :: IO ()
main = do
  let ro = fdMap (fdFromBuffer (newBuffer 8)) 8
  _ <- mapWriteU32 ro 0 1
  mapUnmap ro
