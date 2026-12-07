-- A heap field read from a BORROWED parameter, built into a new value: the new value must own a
-- copy, since the caller still owns (and frees) the original. Auto-Drop did not copy it and the
-- drop verifier did not see it — `push s v = s { xs = Cons v (xs s) }` freed the old list twice,
-- found porting rwl to Axion (examples/axrwl). Each function below is called on a value the
-- caller keeps using afterwards. With the copy off (AXION_NO_ALIAS_COPY=1) the verifier now
-- refuses this file (EmbeddedBorrow, run.rs). Interp, cranelift, --release and ASan/LSan agree.
data S = S { xs :: List Int, n :: Int }
data T = T { inner :: S, tag :: Int }

consField :: S -> Int -> List Int
consField s v = Cons v (xs s)

rebuild :: S -> Int -> S
rebuild s v = S { xs = Cons v (xs s), n = n s + 1 }

push :: S -> Int -> S
push s v = s { xs = Cons v (xs s), n = n s + 1 }

pair :: S -> (List Int, Int)
pair s = (xs s, n s)

deep :: T -> Int -> List Int
deep t v = Cons v (xs (inner t))

pushAll :: S -> List Int -> S
pushAll s vs = case vs of
  Nil -> s
  Cons v rest -> pushAll (push s v) rest

sumL :: List Int -> Int
sumL l = case l of
  Nil -> 0
  Cons h t -> h + sumL t

main :: IO ()
main = do
  let s = S { xs = [1, 2, 3], n = 0 }
  let a = consField s 10
  let b = rebuild s 20
  let c = push s 30
  let p = pair s
  let t = T { inner = s, tag = 7 }
  let d = deep t 40
  let e = pushAll c [4, 5, 6]
  putStrLn (showInt (sumL a) ++ " " ++ showInt (sumL (xs b)) ++ " " ++ showInt (sumL (xs c)))
  putStrLn (showInt (case p of
    (l, k) -> sumL l + k))
  putStrLn (showInt (sumL d) ++ " " ++ showInt (sumL (xs e)) ++ " " ++ showInt (n e))
  putStrLn (showInt (sumL (xs (inner t))) ++ " " ++ showInt (tag t))
