-- A record's heap field handed to a function that CONSUMES it (rebuilds the list it is given):
-- the most common functional update, `w { cs = change w (cs w) }`, and plain `change w (cs w)`.
-- Every shape here was refused natively (AX0910; found porting rwl, a window manager whose state
-- is a list of window records):
--   * the record owned (it dies at the call): its shell is freed and the list moves on — the drop
--     verifier now sees the read as the list's owner from the read on (it was a borrow of `w`
--     until `w`'s skip-drop, so handing it to `change` first looked like a use after free);
--   * the record borrowed (the caller uses it again): the field is copied where it is consumed;
--   * the update bound by `let` and handed on to another function, the record having no other
--     heap field (`zoom`): the record frees its shell right after the update;
--   * the same with an `if` in between that touches neither the record nor the field (`grab`);
--   * a heap field of a list element returned on one path, a fresh value on another (`keyAct`):
--     copied out, as a getter's result.
-- Interp, cranelift, --release and ASan/LSan agree.
data C = C { cid :: Int, ct :: Int }
data W = W { cs :: List C, f :: Int }

change :: Int -> List C -> List C
change w l = case l of
  Nil -> Nil
  Cons c rest -> if cid c == w then Cons (c { ct = ct c + 9 }) rest else Cons c (change w rest)

-- the list rebuilt up to window `w` (consumes it, as `change`)
rebuild :: Int -> List C -> List C
rebuild w l = case l of
  Nil -> Nil
  Cons c rest -> if cid c == w then Cons c rest else Cons c (rebuild w rest)

-- the record owned here: updated on one path, returned whole on the other
onePath :: W -> W
onePath w = if f w == 0 then w else w { cs = change (f w) (cs w) }

-- always updated
always :: W -> W
always w = w { cs = change (f w) (cs w) }

-- no update: the field itself handed on
justList :: W -> List C
justList w = change (f w) (cs w)

-- the update handed to another function
setF :: W -> Int -> W
setF w k = if k == f w then w else w { f = k }

zoom :: W -> W
zoom w =
  let t = f w in
  if t == 0 then w else setF (w { cs = rebuild t (cs w) }) (t + 1)

-- the same with a conditional between the read and the update that touches neither (`grab`)
grab :: W -> Int -> W
grab w k =
  let l = rebuild k (cs w) in
  let g = if k > 1 then 7 else 8 in
  setF (w { cs = l, f = g }) (g + 1)

data Act = Go Int | Stop | None
data Key = Key { ksym :: Int, kact :: Act }

keyAct :: Int -> List Key -> Act
keyAct i ks = case ks of
  Nil -> None
  Cons k rest -> if i == 1 then kact k else keyAct (i - 1) rest

table :: Int -> List Key
table m = [Key { ksym = 1, kact = Go m }, Key { ksym = 2, kact = Stop }]

score :: Act -> Int
score a = case a of
  Go n -> n
  Stop -> 100
  None -> 1000

tot :: List C -> Int
tot l = case l of
  Nil -> 0
  Cons c r -> cid c * 10 + ct c + tot r * 100

mk :: Int -> W
mk k = W { cs = [C { cid = 1, ct = 0 }, C { cid = 2, ct = 0 }, C { cid = 3, ct = 0 }], f = k }

main :: IO ()
main = do
  -- owned: each record dies at the call
  putStrLn (showInt (tot (cs (onePath (mk 2)))) ++ " " ++ showInt (tot (cs (onePath (mk 0)))))
  putStrLn (showInt (tot (cs (always (mk 3)))) ++ " " ++ showInt (tot (justList (mk 1))))
  let z = zoom (mk 3)
  putStrLn (showInt (tot (cs z)) ++ " " ++ showInt (f z))
  let g = grab (mk 2) 2
  putStrLn (showInt (tot (cs g)) ++ " " ++ showInt (f g))
  -- borrowed: the same record used again after each call
  let w = mk 2
  let a = always w
  let l = justList w
  putStrLn (showInt (tot (cs a)) ++ " " ++ showInt (tot l) ++ " " ++ showInt (tot (cs w)))
  -- a list element's field, or a fresh value
  let t = table 7
  putStrLn (showInt (score (keyAct 1 t) + score (keyAct 2 t) + score (keyAct 3 t)) ++ " "
    ++ showInt (score (keyAct 1 (table 5))))
