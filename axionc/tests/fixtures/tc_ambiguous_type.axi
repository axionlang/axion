-- AX0406: a method used at a type nothing fixes (`[]` of what?) has no instance to pick.
twoOf :: a -> List a
twoOf x = replicate 2 x

main :: IO ()
main = putStrLn (show (twoOf []))
