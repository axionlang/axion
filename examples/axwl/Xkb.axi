-- axwl Xkb — the keyboard's layout and modifiers, worked out by libxkbcommon (as every client
-- does) instead of a table of US key codes. The keymap is compiled from the system's rules with
-- the standard variables — XKB_DEFAULT_LAYOUT (`pt`, `us,pt`), XKB_DEFAULT_VARIANT,
-- XKB_DEFAULT_OPTIONS (`grp:alt_shift_toggle`, `ctrl:nocaps`), XKB_DEFAULT_MODEL,
-- XKB_DEFAULT_RULES — and sent to the clients as text, so they and axwl read the keys alike.
-- Each key from evdev goes through the keymap's state (`xkb_state_update_key`), and the
-- modifiers the clients are sent come from it: held, latched (sticky keys), locked (Caps Lock,
-- Num Lock) and the layout group. So AltGr is Mod5 where the layout says so, not Alt.
--
-- Every call is libxkbcommon's or libc's with integer arguments, so the interpreter runs them
-- too: the keymap text goes from libxkbcommon's buffer to the clients' memfd by `write`, never
-- through an Axión string.

foreign "libxkbcommon.so.0" xkbContextNew = "xkb_context_new" :: I32 -> Int
foreign "libxkbcommon.so.0" xkbKeymapFromNames = "xkb_keymap_new_from_names" :: Int -> Int -> I32 -> Int
foreign "libxkbcommon.so.0" xkbKeymapAsString = "xkb_keymap_get_as_string" :: Int -> I32 -> Int
foreign "libxkbcommon.so.0" xkbStateNew = "xkb_state_new" :: Int -> Int
foreign "libxkbcommon.so.0" xkbStateUnref = "xkb_state_unref" :: Int -> ()
foreign "libxkbcommon.so.0" xkbKeymapUnref = "xkb_keymap_unref" :: Int -> ()
foreign "libxkbcommon.so.0" xkbContextUnref = "xkb_context_unref" :: Int -> ()
foreign "libxkbcommon.so.0" xkbUpdateKey = "xkb_state_update_key" :: Int -> U32 -> I32 -> I32
foreign "libxkbcommon.so.0" xkbSerializeMods = "xkb_state_serialize_mods" :: Int -> I32 -> U32
foreign "libxkbcommon.so.0" xkbSerializeLayout = "xkb_state_serialize_layout" :: Int -> I32 -> U32
foreign "libc.so.6" strlenC = "strlen" :: Int -> Int
foreign "libc.so.6" writeAt = "write" :: I32 -> Int -> Int -> Int
foreign "libc.so.6" freeC = "free" :: Int -> ()

-- the keymap and its state (libxkbcommon's, by address; 0: none, the US table is used)
data Xkb = Xkb { xkeymap :: Int, xstate :: Int }

noXkb :: Xkb
noXkb = Xkb 0 0

-- the keymap of the XKB_DEFAULT_* variables (the system's US layout without them) and a state
-- for it; `noXkb` when libxkbcommon cannot compile it
xkbOpen :: Xkb
xkbOpen = do
  let ctx = xkbContextNew 0
  let km = if ctx == 0 then 0 else xkbKeymapFromNames ctx 0 0
  let st = if km == 0 then 0 else xkbStateNew km
  -- (the keymap holds the context while it needs it)
  _ <- xkbContextUnref ctx
  if st == 0 then do
    _ <- xkbKeymapUnref km
    noXkb
  else Xkb km st

-- the keymap and its state let go (axwl stopping)
xkbClose :: Int -> Int -> Int
xkbClose km st = do
  _ <- xkbStateUnref st
  _ <- xkbKeymapUnref km
  0

-- the keymap's text in a memfd, NUL-terminated as clients read it, and its size (with the NUL);
-- size 0 when it cannot be had
xkbKeymapFd :: Int -> (Fd, Int)
xkbKeymapFd km = do
  let s = xkbKeymapAsString km 1
  let n = if s == 0 then 0 else strlenC s
  let f = fdMemfd (n + 1)
  let w = if n > 0 then writeAt (fdNum f) s n else 0
  _ <- if s /= 0 then freeC s else freeC 0
  (f, if w == n && n > 0 then n + 1 else 0)

-- key `code` (evdev) pressed (`v` 1) or released (0): the modifiers after it — held, latched,
-- locked, and the layout group
xkbKey :: Int -> Int -> Int -> List Int
xkbKey st code v = do
  _ <- xkbUpdateKey st (code + 8) (if v == 1 then 1 else 0)
  [xkbSerializeMods st 1, xkbSerializeMods st 2, xkbSerializeMods st 4, xkbSerializeLayout st 128]

-- the modifiers now: held, latched, locked, and the layout group
xkbNow :: Int -> List Int
xkbNow st = [xkbSerializeMods st 1, xkbSerializeMods st 2, xkbSerializeMods st 4, xkbSerializeLayout st 128]

-- a fresh state for keymap `km`, the old one `st` let go (the keys held when the seat went
-- elsewhere were released there, unseen); 0 when there is none
xkbFresh :: Int -> Int -> Int
xkbFresh km st =
  if km == 0 then 0
  else do
    _ <- if st /= 0 then xkbStateUnref st else xkbStateUnref 0
    xkbStateNew km
