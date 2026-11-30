-- Calling a constrained function (`elemBy :: Eq a => …`) at a type with no `Eq` instance is
-- AX0404 at the call, like a direct `eq`. It used to type-check and fail at run time ("no
-- instance of method 'eq' for type T"; native builds dropped `main`).
data T = T Int

main :: IO ()
main = putStrLn (show (elemBy (T 1) (Cons (T 1) Nil)))
