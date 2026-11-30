  --> axionc/tests/fixtures/multi_constraint_missing_reject.axi:9:18
  = help: `tag` requires `Eq` of this argument's type: declare `instance Eq T`, or add `deriving (Eq)` to `T`.
  |
  |                  ^^^ `tag` needs `Eq` here
9 | main = putStrLn (tag (T 1))
error[AX0404]: no instance of `Eq` for `T`
