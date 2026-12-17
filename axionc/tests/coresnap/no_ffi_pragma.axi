   --> axionc/tests/fixtures/no_ffi_pragma.axi:10:9
   |
   |         ^^^^^^^^ outside what Axión checks
  --> axionc/tests/fixtures/no_ffi_pragma.axi:4:1
  --> axionc/tests/fixtures/no_ffi_pragma.axi:7:10
  = help: the file says {-# NO_FFI #-}: remove this use, or the pragma (`axionc --emit ffi` lists the whole boundary)
  = help: the file says {-# NO_FFI #-}: remove this use, or the pragma (`axionc --emit ffi` lists the whole boundary)
  = help: the file says {-# NO_FFI #-}: remove this use, or the pragma (`axionc --emit ffi` lists the whole boundary)
  |
  |
  |          ^^^^^^^^^^ outside what Axión checks
  | ^ outside what Axión checks
10 | ptr a = intToPtr a
4 | foreign "libc.so.6" cAbs = "abs" :: Int -> Int
7 | peek a = peekAddrU8 a 0
error[AX0008]: `foreign` import `cAbs` in a program built without FFI
error[AX0008]: `intToPtr` (a pointer made from an integer) in a program built without FFI
error[AX0008]: `peekAddrU8` (raw C memory) in a program built without FFI
