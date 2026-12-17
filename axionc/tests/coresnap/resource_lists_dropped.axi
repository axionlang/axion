   --> axionc/tests/fixtures/resource_lists_dropped.axi:21:7
   --> axionc/tests/fixtures/resource_lists_dropped.axi:21:7
   --> axionc/tests/fixtures/resource_lists_dropped.axi:26:7
   --> axionc/tests/fixtures/resource_lists_dropped.axi:26:7
   --> axionc/tests/fixtures/resource_lists_dropped.axi:30:7
   --> axionc/tests/fixtures/resource_lists_dropped.axi:34:7
   --> axionc/tests/fixtures/resource_lists_dropped.axi:38:25
   --> axionc/tests/fixtures/resource_lists_dropped.axi:43:13
   --> axionc/tests/fixtures/resource_lists_dropped.axi:48:8
   --> axionc/tests/fixtures/resource_lists_dropped.axi:52:7
   --> axionc/tests/fixtures/resource_lists_dropped.axi:52:7
   --> axionc/tests/fixtures/resource_lists_dropped.axi:57:7
   |
   |
   |
   |
   |
   |
   |
   |
   |
   |
   |
   |
   |
   |                         ^^^^ `drop` drops some of its elements
   |             ^^^^ `drop` drops some of 'fs''s elements
   |        ^ 'a part matched by `_`' : Fd %1 (no Drop)
   |       ^ 'f' : Fd %1 (no Drop)
   |       ^ 'fs' : List %1 (no Drop)
   |       ^ 'fs' : List %1 (no Drop)
   |       ^ 'fs' holds a resource with no Drop
   |       ^ 'm' : Maybe %1 (no Drop)
   |       ^ 'ps' : List %1 (no Drop)
   |       ^ write the call as a statement of a `do` block (`x <- e` for a result you use)
   |       ^ write the call as a statement of a `do` block (`x <- e` for a result you use)
   |       ^ write the call as a statement of a `do` block (`x <- e` for a result you use)
   |       ^^ 'ps' : List %1 (no Drop)
  = help: bind the value, take the elements you drop apart with `case` and consume their resources (close, unmap, send) first
  = help: endpoints, Token and handles are must-use (they have no Drop); consume it or return it (§2).
  = help: endpoints, Token and handles are must-use (they have no Drop); consume it or return it (§2).
  = help: endpoints, Token and handles are must-use (they have no Drop); consume it or return it (§2).
  = help: endpoints, Token and handles are must-use (they have no Drop); consume it or return it (§2).
  = help: endpoints, Token and handles are must-use (they have no Drop); consume it or return it (§2).
  = help: endpoints, Token and handles are must-use (they have no Drop); consume it or return it (§2).
  = help: endpoints, Token and handles are must-use (they have no Drop); consume it or return it (§2).
  = help: take the elements you drop apart with `case` and consume their resources (close, unmap, send) first; keep the rest
  = rule: R3 (docs/spec.md#r3)
  = rule: R3 (docs/spec.md#r3)
  = rule: R3 (docs/spec.md#r3)
  = rule: R3 (docs/spec.md#r3)
  = rule: R3 (docs/spec.md#r3)
  = rule: R3 (docs/spec.md#r3)
  = rule: R3 (docs/spec.md#r3)
  = rule: R3 (docs/spec.md#r3)
  = rule: R3 (docs/spec.md#r3)
21 |   let fs = [fdMemfd 16, fdMemfd 8]
21 |   let fs = [fdMemfd 16, fdMemfd 8]
26 |   let ps = [Pool 1 (fdMemfd 16)]
26 |   let ps = [Pool 1 (fdMemfd 16)]
30 | param ps = length ps
34 |   let fs = mkFds k
38 | dropsSome k = closeAll (drop 1 (mkFds k))
42 |   let fs = mkFds k
43 |   closeAll (drop 1 fs)
48 |   Cons _ rest -> closeAll rest
52 |   let m = maybeFd k
52 |   let m = maybeFd k
57 |   (n, f) -> n
error[AX0002]: `drop` drops elements of 'fs', which hold resources nothing consumes
error[AX0002]: `drop` drops elements of a value holding resources nothing consumes
error[AX0002]: must-use resource 'a part matched by `_`' dropped without being consumed
error[AX0002]: must-use resource 'f' dropped without being consumed
error[AX0002]: must-use resource 'fs' dropped without being consumed
error[AX0002]: must-use resource 'fs' dropped without being consumed
error[AX0002]: must-use resource 'm' dropped without being consumed
error[AX0002]: must-use resource 'ps' dropped without being consumed
error[AX0002]: must-use resource 'ps' dropped without being consumed
hint[AX0922]: `fs` is never used: it only orders an effect
hint[AX0922]: `m` is never used: it only orders an effect
hint[AX0922]: `ps` is never used: it only orders an effect
