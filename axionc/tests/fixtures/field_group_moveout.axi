-- A record read only for its fields: several heap fields read out of it, then the record is no
-- longer used. Each read field owns its value from the read on, and the record frees its shell
-- once (`drop v : T skip{…every slot read…}`). Natively refused before (the shell was freed after
-- the LAST read, with the fields read before it still in use).
data Mon = Mon { name :: String, tags :: List Int, num :: Int, sym :: String }

sumL :: List Int -> Int
sumL l = case l of
  Nil -> 0
  Cons h t -> h + sumL t

label :: Mon -> String
label m = name m ++ show (tags m)

-- three heap fields, a scalar one between them, other code between the reads
three :: Int -> String
three k =
  let m = Mon (showInt k) [k, k + 1] (k * 2) "s" in
  let a = name m in
  let w = k + 1 in
  let n = num m in
  let t = tags m in
  let z = sym m in
  a ++ z ++ showInt (sumL t + n + w)

-- the fields leave in a new value
data Pair = Pair { pname :: String, ptags :: List Int }

split :: Int -> Pair
split k =
  let m = Mon "p" [k] k "q" in
  let a = name m in
  let t = tags m in
  Pair { pname = a, ptags = t }

-- a branch after the reads, each field used on one side only
pick :: Bool -> Int -> String
pick b k =
  let m = Mon "left" [k, k] k "right" in
  let a = name m in
  let z = sym m in
  if b then a else z

main :: IO ()
main = do
  let m = Mon "one" [1, 2] 3 "x"
  putStrLn (label m)
  let m2 = Mon "two" [3] 4 "y"
  putStrLn (name m2 ++ show (tags m2))
  putStrLn (three 5)
  let p = split 7
  putStrLn (pname p ++ showInt (sumL (ptags p)))
  putStrLn (pick True 1)
  putStrLn (pick False 1)
