-- Raw C memory (§18): `pokeAddr*`/`peekAddr*` write and read at an address C handed back (here a
-- buffer's own data pointer, to check the round trip): little-endian, any alignment, `I32` read
-- sign-extended. Native-only: the interpreter refuses them (its buffers have no C address).
main :: IO ()
main = do
  let b = newBuffer 16
  let p = bufPtrN b 16
  let w = pokeAddrU64 p 0 81985529216486895 + pokeAddrU32 p 9 4294967295 + pokeAddrU16 p 13 4660 + pokeAddrU8 p 15 513
  putStrLn (showInt (peekAddrU64 p (w * 0)))
  putStrLn (showInt (peekAddrU8 p 0) ++ " " ++ showInt (peekAddrU16 p 1) ++ " " ++ showInt (peekAddrU32 p 3))
  putStrLn (showInt (peekAddrU32 p 9) ++ " " ++ showInt (peekAddrI32 p 9) ++ " " ++ showInt (peekAddrU16 p 13) ++ " " ++ showInt (peekAddrU8 p 15))
  putStrLn (showInt (peekU64 b 0) ++ " " ++ showInt (peekU8 b 15))
