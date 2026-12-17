{-# NO_FFI #-}
-- A program with no FFI at all: `{-# NO_FFI #-}` (and --no-ffi) accept it, and --certified says
-- the guarantee covers all of it. A local named like a raw-memory builtin is not one.
sq :: Int -> Int
sq peekAddrU8 = peekAddrU8 * peekAddrU8

main :: IO ()
main = putStrLn (showInt (sq 7))
