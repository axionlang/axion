# Native backend — the `--dev` "Fast-Path" (Cranelift)

> §11/§18 of the spec. The pipeline lowers the AST to the **Axion Core IR** (ANF,
> strict/linear — see `axionc/src/core.rs`) and from there emits native code:
> **Cranelift in `--dev`** (compiles fast — "zero optimizations in dev") and
> **LLVM in `--release`** (`axionc --release`; lowers the same Core to textual LLVM
> IR and compiles with `clang -O2 -flto` + a small C runtime — on par with C, see
> [benchmarks](benchmarks.md)). Both share the same Core and cover the **same
> subset** (Int, records/tuples, strings/IO, `case`, closures, arenas, Auto-Drop,
> typeclasses via monomorphization, higher-order + partial application via
> eta-expansion). See the Core with `axionc --emit core` and the LLVM IR with
> `axionc --emit llvm`.

### One runtime for both native backends

Both native backends now execute the **same** runtime — the Rust crate `axion-rt`
(docs/rust-runtime-port.md). `--release` links it as a staticlib (`clang -O2 -flto`,
which inlines it into the hot loop); `--dev`'s Cranelift JIT registers the identical
functions as symbols via `axion_rt::runtime_symbols()` (its single source of truth for
the ABI surface). This keeps `--dev` **self-contained** — pure cargo build, no C
toolchain to build *or* run — because `axion-rt` is ordinary Rust (only `libc` for a
few syscalls), so no C compiler is ever needed for `--dev`. (A runtime is the trusted,
inherently-`unsafe` core either way; what Axion sells is compiler-enforced safety on
*Axion programs* — and moving the runtime to Rust shrinks that `unsafe` core to small,
audited blocks.)

Previously the runtime existed **twice** — `axion_rt.c` for `--release` and ~100 Rust
`extern "C"` reimplementations in `codegen.rs` for `--dev` — with a `runtime_backends_agree`
drift guard against changing one but not the other. The C→Rust port unified them, so
runtime drift is now **structurally impossible**. The `runtime_backends_agree` test
(`tests/run.rs`) is retained in a lighter role — a backend-*codegen* agreement check:
the `drift_*.axi` fixtures still exercise the deterministic ops (int reductions crossing
the `i8DotI8` int32-block boundary, the matvecs with a wrapping K, the base-243 codec
across byte boundaries) and assert the Cranelift and LLVM code generators lower them
identically.

This `--dev` backend, over `cranelift-jit`, is a **plain Core→Cranelift emitter**:
multi-clause desugaring, `where` *lifting* and closure conversion have already
happened in the AST→Core lowering, so codegen only walks the ANF.

## What compiles (Int core)

