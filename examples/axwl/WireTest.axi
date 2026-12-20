-- axwl WireTest — the pure layer on every backend: encoding, decoding, a registry conversation,
-- a window with a keyboard and a pointer, input scripts, the nested host window.
import Wire
import Proto
import Input
import Host
import Output

showWords :: List Int -> String
showWords ws = unwords (map showInt ws)

showAct :: HAct -> String
showAct a = case a of
  HBuffer w h -> "buffer " ++ showInt w ++ "x" ++ showInt h
  HKeymap n -> "keymap " ++ showInt n
  HInput x -> case x of
    Key k v -> "key " ++ showInt k ++ " " ++ showInt v
    Move x0 y0 -> "move " ++ showInt x0 ++ " " ++ showInt y0
    _ -> "input"
  HClose -> "close"
  HFail e -> "fail: " ++ e

showMsgs :: List Msg -> String
showMsgs ms = unwords (map (\m -> showInt (obj m) ++ "." ++ showInt (op m) ++ "[" ++ showWords (args m) ++ "]") ms)

-- the client's first messages: get_registry(2), sync(3), then the start of a bind (28 bytes)
hello :: List Int
hello = msg 1 1 [2] ++ msg 1 0 [3] ++ [2, shiftL 28 16, 2]

main :: IO ()
main = do
  putStrLn (showWords (strWords "wl_shm"))
  putStrLn (showWords (strWords "abc"))
  putStrLn (argString (strWords "xdg_wm_base") ++ " " ++ showInt (length (afterString (strWords "xdg_wm_base" ++ [9]))))
  putStrLn (showWords (msg 1 1 [2]))
  case parse hello of
    (ms, left) -> do
      putStrLn (showMsgs ms)
      putStrLn ("left: " ++ showWords left)
      let r = handle fresh (Msg 1 1 [2])
      putStrLn ("objects: " ++ showInt (length (objs (st r))) ++ ", " ++ showInt (length (events r)) ++ " words of globals")
      let bind = Msg 2 0 (Cons 2 (strWords "wl_shm" ++ [1, 5]))
      putStrLn (describe (st r) bind)
      let r2 = handle (st r) bind
      putStrLn ("wl_shm is object 5: " ++ ifaceName (ifaceOf 5 (objs (st r2))) ++ "; events: " ++ showWords (events r2))
      let r3 = handle (st r2) (Msg 1 0 [6])
      putStrLn ("sync: " ++ showWords (events r3) ++ "; objects " ++ showInt (length (objs (st r3))))
      -- wl_compositor bound as 20, xdg_wm_base as 21; a toplevel: surface 7, xdg_surface 8,
      -- toplevel 9. Its first commit is configured; the next, with buffer 10 (4x2, from pool 11)
      -- attached, shows it, releases it and fires frame callback 12
      let r4 = foldl (\s m -> st (handle s m)) (st r3)
                 [Msg 2 0 (Cons 1 (strWords "wl_compositor" ++ [4, 20])),
                  Msg 2 0 (Cons 3 (strWords "xdg_wm_base" ++ [1, 21])),
                  Msg 20 0 [7], Msg 21 2 [8, 7], Msg 8 1 [9], Msg 5 0 [11, 4096],
                  Msg 11 0 [10, 0, 4, 2, 16, 0]]
      let c1 = handle r4 (Msg 7 6 [])
      putStrLn ("first commit: " ++ showWords (events c1) ++ "; shown " ++ showInt (length (shown c1)))
      let c2 = foldl (\s m -> st (handle s m)) (st c1) [Msg 8 4 [2], Msg 7 1 [10, 0, 0], Msg 7 3 [12]]
      let c3 = handle c2 (Msg 7 6 [])
      putStrLn ("second commit: " ++ showWords (events c3) ++ "; shown " ++ showWords (shown c3))
      putStrLn ("callback gone: " ++ ifaceName (ifaceOf 12 (objs (st c3))))
      -- the seat bound as 22 (version 5), the keymap 100 bytes: keyboard 13 gets the keymap, the
      -- repeat rate and, as surface 7 has the focus since its first buffer, enter and modifiers
      let k1 = st (handle ((st c3) { kmSize = 100 }) (Msg 2 0 (Cons 4 (strWords "wl_seat" ++ [5, 22]))))
      let k2 = handle k1 (Msg 22 1 [13])
      putStrLn ("keyboard: " ++ showWords (events k2) ++ "; focus " ++ showInt (focus (st k2)))
      -- pointer 14; "A" is shift, a, a released, shift released
      let k3 = handle (st k2) (Msg 22 0 [14])
      let t = acts (st k3) (typeText "A")
      putStrLn ("typed A: " ++ showWords (events t))
      let p = acts (st t) [Move 3 4, Move 5 4, Button 272 1]
      putStrLn ("pointer: " ++ showWords (events p))
      -- server-side decorations: the manager bound as 23, toplevel 9's decoration 24
      let d1 = st (handle (st p) (Msg 2 0 (Cons 8 (strWords "zxdg_decoration_manager_v1" ++ [1, 23]))))
      let dd = handle d1 (Msg 23 1 [24, 9])
      putStrLn ("decoration: " ++ showWords (events dd))
      -- (from the state after the decoration: every earlier one is read again later)
      -- damage: two rectangles (one empty, dropped; a negative one kept, the server clips it) go
      -- with the next buffer; a commit without a buffer keeps the frame's damage; past 16
      -- rectangles the whole buffer counts
      let dm1 = foldl (\s m -> st (handle s m)) (st dd)
                 [Msg 7 2 [1, 2, 3, 4], Msg 7 9 [0, 0, 0, 5], Msg 7 9 [4294967295, 0, 2, 2],
                  Msg 7 1 [10, 0, 0], Msg 7 6 [], Msg 7 6 []]
      putStrLn ("damage: " ++ showWords (damageShowing 10 dm1))
      let dm2 = foldl (\s m -> st (handle s m)) dm1
                 (map (\k -> Msg 7 9 [k, 0, 1, 1]) [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15,
                                                     16, 17] ++ [Msg 7 1 [10, 0, 0], Msg 7 6 []])
      putStrLn ("damage past 16: " ++ showWords (damageShowing 10 dm2))
      putStrLn ("script steps: " ++ showInt (length (script "wait 3\ntype a;b\n\nkey enter\nclick right"))
                ++ ", " ++ showInt (length (concat (script "type a;b"))) ++ " events")
      -- nested: the host's globals and its first sync, then a configure (640x480) and a ping
      let h1 = hostEvents hostFresh
                 [Msg 2 0 (Cons 1 (strWords "wl_compositor" ++ [6])),
                  Msg 2 0 (Cons 2 (strWords "wl_shm" ++ [1])),
                  Msg 2 0 (Cons 3 (strWords "xdg_wm_base" ++ [5])),
                  Msg 2 0 (Cons 4 (strWords "wl_seat" ++ [7])), Msg 3 0 [9]]
      putStrLn ("host set up: " ++ showInt (length (reqs h1)) ++ " words, started "
                ++ (if started (hst h1) then "yes" else "no"))
      -- the seat has a pointer and a keyboard: the keyboard takes 11, the pointer 12 (a host
      -- refuses a new id that skips one), the buffer then 13 and 14
      let h2 = hostEvents (hst h1) [Msg 7 0 [3], Msg 10 0 [640, 480, 0], Msg 9 0 [77], Msg 6 0 [5]]
      putStrLn ("host configure: " ++ showWords (reqs h2) ++ "; " ++ unwords (map showAct (hacts h2)))
      let h3 = hostEvents (withBuffer (hst h2) 640 480)
                 [Msg 9 0 [78], Msg 11 3 [1, 2, 30, 1], Msg 12 2 [9, 2560, 1280], Msg 10 1 []]
      putStrLn ("host input: " ++ showWords (reqs h3) ++ "; " ++ unwords (map showAct (hacts h3)))
      -- a seat that has a pointer first and a keyboard later, and a host with no seat (7 is a
      -- sync callback then, so the surface can still be 8)
      let p1 = hostEvents (hst h1) [Msg 7 0 [1], Msg 7 0 [3], Msg 7 0 [3]]
      putStrLn ("pointer first: " ++ showWords (reqs p1) ++ "; next " ++ showInt (nextId (hst p1)))
      let n1 = hostEvents hostFresh
                 [Msg 2 0 (Cons 1 (strWords "wl_compositor" ++ [6])),
                  Msg 2 0 (Cons 2 (strWords "wl_shm" ++ [1])),
                  Msg 2 0 (Cons 3 (strWords "xdg_wm_base" ++ [5])), Msg 3 0 [9]]
      putStrLn ("no seat: " ++ showWords (reqs n1) ++ "; "
                ++ showInt (length (hacts (hostEvents (hst n1) [Msg 7 0 [3]]))) ++ " acts")
      putStrLn ("no wm_base: " ++ unwords (map showAct (hacts (hostEvents hostFresh [Msg 3 0 [1]]))))
  -- two screens: wl_output globals 7 and 20; binding 20 (as object 9, version 3) tells of the
  -- second, 2560x1440 at 1920, 600x340 mm, 144 Hz, "HDMI-A-1"
  let two = fresh { outs = [Output 0 0 0 0 1920 1080 0 0 340 190 60000 "eDP-1",
                            Output 0 0 0 1920 2560 1440 0 0 600 340 144000 "HDMI-A-1"] }
  let g = handle two (Msg 1 1 [2])
  _ <- putStrLn ("screens: " ++ showInt (length (events g)) ++ " words of globals, "
                 ++ showWords (drop (length (events (handle fresh (Msg 1 1 [2])))) (events g)))
  let o = handle (st g) (Msg 2 0 (Cons 20 (strWords "wl_output" ++ [3, 9])))
  _ <- putStrLn ("second screen: " ++ showWords (events o))
  -- surface 10 on the second screen: entered (wl_output 9); then on none: left; then gone (no
  -- longer a surface): nothing more
  let on1 = onScreens ((st o) { surfs = [newSurf 10] }) [(10, 1), (10, 0)]
  let on2 = onScreens (st on1) [(10, 0)]
  let on3 = onScreens (st on2) Nil
  let on4 = onScreens ((st on3) { surfs = Nil }) Nil
  _ <- putStrLn ("on screens: " ++ showWords (events on1) ++ "; " ++ showWords (events on2) ++ "; "
                 ++ showWords (events on3) ++ "; " ++ showWords (events on4))
  -- the second screen resized to 1280x720 (zxdg_output 11 of wl_output 9): its mode, its logical
  -- size, done (version 3)
  let rs = resizeOutputs [Output 0 0 0 0 1920 1080 0 0 340 190 60000 "eDP-1",
                          Output 0 0 0 1920 1280 720 0 0 600 340 144000 "HDMI-A-1"]
                         ((st o) { xouts = [(11, 9)] })
  _ <- putStrLn ("resized: " ++ showWords (events rs))
  putStrLn (showInt (signed 4294967295) ++ " " ++ showInt (signed 5))
