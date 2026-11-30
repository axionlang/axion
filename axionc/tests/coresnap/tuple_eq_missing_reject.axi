  --> axionc/tests/fixtures/tuple_eq_missing_reject.axi:7:19
  --> axionc/tests/fixtures/tuple_eq_missing_reject.axi:8:19
  = help: a tuple, or a `deriving (Eq)` type, compares its components or fields, so each needs `Eq T` — declare it (or derive it), or drop `Eq` from the deriving clause.
  = help: a tuple, or a `deriving (Eq)` type, compares its components or fields, so each needs `Eq T` — declare it (or derive it), or drop `Eq` from the deriving clause.
  |
  |
  |                   ^^^^^^ compared here, through a field or tuple component of this type
  |                   ^^^^^^^^^^^^^^^^^^^^ compared here, through a field or tuple component of this type
7 |   putStrLn (show ((1, T 2) == (1, T 2)))
8 |   putStrLn (show (elemBy (1, T 2) (Cons (1, T 2) Nil)))
error[AX0404]: no instance of `Eq` for `T`
error[AX0404]: no instance of `Eq` for `T`
