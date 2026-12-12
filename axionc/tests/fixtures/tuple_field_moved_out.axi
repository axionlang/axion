-- Heap fields moved out of an OWNED tuple are freed on every path.
--  * `lookupOwn` takes the list (`%1`): a `(key, val)` entry's `val` is handed to a consuming
--    `copyValue` on the path that finds the key and was freed on no other path (each entry
--    walked past leaked its Value and the String inside it);
--  * `lookupLent` borrows the list, and a caller whose list dies at the call reaches an owning
--    copy of it (`lookupLent$own1`), which had the same leak;
--  * `data Both a = Both (a, a)`: a tuple field built from a type parameter counted as a
--    scalar, so taken out of an owned `Both String` the tuple and its strings were never freed.
data Value = IntV Int | StrV String

copyValue :: Value %1 -> Value
copyValue v = case v of
  IntV n -> IntV n
  StrV s -> StrV (strAppend s "")

lookupOwn :: String -> List (String, Value) %1 -> Either String Value
lookupOwn k env = case env of
  Nil -> Left (strAppend "unbound: " k)
  Cons kv rest -> case kv of
    (key, val) -> if strCmp key k == 0 then Right (copyValue val) else lookupOwn k rest

readValue :: Value -> Value
readValue v = case v of
  IntV n -> IntV n
  StrV s -> StrV (strAppend s "")

lookupLent :: String -> List (String, Value) -> Either String Value
lookupLent k env = case env of
  Nil -> Left (strAppend "unbound: " k)
  Cons kv rest -> case kv of
    (key, val) -> if strCmp key k == 0 then Right (readValue val) else lookupLent k rest

env :: Int -> List (String, Value)
env n = [(strAppend "a" "", StrV (strAppend "x" "")), (strAppend "b" "", StrV (strAppend "y" "")), (strAppend "c" "", IntV n)]

found :: Either String Value -> Int
found r = case r of
  Left e -> 0
  Right v -> case v of
    IntV n -> n
    StrV s -> 0

data Both a = Both (a, a)

joinBoth :: Both String %1 -> String
joinBoth b = case b of
  Both p -> case p of
    (x, y) -> x ++ y

larger :: Both Int %1 -> Int
larger b = case b of
  Both p -> case p of
    (x, y) -> if x < y then y else x

rounds :: Int -> Int -> Int
rounds i acc =
  if i == 0 then acc
  else
    let a = found (lookupOwn "c" (env i)) in
    let b = found (lookupLent "c" (env i)) in
    let c = strLen (joinBoth (Both (strAppend "p" "", strAppend "q" ""))) in
    rounds (i - 1) (acc + a + b + c + larger (Both (i, 1)))

main :: IO ()
main = putStrLn (show (rounds 100 0))
