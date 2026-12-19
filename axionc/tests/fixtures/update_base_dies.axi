-- A by-copy update of an owned parameter that is never named again, handed to a function that
-- only borrows it: the parameter is freed first, leaving the fields the result shares to it, so
-- the result frees them. (Both freed skipping them leaked them: axwl's `get_data_device`.)
data R = R { xs :: List Int, ys :: List Int, tag :: String, n :: Int }

data Out = Out { st :: R, ev :: List Int }

wrap :: R -> Out
wrap r = Out r Nil

-- borrows its record: the result is a copy
grow :: Int -> R -> R
grow k r = r { xs = Cons k (xs r) }

total :: R -> Int
total r = length (xs r) + length (ys r) + strLen (tag r)

-- handed on whole on one path; on the other an update reading its own field, lent to `grow`
both :: R -> Int -> Out
both s k = if k > 5 then wrap (grow k (s { ys = Cons k (ys s) })) else wrap s

-- two fields set, the update only read
two :: R -> Int -> Int
two s k = if k > 0 then total (s { xs = Cons k (xs s), ys = Cons k (ys s) }) else n s

main :: IO ()
main = do
  case both (R [1, 2] [3] "ab" 0) 9 of
    Out r _ -> case both (R [1] [3] "c" 0) 1 of
      Out r2 _ -> putStrLn (showInt (total r) ++ " " ++ showInt (total r2))
  putStrLn (showInt (two (R [1] [2, 3] "xyz" 7) 4) ++ " " ++ showInt (two (R [] [] "" 7) 0))
