-- A `case` on a field read of a borrowed parameter: what it binds is part of that parameter, so
-- moving a binder into a result copies it (as a `case` on the parameter itself does). It was not
-- copied, and the native build was refused (the binder freed with the result and the parameter).
data Clip = Accept String | Other | Pair String (List Int)

data Req = Req { who :: Int, clip :: Clip }

data D = D { tm :: String, n :: Int, xs :: List Int }

accepted :: String -> D -> D
accepted s d = d { tm = s }

step :: Req -> D -> D
step q d = case clip q of
  Accept mime -> accepted mime d
  Pair s ys -> d { tm = s, xs = ys }
  Other -> d

-- the field read bound first, then the case on it
step2 :: Req -> D -> D
step2 q d = do
  let c = clip q
  case c of
    Accept mime -> D mime (who q) Nil
    _ -> d

main :: IO ()
main = do
  let q = Req 1 (Accept "text/plain")
  let d = step q (D "" 1 Nil)
  putStrLn (tm d)
  case clip q of
    Accept s -> putStrLn s
    _ -> putStrLn "-"
  let p = Req 2 (Pair "pair" [4, 5])
  let e = step p (D "" 2 [1])
  putStrLn (tm e ++ " " ++ showInt (sum (xs e)))
  case clip p of
    Pair s ys -> putStrLn (s ++ " " ++ showInt (length ys))
    _ -> putStrLn "-"
  let f = step2 q (D "x" 0 Nil)
  putStrLn (tm f ++ " " ++ showInt (n f) ++ " " ++ showInt (who q))
