# Effects in ordinary functions: plan

Status: step 1 done (2026-12-06): Av.axi and axmpv.axi write their C call sequences as `do`
blocks (same calls in the same order, LLVM IR identical or minus the additions that summed
results), `else`/`then` lined up under an `if` in a `do` block go on with it (DoAndIfThenElse,
`layout.rs`), AX0922 is a hint (a new severity: `--check` and the editor, not a run),
by-example §18, ffi-trust-boundary checklist item 8. Step 3 done (2026-12-06): `--emit effects`
(each function `pure` or `effect`, the chain of calls down to the C import or built-in, and where
the first call is) and the editor's hover on a function name, both from
`check::effect_reasons`, which `Effects::of` is now derived from. Step 4 done (2026-12-06):
`{-# PURE f g #-}` and `{-# PURE module #-}` (`pure.rs`, AX0704/AX0705), closures settled as
recommended (pure when the functions passed in are: the caller that passes one mentions it);
besides `is_effectful`, a pure function may not read the world, use a channel, session or task,
or write a `Buffer` in place; the analysis is now scope-aware (a parameter `close` is not the
built-in) and follows class methods into their instances; a pragma written in a `--` comment
declares nothing; Core.axi is `PURE module` (its three `getEnv` helpers moved to axmpv.axi) and
the axmpv gate checks it; fuzz `gen_pure` (exact refusals, and no stderr from accepted programs
on any executor) found a native miscompile, fixed: a local named like a top-level function that
the same function also calls was taken for the local (`letlift::rename_global_shadows`).

**Step 2 done.** `docs/spec.md` §8 states the order (R21), `where` values (R22) and top-level
values (R23); `gen_effect_order` in `scripts/fuzz.py` checks them against a model of the rules
(the trace on stderr and the results), not only executor against executor. Checking first by hand
found two places where native code did not follow the interpreter, both fixed by source rewrites
that run before every executor (`evalorder.rs`):

- a `where` value was evaluated at each mention natively (a function of the enclosing variables),
  so its effect happened again and `h + h where h = f (n - 1)` went exponential (`doubling 40`:
  0.27 s interpreted, over a minute natively). It is now bound at its first use on each path.
  Where that cannot be exact (a use in a branch and again after it, in a guard and its result,
  inside a lambda or a local function) a value with an effect is refused (AX0706); a pure one
  only costs time there.
- a partial application `f3 (say 1)` became a closure that evaluated `say 1` at each call, after
  the other arguments. Its arguments with an effect, and those naming a top-level or `where`
  value, are now evaluated when it is made.

The generator then found the second rewrite missed arguments that are a `where` or top-level value
(`f3 h`). Making the `where` values shared exposed that the checker did not see `case e of v -> …`
as naming the whole value (`case xs of v -> T v v` was refused only by the native verifier); it
now treats it like `let v = e` (AX0001 on every executor).

## What the libav work asked for, and what is actually missing

Moving axmpv to in-process libav (`examples/axmpv/Av.axi`) needed many helpers that perform C calls
and return a value or nothing: `closeDec`, `seekDec`, `audioGraph`. They were written as chains of
`let`s whose names are never used:

```haskell
closeDec d =
  let a = handleAddr d in
  let g = (if slot d 144 == 1 then avGraphFree (a + 32) else swsFree (slot d 32)) in
  let f1 = avFrameFree (a + 96) in
  ...
  avFree d
```

The request was "IO helpers that return values" (`IO Int` with `pure`). Checking what exists today:

- **`do` already sequences effects in any function, at any type.** A statement is
  `case e of _ -> rest` and `x <- e` is `case e of x -> rest` (`ast::desugar_bind`), so the
  statements may be `()`, `IO ()` or `Int`, and the block's value is its last expression:

  ```haskell
  draw :: Int -> Int
  draw s = do
    srand s          -- C void: ()
    r <- rand        -- C int
    ePutStrLn "drew" -- IO ()
    r
  ```

  This runs the same on the interpreter, Cranelift and LLVM, and `closeDec` rewritten this way
  passes `axionc --check` (types, linearity, Auto-Drop). The `let` chains were a habit, not a
  limitation.
- **Effects are already tracked.** `check::Effects::of` computes every function that reaches an
  effectful built-in or a non-`pure` `foreign`, transitively. It feeds only AX0920 (an unused
  effectful `where` binding).
- **Order is already left to right everywhere.** `add3 (say 1) (say 2) (say 3)`,
  `say 4 + say 5` and `if say 6 > 0 then …` print in source order on all three executors.
