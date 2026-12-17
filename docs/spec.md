# Ownership and evaluation order specification

This page states Axion's ownership rules (§1–7), its evaluation order (§8) and its integer
arithmetic (§9) as numbered, normative rules. [`ownership.md`](ownership.md)
explains them with examples; this page is the reference. Each rule names the fixture under
`axionc/tests/fixtures/` that pins it, and every ownership error prints the rule it enforces
(`= rule: R5 (docs/spec.md#r5)`). A test (`spec_rules_are_pinned`) keeps the rule numbers, the
error codes and the fixtures in step.

Rule numbers are stable: a rule may be reworded, but a number is never reused for another rule.

## 1. Values

<a id="r1"></a>
### R1. Scalars are copied

`Int`, `Float` and `Bool` are copied on every use. No ownership rule applies to them.

Pinned by: `borrow_twice_ok.axi`

<a id="r2"></a>
### R2. Data is affine and freed by the compiler

A `String`, `List`, tuple, record, `data` value with fields, `Integer`, `Array`, `Buffer` or
closure has one owner. The compiler frees it after its last use, on every path, including the
early return of a `<-!`/`<-?` bind. A program never frees data itself.

Pinned by: `linear_move.axi`

<a id="r3"></a>
### R3. Resources are linear

A `Handle a`, `Sock`, `Listener` or session endpoint `Ep s`, and any value with a field of such a
type, is a resource. From where it is bound (`let`, `x <- …` in a `do`, a `%1` parameter), a
resource is consumed **exactly once on every path**, by a function that takes it with `Own` or
`%1`. Not consuming it, on any path, or discarding it (`_ <- …`, a bare statement) is **AX0002**.

Pinned by: `drop_linear.axi`, `struct_mustuse.axi`

## 2. Uses

<a id="r4"></a>
### R4. Reading is free

Passing a value to a position that only reads it (a borrowed parameter, a primitive such as
`strLen`, a `case` scrutinee) lends it. A value can be lent any number of times.

Pinned by: `borrow_twice_ok.axi`

<a id="r5"></a>
### R5. A value moves at most once

Putting a value in an *owned position* moves it: a constructor field, a `%1` argument, an
argument the callee owns (R9–R11), a closure capture, the function result. A value of kind R2
or R3 moved twice (`Pair xs xs`) is **AX0001**.

Pinned by: `heap_duplication.axi`

<a id="r6"></a>
### R6. No use after a move

After a value moved, the program may not read or move it again: **AX0004**. The compiler inserts
a copy instead when the move is its own choice (an owning callee, R10–R11, followed by a later
read); a `%1` parameter written by the user is never copied.

Pinned by: `let_use_after_move.axi`

<a id="r7"></a>
### R7. A lent resource is not consumed

A resource parameter whose type has no `%1` is lent by the caller, who still consumes it.
Consuming it in the callee is **AX0007**. (Data has no such error: the compiler copies, R6.)

Pinned by: `bracket_handle.axi`

## 3. Function signatures

<a id="r8"></a>
### R8. `%1` parameters are owned

A parameter written `%1` belongs to the callee. The caller may not use the argument afterwards
(R6), and the callee consumes it (R3) or lets the compiler free it (R2).

Pinned by: `linear_move.axi`

<a id="r9"></a>
### R9. Other data parameters are borrowed unless the body keeps them

A data parameter without `%1` is borrowed, and the caller keeps its value, unless the body keeps
it. The compiler infers the parameter as owned when the body:

1. stores the parameter whole in a new value or the result (Rule A′);
2. stores a part of it, brought out by a pattern, in a new value, and the parameter's type is
   concrete (Rule A);
3. passes it whole to an owned position of another function (Rule C);
4. returns its own spine (a *view*, such as `tail` or `dropWhile`) (Rule V);
5. is generic in the element type and moves every part it brings out on (Rule B).

`axionc --emit ownership` shows the result for every parameter.

Pinned by: `embed_param_consume.axi`, `field_handoff_consume.axi`, `view_consumes_reclaim.axi`,
`generic_consume_box.axi`, `tuple_param_borrow.axi`

<a id="r10"></a>
### R10. A returned part is lent back

A function that returns a part of a borrowed parameter, and stores none, keeps the parameter
borrowed. The part comes back as a borrow when every path returns one; when another path returns
a fresh value, it is copied on the paths that return the part.

Pinned by: `accessor_keeps_arg.axi`, `mixed_param_return_reclaim.axi`

<a id="r11"></a>
### R11. `fst` and `snd` on a variable read it

`fst x` and `snd x`, applied to a variable, only read `x`. Applied to any other expression, they
take the tuple and free the other component.

Pinned by: `tuple_accessors_borrow.axi`

<a id="r12"></a>
### R12. A prelude call gets a copy of a variable used again

