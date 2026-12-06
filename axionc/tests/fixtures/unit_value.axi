-- `()`, the unit value: what an effect with nothing to return gives (a C `void` result). It is
-- written `()` as an expression and as a pattern, has type `()`, and is no number: `() + 1` is
-- a type error. An `if` or `case` whose effect happens on one branch only gives `()` on the other.
foreign "libc.so.6" srand :: U32 -> ()
foreign "libc.so.6" cAbs = "abs" :: I32 -> I32

-- seed only when asked: the other branch does nothing
seedIf :: Int -> Int -> ()
seedIf on s = if on == 1 then srand s else ()

pick :: Int -> ()
pick k = case k of
  0 -> ()
  _ -> srand k

nothing :: ()
nothing = ()

-- a `()` argument orders an effect before the call that takes it
after :: () -> Int -> Int
after u n = cAbs n

byCase :: () -> Int
byCase u = case u of
  () -> 1

byClause :: () -> Int
byClause () = 2

main :: IO ()
main = do
  let a = seedIf 1 7
  let b = seedIf 0 99
  let c = pick 0
  let d = pick 5
  putStrLn (showInt (after (seedIf 1 3) (0 - 42)))
  putStrLn (showInt (after nothing 5))
  putStrLn (showInt (byCase () + byClause () + (\() -> 3) ()))
  putStrLn "unit ok"
