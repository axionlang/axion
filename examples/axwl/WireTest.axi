-- axwl WireTest — the pure layer on every backend: encoding, decoding, a registry conversation.
import Wire
import Proto

showWords :: List Int -> String
showWords ws = unwords (map showInt ws)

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
      case handle [(1, ifDisplay)] (Msg 1 1 [2]) of
        (t, out) -> do
          putStrLn ("objects: " ++ showInt (length t) ++ ", " ++ showInt (length out) ++ " words of globals")
          let bind = Msg 2 0 (Cons 2 (strWords "wl_shm" ++ [1, 5]))
          putStrLn (describe t bind)
          case handle t bind of
            (t2, out2) -> do
              putStrLn ("wl_shm is object 5: " ++ ifaceName (ifaceOf 5 t2) ++ "; events: " ++ showWords out2)
              case handle t2 (Msg 1 0 [6]) of
                (t3, out3) -> putStrLn ("sync: " ++ showWords out3 ++ "; objects " ++ showInt (length t3))
  putStrLn (showInt (signed 4294967295) ++ " " ++ showInt (signed 5))
