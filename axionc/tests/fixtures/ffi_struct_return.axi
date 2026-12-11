-- ffi_struct_return.axi — a `foreign` import whose RESULT is a `foreign struct` (§18): C fills a
-- zeroed struct it is handed the address of as its first argument, and the call's value is that
-- struct, read by field name (no numbered slots, no getter per field). The C function's own
-- result is ignored. Native only, as every pointer-passing import.
--
-- `memset(p, c, n)` stands in for a C function that fills a struct: every byte of the first `n`
-- becomes `c`, the rest stay zero. `pipe(int fds[2])` fills two descriptors.

foreign struct Pair { lo :: I64, hi :: I64 }
foreign struct Mixed { tag :: U8, num :: I32, total :: I64 }
foreign struct Fds { rd :: I32, wr :: I32 }

foreign "libc.so.6" fillPair = "memset" :: Int -> Int -> Pair
foreign "libc.so.6" fillMixed = "memset" :: Int -> Int -> Mixed
foreign "libc.so.6" openPipe = "pipe" :: Fds

main :: IO ()
main = do
  let p = fillPair 1 8
  putStrLn (showInt (lo p) ++ " " ++ showInt (hi p))      -- 72340172838076673 0
  let m = fillMixed 2 6
  putStrLn (showInt (tag m) ++ " " ++ showInt (num m) ++ " " ++ showInt (total m))  -- 2 514 0
  let f = openPipe
  putStrLn (if wr f == rd f + 1 && rd f > 2 then "pipe" else "no pipe")
