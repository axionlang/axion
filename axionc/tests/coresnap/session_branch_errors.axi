   --> axionc/tests/fixtures/session_branch_errors.axi:13:11
   --> axionc/tests/fixtures/session_branch_errors.axi:18:1
   --> axionc/tests/fixtures/session_branch_errors.axi:29:1
   |
   |
   |
   |           ^^^^^^^^ invalid session operation
   | ^ incomplete protocol in a branch
   | ^ session recursion type mismatch
  = help: every branch of an `if`/`case` must finish each endpoint: `close` it,                          pass it to the recursive call, or consume it with `offer`/`cancel`.
  = help: the endpoint passed to the recursive call must be at the same session state as the function's parameter.
  = help: the operation must follow the endpoint's session type: `send` on a `Send`, `recv` on a `Recv`, `close` on an `End`, and the label of `select` must belong to the `Select`.
13 |     d2 <- send d 1
18 | leftOpen d n =
29 | loopBad d m = case m of
error[AX0300]: `send` on endpoint 'd' does not follow the protocol: expected a `Send`, but it is at `Recv`
error[AX0300]: recursive call `loopBad d2` does not continue the session protocol of 'd2' (its type here is not `loopBad`'s parameter type)
error[AX0301]: endpoint 'd2' did not complete its session protocol in this branch (it must be consumed up to `close`)