- `IO` itself exists only as `IO ()` (the result of `putStrLn`, `close`, …). There is no `IO a`,
  no `pure`, and `x <- e` does not unwrap anything.

So what is missing is not a way to write effectful helpers. It is that nothing says which functions
have effects, nothing checks that a function meant to be pure is pure, and the order that already
holds is a property of the implementation, not a stated and tested rule.

## Recommendation: effects stay values, made visible and checked (steps 1-4)

Not a monadic `IO a`. Axión types effects as the values they produce and orders them by strict
evaluation; that model is sound and already consistent across executors. A monad would retype every
effectful built-in and every `foreign` import, touch every example, and add a second way to write
the same program, for a guarantee (ordering) the language already gives. The steps below keep the
model and close what is actually open.

### 1. Write effect sequences as `do` blocks, and say so

- `docs/by-example.md` and `docs/ffi-trust-boundary.md`: `do` in any function sequences effects;
  the last expression is the value; `x <- e` names a result. Show the `let`-chain anti-pattern.
- Rewrite `Av.axi`'s and `axmpv.axi`'s `let` chains as `do` blocks (dogfood). Check: Core of every
  other function unchanged, axmpv gate (ASan/LSan, audio after seek) clean.
- AX0920 gains a second case: a `let` whose name is never used and whose value is effectful gets a
  hint (not a warning: it does run) to write it as a `do` statement. Off for `_` names.

Cost: small (docs, two example files, one checker rule).

### 2. State and test the evaluation order

- `docs/spec.md`: effects run in source order: arguments left to right, then the call; `if` runs
  the condition, then one branch; `case` the scrutinee, then one arm; `let` its right-hand side,
  then the body; operators left operand first.
- `fuzz.py` generator `gen_effect_order`: programs whose effects append to stderr in nested calls,
  operators, `if`/`case` and `do`; the interpreter's stderr is the oracle for Cranelift and LLVM
  (today stdout only is compared). Catches a future pass that reorders or merges calls.

Cost: small-to-medium (a generator, a spec section).

### 3. Show which functions have effects

- `axionc --emit effects`: each top-level function, `effect` or `pure`, with the call that makes it
  effectful (`closeDec: effect (avFree, Av.axi:180)`), from `Effects::of`.
- LSP hover adds `effect` to a function's signature line.

Cost: small (the analysis exists).

### 4. Opt-in purity: `{-# PURE f #-}`

Like `{-# TOTAL f #-}`: a function declared pure that reaches an effect is an error (a new error
code), naming the path (`f -> g -> rand`). A program without the
pragma is unaffected. Optional extension: `{-# PURE module #-}` for a whole file (Core.axi is meant
to be pure; today nothing checks that it stays so).

Two rules to settle before it is built:

- **Closures.** `Effects::of` works by name, so a `PURE` function that calls a function it was
  given (`map f xs`) cannot know whether `f` has effects. Recommended: `PURE` means "pure whenever
  its function arguments are", checked again at each call site against the closures passed in; a
  fuzz generator aims at it. (The strict alternative refuses calls through closure parameters in a
  `PURE` function: simple and sound, but rejects `map`.)
- **What it rests on.** A `foreign pure` declaration is trusted, like all C code
  (docs/ffi-trust-boundary.md). The effect analysis is tested and fuzzed, not proved in Lean like
  the drop verifier; a Lean model of it would be work of its own.

Cost: small-to-medium (a pragma like TOTAL, a check over `Effects`, explain text, fixtures).

## What it changes, and what it does not

- Memory safety, data-race freedom and their proofs: untouched (no change to ownership, lowering
  or the runtime).
- Performance: no runtime cost. Every step is a compile-time check, a report, documentation or a
  test; the `do` rewrite of Av.axi must give the same Core.
- Programs: none changes meaning; `PURE` is opt-in like `TOTAL` and `CONTRACT`.

### Not recommended: a monadic `IO a`

What it would take, for comparison: `pure`/`return`, `IO a` for every effectful built-in (~25) and
every non-pure `foreign` result, a typed `do` (an `IO` block vs a `Maybe`/`Either` one), unwrapping
in `<-`, erasing `IO` in Core and the backends, the effect analysis replaced by types, and every
example rewritten. It would make effects visible in signatures, which step 3 gives without the
churn, and enforce purity everywhere, which step 4 gives where it is wanted.

## Order and checks

1 → 3 → 4 → 2 (2 can go in parallel). Each step: full gate, fuzz seeds 1/7/42, axmpv gate; steps
1 and 4 add fixtures on all three executors; step 2 runs its generator against the current compiler
first (it must pass before it guards anything).
