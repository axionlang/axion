-- Top-level functions written without a signature compile natively: each gets the signature
-- inference found for it (an unsigned top-level function is not generalized, so that type is
-- the one type the program uses it at). They used to drop every caller, `main` included, from
-- the native build ("'main' must be a native function"). Covers heap params and results,
-- recursion, mutual recursion, `where`, closures, array operations at a heap element type, and
-- an unused unsigned function (it stays generic and is never compiled).
data P = P String Int

dup x = Cons x (Cons x Nil)

total xs = case xs of
  Nil -> 0
  Cons y ys -> y + total ys

greet name = "hello, " ++ name ++ suffix
  where suffix = "!"

label p = case p of
  P s n -> s ++ "=" ++ showInt n

isEven n = if n == 0 then True else isOdd (n - 1)
isOdd n = if n == 0 then False else isEven (n - 1)

swap0 a =
  let x = getArray a 0 in
  let y = getArray a 1 in
  setArray (setArray a 0 y) 1 x

firstWord ws = case ws of
  Nil -> "none"
  Cons w _ -> w

unused z = z

mkAdder k = \v -> v + k

main :: IO ()
main = do
  putStrLn (showInt (total (dup 21)))
  putStrLn (greet "axion")
  putStrLn (label (P "k" 3))
  putStrLn (if isEven 10 then "even" else "odd")
  let a = swap0 (newArray 2 "a")
  putStrLn (getArray a 0)
  putStrLn (firstWord (Cons "w" Nil))
  putStrLn (showInt ((mkAdder 4) 5))
