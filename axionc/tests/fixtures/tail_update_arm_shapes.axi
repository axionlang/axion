-- A record's heap field moved out (handed to a call, or read and used after) and the record then
-- updated by copy at the end of each arm of a tail conditional — one a `_ <- …` statement makes,
-- a choice of updates, nested ones, an arm where the record is dead — or read, updated and the
-- read used after the update. Each record must be freed once on every path, without the fields
-- moved out or still read. All of these were refused natively (AX0910) before.
data R = R { rp :: List Int }
data H = H { hp :: List Int, hq :: List Int, hs :: String, hn :: Int }
data W = W { wh :: H, ws :: String }

pass :: Int -> List Int -> R
pass n ps = if n > 0 then R (Cons n ps) else R ps

-- a statement, then the update
a1 :: Int -> W %1 -> W
a1 n w = case w of
  W h s -> do
    let r = pass n (hp h)
    let ps = rp r
    _ <- putStr ""
    W (h { hp = ps }) s

-- one arm updates, the other returns a fresh record (h dead there)
a2 :: Int -> W %1 -> W
a2 n w = case w of
  W h s -> do
    let r = pass n (hp h)
    let ps = rp r
    if n > 5 then W (h { hp = ps }) s else W (H ps [] "fresh" 0) s

-- arms update different fields
a3 :: Int -> W %1 -> W
a3 n w = case w of
  W h s -> do
    let r = pass n (hp h)
    let ps = rp r
    if n > 5 then W (h { hp = ps, hs = "big" }) s else W (h { hp = ps, hq = [7] }) s

-- nested conditionals, a case on a scalar field
a4 :: Int -> W %1 -> W
a4 n w = case w of
  W h s -> do
    let r = pass n (hp h)
    let ps = rp r
    _ <- putStr ""
    if n > 5 then (if hn h > 0 then W (h { hp = ps }) s else W (h { hp = ps, hn = 1 }) s)
    else case n of
      0 -> W (h { hp = ps, hs = "zero" }) s
      _ -> W (h { hp = ps }) (s ++ "!")

-- the read field used after the update in one arm (alias kept)
a5 :: Int -> W %1 -> W
a5 n w = case w of
  W h s -> do
    let q = hq h
    let r = pass n (hp h)
    let ps = rp r
    _ <- putStr ""
    if n > 5 then W (h { hp = ps }) (s ++ showInt (length q)) else W (h { hp = ps }) s

-- the string field read and moved into the result in an arm
a6 :: Int -> W %1 -> W
a6 n w = case w of
  W h s -> do
    let t = hs h
    let r = pass n (hp h)
    let ps = rp r
    _ <- putStr ""
    if n > 5 then W (h { hp = ps, hs = "x" }) t else W (h { hp = ps }) s

-- a field read, the record updated, the read used after the update (no branch)
st :: Int -> W %1 -> W
st n w = case w of
  W h s -> do
    let q = hq h
    let t = hp h
    W (h { hp = Cons n t }) (s ++ showInt (length q))

-- a read moved into the result in the dead arm
d2 :: Int -> W %1 -> W
d2 n w = case w of
  W h s -> do
    let t = hs h
    let r = pass n (hp h)
    let ps = rp r
    if n > 5 then W (h { hp = ps }) s else W (H ps [] t 0) s

-- three arms: update, dead, update
d3 :: Int -> W %1 -> W
d3 n w = case w of
  W h s -> do
    let r = pass n (hp h)
    let ps = rp r
    _ <- putStr ""
    case n of
      0 -> W (h { hp = ps, hs = "zero" }) s
      1 -> W (H ps [9, 9] "one" 1) (s ++ "1")
      _ -> W (h { hp = ps }) s

-- dead arm drops both the record and the scrutinee string
d4 :: Int -> W %1 -> String
d4 n w = case w of
  W h s -> do
    let r = pass n (hp h)
    let ps = rp r
    if n > 5 then (case W (h { hp = ps }) s of
                     W h2 s2 -> s2 ++ showInt (length (hp h2)))
    else "d" ++ showInt (length ps)

shw :: W -> String
shw w = case w of
  W h s -> showInt (length (hp h)) ++ "/" ++ showInt (length (hq h)) ++ "/" ++ hs h ++ "/" ++ showInt (hn h) ++ "/" ++ s

mk :: W
mk = W (H [1, 2] [3] "s" 0) "w"

main :: IO ()
main = do
  _ <- putStrLn (shw (a1 1 mk) ++ " " ++ shw (a1 0 mk))
  _ <- putStrLn (shw (a2 9 mk) ++ " " ++ shw (a2 1 mk))
  _ <- putStrLn (shw (a3 9 mk) ++ " " ++ shw (a3 1 mk))
  _ <- putStrLn (shw (a4 9 mk) ++ " " ++ shw (a4 0 mk) ++ " " ++ shw (a4 2 mk))
  _ <- putStrLn (shw (a5 9 mk) ++ " " ++ shw (a5 1 mk))
  _ <- putStrLn (shw (a6 9 mk) ++ " " ++ shw (a6 1 mk))
  _ <- putStrLn (shw (st 3 mk))
  _ <- putStrLn (shw (d2 9 mk) ++ " " ++ shw (d2 1 mk))
  _ <- putStrLn (shw (d3 0 mk) ++ " " ++ shw (d3 1 mk) ++ " " ++ shw (d3 4 mk))
  putStrLn (d4 9 mk ++ " " ++ d4 1 mk)
