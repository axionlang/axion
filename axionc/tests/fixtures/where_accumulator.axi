-- A `where`-local accumulator over heap values (`go acc (Cons y ys) = go (Cons y acc) ys`):
-- * unsigned, it was refused natively (AX0910): its accumulator was not freed on the path where
--   no clause matches, and the cells it built were typed `List Int` (the local is generalized
--   over its own variables; they now take the one type it is used at);
-- * signed, it compiled but leaked every String: the cells' destructor was `List Int`'s.
-- `rev ws` then `ws` again is AX0004 in the editor, as natively: `rev` hands its list to a local
-- that rebuilds from it (see salsa.rs); here each list is used once.
data Item = Item String Int

rev :: List String -> List String
rev xs = go Nil xs
  where
    go acc Nil = acc
    go acc (Cons y ys) = go (Cons y acc) ys

revSigned :: List String -> List String
revSigned xs = go Nil xs
  where
    go :: List String -> List String -> List String
    go acc Nil = acc
    go acc (Cons y ys) = go (Cons y acc) ys

names :: List Item -> List String
names items = walk Nil items
  where
    walk acc Nil = rev acc
    walk acc (Cons (Item n k) rest) = walk (Cons (n ++ "=" ++ showInt k) acc) rest

main :: IO ()
main = do
  putStrLn (strJoin "," (rev ["a", showInt 1, "c"]))
  putStrLn (strJoin "," (revSigned ["x", showInt 2, "z"]))
  putStrLn (strJoin "," (names [Item "p" 1, Item (showInt 7) 2]))
