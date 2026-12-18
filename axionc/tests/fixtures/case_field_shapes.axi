-- Four `case` shapes axwl's move/resize ran into (1-3 refused natively, AX0910/AX0911; 4 leaked):
--  1. a scrutinee stored whole in one arm that also returns a scalar field of it (`(d, Cons a l)`):
--     the field was taken for a pointer into the scrutinee, so the other arms never freed it;
--  2. an `Int` from a nested `List Int` pattern on a call's result, stored twice (`G b c c`):
--     taken for a heap value;
--  3. a heap field matched by `_` (`S k _`) of a value handed on whole on another path: never freed;
--  4. a String made inside an arm of a let-bound `case` and only read there (`n ++ (case sc of
--     Sc k g -> " " ++ show k)` in `main`): never freed, and the verifier did not see it.

data Act = Key Int String | Move Int Int | Mods Int Int

-- 1
keep :: Act -> List Act -> (Int, List Act)
keep a l = case a of
  Move x y -> (x + y, l)
  Mods d _ -> (d, Cons a l)
  Key d _ -> (d, Cons a l)

label :: Act -> String
label a = case a of
  Key _ s -> s
  Move _ _ -> "move"
  Mods _ _ -> "mods"

-- 2
data G = NoG | G Int Int Int

look :: Int -> List Int
look x = [x, x + 1, x + 2]

pick :: Int -> G
pick x = case look x of
  Cons _ (Cons b (Cons c _)) -> G b c c
  _ -> NoG

-- 3
data Grab = NoGrab | Grab Int String
data Sc = Sc Int Grab
data Wd = Wd String Sc

held :: Sc -> Bool
held s = case s of
  Sc _ g -> case g of
    NoGrab -> False
    _ -> True

release :: Int -> Wd -> Wd
release b w =
  if b == 0 && held (wsc w) then case w of
    Wd n sc -> case sc of
      Sc k _ -> Wd n (Sc k NoGrab)
  else w

wsc :: Wd -> Sc
wsc w = case w of
  Wd _ s -> s

main :: IO ()
main = do
  let r1 = keep (Move 2 3) Nil
  let r2 = keep (Key 7 ("k" ++ "ey")) (snd r1)
  let r3 = keep (Mods 8 0) (snd r2)
  putStrLn (show (fst r1) ++ " " ++ show (fst r2) ++ " " ++ show (fst r3) ++ " "
            ++ strJoin "," (map label (snd r3)))
  putStrLn (case pick 5 of
    G b c d -> show (b + c + d)
    NoG -> "-")
  let w = release 0 (Wd ("w" ++ "1") (Sc 4 (Grab 1 ("g" ++ "rab"))))
  putStrLn (case w of
    Wd n sc -> n ++ (case sc of
      Sc k g -> " " ++ show k ++ (if held (Sc k g) then " held" else " free")))
  let w2 = release 1 (Wd ("w" ++ "2") (Sc 5 (Grab 2 "x")))
  putStrLn (case w2 of
    Wd n sc -> n ++ (if held sc then " held" else " free"))
