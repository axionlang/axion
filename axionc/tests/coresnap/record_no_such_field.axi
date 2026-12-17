   --> axionc/tests/fixtures/record_no_such_field.axi:10:7
   |
   |       ^ `s` is not a field of `C`
  --> axionc/tests/fixtures/record_no_such_field.axi:7:7
  = help: `s` is a field of `A`
  = help: `x` is a field of `A`
  |
  |       ^ `x` is not a field of `C`
10 | g k = C { y = k, s = "no" }
7 | f c = c { x = 5 }
error[AX0206]: `C` has no field `s`
error[AX0206]: `C` has no field `x`
