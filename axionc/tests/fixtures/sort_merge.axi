-- `sort`/`sortBy` are merge sorts: n log n on every input (sorted, reversed, duplicates) and
-- stable (`sortBy` on the key keeps equal keys in input order). Heap elements (String, records)
-- are moved, not copied: leak-free and corruption-free natively. `show` on a list and
-- `toUpper`/`toLower` join their pieces once.
data Item = Item Int String

key :: Item -> Int
key it = case it of
  Item k _ -> k

label :: Item -> String
label it = case it of
  Item _ s -> s

labels :: List Item -> List String
labels xs = case xs of
  Nil -> Nil
  Cons y ys -> Cons (label y) (labels ys)

main :: IO ()
main = do
  putStrLn (show (sort (Cons 3 (Cons 1 (Cons 2 (Cons 1 (Cons 5 (Cons 4 Nil))))))))
  putStrLn (show (sort (reverse (range 1 9))))
  putStrLn (show (sort (range 1 0)))
  putStrLn (show (sort (Cons 7 Nil)))
  putStrLn (unwords (sort (Cons "pear" (Cons "apple" (Cons "fig" (Cons "apple" Nil))))))
  putStrLn (unwords (labels (sortBy (\a b -> key a <= key b) (Cons (Item 2 "b1") (Cons (Item 1 "a1") (Cons (Item 2 "b2") (Cons (Item 1 "a2") (Cons (Item 0 "z") Nil))))))))
  putStrLn (showInt (sum (sortBy (\a b -> b <= a) (range 1 100))))
  putStrLn (toUpper "Hello, World" ++ toLower " ABC def")
