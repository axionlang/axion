-- A record updated with a field read out of ANOTHER of its fields, chosen by an `if`
-- (`x { dm = if b /= 0 then pd x else dm x }`), where `x` is a surface found in the state. The new
-- record must hold its own copy: it went in sharing `x`'s list, `x` was freed when the state
-- replaced it, and the native build freed that list twice (axwl's damage tracking hit it). The
-- verifier missed it too: the value of an `if` whose branches read a borrowed parameter's field
-- was not seen as such a read.
data Surf = Surf { sid :: Int, pd :: List Int, dm :: List Int }

data St = St { surfs :: List Surf, n :: Int }

putSurf :: Surf -> List Surf -> List Surf
putSurf n ss = map (\s -> if sid s == sid n then n else s) ss

commit :: St -> Surf -> Int -> St
commit s x b =
  let x2 = x { dm = if b /= 0 then pd x else dm x, pd = Nil } in
  s { surfs = putSurf x2 (surfs s) }

-- the same through nested conditionals and a `case`, every branch a field of `x`
pick :: St -> Surf -> Int -> St
pick s x b =
  let x2 = x { pd = (if b > 2 then (if b > 4 then dm x else pd x) else (case b of
                                                                         0 -> dm x
                                                                         _ -> pd x)) } in
  s { surfs = putSurf x2 (surfs s) }

req :: (St -> Surf -> Int -> St) -> St -> Int -> Int -> St
req f s i b = case find (\x -> sid x == i) (surfs s) of
  Nothing -> s
  Just x -> f s x b

-- the field read out of a field read (`pd (cur o)`), and a `where`-local updating its
-- parameter, applied to a field read (`g (cur o)`): the update shares the other fields with
-- `cur o`, which `o` frees (refused natively until the update's copies were made once the local's
-- parameter was known to be borrowed)
data Box = Box { cur :: Surf, tag :: Int }

deep :: Box -> Int -> Surf
deep o b = (cur o) { dm = if b > 0 then pd (cur o) else dm (cur o) }

viaWhere :: Box -> Int -> Surf
viaWhere o b = g (cur o)
  where
    g q = q { sid = b }

measure :: Surf -> Int
measure x = 10 * sum (pd x) + sum (dm x) + sid x

total :: St -> Int
total s = sum (map (\x -> 10 * sum (pd x) + sum (dm x)) (surfs s))

main :: IO ()
main = do
  let s0 = St [Surf 1 [1, 2] [3], Surf 2 [4] [5, 6], Surf 3 [7] [8]] 0
  let s1 = req commit (req commit s0 1 1) 2 0
  putStrLn (showInt (total s1))
  let s2 = req pick (req pick (req pick s1 3 5) 1 0) 2 3
  putStrLn (showInt (total s2))
  let s3 = req commit (req pick s2 3 1) 3 7
  putStrLn (showInt (total s3))
  let o = Box (Surf 4 [1, 2] [3]) 0
  putStrLn (showInt (measure (deep o 1) + measure (deep o 0) + measure (viaWhere o 9) + measure (cur o)))
