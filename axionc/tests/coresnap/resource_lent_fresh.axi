   --> axionc/tests/fixtures/resource_lent_fresh.axi:12:18
   --> axionc/tests/fixtures/resource_lent_fresh.axi:13:19
   --> axionc/tests/fixtures/resource_lent_fresh.axi:14:17
   --> axionc/tests/fixtures/resource_lent_fresh.axi:14:37
   --> axionc/tests/fixtures/resource_lent_fresh.axi:14:44
   --> axionc/tests/fixtures/resource_lent_fresh.axi:15:17
   --> axionc/tests/fixtures/resource_lent_fresh.axi:21:20
   |
   |
   |
   |
   |
   |
   |
   |                                            ^^^^^^^^^ `fdDup` only reads it; nothing closes it after
   |                                     ^^^^^^^^^^^^^^^^ `fdNum` only reads it; nothing closes it after
   |                    ^^^^^^^^^ `fdNum` only reads it; nothing closes it after
   |                   ^^^^^^^^^^^^^^^^^^^^^ `mapLen` only reads it; nothing closes it after
   |                  ^^^^^^^^^^ `fdNum` only reads it; nothing closes it after
   |                 ^ `count` only reads it; nothing closes it after
   |                 ^^^^^^^^^ `size` only reads it; nothing closes it after
  = help: bind it with `let` (or `<-`), use it, then consume it (close, unmap, send) — or hand it to a function that takes ownership
  = help: bind it with `let` (or `<-`), use it, then consume it (close, unmap, send) — or hand it to a function that takes ownership
  = help: bind it with `let` (or `<-`), use it, then consume it (close, unmap, send) — or hand it to a function that takes ownership
  = help: bind it with `let` (or `<-`), use it, then consume it (close, unmap, send) — or hand it to a function that takes ownership
  = help: bind it with `let` (or `<-`), use it, then consume it (close, unmap, send) — or hand it to a function that takes ownership
  = help: bind it with `let` (or `<-`), use it, then consume it (close, unmap, send) — or hand it to a function that takes ownership
  = help: bind it with `let` (or `<-`), use it, then consume it (close, unmap, send) — or hand it to a function that takes ownership
  = rule: R3 (docs/spec.md#r3)
  = rule: R3 (docs/spec.md#r3)
  = rule: R3 (docs/spec.md#r3)
  = rule: R3 (docs/spec.md#r3)
  = rule: R3 (docs/spec.md#r3)
  = rule: R3 (docs/spec.md#r3)
  = rule: R3 (docs/spec.md#r3)
12 |   let a = fdNum (fdMemfd 16)
13 |   let b = mapLen (fdMap (fdMemfd 16) 16)
14 |   let c = size (fdMemfd 8) + fdNum (fdDup (fdMemfd 2))
14 |   let c = size (fdMemfd 8) + fdNum (fdDup (fdMemfd 2))
14 |   let c = size (fdMemfd 8) + fdNum (fdDup (fdMemfd 2))
15 |   let d = count [fdMemfd 1]
21 |   where k = fdNum (fdMemfd 5)
error[AX0002]: a `List` built around a resource is lent to `count` and never consumed
error[AX0002]: the resource `fdDup` returns is lent to `fdNum` and never consumed
error[AX0002]: the resource `fdMap` returns is lent to `mapLen` and never consumed
error[AX0002]: the resource `fdMemfd` returns is lent to `fdDup` and never consumed
error[AX0002]: the resource `fdMemfd` returns is lent to `fdNum` and never consumed
error[AX0002]: the resource `fdMemfd` returns is lent to `fdNum` and never consumed
error[AX0002]: the resource `fdMemfd` returns is lent to `size` and never consumed
