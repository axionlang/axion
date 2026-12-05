-- A clone the verifier refuses is undone (core::undo_refused_owning_calls): `step` takes its
-- list apart in one branch and hands it on whole in the other; an owning copy of it would leak
-- `steps` on the second path, so the call keeps going to `step`, which borrows. Prints 30.
data Step = Step { at :: Int, act :: Int }

tick :: List Step -> Int -> Int
tick steps now = if now > 100 then 0 else step steps (now + 1)

run :: List Step -> Int -> Int
run rest a = a + step rest 0

step :: List Step -> Int -> Int
step steps now = case steps of
  Cons s rest -> if now >= at s then run rest (act s) else tick steps now
  Nil -> now

main :: Int
main = step (Cons (Step { at = 3, act = 10 }) (Cons (Step { at = 5, act = 20 }) Nil)) 0
