  --> axionc/tests/fixtures/tc_ambiguous_type.axi:6:18
  = help: give the value a type: a signature on the binding, a typed helper (`emptyInts :: List Int`), or an element that fixes it, so `show` can pick the `Show` instance of the element.
  |
  |                  ^^^^ the type of this argument is not fully known
6 | main = putStrLn (show (twoOf []))
error[AX0406]: ambiguous type: `show` used at `List …` with an element type nothing fixes
