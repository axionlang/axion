  --> axionc/tests/fixtures/undefined_backtick.axi:4:27
  = help: did you mean `not`?
  |
  |                           ^^^^^^^^^^ operator not in scope
4 | main = putStrLn (showInt (7 `quot` 2 + 7 `mod` 2))
error[AX0101]: name not found: 'quot'
