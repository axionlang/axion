-- Generic array functions used at heap element types run natively: each use at a concrete
-- type gets a clone at that type (`sortArray$arr$String`, `swapEnds$arr$P`), whose array
-- operations copy the elements in and out. The helpers a clone calls are cloned too.
data P = P String Int

showP :: P -> String
showP p = case p of
  P s n -> s ++ ":" ++ showInt n

swapEnds :: Array a %1 -> Array a
swapEnds a =
  let n = lenArray a in
  let x = getArray a 0 in
  let y = getArray a (n - 1) in
  setArray (setArray a 0 y) (n - 1) x

fill :: Int -> a -> Array a
fill n x = newArray n x

toL :: Array String -> Int -> List String
toL a i = if i >= lenArray a then Nil else Cons (getArray a i) (toL a (i + 1))

sortedPs :: Array P %1 -> List String
sortedPs a = map showP (pList (sortArray a) 0)

pList :: Array P -> Int -> List P
pList a i = if i >= lenArray a then Nil else Cons (getArray a i) (pList a (i + 1))

instance Eq P where
  eq x y = case x of
    P s n -> case y of
      P t m -> s == t && n == m

instance Ord P where
  le x y = case x of
    P s n -> case y of
      P t m -> if s == t then n <= m else s <= t

main :: IO ()
main = do
  let a = setArray (setArray (setArray (newArray 3 "") 0 "pear") 1 "apple") 2 "fig"
  putStrLn (strJoin " " (toL (sortArray a) 0))
  let b = swapEnds (fill 3 "x")
  putStrLn (getArray b 0)
  let c = swapEnds (setArray (fill 2 (P "a" 1)) 1 (P "b" 2))
  putStrLn (showP (getArray c 0))
  let ps = setArray (setArray (setArray (fill 3 (P "b" 2)) 1 (P "a" 9)) 2 (P "b" 1)) 0 (P "c" 0)
  putStrLn (strJoin " " (sortedPs ps))
  let big = fill 40 "w"
  putStrLn (showInt (lenArray (sortArray (setArray big 7 "a"))))
