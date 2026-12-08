-- A heap field read from what a `case` on a BORROWED list brought out (`Cons c rest -> … name c`)
-- and built into a new value: the new value shared the element's String with the list its caller
-- still frees — the same String freed twice (found porting rwl: `pick` rebuilt a window record
-- from the list, then `toFront` dropped the original). The drop verifier did not see it either: it
-- tracked field reads of borrowed parameters only. Such a read is now copied, and the verifier
-- refuses it uncopied (EmbeddedBorrow). In a record, a Maybe, a tuple, a list, a nested pattern.
-- Interp, cranelift, --release and ASan/LSan agree.
data C = C { cid :: Int, name :: String, tags :: List Int }

-- a record rebuilt from the element found
pick :: Int -> List C -> Maybe C
pick w cs = case cs of
  Nil -> Nothing
  Cons c rest -> if cid c == w then Just (C { cid = cid c, name = name c, tags = tags c }) else pick w rest

dropC :: Int -> List C -> List C
dropC w cs = case cs of
  Nil -> Nil
  Cons c rest -> if cid c == w then rest else Cons c (dropC w rest)

-- the element found moved to the front: the copy kept, the original dropped
toFront :: Int -> List C -> List C
toFront w cs = case pick w cs of
  Nothing -> cs
  Just c -> Cons c (dropC w cs)

-- a tuple and a list of the fields of the first element
firstPair :: List C -> (String, List Int)
firstPair cs = case cs of
  Nil -> ("", Nil)
  Cons c _ -> (name c, tags c)

names :: List C -> List String
names cs = case cs of
  Nil -> Nil
  Cons c rest -> Cons (name c) (names rest)

-- a nested pattern: the second element's name
second :: List C -> Maybe String
second cs = case cs of
  Cons _ (Cons d _) -> Just (name d)
  _ -> Nothing

sumL :: List Int -> Int
sumL l = case l of
  Nil -> 0
  Cons h t -> h + sumL t

total :: List C -> Int
total l = case l of
  Nil -> 0
  Cons c r -> cid c * 100 + strLen (name c) * 10 + sumL (tags c) + total r * 1000

lens :: List String -> Int
lens l = case l of
  Nil -> 0
  Cons s r -> strLen s + 10 * lens r

mk :: Int -> String -> C
mk i s = C { cid = i, name = s ++ "!", tags = [i, i] }

main :: IO ()
main = do
  putStrLn (showInt (total (toFront 2 [mk 1 "ab", mk 2 "xyz"])))
  let l = [mk 3 "a", mk 4 "bcd"]
  let pairLen = case firstPair l of
        (a, b) -> strLen a + sumL b
  let n = names l
  let s = second l
  putStrLn (showInt pairLen ++ " " ++ showInt (lens n) ++ " "
    ++ showInt (strLen (fromMaybe "" s)) ++ " " ++ showInt (total l))
