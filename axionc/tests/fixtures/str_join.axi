-- `strJoin sep xs` joins the strings of `xs` with `sep` between them in one allocation (linear,
-- where a chain of `++` copies the growing result each step); `strConcat`, `unwords` and
-- `unlines` are built on it. It only reads its arguments: the list is used again afterwards.
piece :: Int -> String
piece i = substr i 3 "abcdefgh"

pieces :: Int -> List String
pieces n = if n == 0 then Nil else Cons (piece (n - 1)) (pieces (n - 1))

lens :: List String -> Int
lens xs = sum (map strLen xs)

main :: IO ()
main = do
  let ws = pieces 4
  putStrLn (strJoin ", " ws)
  putStrLn (strConcat ws ++ " " ++ show (lens ws))
  putStr (unlines ws)
  putStrLn (unwords ws)
  putStrLn ("[" ++ strJoin "-" Nil ++ "|" ++ unwords Nil ++ "|" ++ unlines Nil ++ "|" ++ strConcat [piece 5] ++ "]")
  let sep = piece 2
  putStrLn (strJoin sep (pieces 2) ++ " " ++ sep)
  putStrLn (show (strLen (strConcat (map piece [0, 1, 2, 3, 4, 5]))))
