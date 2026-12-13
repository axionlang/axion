# Axion by Example

A guided tour of Axion, with **progressive disclosure** (§8): each step
introduces *one* new concept, with code that runs. Follow in order — you never
see `bound`/sessions before mastering the linear core.

Assumes the compiler is built (`cd axionc && cargo build`). We use the shortcut:

```sh
AX=axionc/target/debug/axionc          # from the repo root
```

`$AX prog.axi` runs in the interpreter; `$AX --check prog.axi` only checks;
`$AX --explain AXnnnn` explains an error code.

---

## L0 — the familiar core (strict Haskell)

Anyone who knows functional programming reads this on day 1. Not a single
linearity annotation.

### 1. Hello World — `putStrLn`, IO

```haskell
main :: IO ()
main = putStrLn "Hello, Axion!"
```
```sh
$AX examples/01_hello.axi          # → Hello, Axion!
```

### 2. Fibonacci — recursion, pattern matching, `where`

```haskell
fib :: Int -> Int
fib 0 = 0
fib 1 = 1
fib n = fib (n - 1) + fib (n - 2)          -- multi-clause
```
```sh
$AX examples/02_fib.axi            # → 832040   (fib 30)
```
`examples/02_fib.axi` also shows `fibFast` with an accumulator in `where` (the
functional "loop", O(n)).

Signatures are optional on top-level functions. A function without one is not
generalized: it gets the one type the program uses it at (`dup x = Cons x (Cons x Nil)`
used on `Int` is `Int -> List Int`), and compiles natively with that type. Write a
signature to make a function polymorphic. Likewise a binding with no parameters
(`let n = 5`) has one type, fixed by its uses: `n` used as an `Integer` is an
`Integer`, and using it as both an `Int` and an `Integer` is a type error.

### 3. FizzBuzz — guards, `mod`, ranges, composition, `mapM_`

```haskell
fizzbuzz :: Int -> String
fizzbuzz n
  | n `mod` 15 == 0 = "FizzBuzz"
  | n `mod` 3  == 0 = "Fizz"
  | n `mod` 5  == 0 = "Buzz"
  | otherwise       = show n

main :: IO ()
main = mapM_ (putStrLn . fizzbuzz) [1 .. 15]     -- range, compose (.), mapM_
```
```sh
$AX examples/03b_fizzbuzz.axi      # → 1  2  Fizz  4  Buzz  Fizz … FizzBuzz
```
Lists (`[1..15]`, `:`, `[a,b,c]`) and `List a` come from a built-in prelude — no
need to declare anything.

### 4. Parametric sum types — `Maybe`, `Either`, `case`

```haskell
data Maybe a = None | Some a

fromMaybe :: Int -> Maybe Int -> Int
fromMaybe d m = case m of
  None   -> d
  Some x -> x

main :: Int
main = fromMaybe 0 (Some 42) + fromMaybe 7 None       -- → 49
```
```sh
$AX axionc/tests/fixtures/parametric_data.axi        # → 49
```
Constructors generalize (`Some :: forall a. a -> Maybe a`). Runs on all three
executors: `$AX --backend cranelift …` (Cranelift), `$AX --release …` (LLVM).
A field can be a tuple, written in place: `data Entry = Entry (String, Int) Int`.

Patterns nest, natively too: `Just (Rect w h)`, `Cons a (Cons b _)`, `Just (0, y)`, `Just 0`.
Arms are tried top to bottom, so a specific arm can come before a general one for the same
constructor:

```haskell
classify :: List Int -> String
classify xs = case xs of
  Cons 0 (Cons 0 _) -> "two zeros"
  Cons 0 _          -> "zero first"
  Cons a Nil        -> "one " ++ showInt a
  ys                -> "other " ++ showInt (length ys)
```
```sh
$AX --release axionc/tests/fixtures/nested_patterns_native.axi
```

An or-pattern lets alternatives share one arm; each binds the same variables:

