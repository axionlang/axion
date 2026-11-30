-- A call to a function with several constraints needs every one of them at its types: `T` has
-- no `Eq`, so `tag (T 1)` is AX0404 at the call.
data T = T Int

tag :: (Eq a, Show a) => a -> String
tag x = show x

main :: IO ()
main = putStrLn (tag (T 1))
