-- derive_copy.axi — `deriving (Copy)`: `copy x` is a value equal to `x` that shares nothing with
-- it, and `x` is only read. It is the copy the ownership rules ask for when a value is taken out
-- of a structure that keeps it (a record picked out of a list), written by the compiler field by
-- field instead of by hand; nothing is ever shared implicitly. Built-in for Int, Float, Bool,
-- String, lists and Maybe of copyable values; a data type derives it when every field has it.
data Mon = Mon { mid :: Int, name :: String, tags :: List Int, subs :: List String, f :: Float, on :: Bool }
  deriving (Copy)
data Sh = Circle Int String | Box (List Int) | Empty
  deriving (Copy)
data Holder = Holder { mon :: Mon, shapes :: List Sh, best :: Maybe Mon }
  deriving (Copy)

findMon :: Int -> List Mon -> Mon -> Mon
findMon m ms d = case ms of
  Nil -> d
  Cons x rest -> if mid x == m then copy x else findMon m rest d

main :: IO ()
main = do
  let ms = [Mon 1 "a" [1, 2] ["p"] 1.5 True, Mon 2 "b" [3] ["q", "r"] 2.5 False]
  let m = findMon 2 ms (Mon 0 "" [] [] 0.0 False)
  let m2 = copy m
  putStrLn (strConcat [name m, name m2, show (tags m2), show (length ms), show (f m2)])
  let s = Circle 3 "c"
  let s2 = copy s
  let b = Box [4, 5]
  let b2 = copy b
  let h = Holder m [s, b] (Just m2)
  let h2 = copy h
  putStrLn (show (length (shapes h2)) ++ " " ++ name (mon h))
  case s2 of
    Circle k t -> putStrLn (t ++ show k)
    _ -> putStrLn "?"
  case b2 of
    Box l -> putStrLn (show l)
    _ -> putStrLn "?"
  case best h2 of
    Just x -> putStrLn (name x ++ show (subs x))
    Nothing -> putStrLn "-"
  putStrLn (show (copy 5) ++ copy "x" ++ show (copy [1, 2]))
