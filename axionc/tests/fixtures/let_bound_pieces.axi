-- let_bound_pieces.axi — a piece of a borrowed value bound by a `let` (`let a = case p of Box _ x
-- -> x`, `let a = if c then fst p else snd p`, `case snd p of …`) and then taken apart: what that
-- `case` binds is still the caller's, so a field of it built into a new value must be a copy.
-- Natively it was not (the piece looked like a fresh value of its own), and the verifier did not
-- see it either: each function below freed the caller's String twice (`map f xs` over a list the
-- caller frees later). One function per shape; ASan/LSan in sanitize.sh.
data Activ = TokenAsked Int | Activate String Int
data Box = Box Int Activ

-- a single-constructor box taken apart in a `let`
boxed :: Box -> (Int, String)
boxed p = do
  let a = case p of
            Box _ x -> x
  case a of
    Activate tok sf -> (sf, tok)
    _ -> (0, "")

-- either half of a pair, chosen by an `if`
eitherHalf :: Bool -> (Activ, Activ) -> (Int, String)
eitherHalf b p = do
  let a = if b then fst p else snd p
  case a of
    Activate tok sf -> (sf, tok)
    _ -> (0, "")

-- `snd p` taken apart at once, built into a constructor
sndTaken :: (Int, Activ) -> Maybe String
sndTaken p = case snd p of
  Activate tok _ -> Just tok
  _ -> Nothing

-- the activations shape of axwl: a lambda over pairs made in the same function, the result used
-- twice afterwards
asked :: List String -> List (Int, Activ) -> Int
asked known reqs = do
  let wanted = concatMap (\p -> case snd p of
                                  Activate tok sf -> if any (\t -> t == tok) known then [(fst p, sf, tok)] else Nil
                                  _ -> Nil) reqs
  let used = map (\w -> case w of
                          (_, _, tok) -> tok) wanted
  case last wanted of
    Just w -> case w of
      (i, sf, _) -> i + sf + length used
    Nothing -> length used

lens :: List (Int, String) -> Int
lens ws = sum (map (\w -> strLen (snd w)) ws)

main :: IO ()
main = do
  let bs = [Box 1 (Activate (strAppend "a" "b") 5), Box 2 (TokenAsked 3)]
  putStrLn (showInt (lens (map boxed bs) + length bs))
  let ps = [(Activate (strAppend "c" "d") 1, TokenAsked 2), (TokenAsked 3, Activate (strAppend "e" "fg") 4)]
  putStrLn (showInt (lens (map (eitherHalf True) ps) + lens (map (eitherHalf False) ps) + length ps))
  let qs = [(1, Activate (strAppend "h" "ij") 5), (2, TokenAsked 6)]
  putStrLn (showInt (sum (map (\m -> strLen (fromMaybe "" m)) (map sndTaken qs)) + length qs))
  putStrLn (showInt (asked ["hij", "x"] qs + length qs))
