   --> axionc/tests/fixtures/session_reuse_errors.axi:16:8
   |
   |
   |        ^^^^^^^^^ 'd2' used again here
   |        ^^^^^^^^^ 'd2' was consumed here
  --> axionc/tests/fixtures/session_reuse_errors.axi:8:8
  = help: a session operation consumes the endpoint it is given and returns the endpoint for the          rest of the protocol (`c2 <- send c 1`, or `c <- send c 1` to keep the name): use that          one from then on.
  = help: a session operation consumes the endpoint it is given and returns the endpoint for the          rest of the protocol (`c2 <- send c 1`, or `c <- send c 1` to keep the name): use that          one from then on.
  |
  |
  |        ^^^^^^^^ 'd' used again here
  |        ^^^^^^^^ 'd' was consumed here
15 |   e <- send d2 2
16 |   f <- send d2 3
7 |   e <- send d 2
8 |   f <- send d 3
error[AX0300]: endpoint 'd' is used by `send` after it was already consumed
error[AX0300]: endpoint 'd2' is used by `send` after it was already consumed
