-- lint_simpler_forms.axi — the advisory lints (hints, shown by `--check` and the editor; the
-- program is unchanged): `0 - 3` is `-3` (AX0925); an `if` chain testing one variable against
-- integer values is a `case` (AX0926); hand-written list walks that are the prelude's
-- any/all/find/filter/map (AX0927). `total` (a fold), `twoChain` (two values only) and
-- `keepState` (state threaded through) are not flagged.

classify :: Int -> Int
classify k = if k == 1 then 10 else if k == 2 then 20 else if k == 3 then 30 else 0

twoChain :: Int -> Int
twoChain k = if k == 1 then 10 else if k == 2 then 20 else 0

hasBig :: List Int -> Bool
hasBig xs = case xs of
  Nil -> False
  Cons y rest -> y > 5 || hasBig rest

allSmall :: List Int -> Bool
allSmall xs = case xs of
  Nil -> True
  Cons y rest -> y < 5 && allSmall rest

firstBig :: List Int -> Maybe Int
firstBig xs = case xs of
  Nil -> Nothing
  Cons y rest -> if y > 5 then Just y else firstBig rest

evens :: List Int -> List Int
evens xs = case xs of
  Nil -> Nil
  Cons y rest -> if mod y 2 == 0 then Cons y (evens rest) else evens rest

bump :: List Int -> List Int
bump xs = case xs of
  Nil -> Nil
  Cons y rest -> Cons (y + 1) (bump rest)

total :: List Int -> Int
total xs = case xs of
  Nil -> 0
  Cons y rest -> y + total rest

keepState :: Int -> List Int -> Int
keepState acc xs = case xs of
  Nil -> acc
  Cons y rest -> keepState (acc + y) rest

main :: IO ()
main = do
  let xs = [1, 2, 7, 4]
  let big = case firstBig xs of
        Just b -> b
        Nothing -> 0
  putStrLn (strJoin " " [show (0 - 3), show (twoChain 2 / 10), show (hasBig xs), show (allSmall xs), show big, show (evens xs), show (bump [1, 2, 3]), show (keepState 0 [2, 3, 4] + classify 9)])
