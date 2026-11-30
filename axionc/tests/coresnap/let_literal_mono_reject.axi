  --> axionc/tests/fixtures/let_literal_mono_reject.axi:9:13
  --> axionc/tests/fixtures/let_literal_mono_reject.axi:9:26
  = help: inference required these two types to be equal; check the signature and the arguments of the application.
  = help: inference required these two types to be equal; check the signature and the arguments of the application.
  |
  |
  |                          ^^^^^^^^^^^^^^^^^^^^^^^^^ expected Int, found Integer
  |             ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ expected Integer, found Int
9 |   putStrLn (showInteger (n * 100000000000000000000))
9 |   putStrLn (showInteger (n * 100000000000000000000))
error[AX0200]: type mismatch: Int vs Integer
error[AX0200]: type mismatch: Integer vs Int
