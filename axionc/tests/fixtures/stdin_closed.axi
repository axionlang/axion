-- Key reads after stdin has ENDED (run with stdin closed, e.g. `</dev/null`): `readKeyTimeout`
-- returns "" as on a timeout, `stdinClosed` tells the two apart, and "" still takes the full
-- timeout, so a loop that only waits for keys idles instead of spinning a core (axfm once did,
-- at 100% CPU, after its terminal went away).

waitClosed :: Int -> Int
waitClosed n =
  if n > 50 then n
  else if strLen (readKeyTimeout 100) > 0 then waitClosed (n + 1)
  else if stdinClosed 0 == 1 then n
  else waitClosed (n + 1)

ticks :: Int -> Int
ticks k = if k == 0 then 0 else if strLen (readKeyTimeout 100) > 0 then 1 else ticks (k - 1)

main :: IO ()
main = do
  putStrLn (show (stdinClosed 0))
  putStrLn (show (waitClosed 0))
  putStrLn (show (ticks 5))
  putStrLn (show (stdinClosed 0))
