-- Effects in an ordinary function, written as a `do` block: one effect per line, `x <- e` for a
-- result that is used, the last line is the value. `then`/`else` lined up under the `if` go on
-- with it (they do not start a new statement). Same order on every executor.
say :: Int -> Int
say n = do
  ePutStrLn (showInt n)
  n

-- an effect on one branch only; each branch a block of its own
pick :: Int -> Int
pick r = do
  say 1
  if r < 0 then do
    say 2
    say 3
  else do
    say 4
    say 5

-- the guard first, then a block
guarded :: Int -> Int
guarded x = if x < 0 then 0 else do
  say 6
  y <- say 7
  y + 1

-- `then` on its own line too
lined :: Int -> Int
lined x = do
  if x > 0
  then say 8
  else say 9

main :: IO ()
main = do
  putStrLn (showInt (pick 0 + pick (0 - 1)))
  putStrLn (showInt (guarded 1))
  putStrLn (showInt (lined 1))
