-- A let-bound `if`/`case` handing back one of the function's parameters (`let sel = if k then c
-- else p`) names that parameter: the parameter moves only where the chosen value does. Read only,
-- both stay the caller's (was refused natively: lowering took each as moved).
data Sel = Sel { so :: Int, sm :: List String }

-- one of two records, chosen per element and read
walk :: Sel -> Sel -> List Int -> Int
walk c p xs = case xs of
  Nil -> 0
  Cons x rest -> do
    let sel = if x == 0 then c else p
    so sel + length (sm sel) + walk c p rest

-- chosen by a case, three ways
three :: Int -> Sel -> Sel -> Sel -> Int
three k a b c = do
  let s = case k of
    0 -> a
    1 -> b
    _ -> c
  so s

-- (handed back or stored, the chosen one would move and the other be freed: still refused, as
-- before — the one not chosen is not freed on each path)

names :: Sel -> String
names s = strJoin "," (sm s)

main :: IO ()
main = do
  let c = Sel 1 ["a"]
  let p = Sel 10 ["b", "c"]
  let n = walk c p [0, 1, 1]
  putStrLn (showInt n ++ " " ++ showInt (so c + so p) ++ " " ++ showInt (three 1 c p (Sel 5 Nil)))
  putStrLn (names c ++ names p)
