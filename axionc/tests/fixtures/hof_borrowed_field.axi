-- A higher-order call over a FIELD of a borrowed value (`map member ms` where `ms` came out of
-- the parameter) lends the field when the function passed in is a monomorphic top-level function
-- that consumes nothing: the call compiles to the clone `map$$member`, which only reads its list.
-- The generic `map` owns its list (an unknown closure may keep each element), and the enclosing
-- function used to inherit that through the field, so a caller using the value twice was refused
-- on every backend (AX0001) — the shape of any recursive walk over key/value lists (JSON, ASTs,
-- environments), mutually recursive or not. `cons2` stores its argument, so a fold with it still
-- owns its list (see `consumeds` below, used once). The same holds for a variable passed to a
-- user HOF twice (`sumWith strLen2 v + sumWith strLen2 v`): the linear checker lends it at each
-- call, in the batch build (the clone's caller view) and in the editor (the generic call) alike.
-- A lambda that captures nothing and only reads its parameter lends the same way (`lens` below).
data Json = JNum Int | JStr String | JObj (List (String, Json)) | JArr (List Json)

render :: Json -> String
render j = case j of
  JNum n -> showInt n
  JStr s -> "\"" ++ s ++ "\""
  JObj ms -> "{" ++ strJoin "," (map member ms) ++ "}"
  JArr xs -> "[" ++ strJoin "," (map render xs) ++ "]"

member :: (String, Json) -> String
member p = case p of
  (k, v) -> k ++ ":" ++ render v

size :: Json -> Int
size j = case j of
  JNum n -> 1
  JStr s -> strLen s
  JObj ms -> foldl addMember 1 ms
  JArr xs -> 1 + sum (map size xs)

addMember :: Int -> (String, Json) -> Int
addMember acc p = case p of
  (k, v) -> acc + strLen k + size v

data Env = Env { names :: List (String, String), depth :: Int }

binding :: (String, String) -> String
binding p = case p of
  (k, v) -> k ++ "=" ++ v

showEnv :: Env -> String
showEnv e = strJoin ";" (map binding (names e)) ++ "@" ++ showInt (depth e)

addLen :: String -> Int -> Int
addLen s acc = strLen s + acc

data Bag = Bag (List String) Int

weigh :: Bag -> Int
weigh b = case b of
  Bag ss n -> n + foldr addLen 0 ss

cons2 :: String -> List String -> List String
cons2 x acc = Cons x acc

consumeds :: Bag -> List String
consumeds b = case b of
  Bag ss n -> foldr cons2 Nil ss

strLen2 :: String -> Int
strLen2 s = strLen s * 2

sumWith :: (String -> Int) -> List String -> Int
sumWith f xs = case xs of
  Nil -> 0
  Cons x rest -> f x + sumWith f rest

twice :: List String -> Int
twice v = sumWith strLen2 v + sumWith strLen2 v

data Doc = Doc (List String) Int

lens :: Doc -> Int
lens d = case d of
  Doc ws n -> n + sum (map (\w -> strLen w * 10) ws) + sumWith (\_ -> 1) ws

-- a capturing lambda that only reads its parameter lends, as does a partial application of a
-- function consuming nothing (the clone takes the captures as leading parameters)
capture :: Int -> List String -> Int
capture n v = sumWith (\s -> strLen s + n) v + sumWith (\s -> n) v

big :: Int -> String -> Int
big n s = strLen s + n

partial :: List String -> Int
partial v = sumWith (big 1) v + sumWith (big 2) v

selfCap :: List String -> Int
selfCap v = sumWith (\s -> strLen s + length v) v + sumWith strLen2 v

docCap :: Int -> Doc -> Int
docCap k d = case d of
  Doc ws n -> sumWith (\w -> strLen w + k) ws + n

main :: IO ()
main = do
  let j = JObj [("a", JNum 1), ("b", JArr [JStr "x", JObj [("c", JNum 2)]]), ("d", JObj [])]
  putStrLn (render j)
  putStrLn (render j)
  putStrLn (showInt (size j + size j))
  let e = Env [("x", "1"), ("y", "22")] 3
  putStrLn (showEnv e)
  putStrLn (showEnv e)
  let b = Bag ["ab", "cde", ""] 4
  putStrLn (showInt (weigh b + weigh b))
  putStrLn (strJoin "," (consumeds b))
  let v = ["ab", "c"]
  putStrLn (showInt (sumWith strLen2 v + twice v + length (map strLen2 v)))
  putStrLn (strJoin "" (map binding (names e)))
  let d = Doc ["abc", "de"] 1
  putStrLn (showInt (lens d + lens d + sumWith (\w -> strLen w) v + sumWith (\w -> strLen w) v))
  putStrLn (showInt (capture 10 v + partial v + selfCap v + docCap 5 d + docCap 5 d))
