-- A generic function that returns an element of a container it only borrows (`lookup`) is cloned
-- at each heap value type, so the clone copies the element out: the caller frees the table and
-- the result separately (the generic body would hand back the table's own string).

lookupI :: Int -> List (Int, v) -> Maybe v
lookupI k xs = case xs of
  Nil -> Nothing
  Cons p rest -> case p of
    (a, b) -> if a == k then Just b else lookupI k rest

lookupE :: Eq k => k -> List (k, v) -> Maybe v
lookupE k xs = case xs of
  Nil -> Nothing
  Cons p rest -> case p of
    (a, b) -> if a == k then Just b else lookupE k rest

-- reached through another generic function: each clone of `firstOf` calls the matching clone
grabHead :: List a -> Maybe a
grabHead xs = case xs of
  Nil -> Nothing
  Cons y ys -> Just y

firstOf :: List a -> Maybe a
firstOf xs = grabHead xs

data Tree k v = Leaf | Node (Tree k v) k v (Tree k v)

insertT :: Ord k => k -> v -> Tree k v %1 -> Tree k v
insertT k v t = case t of
  Leaf -> Node Leaf k v Leaf
  Node l k2 v2 r ->
    if k < k2 then Node (insertT k v l) k2 v2 r
    else if k2 < k then Node l k2 v2 (insertT k v r)
    else Node l k v r

findT :: Ord k => k -> Tree k v -> Maybe v
findT k t = case t of
  Leaf -> Nothing
  Node l k2 v r -> if k < k2 then findT k l else if k2 < k then findT k r else Just v

orNone :: Maybe String -> String
orNone m = case m of
  Just s -> s
  Nothing -> "none"

main :: IO ()
main = do
  let tbl = [(1, "one" ++ "!"), (2, "two" ++ "!")]
  putStrLn (orNone (lookupI 2 tbl))
  putStrLn (orNone (lookupI 3 tbl))
  let named = [("k1", "v" ++ "1"), ("k2", "v" ++ "2")]
  putStrLn (orNone (lookupE "k1" named))
  putStrLn (orNone (lookupE "zz" named))
  case lookupE 2 [(1, 10), (2, 20)] of
    Just n -> putStrLn (show n)
    Nothing -> putStrLn "no"
  let ws = ["x" ++ "1", "y" ++ "2"]
  putStrLn (orNone (firstOf ws))
  putStrLn (orNone (grabHead ws))
  let t = insertT "b" ("B" ++ "") (insertT "a" ("A" ++ "") (insertT "c" ("C" ++ "") Leaf))
  putStrLn (orNone (findT "a" t))
  putStrLn (orNone (findT "c" t))
  putStrLn (orNone (findT "q" t))
