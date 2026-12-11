-- lint_simpler_forms.axi — the advisory lints (hints, shown by `--check` and the editor; the
-- program is unchanged): `0 - 3` is `-3` (AX0925); an `if` chain testing one variable against
-- integer values is a `case` (AX0926); hand-written list walks that are the prelude's
-- any/all/find/filter/map/length/sum/product/foldr/foldl (AX0927); a `case` arm building again
-- what it matched (AX0928). `twoChain` (two values only), `twoAcc` (two arguments change), `swap`
-- (built in another order), `headOr` (a field left out) and `lenOf` (another type) are not
-- flagged.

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

flipS :: Int -> Int
flipS x = 0 - x

count :: List Int -> Int
count xs = case xs of
  Nil -> 0
  Cons _ rest -> 1 + count rest

prod :: List Int -> Int
prod xs = case xs of
  Nil -> 1
  Cons y rest -> prod rest * y

alt :: List Int -> Int
alt xs = case xs of
  Nil -> 0
  Cons y rest -> y - alt rest

twoAcc :: Int -> Int -> List Int -> Int
twoAcc a b xs = case xs of
  Nil -> a + b
  Cons y rest -> twoAcc (a + y) (b * y) rest

same :: Int -> List Int -> List Int
same n xs = case xs of
  Nil -> Nil
  Cons y rest -> if n > 100 then Nil else Cons y rest

-- not flagged: `rest` is used on the other branch too (the arm moves it out of `xs`)
same2 :: List Int -> List Int
same2 xs = case xs of
  Nil -> Nil
  Cons y rest -> if y > 100 then rest else Cons y rest

data P = P Int Int

swap :: P -> P
swap p = case p of
  P a b -> P b a

-- not the scrutinee: `Left e` here is an `Either String Int`, `r` an `Either String Bool`
lenOf :: Either String Bool -> Either String Int
lenOf r = case r of
  Left e -> Left e
  Right b -> Right (if b then 1 else 0)

headOr :: List Int -> List Int
headOr xs = case xs of
  Nil -> Nil
  Cons y _ -> Cons y Nil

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
  putStrLn (strJoin " " [show (0 - 3), show (flipS 2), show (twoChain 2 / 10), show (hasBig xs), show (allSmall xs), show big, show (evens xs), show (bump [1, 2, 3]), show (keepState 0 [2, 3, 4] + classify 9), show (count [1, 2, 3] + prod [2, 3] + alt [5, 1] + twoAcc 0 1 [2]), show (same 1 [1, 200]) ++ show (same2 [1, 200]), show (case swap (P 1 2) of
    P a b -> a * 10 + b), show (headOr [4, 5]), show (case lenOf (Right True) of
    Left _ -> 0
    Right n -> n)])
