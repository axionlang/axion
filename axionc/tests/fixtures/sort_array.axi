-- `sortArray`: in-place introsort over an `Array` (quicksort + insertion sort + heapsort
-- fallback). Checked against the list `sort` on random, duplicate-heavy, sorted, reversed and
-- tiny inputs, over Int, Float and Bool; `sortArrIntro … 0` forces the heapsort path.
lcg :: Int -> Int
lcg s = mod (s * 1103515245 + 12345) 2147483648

fillWith :: Array Int %1 -> Int -> Int -> Int -> Int -> Array Int
fillWith a i n s m = if i >= n then a else fillWith (setArray a i (mod s m)) (i + 1) n (lcg s) m

fillDesc :: Array Int %1 -> Int -> Int -> Array Int
fillDesc a i n = if i >= n then a else fillDesc (setArray a i (n - i)) (i + 1) n

toList :: Array Int -> Int -> Int -> List Int
toList a i n = if i >= n then Nil else Cons (getArray a i) (toList a (i + 1) n)

listOf :: Int -> Int -> Int -> Int -> List Int
listOf i n s m = if i >= n then Nil else Cons (mod s m) (listOf (i + 1) n (lcg s) m)

sameAsList :: Int -> Int -> Int -> Bool
sameAsList n s m =
  let a = sortArray (fillWith (newArray n 0) 0 n s m) in
  toList a 0 n == sort (listOf 0 n s m)

heapPath :: Int -> Int -> Bool
heapPath n s =
  let a = sortArrIntro (fillWith (newArray n 0) 0 n s 1000) 0 n 0 in
  toList a 0 n == sort (listOf 0 n s 1000)

fl :: Array Float %1 -> Array Float
fl a = setArray (setArray (setArray (setArray a 0 2.5) 1 (0.0 -. 1.0)) 2 10.0) 3 0.5

bl :: Array Bool %1 -> Array Bool
bl a = setArray (setArray a 0 True) 2 True

main :: IO ()
main = do
  putStrLn (show (sameAsList 400 7 1000000))
  putStrLn (show (sameAsList 300 11 3))
  putStrLn (show (sameAsList 200 5 1))
  putStrLn (show (heapPath 300 13))
  putStrLn (show (heapPath 5 17))
  let d = sortArray (fillDesc (newArray 200 0) 0 200)
  putStrLn (show (toList d 0 5))
  let s2 = sortArray d
  putStrLn (show (toList s2 195 200))
  putStrLn (show (toList (sortArray (fillWith (newArray 2 0) 0 2 3 10)) 0 2))
  putStrLn (show (lenArray (sortArray (newArray 0 4))))
  putStrLn (show (toList (sortArray (newArray 1 4)) 0 1))
  let f = sortArray (fl (newArray 4 0.0))
  putStrLn (show (getArray f 0) ++ " " ++ show (getArray f 1) ++ " " ++ show (getArray f 2) ++ " " ++ show (getArray f 3))
  let b = sortArray (bl (newArray 3 False))
  putStrLn (show (getArray b 0) ++ " " ++ show (getArray b 1) ++ " " ++ show (getArray b 2))
