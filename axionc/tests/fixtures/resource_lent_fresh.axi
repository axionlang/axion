-- AX0002: a resource made right there and only lent is never consumed. Each call below reads a
-- descriptor or mapping nobody named, so nothing can close or unmap it: every one leaked with no
-- error. Bound, used and consumed (the last lines), it compiles.
size :: Fd -> Int
size f = fdNum f

count :: List Fd -> Int
count fs = length fs

main :: IO ()
main = do
  let a = fdNum (fdMemfd 16)
  let b = mapLen (fdMap (fdMemfd 16) 16)
  let c = size (fdMemfd 8) + fdNum (fdDup (fdMemfd 2))
  let d = count [fdMemfd 1]
  putStrLn (showInt (a + b + c + d + k))
  fdClose (fdMemfd 3)
  let f = fdMemfd 4
  putStrLn (showInt (fdNum f))
  fdClose f
  where k = fdNum (fdMemfd 5)
