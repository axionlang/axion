-- `maybe` and `fromMaybe` with a heap default: generic in two variables (`maybe :: b -> (a -> b)
-- -> Maybe a -> b`), their clones substituted only the variable of the `Maybe`, so the default
-- kept its generic type (no destructor) and leaked natively whenever the value was `Just` (a
-- list, a record), unseen by the verifier; with a String the clone was refused (AX0910). Now one
-- clone substitutes every variable of the owned and bare params (`maybe$Surf$Surf`).
data Surf = Surf { sid :: Int, attached :: Int }

-- two variables, the second unused on one path
firstOr :: b -> (a -> b) -> List a -> b
firstOr d f xs = case xs of
  Nil -> d
  Cons x _ -> f x

pickSecond :: a -> b -> b
pickSecond x y = y

main :: IO ()
main = do
  putStrLn (fromMaybe (strAppend "de" "fault") (Just (strAppend "va" "lue")))
  putStrLn (fromMaybe (strAppend "de" "fault") Nothing)
  putStrLn (showInt (length (fromMaybe [1, 2] (Just [3]))))
  putStrLn (showInt (sid (fromMaybe (Surf 0 0) (Just (Surf 2 5)))))
  putStrLn (showInt (sid (maybe (Surf 0 0) (\s -> s { sid = sid s + 1 }) (Just (Surf 2 5)))))
  putStrLn (maybe "none" (\n -> showInt n) (Just 7))
  putStrLn (showInt (maybe 0 (\x -> x + 1) (Just 5)))
  putStrLn (firstOr "empty" (\n -> "first " ++ showInt n) [4, 5])
  putStrLn (showInt (length (pickSecond [1, 2, 3] [9])))
  putStrLn (pickSecond (Surf 1 1) "second")
