-- Both fields of one `let` tuple read in one expression (`fst t ++ snd t`): `fst t` is inlined as
-- `case t of (a, _) -> a`, which handed back a pointer into `t`, and the `case` for `snd t` then
-- took its field out and freed `t` with the other one still to be read: a use after free (a
-- double free through `strConcat`). The first field is now copied, as a `data` field is.
data P = P String String

main = do
  let a = "ab" ++ "cd"
  let b = "x" ++ "y"
  let t = (a, b)
  putStrLn (fst t ++ snd t)
  let u = (a ++ "1", b ++ "2")
  putStrLn (strConcat [fst u, snd u])
  let v = ("p" ++ "q", "r" ++ "s")
  let x = fst v
  let y = snd v
  putStrLn (y ++ x)
  let w = ("k" ++ "l", 7)
  putStrLn (fst w ++ showInt (snd w))
  let n = (fromInt 1234567 * fromInt 7654321, "z" ++ "z")
  putStrLn (showInteger (fst n) ++ snd n)
  let p = P ("m" ++ "n") ("o" ++ "p")
  putStrLn ((case p of P c _ -> c) ++ (case p of P _ d -> d))
