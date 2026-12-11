  --> axionc/tests/fixtures/sig_too_general.axi:6:1
  --> axionc/tests/fixtures/sig_too_general.axi:9:1
  = help: write `Int` for `a` in the signature (a literal like `1` is an `Int`: Axión has no overloaded literals)
  = help: write the same variable for both in the signature
  |
  |
  | ^ `a` and `b` must be one variable
  | ^ `a` is `Int` here
6 | inc x = x + 1
9 | pick x y = y
error[AX0205]: `inc`'s signature promises any type for `a`, but its body needs `Int`
error[AX0205]: `pick`'s signature has two type variables, `a` and `b`, but its body makes them the same type
