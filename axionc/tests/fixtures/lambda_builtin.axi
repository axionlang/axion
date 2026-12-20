-- A lambda naming a built-in the runtime implements (`chr`) while it captures a buffer: the
-- built-in was taken for a captured variable ("variable 'chr' not bound" natively). A local of a
-- built-in's name shadows it, as in the interpreter (natively the built-in was called: a silent
-- wrong value), in a lambda too.
shadowed :: Buffer U8 -> String
shadowed b = do
  let chr = \k -> showInt (k + bufLen b)
  let abs = \k -> k * 10
  strConcat (map (\i -> chr (peekU8 b i)) (range 0 1)) ++ " " ++ showInt (abs 3)

-- a lambda using a built-in lowered as an operation (`putStr`), then one shadowing it
framed :: String -> IO ()
framed s = do
  let putStrLn = \t -> putStr ("[" ++ t ++ "]\n")
  putStrLn s

main :: IO ()
main = do
  let b = newBuffer 4
  _ <- pokeU8 b 0 104
  _ <- pokeU8 b 1 105
  putStrLn (strConcat (map (\i -> chr (peekU8 b i)) (range 0 1)))
  putStrLn (strConcat (map (\i -> getArg i ++ chr (bufLen b + 93)) [9]))
  putStrLn (shadowed b)
  framed "x"
