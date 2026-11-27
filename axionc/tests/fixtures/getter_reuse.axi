-- A function that only RETURNS a field of its argument (a getter), or returns one on some
-- branches and a fresh value on others, borrows that argument: a caller may call it again
-- on the same value. It used to be inferred as consuming the argument for a container field
-- (`boxOf :: Holder -> Box`) or a field of a generic type (`fromJustS :: Maybe String ->
-- String`), so the second call was AX0001 on every backend.
data Box = Box String
data Holder = Holder Box Int
data Maybe a = Nothing | Just a

boxOf :: Holder -> Box
boxOf h = case h of
  Holder b _ -> b

boxOr :: Bool -> Holder -> Box
boxOr b h = if b then boxOf h else Box "fresh"

fromJustS :: Maybe String -> String
fromJustS m = case m of
  Just s -> s
  Nothing -> "none"

unbox :: Box -> String
unbox b = case b of
  Box s -> s

main :: IO ()
main = do
  let h = Holder (Box "inner") 1
  putStrLn (unbox (boxOf h) ++ unbox (boxOf h))
  putStrLn (unbox (boxOr True h) ++ unbox (boxOr False h))
  let m = Just "j"
  putStrLn (fromJustS m ++ fromJustS m)
  putStrLn (unbox (boxOf h))
