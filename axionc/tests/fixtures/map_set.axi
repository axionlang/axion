-- The prelude's `Map` (AVL tree ordered by `Ord`) and `Set`, at heap and scalar key and value
-- types: lookups copy the value out, so the map stays usable after them; updates consume it.

showMI :: Maybe Int -> String
showMI m = case m of
  Just n -> show n
  Nothing -> "none"

showMS :: Maybe String -> String
showMS m = case m of
  Just s -> s
  Nothing -> "none"

countWords :: List String %1 -> Map String Int %1 -> Map String Int
countWords ws m = case ws of
  Nil -> m
  Cons w rest -> case mapLookup w m of
    Nothing -> countWords rest (mapInsert w 1 m)
    Just n -> countWords rest (mapInsert w (n + 1) m)

build :: Int -> Map Int String %1 -> Map Int String
build i m = if i > 200 then m else build (i + 1) (mapInsert ((i * 37) `mod` 101) (show i) m)

pairText :: (String, Int) -> String
pairText p = case p of
  (k, n) -> k ++ "=" ++ show n

main :: IO ()
main = do
  -- String keys, Int values
  let c = countWords ["to" ++ "", "be" ++ "", "or", "not", "to", "be" ++ ""] mapEmpty
  putStrLn (showMI (mapLookup "to" c))
  putStrLn (showMI (mapLookup "or" c))
  putStrLn (showMI (mapLookup "is" c))
  putStrLn (strJoin " " (map pairText (mapToList c)))
  -- Int keys, String values: 201 inserts over 101 keys, then deletes
  let t = build 0 mapEmpty
  putStrLn (show (mapSize t))
  putStrLn (showMS (mapLookup 5 t))
  putStrLn (show (mapMember 100 t))
  let t2 = mapDelete 5 (mapDelete 6 (mapDelete 999 t))
  putStrLn (show (mapSize t2))
  putStrLn (showMS (mapLookup 5 t2))
  putStrLn (showMS (mapLookup 7 t2))
  putStrLn (show (mapKeys (mapDelete 0 (mapFromList [(3, "c"), (1, "a"), (0, "z"), (2, "b")]))))
  -- String keys, String values
  let f = mapFromList [("pear", "P" ++ ""), ("fig", "F" ++ ""), ("pear", "Q" ++ "")]
  putStrLn (showMS (mapLookup "pear" f))
  putStrLn (strJoin "," (mapElems f))
  -- Set
  let s = setFromList ["kiwi" ++ "", "apple", "kiwi", "fig" ++ ""]
  putStrLn (show (setSize s))
  putStrLn (show (setMember "apple" s))
  let s2 = setDelete "apple" (setInsert "plum" s)
  putStrLn (strJoin "," (setToList s2))
  putStrLn (show (setToList (setFromList [5, 3, 9, 3, 1])))
