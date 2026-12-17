{-# NO_FFI #-}
-- AX0008: the file says NO_FFI, so no `foreign` import, raw C memory or `intToPtr` anywhere in
-- the program (here three of them).
foreign "libc.so.6" cAbs = "abs" :: Int -> Int

peek :: Int -> Int
peek a = peekAddrU8 a 0

ptr :: Int -> Ptr Int
ptr a = intToPtr a

main :: IO ()
main = putStrLn (showInt (cAbs (-3)))