A variable passed to a prelude function at a position the function owns (`reverse xs`,
`dropWhile p xs`, `take n xs`, …) is copied for that call when the variable may be used again
after it: a later occurrence on a path where both run, or an occurrence inside a lambda or a
local function. The call then owns the copy and the variable stays the caller's. A parameter of
the function is copied on its last use too, so the function only reads it (R9) and its caller
keeps the value — unless the parameter is written `%1`, the function owns it for another reason
anyway, or the call's result is handed to the function itself (a loop over the list, which moves
it on). Any other variable's last use moves the value, with no copy. Natively, a copy whose
callee (once specialized) only reads it is removed again. Calls to the program's own functions
are not rewritten (R5, R6 apply).

The same holds for a variable placed in a constructor, tuple or record field (`Box a`, `Cons a
xs`, `[a, b]`, `(a, n)`, `R { f = a }`) and used again after it: the field gets a copy and the
variable stays usable; its last use moves it, and a `%1` parameter is never copied. A variable
given to two fields of the same value is a duplication (R5, AX0001), except a `String`, which is
copied for each field but the last (`strConcat [s, "-", s]`). That `String` is a `let` value (one
whose value is visibly a String: a literal, `++`, a call returning `String`, or another such
`let`), or a parameter the signature types `String` or `Integer` and does not write `%1`, or, in a
function without a signature, a parameter placed in a list literal that also holds a visible String
or is passed where a `List String` is expected. A `data` value, a tuple and a `%1` parameter are
never copied this way.

Pinned by: `move_or_copy.axi`, `constructor_field_reuse.axi`, `string_param_dup.axi`

## 4. Patterns

<a id="r13"></a>
### R13. A pattern on an owned value moves its parts out

A `case` (or a clause head) on a value the function owns hands each bound part to its binder,
which then owns it (R2); parts bound to `_` are freed.

Pinned by: `case_extract_escape.axi`

<a id="r14"></a>
### R14. A pattern on a borrowed value lends its parts

The parts bound out of a borrowed value are borrowed too. Moving such a part into an owned
position copies it, so the caller's value and the new one each own their own.

Pinned by: `nested_borrowed_embed.axi`, `borrowed_tuple_field_consume.axi`

## 5. Closures and local functions

<a id="r15"></a>
### R15. A closure owns its captures

A lambda or partial application owns what it captures, keeps it alive until its last call, and
is freed after that.

