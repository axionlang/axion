-- A variable placed in a constructor, tuple or record field and used again afterwards gets a copy
-- in the field (spec R12); its last use moves it. The same String twice in one list is copied for
-- the first field. Natively these were refused (AX0910, use after free).
data Box = Box String
data P = P { nm :: String, k :: Int }

unb :: Box -> String
unb b = case b of
  Box t -> t

reuse :: String -> String
reuse a = let p = Box a in unb p ++ a

main :: IO ()
main = do
  let s = "x" ++ "y"
  putStrLn (reuse s)
  let q = P { nm = s, k = 1 }
  let t = (s, 2)
  putStrLn (nm q ++ fst t ++ s)
  putStrLn (strConcat [s, chr 33, s])
  putStrLn (strJoin "," (map nm [q]))
