-- An owned value whose `data` field is built from its type parameters (`MkBag (List a)`): taken
-- apart, the field was freed at the bare head (`drop m : List`), which frees the cells and none of
-- the elements — every String of a `Bag String` leaked, and of a `Set String` through
-- `setToList` (its owning clone takes the set apart). The verifier did not see it. The field is
-- freed at the instance now (`List$String`), and a bare-head drop of it is a TypeMismatch.

data Bag a = MkBag (List a)
data Opt a = MkOpt (Maybe (List a))
data Tally a = MkTally (Map a Int) Int

bagLen :: Bag a %1 -> Int
bagLen b = case b of
  MkBag m -> length m

optLen :: Opt a %1 -> Int
optLen o = case o of
  MkOpt m -> case m of
    Just l -> length l
    Nothing -> 0

tallyKeys :: Tally a %1 -> List a
tallyKeys t = case t of
  MkTally m _ -> mapKeys m

main :: IO ()
main = do
  putStrLn (show (bagLen (MkBag (Cons ("a" ++ "1") (Cons ("b" ++ "2") Nil)))))
  putStrLn (show (optLen (MkOpt (Just (Cons ("c" ++ "") Nil)))))
  putStrLn (show (optLen (MkOpt Nothing)))
  putStrLn (strJoin "," (tallyKeys (MkTally (mapInsert ("k" ++ "2") 2 (mapInsert ("k" ++ "1") 1 mapEmpty)) 0)))
  putStrLn (show (bagLen (MkBag (Cons 1 (Cons 2 (Cons 3 Nil))))))
  let s = setFromList (Cons ("x" ++ "") (Cons ("y" ++ "") (Cons ("x" ++ "") Nil)))
  putStrLn (strJoin "," (setToList s))
