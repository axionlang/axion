-- FFI (§18): narrow C integers and `void` results. A C function returning `int` leaves the upper
-- half of the 64-bit register undefined, so a result declared `I32` is sign-extended (`U16`, `U32`
-- zero-extended) and an argument truncated to its width; a `()` result is a C `void`, which has
-- no value to use (adding it to an Int is a type error). One C symbol may be imported at two C
-- types (`abs` twice). Same answers on all three executors.
foreign "libc.so.6" cAbs = "abs" :: I32 -> I32
foreign "libc.so.6" cAbsWide = "abs" :: Int -> Int
foreign "libc.so.6" htons :: U16 -> U16
foreign "libc.so.6" ntohl :: U32 -> I32
foreign "libc.so.6" srand :: U32 -> ()

main :: IO ()
main = do
  putStrLn (showInt (cAbs (0 - 7)))
  putStrLn (showInt (cAbs 4294967289))
  putStrLn (showInt (htons 4660))
  putStrLn (showInt (htons 69172))
  putStrLn (showInt (ntohl 255))
  srand 1
  let u = srand 2
  putStrLn (showInt (cAbsWide (0 - 9)))
  putStrLn "void ok"
