-- A value bound by `let` to an `if`/`case` some arms of which hand back a piece of a borrowed
-- value (a list element, a field) and others a fresh one: owned, so the borrowed arms return a
-- copy. Before, the borrow went out as is: a callee that frees its argument freed the caller's
-- element (axwl's pointer clamp: a double free the verifier missed), and a value only read
-- leaked on the fresh path.
data Act = Key Int Int | Move Int Int | Leave
data InAct = Do Act | Quit

data W = W { wn :: Int, wl :: List Int }

-- uses its action up (the list it is put in is consumed)
sink :: List Act %1 -> Int
sink xs = case xs of
  Nil -> 0
  Cons x rest -> (case x of
    Move a b -> a + b
    Key a _ -> a
    Leave -> 1) + sink rest

use :: Act -> W %1 -> W
use a w = case a of
  Move x y -> w { wn = wn w + x + y }
  _ -> case w of
    W n l -> W (n + 100 + sink [a]) (Cons n l)

-- `case` form, handed to a callee that frees it
go :: List InAct -> W %1 -> W
go xs w = case xs of
  Nil -> w
  Cons x rest -> case x of
    Do a0 -> do
      let a = case a0 of
                Move px py -> if wn w > 1000 then a0 else Move px (min py 5)
                _ -> a0
      go rest (use a w)
    Quit -> go rest w

-- `if` form, renamed, then freed by the callee
go2 :: List Act -> Int -> Int
go2 xs n = case xs of
  Nil -> n
  Cons a0 rest -> do
    let a = if n > 50 then Key n 0 else a0
    let b = a
    go2 rest (n + sink [b])

-- only read: the fresh path freed, the borrowed one not
peek :: List Act -> Int
peek xs = case xs of
  Nil -> 0
  Cons a0 rest -> do
    let a = case a0 of
              Leave -> Move 7 7
              _ -> a0
    (case a of
      Move x y -> x * y
      Key k _ -> k
      Leave -> 0) + peek rest

-- a String field of a borrowed record
data Named = Named { nm :: String, nn :: Int }

label :: Named -> String
label r = do
  let s = if nn r > 2 then nm r else "anon"
  s ++ "!"

keepName :: List Named -> List String
keepName rs = case rs of
  Nil -> Nil
  Cons r rest -> do
    let s = if nn r > 2 then nm r else showInt (nn r)
    Cons s (keepName rest)

main :: IO ()
main = do
  let l = [Do (Move 3 9), Do (Key 4 0), Do Leave, Quit, Do (Move 1 2)]
  let w = go l (W 2 Nil)
  _ <- putStrLn (showInt (wn w) ++ " " ++ showInt (length (wl w)) ++ " " ++ showInt (length l))
  let acts = [Move 1 2, Key 60 0, Leave, Move 4 4]
  _ <- putStrLn (showInt (go2 acts 0) ++ " " ++ showInt (go2 acts 49) ++ " " ++ showInt (length acts))
  _ <- putStrLn (showInt (peek acts) ++ " " ++ showInt (peek [Leave, Leave]))
  let rs = [Named "ann" 3, Named "bo" 1]
  _ <- putStrLn (label (Named "cy" 5) ++ " " ++ label (Named "di" 1))
  putStrLn (strJoin "," (keepName rs) ++ " " ++ strJoin "," (map nm rs))
