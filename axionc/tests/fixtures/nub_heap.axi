-- `nub`/`nubBy` over heap elements compile natively and free every dropped duplicate: the
-- pivot is handed back by the remover (moved, never shared), so nothing is aliased. They used
-- to filter with a lambda capturing the pivot, which the native backends refused (AX0912).
data Pt = Pt Int String deriving (Eq, Show)

sameLen :: String -> String -> Bool
sameLen a b = strLen a == strLen b

samePtX :: Pt -> Pt -> Bool
samePtX p q = case p of
  Pt x _ -> case q of
    Pt y _ -> x == y

main :: IO ()
main = do
  let ws = ["b", "a", "b", "c", "a", "b"]
  putStrLn (show (nub ws))
  putStrLn (show (length ws))
  putStrLn (show (nub [[1, 2], [], [1, 2], [3], []]))
  putStrLn (show (nub [Just "x", Nothing, Just "y", Just "x", Nothing]))
  putStrLn (show (nub [Pt 1 "a", Pt 2 "b", Pt 1 "a", Pt 1 "z"]))
  putStrLn (show (nubBy sameLen ["aa", "b", "cc", "ddd", "e"]))
  putStrLn (show (nubBy samePtX [Pt 1 "a", Pt 2 "b", Pt 1 "z"]))
  putStrLn (show (nubBy (\a b -> strLen a == strLen b) ["xy", "z", "uv"]))
  putStrLn (show (nub (drop 1 ["w"])))
  putStrLn (show (nub [7, 7, 7]))
