-- Record-update and capture shapes axwl's popups ran into (each refused natively before, AX0910):
--  1. a record update captured by a lambda and returned from it (`\q -> if … then p2 else q`, with
--     `p2 = p { pb = 7 }`): the update's result had no type the capture copy knew, so the lambda
--     handed on a value it only borrows (DropOfAlias);
--  2. the same with a conditional (`p2 = if c then P 1 7 else p`, or a String): uncopied too, and
--     never freed after the closure — it was freed only when still used after the closure died;
--  3. an update's result handed to a function that stores it (`quiet (s2 { surfs = l })`): the
--     new field `l` stayed in the owned set and was freed after the call, under the result;
--  4. an update of `s` in one branch and a read of a field of `s` in a sibling branch: the
--     verifier took the first branch's sharing for the second's, a false use after free;
--  5. a heap field handed on out of a record still read later (`w (left g) 0`, then `found g`
--     after a print, or in each arm of a case): the verifier saw the read as one it must not free
--     (DropOfAlias), the field's move-out through `do` sequencing and the arms escaping it.

data P = P { pa :: Int, pb :: Int }
data T = T { objs :: List Int, ss :: List Int, ps :: List Int }
data Out = Out { st :: T, events :: List Int }

-- 1
setB :: List P -> P -> Int -> List P
setB qs p o = let p2 = p { pb = 7 } in map (\q -> if pa q == o then p2 else q) qs

-- 2
pickB :: List P -> P -> Int -> List P
pickB qs p o = let p2 = if o == 1 then P 1 70 else p in map (\q -> if pa q == o then p2 else q) qs

pickS :: List String -> String -> Int -> List String
pickS qs p o = let p2 = if o == 1 then "x" ++ "y" else p in map (\q -> if strLen q == 1 then p2 else q) qs

-- 3
quiet :: T -> Out
quiet s = Out s Nil

added :: Int -> T -> T
added o s = s { objs = Cons o (objs s) }

addAll :: T -> Int -> Out
addAll s a0 =
  let s2 = added a0 s in
  case find (\x -> x == a0) (ss s) of
    Nothing -> quiet s2
    Just x -> quiet (s2 { ss = map (\y -> y + x) (ss s) })

-- 4
step :: T -> Int -> Int -> Out
step s o a0 =
  if o == 0 then quiet (s { ss = map (\x -> x + a0) (ss s) })
  else if o == 1 then quiet ((added a0 s) { ps = Cons a0 (ps s) })
  else quiet s

total :: T -> Int
total t = sum (objs t) + sum (ss t) + sum (ps t)

data Got = Got { found :: Maybe Int, left :: List Int }

waitG :: List Int -> Int -> Got
waitG pend n = if n == 0 then Got Nothing pend else Got (Just n) [n]

leftover :: Int -> String
leftover n = do
  let g = waitG [1, 2] n
  let g2 = waitG (left g) 0
  _ <- putStrLn (show (length (left g2)))
  case found g of
    Just _ -> "got"
    Nothing -> "none"

main :: IO ()
main = do
  putStrLn (show (map pb (setB [P 1 2, P 2 3, P 1 4] (P 1 9) 1)))
  putStrLn (show (map pb (pickB [P 1 2, P 2 3] (P 2 9) 1)))
  putStrLn (show (map pb (pickB [P 1 2, P 2 3] (P 2 9) 2)))
  putStrLn (strJoin "," (pickS ["a", "bc", "d"] ("z" ++ "z") 1))
  putStrLn (strJoin "," (pickS ["a", "bc"] ("z" ++ "z") 0))
  putStrLn (show (total (st (addAll (T [1] [2, 5] [3]) 5))))
  putStrLn (show (total (st (addAll (T [1] [2] [3]) 4))))
  putStrLn (show (total (st (step (T [1] [2] [3]) 0 10))))
  putStrLn (show (total (st (step (T [1] [2] [3]) 1 10))))
  putStrLn (show (total (st (step (T [1] [2] [3]) 2 10))))
  putStrLn (leftover 3)
  putStrLn (leftover 0)
