-- fdOpen / fdMapAt / fdRead (axwl's DRM and input primitives) on every backend: a device that is
-- not there, /dev/null read empty, a memfd seen at an offset through a second mapping that leaves
-- its fd open, and read back through its /proc/self/fd path.

main :: IO ()
main = do
  let missing = fdOpen "/nonexistent/card"
  putStrLn (show (fdNum missing))
  _ <- fdClose missing
  let null = fdOpen "/dev/null"
  let none = fdRead null 64
  putStrLn (show (bufLen none))
  _ <- fdClose null
  -- 8 KiB of memory: words written through one mapping, seen at offset 4096 through another
  let f = fdMemfd 8192
  let w = fdMap (fdDup f) 8192
  _ <- mapWriteU32 w 4096 305419896
  _ <- mapWriteU32 w 4100 65
  let at = fdMapAt f 4096 4096
  putStrLn (show (mapLen at))
  putStrLn (show (mapReadU32 at 0))
  -- (fdMapAt left `f` open: it is still there to be opened again)
  let again = fdOpen ("/proc/self/fd/" ++ showInt (fdNum f))
  let first = fdRead again 4
  putStrLn (show (bufLen first))
  _ <- fdClose again
  _ <- mapUnmap at
  _ <- mapUnmap w
  fdClose f
