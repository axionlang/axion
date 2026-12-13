-- A function that owns its argument (callers move it in) and returns a field it takes out of it:
-- the result is the caller's. A clause chain tests the argument before it destructures it, and
-- the alias summary read the field as a piece of a value the caller still held, so the call's
-- result was never freed (a leak; fuzz `clauses`).
data T = A | B Int | C T T

size t = case t of
  A -> 1
  B k -> k
  C l r -> size l + size r + 1

h :: T -> T
h (C v1 _) = v1
h t = t

f (C v1 A) (C _ A) = v1
f _ v3 = v3

main = do
  putStrLn (showInt (size (h (C (B 3) A))))
  putStrLn (showInt (size (h (B 4))))
  putStrLn (showInt (size (f (B 3) (C (C A A) (B 1)))))
  putStrLn (showInt (size (f (C (B 5) A) (C A A))))
