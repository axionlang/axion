-- Both fields of a `let` tuple read in one expression when they are lists, records, `Maybe`s or
-- nested tuples (`fst t ++ snd t`): the first field is copied with the type's generated deep
-- copier, as a String field is (they were refused natively, AX0910, before).
data R = R { nm :: String, k :: Int }
data B = B String | E

main = do
  let t = ([1, 2], [3])
  putStrLn (showInt (length (fst t ++ snd t)))
  let r = (R { nm = "a" ++ "b", k = 1 }, R { nm = "c" ++ "d", k = 2 })
  putStrLn (nm (fst r) ++ nm (snd r))
  let u = (B ("e" ++ "f"), ["x" ++ "y"])
  let x = fst u
  let y = snd u
  putStrLn (strConcat y)
  case x of
    B s -> putStrLn s
    E -> putStrLn "e"
  let v = (["g" ++ "h"], ["i" ++ "j"])
  putStrLn (strConcat (fst v ++ snd v))
  let m = (Just ("k" ++ "l"), Just ("m" ++ "n"))
  putStrLn (fromMaybe "" (fst m) ++ fromMaybe "" (snd m))
  let n = (("o" ++ "p", 1), ("q" ++ "r", 2))
  putStrLn (fst (fst n) ++ fst (snd n))
