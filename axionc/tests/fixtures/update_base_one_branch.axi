-- A record updated and handed on in one branch only (`if c then view (w1 { cs = … }) else w1`):
-- the update shares `w1`'s other fields with its result, so there `w1` frees only what the update
-- replaced; the other branch had the same skip and leaked every field of `w1` (axrwl's `opened`,
-- each window opened). Now a path without the update frees `w1` whole.
data W = W { cs :: List Int, ks :: List String, t :: Int, m :: Int }

change :: Int -> List Int -> List Int
change x cs = case cs of
  Nil -> Nil
  Cons c rest -> if c == x then Cons (c + 1) rest else Cons c (change x rest)

view :: W -> Int -> W
view w n =
  if n == t w then w
  else w { t = n, m = t w }

opened :: W -> Int -> Bool -> W
opened w x sw =
  let w1 = w { cs = Cons x (cs w) } in
  let w2 = if sw && m w1 /= x then view (w1 { cs = change x (cs w1) }) x else w1 in
  let w3 = w2 { m = m w2 + 1 } in
  if t w3 > 0 then w3 { t = t w3 - 1 } else w3

-- a heap field of `w1` read (a borrow, nothing moved out) before the branches
labelled :: W -> Int -> W
labelled w x =
  let w1 = w { cs = Cons x (cs w) } in
  let n = strLen (strJoin "" (ks w1)) in
  let w2 = if x > 3 then view (w1 { cs = change x (cs w1) }) n else w1 in
  w2

shape :: W -> String
shape w = showInt (length (cs w)) ++ " " ++ strJoin "," (ks w) ++ " " ++ showInt (t w) ++ " " ++ showInt (m w)

main :: IO ()
main = do
  let w = W { cs = [1, 2], ks = ["a", "b"], t = 1, m = 0 }
  let a = opened w 5 False
  let b = opened a 6 True
  putStrLn (shape b)
  putStrLn (shape (labelled b 2))
  putStrLn (shape (labelled (opened w 1 True) 7))
