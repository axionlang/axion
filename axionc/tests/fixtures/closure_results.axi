-- A closure call's result is its caller's (the closure ABI): a fresh result is freed by the caller
-- (it leaked: the call's result was never owned), and a closure returning a capture it only
-- borrows, or a heap field taken out of one, returns a copy (stored into a list, a returned
-- capture was freed twice: once with the list, once as the capture).
data Box = Box String Int

data Cfg = Cfg { name :: String, level :: Int }

app :: (String -> String) -> String -> String
app f s = f s

mk :: String -> String -> String
mk d = \xs -> d ++ xs

main = do
  let g = \x -> x ++ "!"
  putStrLn (g "a")
  putStrLn (app g "b")
  let f0 = mk ("s7" ++ "")
  putStrLn (f0 "x")
  let s = "c" ++ ""
  let h = \n -> s
  let xs = [h 1, h 2]
  putStrLn (strJoin "," xs)
  putStrLn s
  let b = Box ("d" ++ "") 3
  let fld = \k -> case b of
    Box t n -> t
  let num = \k -> case b of
    Box t n -> n
  putStrLn (fld 1 ++ show (num 1) ++ fld 2)
  let m = 3 + 4
  let k = \u -> m
  putStrLn (show (k 1 + k 2))
  let mkc = \l -> Cfg { name = "n" ++ show l, level = l }
  putStrLn (show (level (mkc 5)))
