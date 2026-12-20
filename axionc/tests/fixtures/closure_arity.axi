-- A closure called with a different number of arguments than its lambda takes. A native closure
-- carries no arity (a call passes the arguments written), so these gave wrong values or crashed:
-- each lambda now takes as many parameters as its type has arrows, and a call leaving arrows
-- over is completed with a lambda.
data Box = Box { op :: Int -> Int -> Int, name :: String }

data Pair = Pair Int Int

data Lbl = Lbl String Int

pick :: Bool -> Int -> Int
pick b = if b then \x -> x + 1 else \x -> x * 2

greet :: String -> String -> String
greet a b = a ++ ", " ++ b

use :: Box -> Int
use b = do
  let g = op b 100
  g 3 + op b 6 7

apply2 :: (Int -> Int -> Int) -> Int
apply2 f = f 4 5

main :: IO ()
main = do
  -- partial and over-application of local closures
  let max3 = \a b -> if a > b then a else b
  let atLeast = max3 100
  let curried = \a -> \b -> a * b
  putStrLn (showInt (atLeast 3) ++ " " ++ showInt (curried 6 7) ++ " " ++ showInt ((curried 2) 9))
  -- closures in data, applied partially and fully
  putStrLn (showInt (use (Box (\a b -> a - b) "two")) ++ " " ++ showInt (use (Box (\a -> \b -> a - b) "one")))
  -- a String-building closure partly applied, kept and used twice
  let tag = "<" ++ showInt 7 ++ ">"
  let wrap3 = \pre mid post -> pre ++ tag ++ mid ++ post
  let half = wrap3 "["
  putStrLn (half "a" "]" ++ half "b" ")")
  -- a lambda computing something before returning another (eta-expanded)
  let scaled = \k -> let m = k * 10 in \x -> x + m
  putStrLn (showInt (scaled 2 5) ++ " " ++ showInt (apply2 (\a -> let s = a + 1 in \b -> s * b)))
  -- a function returning a function, as a value and partly applied
  let p = pick
  let inc = pick True
  putStrLn (showInt (p False 21) ++ " " ++ showInt (inc 41) ++ " " ++ showInt (sum (map (pick False) [1, 2, 3])))
  -- closures held in a list: applied fully, and partly then fully
  let ops = [(\a b -> a + b), (\a -> \b -> a * b), max3]
  putStrLn (showInt (sum (map (\f -> f 3 4) ops)))
  let firsts = [max3 10, curried 10, (\a b -> a - b) 10]
  putStrLn (showInt (sum (map (\g -> g 2) firsts)))
  -- a pattern parameter, then the rest
  let addPair = \(Pair a b) -> \c -> a + b + c
  putStrLn (showInt (addPair (Pair 1 2) 3) ++ " " ++ showInt ((addPair (Pair 4 5)) 6))
  -- pattern parameters holding Strings, partly applied and kept
  let label = \(Lbl s k) suffix -> s ++ showInt k ++ suffix
  let l1 = label (Lbl ("x" ++ showInt 1) 2)
  let both = \(a, b) -> a ++ "/" ++ b
  putStrLn (l1 "!" ++ l1 "?" ++ " " ++ both ("p" ++ "q", "r"))
  -- a top-level function partly applied through a local
  let hello = greet "hello"
  putStrLn (hello "you" ++ "; " ++ strJoin " | " (map (greet "hi") ["a", "b"]))
  -- a where function returning a lambda
  putStrLn (showInt (twice 5))
  where
    adder k = \x -> x + k
    twice x = adder 3 (adder 4 x)
