-- Tuple types as positional constructor fields: `Entry (String, Int) Int`, a parametric
-- `Both (a, a)`, a nested tuple. Built, read, updated and freed on every backend (the tuple
-- cells and the strings inside them are reclaimed with their constructor).
data Entry = Entry (String, Int) Int
data Both a = Both (a, a)
data Deep = Deep ((String, String), Int)

key :: Entry -> String
key e = case e of
  Entry p _ -> case p of
    (s, _) -> s

total :: Entry -> Int
total e = case e of
  Entry p n -> case p of
    (_, k) -> k + n

bump :: Entry %1 -> Entry
bump e = case e of
  Entry p n -> Entry p (n + 1)

larger :: Both Int -> Int
larger b = case b of
  Both p -> case p of
    (x, y) -> if x < y then y else x

joinBoth :: Both String -> String
joinBoth b = case b of
  Both p -> case p of
    (x, y) -> x ++ "+" ++ y

inner :: Deep -> String
inner d = case d of
  Deep t -> case t of
    (q, _) -> case q of
      (a, b) -> a ++ b

main :: IO ()
main = do
  let e = Entry ("k" ++ "ey", 4) 3
  putStrLn (key e)
  putStrLn (show (total e))
  let e2 = bump e
  putStrLn (show (total e2))
  putStrLn (show (larger (Both (7, 9))))
  putStrLn (joinBoth (Both ("a" ++ "", "b" ++ "")))
  putStrLn (inner (Deep (("x" ++ "", "y" ++ ""), 1)))
