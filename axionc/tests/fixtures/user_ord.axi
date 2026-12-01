-- A user `Ord` instance (a key ordered by length, then text) drives `<`, `<=`, `compare`,
-- `max`/`min`, `sort`, `maxOr` and the order of a `Map`; `Ordering` itself has `Eq` and `Ord`.
-- a key ordered by length first, then text
data Name = Name String

instance Eq Name where
  eq a b = case a of
    Name x -> case b of
      Name y -> x == y

instance Ord Name where
  le a b = case a of
    Name x -> case b of
      Name y -> if strLen x < strLen y then True else if strLen y < strLen x then False else x <= y

nm :: Name -> String
nm n = case n of
  Name s -> s

main :: IO ()
main = do
  putStrLn (show (Name "zz" < Name "abc"))
  putStrLn (show (Name "abc" <= Name "abd"))
  putStrLn (show (compare (Name "b") (Name "a") == GT))
  putStrLn (strJoin "," (map nm (sort [Name "ccc", Name "a", Name "bb", Name "ab"])))
  let m = mapInsert (Name "long") 1 (mapInsert (Name "z") 2 mapEmpty)
  putStrLn (strJoin "," (map nm (mapKeys m)))
  putStrLn (show (maxOr (Name "") [Name "q", Name "ppp"] == Name "ppp"))
  putStrLn (nm (max (Name "ab") (Name "c")))
  putStrLn (nm (min (Name ("ab" ++ "")) (Name ("c" ++ ""))))
  putStrLn (show (max 3 9 + min 3 9))
  putStrLn (max "pear" "apple")
  putStrLn (show (compare 2 5 == LT))
  putStrLn (show (sort [GT, LT, EQ, LT]))
