  --> axionc/tests/fixtures/constrained_no_instance_reject.axi:7:24
  = help: `elemBy` requires `Eq` of its argument's type: declare `instance Eq T`, or add `deriving (Eq)` to `T`.
  |
  |                        ^^^^^^ `elemBy` needs `Eq` here
7 | main = putStrLn (show (elemBy (T 1) (Cons (T 1) Nil)))
error[AX0404]: no instance of `Eq` for `T`
