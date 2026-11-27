   --> axionc/tests/fixtures/heap_duplication.axi:10:4
   |
   |
   |
   |                ^^ stored in the constructor `Two` here
   |             ^^ stored in the constructor `Two` here
   |    ^^ 'xs' is %1: consumable only once
  = help: reading (borrowing) a %1 is free and unlimited; moving ownership (consuming) may happen only once — to share it by ownership, use 'split' into two %0.5 halves (§2).
  = rule: R5 (docs/spec.md#r5)
10 | mk xs = Two xs xs
10 | mk xs = Two xs xs
10 | mk xs = Two xs xs
error[AX0001]: linear resource 'xs' consumed 2 times (contraction forbidden)
