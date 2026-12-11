-- A closure capturing a record whose list field is replaced, in a branch (`if c then st else
-- st { cls = map (\c -> … view st …) (cls st) }`, axrwl's state updates): the closure only
-- borrows `st` and is dropped before `st` is, so `st` is freed on that branch after the update
-- (refused natively before: AX0910 Unbalanced). A closure that escapes keeps its record alive.
data Cl = Cl { cid :: Int, ctags :: Int, cname :: String, cfloat :: Bool }
data St = St { cls :: List Cl, focus :: Int, view :: Int, picked :: List String }
data Keep = Keep { kf :: Int -> Int, kst :: St }

retag :: St -> Int -> St
retag st v = if view st == v then st else st { cls = map (\c -> if ctags c == view st then c { cfloat = not (cfloat c) } else c) (cls st) }

-- two calls lend the closure
both :: St -> Int -> St
both st v =
  if v > 5 then st
  else
    let keep = \c -> ctags c == view st || cid c == focus st in
    st { cls = map (\c -> c { ctags = ctags c + 1 }) (filter keep (cls st)), focus = length (filter keep (cls st)) }

-- in a `case` arm
byPick :: St -> Maybe Int -> St
byPick st m = case m of
  Nothing -> st
  Just k -> st { cls = filter (\c -> cid c /= k && ctags c /= view st) (cls st) }

-- the closure escapes (stored with the record): `st` stays alive in it
keepIt :: St -> Keep
keepIt st = let f = \x -> x + view st in Keep { kf = f, kst = st }

sumCl :: List Cl -> Int
sumCl l = case l of
  Nil -> 0
  Cons c t -> cid c * 7 + ctags c + strLen (cname c) + (if cfloat c then 1 else 0) + sumCl t

mk :: Int -> St
mk v = St { cls = [Cl 1 1 "a" False, Cl 2 2 "bb" True, Cl 3 1 "ccc" False], focus = 2, view = v, picked = ["p"] }

main :: IO ()
main = do
  let s1 = retag (mk 1) 3
  let s2 = retag s1 1
  putStrLn (showInt (sumCl (cls s2)))
  let s3 = both (mk 2) 1
  putStrLn (showInt (sumCl (cls s3) + focus s3))
  let s4 = both s3 9
  putStrLn (showInt (sumCl (cls s4)))
  putStrLn (showInt (sumCl (cls (byPick (mk 1) (Just 2)))))
  putStrLn (showInt (sumCl (cls (byPick (mk 1) Nothing))))
  let k = keepIt (mk 4)
  putStrLn (showInt (kf k 10 + sumCl (cls (kst k))))