A capture the lambda only builds into the values it makes (`\x -> Cons x ys`, `\_ -> Box s`, a
tuple or record field) is lent to it: the lambda may run any number of times, and each run builds
in a copy of its own. The captured variable stays usable after the lambda's calls (`map (\x ->
Cons x ys) xs ++ [ys]`), and its owner frees it.

Pinned by: `closure_reclaim.axi`, `capture_built_into_values.axi`

<a id="r16"></a>
### R16. Local functions follow the same rules

A `where` or `let` function is inferred by R8–R14 like a top-level one; a generic local function
is compiled at each type it is used at.

Pinned by: `local_function_ownership.axi`, `let_local_functions.axi`

## 6. The native back end

<a id="r17"></a>
### R17. A generic function may not alias a heap element out of a borrowed list

A generic function that keeps a borrowed parameter and puts one of its elements in its result
(`grabHead xs = case xs of Cons y _ -> Just y`) would leave the element with two owners at a heap
element type. A native build at such a type stops with **AX0912**; the interpreter runs it.
Prelude consumers (`filter`, `take`, `head`, …) avoid this by owning their list, and a `filter`
whose predicate is a known function or lambda, also through a closure parameter, is specialized
so its kept elements move.

Pinned by: `user_alias_borrow.axi`, `filter_heap_reject.axi` (now accepted)

<a id="r18"></a>
### R18. A native array of heap values needs a concrete element type

A native `Array` of heap values has value semantics (reads copy) at a concrete element type. A
generic function over `Array a` (with a signature) used at a heap type is cloned at that type.
An array of values that cannot be copied, or one whose element type stays generic where it is
used, is **AX0914**; the interpreter runs it.

Pinned by: `array_closure_elem_reject.axi`, `array_heap_elem_generic.axi`

## 7. What is checked

<a id="r19"></a>
### R19. Every native build passes the drop-balance verifier

After all inference and lowering, `axionc/src/verify.rs` re-checks the final program. A possible
double free or use after free is **AX0910**; a value not freed on some path is **AX0911**. The
code is emitted only if the verifier accepts it. `--allow-leaks` tolerates AX0911,
`--no-verify` skips the verifier, and `--certified` refuses both.

The rules R1–R18 are implemented by inference that is *not* trusted: a mistake in it is caught
here, as a refused build, not as unsafe code. The verifier's judgment is modeled in Lean
(`metatheory/`), and `metatheory/model-trace.sh` checks that the model and the verifier agree on
the corpus. [`GUARANTEE.md`](../metatheory/GUARANTEE.md) states exactly what is proven.

Pinned by: `cond_owned_temp.axi`, `borrowed_list_elem_consume.axi`

<a id="r20"></a>
### R20. Foreign code is trusted

`Own`/`Borrow` annotations on `foreign` imports, buffer sizes and the C functions themselves are
outside the checks. `axionc --emit ffi` lists every import and call site.

Pinned by: `ffi_handle.axi`

## 8. Evaluation order

Axión is strict, and an effect (output, a command, a file written, a C call not declared
`foreign pure`) is the value it produces: there is no `IO a` to thread. What orders effects is
the order of evaluation, the same on the interpreter, Cranelift and LLVM. `scripts/fuzz.py`
(`gen_effect_order`) checks these rules on random programs against a model of them, with
stderr as the trace.

<a id="r21"></a>
### R21. Effects happen in the order the program is written

- A call evaluates its arguments left to right, then calls. An operator evaluates its left
  operand, then its right one. Constructor fields, tuple components and record fields are
  evaluated in the order they are written.
- `if` evaluates its condition, then one branch; `case` its scrutinee, then one arm. The branch
  or arm not taken is not evaluated. `a && b` and `a || b` evaluate `b` only when they need it.
- `let` evaluates its values in order, then its body. A `do` block evaluates its statements
  in order; its value is the last one.
- A lambda's body is evaluated when the lambda is called, at each call.
- A partial application evaluates its arguments when it is made: in
  `let g = f3 (say 1) in g 2 3 + g 4 5`, `say 1` happens once, before either call.

Pinned by: `eval_order.axi`, `do_effects.axi`

<a id="r22"></a>
### R22. A `where` value is evaluated at its first use, and kept

A `where` definition without parameters is evaluated when the body first uses it, not before:
a value that only one branch uses is evaluated only when that branch runs. Later uses in the
same call of the function have the same value, without evaluating it again.

When it has an effect, its first use must not depend on the path taken. Used in a branch and
again after it, in a guard and in that guard's result, inside a lambda or a local function, or
by another `where` definition and again, it is **AX0706**. Used once, or several times on one
path, it is accepted. To have the effect happen once at a chosen point, bind it with `let` or
`x <- …` in a `do`.

Pinned by: `eval_order.axi`

<a id="r23"></a>
### R23. A top-level definition without parameters is evaluated at each use

`seven = say 7` is evaluated each time it is mentioned, so `seven + seven` says 7 twice. To
evaluate something once, bind it with `let` or as a `where` value (R22).

Pinned by: `eval_order.axi`

## 9. Arithmetic

`Int` is a 64-bit two's-complement integer. Its arithmetic is defined for every input and is
the same on the interpreter, Cranelift and LLVM: no operation is undefined, and an optimization
may not assume an overflow away. Where the refinement checker proves an operation cannot
overflow (`docs/refinements.md`), the native code may use that proof; the result is the same.
For integers that do not wrap, use `Integer` (arbitrary precision): its `+`, `-`, `*`, `div` and
`mod` never overflow.

<a id="r24"></a>
### R24. `+`, `-`, `*` and negation wrap

The result is the exact result modulo 2^64, read as a signed value:
`9223372036854775807 + 1` is `-9223372036854775808`, and `- (-9223372036854775808)` is
`-9223372036854775808`. Nothing is reported. An `Int` literal is at most `9223372036854775807`;
a larger one is an `Integer`. `readInt` returns `Nothing` for a number that does not fit, rather
than a wrapped one.

Pinned by: `int_arith.axi`

<a id="r25"></a>
### R25. `div` and `mod` truncate; a zero divisor stops the program

`div` rounds toward zero and `mod` has the sign of the dividend (C's `/` and `%`, Haskell's
`quot` and `rem`), so `div x y * y + mod x y == x`: `div (-7) 2` is `-3`, `mod (-7) 2` is `-1`,
`mod 7 (-2)` is `1`. `/` on `Int` is `div`; `Integer`'s `div` and `mod` truncate the same way. The one quotient that does not fit, `div (-9223372036854775808) (-1)`, wraps to
`-9223372036854775808` (R24), and its `mod` is `0`. A zero divisor stops the program with
`axion: division by zero` on stderr and exit status 1; effects before it have happened.

Pinned by: `int_arith.axi`, `int_div_zero.axi`

<a id="r26"></a>
### R26. A shift amount is taken modulo 64

`shiftL x n` and `shiftR x n` shift by `n mod 64` (the low six bits of `n`): `shiftL 1 64` is
`1`, `shiftL 1 (-1)` is `shiftL 1 63`. `shiftR` is arithmetic (it copies the sign bit).

Pinned by: `int_arith.axi`

<a id="r27"></a>
### R27. `truncate` saturates

`truncate` rounds a `Float` toward zero. A value above the largest `Int` gives
`9223372036854775807`, one below the smallest `-9223372036854775808`, and NaN `0`.

Pinned by: `int_arith.axi`
