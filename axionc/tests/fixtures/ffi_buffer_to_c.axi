-- ffi_buffer_to_c.axi — a buffer's address handed to C (`bufPtrN`): natively C fills the buffer
-- (clock_gettime writes a timespec: seconds, nanoseconds); the interpreter's buffers have no C
-- address, so it does not call C (it used to pass 0 and crash in libc): the call fails (-1),
-- stderr says why (once), and the program goes on.
foreign "libc.so.6" clockGettime = "clock_gettime" :: I32 -> Int -> I32

clock :: Buffer U8 -> Int -> String
clock t p = do
  let r = clockGettime 1 p
  if r == 0 && peekU64 t 0 + peekU64 t 8 > 0 then "clock read" else "no clock (" ++ showInt r ++ ")"

main :: IO ()
main = do
  let t = newBuffer 16
  let p = bufPtrN t 16
  -- (arithmetic on the address is fine everywhere)
  putStrLn (showInt ((p + 8) - p))
  putStrLn (clock t p)
  putStrLn (clock t p)
