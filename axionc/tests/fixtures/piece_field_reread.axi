-- A field of a record matched out of a value the function owns (`find`'s result, a call's `Maybe`)
-- given to a function that consumes it, while another field of that record is read later: the
-- field is copied (the `Maybe` frees the record whole afterwards). Natively this was refused
-- (AX0910 DropOfAlias) — the reads would have freed the first field twice.
data St = St { surfs :: List Int, serial :: Int }
data C = C { cid :: Int, cst :: St, xs :: List Int, ys :: List Int }

mk :: Int -> Maybe C
mk i = if i > 0 then Just (C i (St [i, 2] 0) [5, 6] [1, 2, 3]) else Nothing

-- through `find`, a nested field first
look :: Int -> List C -> Int
look i cs = case find (\c -> cid c == i) cs of
  Nothing -> 0
  Just c -> case head (surfs (cst c)) of
    Nothing -> 0
    Just x -> x + length (ys c)

-- a call's result
viaCall :: Int -> Int
viaCall i = case mk i of
  Nothing -> 0
  Just c -> case head (xs c) of
    Nothing -> 0
    Just x -> x + length (ys c) + sum (xs c)

-- the record read once: the field is moved out of it (no copy)
once :: Int -> Int
once i = case mk i of
  Nothing -> 0
  Just c -> case head (xs c) of
    Nothing -> 0
    Just x -> x

main :: IO ()
main = do
  let cs = [C 1 (St [7] 0) [1] [9, 9], C 2 (St Nil 0) Nil [4]]
  putStrLn (showInt (look 1 cs + look 2 cs + look 3 cs))
  putStrLn (showInt (viaCall 4 + viaCall 0))
  putStrLn (showInt (once 1))
