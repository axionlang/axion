-- A String `let` built only from other String `let`s (`s1 = s0 ++ s0`, no literal side) and then
-- used twice in one value (`[s1, s1]`): the copy for every use but the last was missing, so the
-- program was refused (AX0910) though the checker accepts it (fuzz gap repro).
main = do
  let s0 = "ab"
  let s1 = s0 ++ s0
  putStrLn (strJoin "," [s1, s1])
  let s2 = s1 ++ s1
  let s3 = s2 ++ s0
  putStrLn (strConcat [s3, "-", s3, "-", s2])
  let t = (s3, s3)
  putStrLn (fst t ++ snd t)
