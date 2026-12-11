-- A heap field of a record this function OWNS, handed to a function that consumes it, while
-- the record itself is still used whole (returned, passed on, put in a tuple): the field is
-- copied where it is consumed. It was given away and freed under the record handed back — a
-- use-after-free the drop verifier accepted (found porting rwl: its overview). The same for a
-- local record whose field goes into a list that is freed while the record is kept (a double
-- free, found writing `deriving (Copy)`). With the copy off (AXION_NO_ALIAS_COPY=1) the verifier
-- refuses every shape (DropOfAlias).

data C = C { cid :: Int, cname :: String }
data Inner = Inner { items :: List C, tag :: Int }
data W = W { cs :: List C, inner :: Inner, n :: Int }

keep :: List C -> List C
keep xs = case xs of
  Nil -> Nil
  Cons c rest -> if strLen (cname c) == 0 then keep rest else Cons c (keep rest)

ids :: List C -> List Int
ids xs = case xs of
  Nil -> Nil
  Cons c rest -> Cons (cid c) (ids rest)

total :: List Int -> Int
total ws = case ws of
  Nil -> 0
  Cons w rest -> w + total rest

names :: List C -> String
names xs = strConcat (nameList xs)

nameList :: List C -> List String
nameList xs = case xs of
  Nil -> Nil
  Cons c rest -> Cons (strAppend (cname c) "") (nameList rest)

-- returned whole after a let-bound consumer of its field (axrwl's overview)
overview :: W -> W
overview w =
  let xs = ids (keep (cs w)) in
  do
    _ <- putStrLn (show (total xs))
    w

-- returned from both branches of a test on the consumed field
check :: W -> W
check w = if length (reverse (cs w)) > 2 then w else w

-- passed on whole to another function
bumpN :: W -> W
bumpN w = w { n = n w + 1 }

passOn :: W -> W
passOn w =
  let k = length (keep (cs w)) in
  bumpN (w { n = n w + k })

-- in a tuple with a value computed from its consumed field
withCount :: W -> (W, Int)
withCount w =
  let k = total (ids (keep (cs w))) in
  (w, k)

-- a field of a field
deep :: W -> W
deep w =
  let k = total (ids (keep (items (inner w)))) in
  if k > 0 then w else w

-- a LOCAL record: its field built into a list that is consumed, and the record kept after
local :: Int -> Int
local i =
  let c = mk i in
  let s = strConcat [cname c, "!"] in
  let kept = Just c in
  case kept of
    Just k -> strLen s + strLen (cname k)
    Nothing -> 0

mk :: Int -> C
mk i = C i (if i == 2 then "" else strAppend "c" (show i))

main :: IO ()
main = do
  let w0 = W (Cons (mk 1) (Cons (mk 2) (Cons (mk 3) Nil))) (Inner (Cons (mk 4) (Cons (mk 2) Nil)) 9) 7
  let w1 = overview w0
  let w2 = check w1
  let w3 = passOn w2
  let p = withCount w3
  case p of
    (w4, k) -> do
      let w5 = deep w4
      putStrLn (show k ++ " " ++ show (n w5) ++ " " ++ show (length (cs w5)))
      putStrLn (names (cs w5) ++ " " ++ names (items (inner w5)) ++ " " ++ show (tag (inner w5)))
      putStrLn (show (local 3))
