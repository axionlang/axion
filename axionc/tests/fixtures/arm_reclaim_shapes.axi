-- Records freed per path when a field is read in some arms and moved out or handed on in others
-- (each leaked before, or was refused natively):
--  1. a heap field moved out on one path and only read on another (`Just _ -> name g ++ "!"`,
--     `Nothing -> name g`): the record's drop skipped it on every path, so the read one leaked;
--  2. a record moved on one path of a `case` on one of its fields (`case found g of Just k -> if
--     k > 2 then keep (sink g) else k`): the read was taken as a pointer into the record, which
--     then was freed on no path — though `k` is an Int copied out at the match;
-- (Not yet: the same with a `Maybe String` field, whose binder points into the record: the record
-- would have to be freed after the binder's last read, so it is refused natively, AX0910.)

data Got = Got { found :: Maybe Int, left :: List Int, name :: String }

got :: List Int -> Int -> Got
got pend n =
  if n == 0 then Got Nothing pend "e"
  else Got (Just n) [n] ("n" ++ "x")

keep :: Got -> Int
keep g = length (left g)

sink :: Got -> Got
sink g = g

-- 1
tagged :: Int -> String
tagged n = do
  let g = got [1, 2] n
  let g2 = got (left g) 0
  _ <- putStrLn (show (length (left g2)))
  case found g of
    Just _ -> name g ++ "!"
    Nothing -> name g

-- 2
counted :: Int -> Int
counted n = do
  let g = got [1, 2] n
  case found g of
    Just k -> if k > 2 then keep (sink g) else k
    Nothing -> strLen (name g)

handed :: Int -> Int
handed n = do
  let g = got [1, 2] n
  case found g of
    Just _ -> keep (sink g)
    Nothing -> 0

main :: IO ()
main = do
  putStrLn (tagged 3)
  putStrLn (tagged 0)
  putStrLn (show (counted 3 + counted 1 + counted 0))
  putStrLn (show (handed 3 + handed 0))
