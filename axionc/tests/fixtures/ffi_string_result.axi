-- ffi_string_result.axi — a `foreign` import's `String` result (§18): C returns a `const char*`
-- it keeps, and the call's value is a fresh Axión copy (NULL → ""), owned and freed like any
-- String. Native-only (the interpreter refuses a pointer result).
foreign "libc.so.6" getenvC = "getenv" :: String -> String
foreign "libc.so.6" strerrorC = "strerror" :: I32 -> String
-- a pointer INTO the argument: copied before the argument is freed
foreign "libc.so.6" strchrC = "strchr" :: String -> I32 -> String

-- many calls: each copy freed (LSan) and none read after (ASan)
lens :: Int -> Int -> Int
lens n acc = if n == 0 then acc else lens (n - 1) (acc + strLen (strchrC (strAppend "he" (showInt n)) 101))

main :: IO ()
main = do
  putStrLn ("[" ++ getenvC "AXION_FFI_STRING_RESULT_UNSET" ++ "]")
  putStrLn (strerrorC 2)
  let s = strAppend "hel" "lo"
  putStrLn (strchrC s 108)
  putStrLn (strchrC s 122)
  putStrLn (showInt (lens 1000 0))