```haskell
size :: Shape -> Int
size s = case s of
  Circle n | Square n -> n
  Rect w h            -> w * h
  Dot                 -> 0

small :: Maybe Int -> String
small m = case m of
  Just (1 | 2 | 3) -> "small"
  _                -> "other"
```
```sh
$AX --release axionc/tests/fixtures/or_patterns.axi
```

---

### 4a. Building long text — `strJoin`, `strConcat`

A `String` is one flat block, so `a ++ b` copies both strings. A chain like
`piece ++ rest` that grows the result one step at a time copies the growing
text at every step: quadratic. Collect the pieces in a `List String` instead
(a list `++` copies only its left list's cells) and join them once:

```haskell
render :: List Item -> List String
render xs = case xs of
  Nil -> Nil
  Cons x rest -> ["<li>", name x, "</li>\n"] ++ render rest

page :: List Item -> String
page xs = strConcat (render xs)
```

`strJoin sep xs` puts `sep` between the pieces, `strConcat` is `strJoin ""`,
and `unwords`/`unlines` are built on it; all of them only read their list and
cost the length of the result.

The compiler warns about both growing shapes, `x ++ f rest` and
`f (acc ++ x)`, with `AX0921`.

```sh
$AX --release axionc/tests/fixtures/str_join.axi
```

---

### 4b. Floating point — `Float` and the `Num` class

```haskell
main :: Float
main = 3.0 * 2.0 + 1.5                                -- → 7.5
```
```sh
$AX axionc/tests/fixtures/num_float_plain.axi         # → 7.5
```
`Float` is `f64`. Arithmetic `+ - *` (built-in **`Num`**) and comparisons
`== < >` (built-in **`Ord`**) are overloaded over `Int` and `Float` — inference
resolves each use by the operand type, and a use over `Float` is rewritten to a
dotted internal operator (`+` → `+.`, `<` → `<.`) that the backends lower directly
(so there is still no type-directed codegen). A `Num a =>` / `Ord a =>` function
specializes per type, Rust-style:

```haskell
sq :: Num a => a -> a
sq x = x * x
main :: Float
main = sq 3.0 + sq 2.0                                -- → 13  (sq$Int / sq$Float)
```

`Num`/`Ord` do **not** coerce: `3 + 2.0` is a type error. Conversions bridge the
two worlds explicitly — `toFloat :: Int -> Float`, `truncate :: Float -> Int`:

```haskell
main :: Int
main = truncate (toFloat 7 /. 2.0)                    -- → 3  (3.5 truncated)
```

A prefix `-` negates any operand of any `Num` type — `-x`, `-(x + 1)`, `-f x` — at
the precedence of binary minus (`-x * y` is `-(x * y)`), and `-(0.0)` is `-0.0`;
`a - b` is still subtraction, so a negative argument is written `f (-x)`. A literal
is an `Int` (there are no overloaded literals), so a signature cannot promise more
than its body gives: `inc :: Num a => a -> a` with `inc x = x + 1` is AX0205
(`a` is `Int` there) — write `Int -> Int`.

Unary math builtins `sqrt`, `floor`, `abs` (`:: Float -> Float`) lower to native
Cranelift IEEE instructions / LLVM intrinsics (`sqrt 2.0` → `1.4142135623730951`
on all three — `--release` prints the shortest round-tripping decimal, not lossy
`%g`).

Division `/.` stays Float-only (`Int` has no `/`); the dotted forms `+. <. …`
remain valid (they are the internal rewrite targets). The class name `Ord` is
distinct from a user's `Eq` (whose methods are identifiers like `eq`), so there
is no collision — and the prelude's `Ord` (`maxOr`/`minOr`, via `le`) now works
on `Float` too. Under the uniform i64 native ABI the `f64` travels as its
bit-pattern; the operators bitcast `i64 ↔ f64` (`toFloat`/`truncate` are
`sitofp`/`fptosi`). All three executors agree bit-for-bit.

---

## L1 — linearity and GC-free memory (the differentiator)

Axion's core: every datum has an owner, and the compiler frees it at exact static
points. No GC, no manual `free`.

### 5. `%1`: consume once — `AX0001`

A linear resource `%1` can be **read** (borrowed) freely, but **consumed** (moving
ownership) only once. Consuming twice is an error:

```sh
$AX --check axionc/tests/fixtures/use_after_consume.axi   # → error[AX0001]
$AX --explain AX0001                                       # the rule and the fix
```
Reading before consuming is free; **using after moving** is `AX0004`.

### 6. *Must-use* vs Auto-Drop — `AX0002`

Types without `Drop` (`Ep`, `Token`, handles) are *must-use*: dropping them is
`AX0002`. *Droppable* types are managed by **Auto-Drop** — the compiler inserts
the `free` at the death point. See where:

```sh
$AX --emit drops axionc/tests/fixtures/heap_loop.axi   # the `free`s and their reasons
```

### 7. Linear buffer — `%1` in action (§4/§5)

`Buffer` is the **linear** byte array: allocate, operate in-place, and free
without leaks. It is **native** runtime (bulk operations live in the C/Rust
runtime, vectorizable), so it runs with `--backend cranelift` or `--release`:

```sh
$AX --backend cranelift axionc/tests/fixtures/buffer_sum.axi   # → 4950   (sum of bytes)
$AX --check examples/03_linear_buffer.axi                       # the §5 target (alloc+op+free)
```
With `AXION_HEAP_STATS=1 $AX --backend cranelift …` you see `allocs == frees`.

### 8. In-place update — Linear Elision (Listing 2.1)

When the base of a record update is linear and dies there, and every field the update replaces
is a scalar (`Int`, `Float`, `Bool`, `Char`), the compiler **mutates the block** instead of
allocating+copying. An update replacing a heap field (a String, a list, a record) builds a new
record and frees the old one with the field it replaced:

```sh
$AX --check examples/04_process_inplace.axi     # typecheck
$AX --emit inplace examples/04_process_inplace.axi   # the in-place updates
```

---

## L2 — regions and arenas (§3)

For data whose lifetime fits in a scope, an **arena** reclaims everything in a
single reset.

### 9. Arena escape — `AX0003`

A value allocated in a sub-arena cannot escape its scope (otherwise it would
outlive the reset). The compiler rejects it and says how to fix (`promote`):

```sh
$AX --check axionc/tests/fixtures/arena_escape.axi   # → error[AX0003] + help
$AX --explain AX0003
```
`arena_promote_ok.axi` shows the correct version (with `promote parent v`).

---

## L3 — concurrency: channels and session types (§6/§9)

Here Axion sets itself apart: communication **free of data races and deadlocks,
proven by types**. A channel moves ownership; `bound` confines endpoints to a tree.

### 10. A typed protocol — session types (§6)

```haskell
worker :: Ep (Send Int End) %1 -> IO ()      -- sends ONE Int and finishes
worker chan = do
  c2 <- send chan 42
  close c2
```
```sh
$AX --check axionc/tests/fixtures/session_ok.axi     # follows the protocol → accepted
```
Doing `recv` where the type says `Send` is `AX0300`; dropping without `close` is
`AX0301`.

### 11. Concurrency ACTUALLY RUNNING — `bound` + `spawn` (§9/§11)

`bound` opens a nursery; `spawn` forks a child linked by a channel. A concurrent
ping-pong that actually computes:

```sh
$AX axionc/tests/fixtures/session_run_pingpong.axi   # → 42   (parent sends 21, worker doubles)
```

### 11b. Structured fork-join — `parMap` (§9)

The hand-unrolled `spawn`/`send`/`recv`/`close` of an N-worker fork-join collapses
into one combinator. `parMap w xs` opens its own nursery, forks one worker per input
onto the M:N scheduler, and returns the replies as a `List` (in input order) —
identical parallelism to the unrolled form, far less boilerplate:

```haskell
worker :: Ep (Recv Int (Send Int End)) %1 -> IO ()
worker d = do { (n, d2) <- recv d ; d3 <- send d2 (fib n) ; close d3 }

main :: Int
main = sum (parMap worker (replicate 4 34))   -- 4 × fib 34 = 22811548
```

```sh
$AX axionc/tests/fixtures/session_run_parmap.axi   # → 300100 (= 4 × fib 25)
```

The N endpoints live inside the combinator's own nursery, so they never enter the
linear checker — no `bound` needed, and no need for a linear *collection* of
endpoints. Runs on all three executors; `bench/conc_parmap.axi` measures the same
speedup as the unrolled `bench/conc.axi` (the combinator is free).

Replies reclaim exactly, including **heap** payloads: a worker returning a
`List Int` gives a `List (List Int)` result whose inner lists are deep-dropped
(the drop is keyed at the concrete type from inference, reusing the
`axion_drop_List$T` mono-destructor — ASan/LSan-clean, see `session_run_parmap_heap.axi`).
One limit today: the worker must be a **named** top-level session function (an
inline lambda compiles under the interpreter but not natively — `Op::Unsupported`).

### 12. Choice and cancellation — `select`/`offer`/`Closed` (§7)

```sh
$AX axionc/tests/fixtures/session_run_offer.axi      # → 7   (select Live → Live branch)
$AX axionc/tests/fixtures/session_run_cancel.axi     # → 5   (cancel → the peer receives Closed)
```
`Closed` is a normal branch of the protocol — cancellation of a panicking peer is
always handleable (T5, §7).

### 12a. Servers that loop — recursive protocols, several endpoints

A protocol can repeat: `Rec` marks where it starts again and `Loop` jumps back. The
server below offers `More` (one request: receive a number, answer it, start over) or
`Closed` (stop); the client is the mirror image, written with `Select`. A task may hold
**several endpoints** — `drive` talks to the server it spawned on `c` and reports its
total to `main` on `back` — and the recursive call carries each one at its own state:

```haskell
server :: Ep (Rec (Offer (More (Recv Int (Send Int Loop))) (Closed End))) %1 -> IO ()
server d = case offer d of
  More d2 -> do
    (n, d3) <- recv d2
    d4 <- send d3 (n + 1)
    server d4
  Closed d2 -> close d2

drive :: Ep (Rec (Select (More (Send Int (Recv Int Loop))) (Closed End))) %1 -> Int -> Int -> Ep (Send Int End) %1 -> IO ()
drive c m acc back =
  if m == 0
  then do
    c2 <- select Closed c
    close c2
    b2 <- send back acc
    close b2
  else do
    c2 <- select More c
    c3 <- send c2 m
    (r, c4) <- recv c3
    drive c4 (m - 1) (acc + r) back
```
```sh
$AX axionc/tests/fixtures/session_run_twoep_loop.axi   # → 1003000 (2 clients × 1000 rounds)
```

Both branches of the `if` follow the protocol to its end — and the checker verifies
**each branch** separately: a branch that sends where the protocol receives (`AX0300`),
leaves an endpoint open (`AX0301`) or loops back at the wrong state (`AX0300`) is
refused, as §13 shows. Each step consumes the endpoint it is given and returns the one
for the rest of the protocol; that one may keep the name (`c <- send c m`, as in
`session_run_name_reuse.axi`) or take a new one (`c2`, `c3`, …). Using an endpoint again
after a step consumed it is refused (`AX0300`).

### 12b. Many workers — fan-out and fan-in

A task can wait on many children: `main` below spawns 64 workers, sends each a number
and collects 64 answers, in any order it likes. The code the compiler generates for a
task grows linearly with the number of places it waits, so hundreds of workers are fine
(320 compile to 18 000 lines of LLVM IR in under a second and a half).

```haskell
worker :: Ep (Recv Int (Send Int End)) %1 -> IO ()
worker d = do
  (n, d2) <- recv d
  d3 <- send d2 (fib n)
  close d3
```
```sh
$AX axionc/tests/fixtures/session_run_fanin64.axi   # → 3520 (64 × fib 10)
```

### 12c. On many cores — threads, sockets, and how many workers

Natively (`--backend cranelift` or `--release`) the tasks of a `bound` run on a pool of
worker threads: up to 8, or `AXION_SESS_THREADS`. Each worker has its own run queue; a
task woken by a message runs next on the thread that sent it (a client and its server
stay together), and idle workers steal from busy ones. Socket servers use the same pool:
`netRecv`/`netAccept` that would block park the task, and a worker with nothing else to
do waits for the socket to be ready.

```sh
$AX --release examples/echoserver.axi &            # a concurrent echo server on :8080
AXION_SESS_THREADS=2 $AX --release examples/echoserver.axi   # the same, on 2 workers
scripts/net-load.sh                                # requests/s, latency, CPU per request
scripts/session-scaling.sh                         # channel and compute benchmarks by thread count
```

How many workers? **Computation** scales with them (4 workers computing `fib` are 3.7×
one). **Message-heavy and socket work** needs fewer: on a 4-core machine an echo server
serves the most requests per CPU second at 2 workers (one worker costs what a C epoll
server does, 2.5 µs per request; 8 cost 6.7 µs) — measure with `scripts/net-load.sh` and
set `AXION_SESS_THREADS`. A server's memory stays flat however many connections it has
served: a finished task's state is freed at once.

### 13. The guarantees, enforced

The compiler rejects dangerous topologies *before* running:

```sh
$AX --check axionc/tests/fixtures/bound_escape.axi     # AX0302: endpoint escapes the nursery
$AX --check axionc/tests/fixtures/session_spawn_capture.axi  # AX0305: spawn would capture a cycle
$AX --check axionc/tests/fixtures/exhaustive_missing.axi  # AX0202: `case` misses a constructor
$AX --explain AX0302     # why: the topology must be a tree
```
Session protocols are checked in **every branch** of an `if` or a `case` in a task's
body, as the loops of §12a need:

```sh
$AX --check axionc/tests/fixtures/session_branch_errors.axi   # three mistakes, one per branch:
#   AX0300 a send where the protocol receives · AX0301 an endpoint left open
#   AX0300 a loop back before the reply arrived
$AX axionc/tests/fixtures/session_branch_ok.axi               # the same shapes done right → ok
```

Pattern matching is checked for **exhaustiveness** (`AX0202`: a `case` must cover
every constructor, or carry a `_`) — so adding a constructor to a `data` surfaces
every `case` that forgot it — and for **redundancy** (`AX0203`, a warning: an arm
after a catch-all is unreachable).

---

## L4 — general-purpose: typeclasses, HOF, IO (all native)

Axion grows toward a Rust/Haskell. These pieces compile **all the way to native**
(`--release`), not just in the interpreter.

### 14. Higher-order + IO — `map`/`filter`/`foldr`, `mapM_`, `compose`

```haskell
main :: IO ()
main = mapM_ (putStrLn . fizzbuzz) [1 .. 15]     -- partial compose, putStrLn as a value
```
```sh
$AX --release examples/03b_fizzbuzz.axi     # the full FizzBuzz, in machine code
```
Top-level functions as values (`mapM_ greet xs`), partial application
(`compose f g`) and the prelude HOFs compile via **eta-expansion + closures**.

### 15. Typeclasses — `class`/`instance`, `Eq a =>`, zero-cost

```haskell
class Eq a where
  eq :: a -> a -> Bool

instance Eq Int where
  eq x y = x == y

count :: Eq a => a -> List a -> Int              -- constrained polymorphism
count x xs = case xs of
  Nil       -> 0
  Cons y ys -> if eq x y then 1 + count x ys else count x ys

main :: Int
main = count 7 [7, 1, 7, 7]                       -- → 3
```
```sh
$AX --release examples/06_typeclasses.axi         # → 6
```
**Monomorphization** specializes `count` per type (`count$Int`) and resolves `eq`
to the instance (`eq$Int`), which LLVM inlines — **zero-cost abstraction, à la
Rust** (measured: the `dispatch` benchmark ≈ C/Rust, [`docs/benchmarks.md`](benchmarks.md)).
Coherence is checked statically: missing instance, extra method, use without an
instance → `AX0400`–`AX0405` — also a call to a constrained function (`elemBy`, `sort`) at a
type without the instance. Functions with several constraints (`(Eq a, Show a) => …`) are
specialized the same way, per call. Tuples have `Eq`, `Ord` and `Show` whenever their
components do: `(1, "a") < (1, "b")` compares component by component, and `sort`/`nub`/`elemBy`
work over lists of pairs. An `instance Ord T where le a b = …` is all an ordering needs:
`<`, `<=`, `>`, `>=`, `compare` (whose `Ordering` result itself compares), `max`, `min`, `sort`
and the keys of a `Map` all follow it; `instance Integral T` likewise gives `T` its `div`/`mod`.

### 16. `deriving (Eq, Ord, Show, Copy)` — instances for free

```haskell
data Color = Red | Green | Blue
  deriving (Eq, Ord, Show)

main :: IO ()
main = putStrLn (show Green)                       -- → Green
```
```sh
$AX axionc/tests/fixtures/derive_show_enum.axi     # → Green
```
The `deriving` clause synthesizes **structural** instances (as Axion source that
is parsed like any other, so it goes through the same monomorphization and
compiles to native): `Eq` compares constructor-then-fields; `Ord` orders by
constructor declaration order, then lexicographically by field; `Show` renders
the constructor name and each field (`show (Rect 2 3)` → `"Rect 2 3"`). `Show` is
a real class now (`show :: Show a => a -> String`) with base instances for
`Int`/`Float`/`Bool`; native string building uses `strAppend`. A hand-written
`instance` always wins over a derived one.

**Parametric types** derive too — `deriving` on `data Maybe a` generates the
constrained instance `instance Eq a => Eq (Maybe a)`, and a use at a concrete
element specializes the impl (`show$Maybe$Color`, with the inner `show` resolving
to `show$Color`) so it compiles natively, nesting included:

```haskell
data Color = Red | Green | Blue deriving (Eq, Ord, Show)
data Maybe a = None | Some a    deriving (Eq, Ord, Show)
main :: IO ()
main = putStrLn (show (Some Green))                -- → Some Green
```
Native specialization currently covers a **single** type parameter (`Maybe`,
`List`, …); multi-parameter types (`Either a b`) derive and run in the
interpreter, but do not yet compile natively.

**`deriving (Copy)`** gives `copy :: a -> a`: a value equal to its argument that
shares nothing with it, the argument only read. It is the copy the ownership
rules ask for when a value is taken out of a structure that keeps it — a record
picked out of a list — written field by field by the compiler instead of by hand
(nothing is ever shared implicitly). `Int`, `Float`, `Bool`, `String`, lists and
`Maybe` of copyable values have it built in; a type derives it when every field
has it (a function field has none).

```haskell
data Mon = Mon { mid :: Int, name :: String, tags :: List Int }
  deriving (Copy)

findMon :: Int -> List Mon -> Mon -> Mon
findMon m ms d = case ms of
  Nil -> d
  Cons x rest -> if mid x == m then copy x else findMon m rest d
```
```sh
$AX axionc/tests/fixtures/derive_copy.axi
```

### 17. `Map` and `Set` — ordered collections

```haskell
count :: List String %1 -> Map String Int %1 -> Map String Int
count ws m = case ws of
  Nil -> m
  Cons w rest -> case mapLookup w m of
    Nothing -> count rest (mapInsert w 1 m)
    Just n -> count rest (mapInsert w (n + 1) m)

main :: IO ()
main = do
  let m = count ["to", "be", "or", "not", "to", "be"] mapEmpty
  putStrLn (show (mapLookup "to" m))                 -- → Just 2
  putStrLn (show (setToList (setFromList [3, 1, 3]))) -- → [1, 3]
```
```sh
$AX --release axionc/tests/fixtures/map_set.axi
```
The prelude's `Map k v` is a balanced search tree ordered by the key's `Ord` instance:
`mapInsert`, `mapLookup`, `mapMember` and `mapDelete` take O(log n), and `mapSize`,
`mapToList`, `mapKeys`, `mapElems` and `mapFromList` convert to and from lists (in key order).
Updates consume the map (`%1`) and return the new one. Lookups borrow it: `mapLookup` returns a
*copy* of the value, so the map stays usable after any number of lookups. `Set a`
(`setInsert`, `setMember`, `setDelete`, `setSize`, `setToList`, `setFromList`) is a map whose
values are unused. Both compile natively at any key and value types (`Map String String`,
`Map Int (List Int)`, …).

The same rule holds for your own generic functions: one that returns a piece of a container it
only borrows (`lookup :: Eq k => k -> List (k, v) -> Maybe v`, `firstOf :: List a -> Maybe a`)
is compiled once per heap type it is used at, and that copy hands back a copy of the piece. A
function returning pieces of two type variables at once (`List a -> List b -> Maybe (a, b)`)
is not cloned per type, and the native build refuses it at heap types (`AX0912`); mark its
parameters `%1` to consume the containers instead.

### 18. Effects in any function — `do`, `x <- e`, `()`

```haskell
foreign "libc.so.6" srand :: U32 -> ()
foreign "libc.so.6" rand :: I32

draw :: Int -> Int
draw s = do
  srand s              -- an effect whose result is not needed: a line of its own
  r <- rand            -- one that is: `x <- e`
  ePutStrLn "drew"
  r                    -- the last line is the value

seedIf :: Int -> Int -> ()
seedIf on s = if on == 1 then srand s else ()      -- `()`: nothing happens on this branch

pick :: Int -> Int
pick r = do
  if r < 0 then do
    srand 1
    rand
  else do              -- `else` lined up under the `if`
    srand 2
    rand
```
```sh
$AX --release axionc/tests/fixtures/do_effects.axi
```
Axión has no `IO a` to thread through a program: an effect is the value it produces, and effects
run in the order the program is written (arguments left to right, then the call; a `let` before
its body; a `do` line by line), on every executor; [`spec.md` §8](spec.md#r21) states the rules.
A `do` block is that order spelled out, in any function and at any type. A `where` value is
evaluated at its first use and kept; one with an effect may not be used where that first use
depends on the path (`AX0706`), so use a `let` or `x <- …` for an effect that should happen once,
at a chosen point. A `let` whose name is never used and only orders an effect
(`let u = srand s in rand`) works the same, but `axionc --check` suggests the `do` form
(`AX0922`, a hint).

To see which functions have effects, and why, ask the compiler:
```sh
$AX --emit effects axionc/tests/fixtures/do_effects.axi
```
Each function is `pure` or `effect`, with the chain of calls down to the C function or built-in
that has the effect and where the first call is (`pick  effect  say -> ePutStrLn (built-in) at
…/do_effects.axi:12:3`). In the editor, hovering a function name says the same.

To make purity a promise the compiler keeps, declare it, like `TOTAL`:
```haskell
{-# PURE area twice #-}      -- or {-# PURE module #-} for every function of the file

area :: Int -> Int -> Int
area w h = abs (w * h)       -- `abs` imported as `foreign pure`

twice :: (Int -> Int) -> Int -> Int
twice f x = f (f x)          -- what `f` does is the caller's business
```
A function declared pure that reaches an effect, a read of the world (`getEnv`, `readFile`,
`getArgs`, `randHex`), a channel or task, or a `Buffer` written in place is refused with the path
to it (`AX0704: chatty is declared pure but has an effect: chatty -> say -> ePutStrLn`). A
function passed in is not checked inside the pure one: the caller mentions it, so a caller passing
an effectful function has the effect, and is refused if it is declared pure. A class method
reaches what any of its instances reaches. An imported file's pragmas are checked when that file
is compiled (`axionc --check Core.axi`), not by its importers.

---

## Where to go next

- **Networking**: [`docs/networking.md`](networking.md) — TCP sockets via FFI.
- **Arrays**: [`docs/array.md`](array.md) — packed mutable arrays with linear ownership.
- **Stream fusion**: [`docs/fusion.md`](fusion.md) — automatic list elimination.
- How the compiler works: [`docs/backend.md`](backend.md).
- The session calculus formalized: [`docs/phase-3-calculus.md`](phase-3-calculus.md).
- All error codes: [`docs/error-codes.md`](error-codes.md) (or `$AX --explain AXnnnn`).