- Top-level functions with an `Int` signature (params + return), **multi-clause**
  with variable/`_`/**literal** patterns — desugared into an `if` chain (requires a
  catch-all clause at the end). E.g. `fib 0 = 0; fib 1 = 1; fib n = …`.
- **`where`**: locals (e.g. `go`) are *lifted* to native functions with a mangled
  name (`fibFast$go`) and compiled, with recursion and mutual recursion.
- `if … then … else …`, arithmetic (`+ - *`, `mod`), comparisons (`== < >`).
- **`Float`** (`f64`): arithmetic `+ - *` (built-in **`Num`**) and comparisons
  `== < >` (built-in **`Ord`**) are overloaded over `Int`/`Float`; inference
  resolves each use and the AST rewrite (`main::resolve_methods`) leaves `Int`
  as-is and rewrites `Float` uses to the dotted operators (`+` → `+.`, `<` →
  `<.`). Those, plus Float-only `/.`, lower to `Op::PrimF`. Under the uniform i64
  ABI the `f64` travels as its bit-pattern; each operator bitcasts `i64 → f64`,
  does the FP op, and either bitcasts the result back (arithmetic) or zero-extends
  the `fcmp o*` bit (comparison → Bool) — in both Cranelift and LLVM.
  `main :: Float` prints the shortest round-tripping decimal (the runtime's
  `axion_print_float` grows precision until the value parses back exactly, so
  `--release` matches interp/Cranelift's Rust `{}`), and `main :: Bool` prints
  `true`/`false` from the i64 0/1. Conversions `toFloat` (`Op::IntToFloat`,
  `sitofp`) and `truncate` (`Op::FloatToInt`, `fptosi`) bridge `Int` and `Float`;
  unary math `sqrt`/`floor`/`abs` (`Op::FloatUnary`) lower to Cranelift IEEE
  instructions (`fsqrt`/`floor`/`fabs`) / LLVM intrinsics (`@llvm.*.f64`). An
  unconstrained `Num`/`Ord` use defaults to `Int` (à la Haskell). The built-in
  resolution keys on the operator + operand type, so it never shadows a
  same-named user/prelude class's non-operator methods (e.g. the prelude's
  `Ord.le`).
- Calls to other native functions, **including recursion**. A **self-tail-call**
  (`core::has_tail_self_call`) is compiled to a **loop** (TCO): the parameters are
  reassigned and control jumps back to a header block instead of calling+returning
  — no per-iteration call overhead, no stack growth. Axion has no surface loops, so
  this is the natural lowering of tail recursion, not an optimization pass; it
  applies in `--dev` (Cranelift; `--release`'s LLVM already does it) and makes deep
  tail recursion safe. **Non-tail** recursion uses the call stack, which grows in
  segments: a function on a cycle of calls (`core::with_stack_twins`) tests its stack
  pointer before the first call, allocation or drop on each path, and within 1 MiB of
  a 64 MiB boundary calls itself again on a fresh segment (`axion_rt::segstack`), so
  its depth is bounded by memory (a quarter of it, or `AXION_STACK_LIMIT`), past which
  it ends with `axion: stack exhausted (recursion too deep)` — see
  docs/deep-recursion-plan.md.
- `let v = <Int> in …`.
- **Strings / IO** (via a minimal runtime): string literals (data objects,
  C-strings), the `Show` class (`showInt`/`showFloat` primitives →
  `axion_show_int`/`axion_show_float`), `++` (type-directed: on `String` it
  resolves to native concatenation `axion_strcat`, on lists to the prelude's
  `append`), `putStrLn`/`putStr :: String -> IO ()`
  (`axion_puts`/`axion_put`), and do-block sequencing + `mapM_`. So
  `main :: IO ()` runs natively — including the **real examples**
  `examples/01_hello.axi` ("Hello, Axion!"), `examples/02_fib.axi` ("832040"), and
  `examples/03b_fizzbuzz.axi` (via `mapM_ (putStrLn . fizzbuzz)`), with the same
  output as the interpreter.
- **Records** and **tuples** on the heap (`axion_alloc`): construction
  `Con { f = … }` / `(a, b)`, update `r { f = … }` (allocates and copies) and
  selectors `f r` (offset load); each field/component is an `i64`. Functions with
  `data`-typed params/return (pointer) compile. `record_run.axi` runs native (→ 99).
- **Unboxed sum types** (no allocation for nullary constructors):
  - *all-nullary* (a C-like enum, `Color = Red | Green | Blue`): values are
    immediate tags (the constructor index); `MakeCon` is an `iconst`, `case`
    compares the value directly, never `drop`ped.
  - *mixed* (some nullary, some with fields, `Nil | Cons`, `None | Some a`):
    nullary constructors are **tagged immediates** `(idx<<1)|1` (low bit set),
    field-carrying ones stay 8-aligned heap pointers (low bit 0). `case` reads
    the effective tag as `(v & 1) ? (v >> 1) : load[v]`. Memory safety: `axion_free`
    skips low-bit-set values, and a mixed type's deep-drop destructor guards on
    the low bit before dereferencing — so freeing/dropping a nullary immediate is
    a no-op (verified by the ASan/LSan gate).

  Heap/drop decisions use the `boxed` set (data types with ≥1 field-carrying
  constructor). `Nothing`/`Nil`/`None` cost zero allocation (`AXION_HEAP_STATS`).
- **`case`**: an `if` chain over the scrutinee; `Int` patterns (compare),
  variable/`_` (catch-all), and tuple `(a, b)` (destructure by offset). Requires a
  catch-all at the end. `native_case.axi` runs native and equal to the interpreter.
- **Closures** (lambdas + higher-order functions): each `\p -> body` is *lifted* to
  a native function with ABI `(env, params…)`, which loads the captured variables
  from `env`. At the lambda site the environment `{fn_ptr, captures…}` is built on
  the heap (`axion_alloc`); function types are the pointer to that environment.
  Applying a function value (an `Int -> Int` parameter, or a lambda applied
  directly) is done via `call_indirect` over `env[0]`, with the closure itself
  passed as env. `native_closure.axi` runs native (→ 42) and equal to the
  interpreter (incl. multiple captures and nested application).
- **First-class functions** (higher-order + partial application): a top-level
  function/builtin used as a value, or partially applied (`compose g h`), is
  **eta-expanded** into a lambda (`\v -> f v`) — reusing the closure machinery.
  So `map succ xs`, `mapM_ greet xs` and `compose`/sections compile natively.
- **Typeclasses**: method calls over statically-concrete types are resolved to the
  instance impl, and constrained functions (`C a =>`) are **monomorphized** per
  type (`count$Int`, `eq$Int`) — zero-cost, à la Rust. See
  [benchmarks](benchmarks.md).

## How to use

```sh
# dumps the Cranelift IR of the compilable functions
axionc --emit clif program.axi

# JIT-compiles the Int core and runs 'main :: Int', printing the result
axionc --backend cranelift program.axi
```

Example (`axionc/tests/fixtures/native_fib.axi`):

```
fib :: Int -> Int
fib n = if n < 2 then n else fib (n - 1) + fib (n - 2)

main :: Int
main = fib 20
```

`axionc --backend cranelift native_fib.axi` → `6765` (real machine code, via JIT).
`--emit clif` shows the IR (blocks, `brif`, recursive `call`).

## What still does NOT compile (falls back to the interpreter)

- Sessions/concurrency (`spawn`/`send`/`recv`/`close`) and arenas' interpreter
  fallbacks: sessions are interpreter-only (the native concurrency road is future
  work).
- (Clause heads compile natively whatever their patterns: constructors, nested
  ones, tuples, literals and `True`/`False`, in one clause or several. The clauses
  are tried in order, each head tested before it is taken apart, as in the
  interpreter. A call that no clause matches, or whose guards all fail, stops with
  the interpreter's run-time error — `no clause of 'f' matched the arguments`,
  `no guard was true` — and aborts, like a failed bounds check.)
- (Non-exhaustive `case`/clauses are now rejected at compile time — `AX0202` —
  before reaching the backend; an exhaustive `case` compiles with its last arm as
  the fallback, no explicit wildcard needed.)
- `String` as a first-class value beyond building/printing (slicing, indexing, …).

The transitive native-candidacy analysis excludes gracefully whatever doesn't
compile; for those programs, use the interpreter (`axionc program.axi`, no
`--backend`).

## Auto-Drop at runtime (reclamation, §2)

The heap is no longer all *leaked*: `axion_alloc` prefixes each block with a size
header and `axion_free` releases it. The reclamation analysis (in `core.rs`)
inserts `drop x` nodes into the Core that free the objects the function **owns** at
their death point. An object is *droppable* if it is **owned** — allocated locally
(`MakeTuple`/`MakeRecord`/`UpdateRecord`/`MakeClosure`), the result of a call that
returns heap (`data`/tuple), or a `%1` heap-typed parameter — and it **never
escapes** (returned, embedded, passed to a call, or aliased). `if`/`case` are
balanced to free once per path, and the scrutinee of a `case` is freed at the head
of each arm.

This gives **cross-function reclamation** for linear values: whoever returns heap
transfers ownership to the caller (who frees it), and a `%1` parameter is owned and
freed by the callee. Ownership sovereignty is the key to soundness — the linear
discipline guarantees no aliasing (`%1` cannot be duplicated), so freeing after the
last read is never use-after-free nor double-free.

See it with `--emit core` (`drop` nodes) and measure with `AXION_HEAP_STATS=1`
(prints `allocs`/`frees`):

- `heap_loop.axi` (300 calls allocating+freeing a tuple) → **300==300**, constant
  memory, no GC.
- `linear_move.axi` (`make` allocates a `Box`, `take` receives it by `%1`) →
  **1==1**: the object crosses the boundary and is freed once.

## Arenas at runtime (§3)

Arenas now run natively (they used to be `--check`-only). `Arena`/`Cell`/`Mark`
are `i64` (handles). The runtime is a **bump-allocator** by fixed chunks (stable
pointers): `withArena (\a -> …)` creates the root arena, runs the body and
**resets it in bulk** at the end (drops all chunks at once — no per-cell `free`);
`withSubArena` does the same for a sub-arena; `allocateCell` bump-allocates;
`promote` copies a cell to the parent arena (saves it from the reset);
`arena_mark`/`arena_release` save/restore the bump-pointer (intra-scope
reclamation). See it with `--emit core` (`withArena`, `allocateCell`, …) and
measure with `AXION_HEAP_STATS=1` (line `arena: N news, M resets, K cells`):
`arena_run.axi` (100 cells) → **100 cells, 1 reset**.

**Reset safety is free**: the static escape analysis (`AX0003`, `AX0005`) already
rejects, at compile time, returning/capturing a value that lives in an arena about
to be reclaimed (only `promote` saves it), so resetting at the end of the scope is
never use-after-reset.

**Still not reclaimed (conservative — safe):** **unrestricted** (`Many`) values
passed between functions — they can be aliased, so ownership isn't enough (they
need linear discipline or RC/GC); **closures** (they can be called). The
interpreter still doesn't run arenas (for them, native is the only runner).

Codegen refuses what doesn't fit with a clear error; for those programs, use the
interpreter (`axionc program.axi`, no `--backend`).

## Implementation notes

- `axionc/src/codegen.rs`: `JITModule` (cranelift-jit) + `FunctionBuilder`.
  Declares all native functions first (so recursion/mutual calls resolve), then
  defines the bodies; `Int` → `i64`; comparisons → `icmp`; `if` → two blocks + a
  join block with a parameter.
- The AST→Core lowering (`core.rs`) is in **ANF**: each compound subexpression is
  named by a `let`, arguments are atoms, and control (`if`/`case`) lives in an
  `Rhs` (a `let` can bind the result of a branch). Structural Drop is already an
  **explicit node** in the Core (`drop x`); arena reset and in-place remain implicit
  (computed by `check.rs`).
- The `--release` backend (LLVM, `axionc/src/llvm.rs`) lowers from the **same
  Core**, without duplicating the AST→IR lowering — it is what closes the `-O2`
  benchmark gap.

## Memory verification (sanitizers)

Axion's value proposition is memory-safe **without GC**, so the native runtime
runs under the LLVM sanitizers in CI (`scripts/sanitize.sh`, `sanitize` job), over
the `--release` LLVM IR + the C runtime:

- **Corruption (AddressSanitizer, all native fixtures):** zero use-after-free and
  zero double-free — the hard guarantee. There is also a `cargo` test
  (`native_runtime_is_leak_free_under_lsan`) that runs a subset under ASan+LSan.
- **Leaks (LeakSanitizer, proven subset):** `allocs == frees` on heap/arena/borrow
  memory (no IO).

### Deep-drop of nested objects

A flat `drop` only frees one block; an object that **owns** another (record inside
record, or sum-type payload) would leak the inner one. Deep-drop generates a
**recursive destructor** `axion_drop_<T>` per type with heap fields (Perceus
style): it frees the owned `data`-typed fields (via their destructor, or `free` if
they are leaves) and then the block itself; sum types dispatch by tag. It works for
**recursive** types (lists/trees) — the destructor recurses at runtime. It is
lowered as normal Core functions (a single new op, `LoadRaw`), so both backends get
it almost for free. Soundness rests on linearity: an embedded field is **moved**
(owned) → freed once by the parent, and the escape analysis already excludes it
from the local drop. `Term::Drop` carries the type name; the backend chooses
destructor vs. flat `free` via `needs_deep_drop`.

### Known conservative leaks (safe, outside the leak gate)

Two categories leak **by conservative choice** — they are not corruption (ASan
passes), and reclaiming them would be unsafe or would require a design decision:

1. **Closures returned by a function:** the return may be a fresh closure
   (`\k -> …`) **or** a borrowed closure parameter (`pick b f g = if b then f else
   g`). Treating the result as owned by the caller would double-free in the second
   case. Reclaiming requires an escape analysis over the closure (like the borrowed
   arguments one, `BorrowArgs`).

2. **`Integer` (bignum) fields of `data`/record types:** `con_drop_slots` excludes
   `Integer` (it includes `String` and nested `data`), so a type's destructor does
   **not** free a boxed `Integer` field. If a container is dropped without that field
   being extracted, the bignum leaks, and `AX0911` does not report it. This is a
   deliberate conservative choice: reclaiming it would double-free the field in the
   common *extract-and-escape* shape (`getV r = rv r`; `map getV`) — the
   partial-consumer-over-a-heap-element class. The sound fix is a per-field move-out
   (which would also let `String` fields be consumed-and-returned, a limitation they
   share today); that is the interprocedural partial-consumer work. Adding `Integer`
   to the slots instead turns the extract-and-escape shape into a sound AX0910
   *rejection* — consistent with `String`, but an expressiveness regression (not shipped).

Minor (rare): a heap object bound to the result of an `if`/`case` (rather than a
direct `Make*`/call) gets a flat `free` — if nested, it leaks the inner one; and
**tuples** that own heap don't have a destructor yet (deep-drop covers `data`
types).

### Known conservative rejection: generic partial consumers over heap elements (`AX0912`)

The predicate-filtered partial consumers — `filter`, `takeWhile`, `dropWhile`,
`span`, `partition` — keep *some* input elements into a fresh output and discard the
rest. Over a **heap** element type (`List Integer`, `List String`, `List Box`) a
kept element must be a genuine move (not an alias), or the input's and the output's
deep-drops both free it (a native double-free). This is reached soundly whenever the
predicate is **statically known** — a named function or a literal lambda
(`filter gt2 xs`, `filter (\n -> n > 2) xs`): default-on higher-order
*specialization* rewrites the call to a `%1`-consuming clone (`filter$$gt2`), so the
kept element moves and the discarded one is freed (`reclaim_cond_escape`). The
element-aliasing — and thus `AX0912` — simply vanishes. The structural borrowers
(`take`/`drop`/`head`/`last`) reach the same place the other way: a `%1` list
parameter in the prelude.

The same holds when the predicate reaches `filter` through a **closure parameter** of your
own function, as long as every call of that function passes a known closure:

```axion
keepWith :: (Integer -> Bool) -> List Integer -> Integer
keepWith p xs = foldr addI 0 (filter p xs)

both :: List Integer -> List Integer -> Integer -> Integer
both ys zs k = keepWith gt2 ys + keepWith (\n -> n > k) zs
```

Specialization clones `keepWith` once per closure it is called with (`keepWith$$gt2`), so
the `filter` inside each clone sees a known predicate. This covers named functions,
lambdas (capturing ones too, including captures of `let`/`do` locals), a lambda bound by
`let p = \x -> …` and then passed by name, and functions taking several closures
(`keepBoth p q xs`, specialized one closure at a time). The generic `keepWith` is dropped
once every call has been specialized (`tests/fixtures/hof_closure_param.axi`).

What remains rejected is a predicate that is **not known at any call site**: one pulled
out of a data structure, a function stored and passed around as a value, a `let`-bound
lambda whose captured variable is re-bound before the call, or a lambda that calls a
`where`/`let` local function (it compiles as an ordinary closure, which `map` and the like
accept, but is not specialized into `filter`). There specialization cannot
fire, so the generic `filter` stays an alias-borrower. Marking its list parameter `%1`
is not enough on its own: the element `y` is handed to the predicate as `p y` through
the generic closure call (`callclo`), whose calling convention **moves** its
argument — so after `p y` the element can no longer be safely kept or freed. Closing
this needs a *generic* closure-call **borrow** convention for the retained element
(sound because a `… -> Bool` predicate's result cannot carry the element out) — the
closure-argument-linearity arc, verifier-backed (`AX0910`/`AX0911` remain the net for
any misinference). It is **deferred**.

Workarounds, in order of preference: pass the predicate (or a function that takes it)
directly at the call; wrap the element in a named `data` record instead of a bare heap
element where the surrounding code allows it; or run the program on the
**interpreter** (`axionc <file>`), which reclaims via Rust `Drop` and has no aliasing
hazard.

Heap **tuple** elements (`List (String, Int)`) work like `data` elements when the
predicate's tuple type is concrete: a function or lambda that only *reads* a tuple's
components borrows it (`big (a, b) = b > 1`, `\t -> case t of (k, _) -> k == key`), so
`filter`/`any`/`takeWhile` keep or skip elements soundly. One that lets a heap component
escape (`fstS (a, _) = a`) still takes ownership. A *polymorphic* tuple reader
(`sndG :: (a, Int) -> Int`) keeps the older owning treatment, so it can be applied to a
given tuple only once; give it a concrete type to lift that.

Already **reclaimed** (they were leaks, now closed): **runtime C-strings** (`show`,
`showInt`, `strAppend`, …) — a heap `String` carries a nonzero size header at offset
−8 (`axion_alloc`) while a `.rodata` literal reads a zero header there (unaligned), so
`axion_str_drop` frees heap strings and skips literals uniformly; the Auto-Drop pass
reclaims `show`/`strcat` results like any other heap value (verified leak-free under
LSan: direct, unused, conditional-fresh-or-literal, and list-of-results-then-dropped —
the "String that marks heap vs. static" the old note called for is this header). Also:
nested objects (deep-drop); positional sum-type constructions (`is_heap_alloc` now
includes `MakeCon`); the closure passed to `withArena`; and the base of a by-copy
`update`.
