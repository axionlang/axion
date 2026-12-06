   --> axionc/tests/fixtures/session_twoep_mismatch.axi:28:1
   |
   | ^ session recursion type mismatch
  = help: the endpoint passed to the recursive call must be at the same session state as the function's parameter.
28 | client d = do
error[AX0300]: recursive call `drive d3` does not continue the session protocol of 'd3' (its type here is not `drive`'s parameter type)
