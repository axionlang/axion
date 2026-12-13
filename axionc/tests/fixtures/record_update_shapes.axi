-- Record updates the Wayland server's state needs, each wrong natively before:
--   * `s { surfs = Nil }` on a linear record was done in place and never freed the old list (a
--     leak the verifier did not see): only scalar fields are now updated in place;
--   * `quiet (s { surfs = f (surfs s) })` was AX0004 (the update's base counted as moved before
--     its new fields, which read it, were computed);
--   * an update in a `case` arm against an arm returning the record whole, or under an `if`,
--     was refused (AX0910 "Unbalanced"): on the skip-drop of the record, every earlier read of
--     the kept field became an owner of it.
data Surf = Surf { sid :: Int, xdg :: Int }
data St = St { objs :: List Int, surfs :: List Surf, serial :: Int }
data Out = Out { st :: St, ev :: List Int }

surfOf :: Int -> List Surf -> Maybe Surf
surfOf o ss = find (\s -> sid s == o) ss

putSurf :: Surf -> List Surf -> List Surf
putSurf n ss = map (\s -> if sid s == sid n then n else s) ss

added :: Int -> St -> St
added o s = s { objs = Cons o (objs s) }

quiet :: St -> Out
quiet s = Out s Nil

cleared :: St %1 -> St
cleared s = s { surfs = Nil }

bumped :: St %1 -> St
bumped s = s { serial = serial s + 1 }

setXdg :: St -> Int -> Out
setXdg s o = case surfOf o (surfs s) of
  Just x -> quiet (s { surfs = putSurf (x { xdg = 5 }) (surfs s) })
  Nothing -> quiet s

setXdgIf :: St -> Int -> Out
setXdgIf s o = if o == 0 then quiet s else case surfOf o (surfs s) of
  Just x -> quiet ((added 9 s) { surfs = putSurf (x { xdg = 6 }) (surfs s) })
  Nothing -> quiet (added 9 s)

setXdgOr :: St -> Int -> St
setXdgOr s o = case surfOf o (surfs s) of
  Just x -> (added 9 s) { surfs = putSurf (x { xdg = 7 }) (surfs s) }
  Nothing -> s

xdgs :: St -> String
xdgs s = unwords (map (\x -> showInt (sid x) ++ ":" ++ showInt (xdg x)) (surfs s))
  ++ " objs " ++ showInt (length (objs s)) ++ " serial " ++ showInt (serial s)

start :: St
start = St [1] [Surf 1 0, Surf 2 0] 0

main :: IO ()
main = do
  putStrLn (xdgs (cleared start))
  putStrLn (xdgs (bumped (bumped start)))
  putStrLn (xdgs (st (setXdg start 2)))
  putStrLn (xdgs (st (setXdg start 3)))
  putStrLn (xdgs (st (setXdgIf start 1)))
  putStrLn (xdgs (st (setXdgIf start 0)))
  putStrLn (xdgs (setXdgOr start 2))
  putStrLn (xdgs (setXdgOr start 4))
