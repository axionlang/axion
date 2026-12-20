-- Closures kept in tuples, read with fst/snd and by pattern. Natively a tuple of closures read
-- with `fst` was refused (AX0910), and one read with `snd` failed to link (no `axion_drop_Closure`).
pairOf :: Int -> (Int -> Int, Int -> Int)
pairOf k = (\x -> x + k, \x -> x * k)

-- closures capturing a String
greeters :: String -> (String -> String, String -> String)
greeters g = (\n -> g ++ ", " ++ n, \n -> n ++ "! " ++ g)

-- a closure beside a String
labelled :: String -> (String, Int -> Int)
labelled s = (s ++ ":", \x -> x + strLen s)

useBoth :: (Int -> Int, Int -> Int) -> Int
useBoth p = fst p 1 + snd p 2

firstOnly :: (Int -> Int, Int -> Int) -> Int
firstOnly p = fst p 5

byPattern :: (Int -> Int, Int -> Int) -> Int
byPattern p = case p of
  (f, g) -> f (g 4)

twice :: (Int -> Int, Int -> Int) -> Int
twice p = fst p (fst p 1) + snd p 3

main :: IO ()
main = do
  let p = pairOf 3
  putStrLn (showInt (fst p 10))
  putStrLn (showInt (snd p 10))
  putStrLn (showInt (useBoth (pairOf 2) + firstOnly (pairOf 4) + byPattern (pairOf 5) + twice p))
  let g = greeters ("hel" ++ "lo")
  putStrLn (fst g "ana")
  putStrLn (snd g "rui")
  let l = labelled ("ab" ++ "c")
  putStrLn (fst l)
  putStrLn (showInt (snd l 10))
