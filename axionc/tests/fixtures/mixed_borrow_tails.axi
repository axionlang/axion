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

-- a field of a value this function owns, or a fresh string; the owner used up before the value
-- is read (it was read after its owner was freed: a wrong length, no crash)
data Hold = Hold { held :: Named, hk :: Int }

useHold :: Hold -> Int
useHold h = strLen (nm (held h)) + hk h

fieldOrFresh :: Hold %1 -> Int -> Int
fieldOrFresh h x = do
  let v = if x == 2 then nm (held h) else "s5"
  _ <- useHold h
  strLen v

-- a getter's result (a field of a borrowed value), or a fresh string (it leaked unseen)
getName :: Named -> String
getName r = nm r

getterOrFresh :: Named -> Hold %1 -> Int -> Int
getterOrFresh p h x = do
  let v = if x == 6 then getName p else nm p ++ "!"
  _ <- useHold h
  strLen v

-- a borrowed parameter itself on one path, a fresh value on the others (it was refused)
eatActs :: List Act -> Int
eatActs l = length l

paramOrFresh :: Act -> Int -> Int
paramOrFresh a0 x = do
  let v = case mod x 2 of
            0 -> if x > 2 then Move 1 x else a0
            _ -> Move 1 x
  eatActs [v]

-- a field read or a literal, handed back to the caller (it took both for borrows and never
-- freed the copy)
fieldOrLit :: Named -> Int -> String
fieldOrLit p x = do
  let v = if x > 0 then nm p else "s2"
  v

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
  _ <- putStrLn (strJoin "," (keepName rs) ++ " " ++ strJoin "," (map nm rs))
  _ <- putStrLn (showInt (fieldOrFresh (Hold (Named "abc" 1) 2) 2) ++ " "
                 ++ showInt (fieldOrFresh (Hold (Named "abc" 1) 2) 3))
  _ <- putStrLn (showInt (getterOrFresh (Named "pq" 1) (Hold (Named "z" 1) 1) 6) ++ " "
                 ++ showInt (getterOrFresh (Named "pq" 1) (Hold (Named "z" 1) 1) 5))
  let n = Named "abcd" 1
  putStrLn (showInt (paramOrFresh Leave 4 + paramOrFresh Leave 1) ++ " "
            ++ fieldOrLit n 6 ++ " " ++ fieldOrLit n 0 ++ " " ++ nm n)
