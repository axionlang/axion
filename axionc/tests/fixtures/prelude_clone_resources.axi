-- A prelude higher-order function (`concatMap`) over a list of records holding a resource (a
-- `Mapping`): the prelude's clone owns the list it consumes and the caller lends a copy, as for
-- any other list. Its clone's concrete parameter type made the checker refuse it (AX0007, shown
-- on an unrelated line of the program, its function name missing a quote).
data Win = Win { wx :: Int, wy :: Int, back :: Mapping }

winRects :: List Win -> List Int
winRects vs = concatMap (\v -> [wx v, wy v]) vs

done :: List Win %1 -> Int
done vs = case vs of
  Nil -> 0
  Cons v rest -> case v of
    Win _ _ m -> do
      _ <- mapUnmap m
      done rest

main :: IO ()
main = do
  let vs = [Win 1 2 (fdMap (fdMemfd 64) 64), Win 3 4 (fdMap (fdMemfd 64) 64)]
  putStrLn (show (winRects vs))
  putStrLn (showInt (sum (winRects vs)))
  _ <- done vs
  putStrLn "ok"
