-- A getter (a function returning a field of a borrowed argument) called on one branch, with an
-- owned value on the others. The result may be the field or a fresh value, so the getter's
-- result is copied on its branch and every path returns an owned value. This used to be refused
-- natively (AX0910: the caller freed the field along with its owner).

data R = R String Int
data Box = Box String
data Holder = Holder Box Integer

getName :: R -> String
getName r = case r of
  R a _ -> a

nm :: R -> String
nm r = getName r

pick :: Bool -> R -> String
pick b r = if b then getName r else "x"

pickVia :: Bool -> R -> String
pickVia b r = if b then nm r else "y"

caseName :: Int -> R -> String
caseName k r = case k of
  0 -> getName r
  1 -> "one"
  _ -> getName r ++ "!"

boxOf :: Holder -> Box
boxOf h = case h of
  Holder b _ -> b

numOf :: Holder -> Integer
numOf h = case h of
  Holder _ n -> n

boxOr :: Bool -> Holder -> Box
boxOr b h = if b then boxOf h else Box "fresh"

numOr :: Bool -> Holder -> Integer
numOr b h = if b then numOf h else fromInt 7

unbox :: Box -> String
unbox b = case b of
  Box s -> s

main :: IO ()
main = do
  let r = R "abc" 1
  let h = Holder (Box "inner") (fromInt 42)
  let h2 = Holder (Box "other") (fromInt 5)
  putStrLn (pick True r ++ pick False r)
  putStrLn (pickVia True r ++ pickVia False r)
  putStrLn (caseName 0 r ++ caseName 1 r ++ caseName 2 r)
  putStrLn (unbox (boxOr True h) ++ unbox (boxOr False h2))
  let n = Holder (Box "n") (fromInt 42)
  putStrLn (showInteger (numOr True n) ++ showInteger (numOr False n))
  putStrLn (getName r)
