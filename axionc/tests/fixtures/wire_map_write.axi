-- Writable shared memory: a memfd of zero bytes (fdMemfd), a second descriptor for it (fdDup),
-- both mapped; words written, filled and copied through one mapping are read through the other;
-- a sealed memfd maps read-only and can be copied from.
main :: IO ()
main = do
  let f = fdMemfd 64
  let g = fdDup f
  let m = fdMap f 64
  let n = fdMap g 64
  _ <- mapFill32 m 0 16 7
  _ <- mapWriteU32 m 4 305419896
  _ <- mapCopy m 32 m 0 8
  putStrLn (showInt (mapReadU32 n 0) ++ " " ++ showInt (mapReadU32 n 4) ++ " " ++ showInt (mapReadU32 n 36)
            ++ " " ++ showInt (mapReadU32 n 60))
  let b = newBuffer 8
  _ <- pokeU32 b 0 99
  let ro = fdMap (fdFromBuffer b) 8
  _ <- free b
  _ <- mapCopy m 0 ro 0 8
  putStrLn (showInt (mapReadU32 n 0) ++ " " ++ showInt (mapLen ro))
  _ <- mapUnmap ro
  _ <- mapUnmap n
  mapUnmap m
