-- FFI (§18): a C function of no arguments (`rand :: I32`). Each mention is a call, as each
-- mention of an effectful top-level value is; a `let` keeps one result.
foreign "libc.so.6" srand :: U32 -> ()
foreign "libc.so.6" rand :: I32
foreign "libc.so.6" getpid :: I32

-- the first number after seeding with `s`: the seed is set before `rand` runs
firstAfter :: Int -> Int
firstAfter s =
  let u = srand s in
  rand

main :: IO ()
main = do
  let a = firstAfter 5
  let b = firstAfter 5
  let c = rand
  putStrLn (if a == b then "same seed, same number" else "differ")
  putStrLn (if c == c then "a let keeps one result" else "differ")
  putStrLn (if rand /= rand || rand /= rand then "each mention calls" else "same")
  putStrLn (if getpid > 0 then "pid ok" else "bad pid")
