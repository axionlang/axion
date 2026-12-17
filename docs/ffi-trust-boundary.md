# The FFI trust boundary

Axión's memory-safety guarantee (`metatheory/GUARANTEE.md`) is **machine-checked up to the FFI
boundary and does not cross it.** This document states, precisely, where that boundary is, what is
still guaranteed on the Axión side of it, and what becomes the programmer's responsibility once a
value is handed to C. It is the detailed treatment behind GUARANTEE.md §5's FFI bullet.

The short version: a `foreign` call is an **unsafe island**. The verifier, the linearity checker,
and the Lean model all stop at `Op::Ffi`. Everything *up to* the call is checked as usual;
everything the C side then does — and every raw pointer that escapes into it — is trusted.

---

## 1. Where the boundary is

A `foreign` import lowers to `Op::Ffi` (`core.rs`). At that node:

- **The drop-balance verifier** (`verify.rs`, AX0910/AX0911) treats the call's arguments per their
  declared ownership (below) and treats the **result as an opaque scalar** — an `Int`/`Ptr`/`Float`,
  never an auto-dropped owned heap value — except a `String` result, which is a fresh copy (next
  item). It does not model anything the C function does.
- **The linearity checker** (`check.rs`) sees the FFI's arguments through the same ownership
  declaration; it cannot see into C.
- **The Lean faithfulness bridge** (`metatheory/model-trace.sh`) classifies any function containing
  an `Op::Ffi` as **out-of-fragment** (`model_trace.rs` returns `Err("ffi")`), so the machine-checked
  `acceptsL = verdict` agreement is simply **not asserted** across the boundary — it is not claimed
  and not relied upon.
- **`load_libs`** (`ffi.rs`) `dlopen`s whatever `.so` paths the program names. Loading and calling
  arbitrary native code is outside the TCB discussion entirely.

So the guarantee's theorem (GUARANTEE.md §1) holds for the compiled Axión code; the behavior of the
C callee, and of any pointer Axión passes it, is assumed-correct, not proven.

---

## 2. What IS still guaranteed, up to the boundary

Crossing to C does **not** weaken the Axión side. For code that only *prepares* FFI arguments and
*reads back* results, the full guarantee still applies, and several FFI-specific checks were added
so the boundary is honest rather than silently lossy:

- **Buffers are reclaimed and bounds-checked.** A `Buffer` (`newBuffer`) is a linear heap resource
  freed by `DropWay::Buf` → `axion_buf_free` at its death point (LSan-proven leak-free); every
  `peek*`/`poke*` is bounds-checked against the buffer's stored length, so **Axión-side** access
  cannot run off the end.
- **Ownership transfer is explicit and verifier-enforced.** `foreign f :: Own T -> …` marks an
  argument whose ownership passes to C: it is **consumed** (`delta.rs` moves it; `check.rs` records
  `Mult::One`), so reusing it after the call is a use-after-move (AX0910) and Axión never also frees
  it. Unmarked / `Borrow T` arguments stay owned by Axión and are freed exactly once. The default is
  borrow.
- **Handles are type-distinct.** `Ptr a` is a type-safe opaque handle: `Ptr Window ≠ Ptr Renderer ≠
  Int`, so mixing handle kinds (or an `Int`) is a compile error (AX0200), not a silent raw-integer
  confusion. It flows as a raw `i64` and is never reclaimed.
- **The float ABI is correct.** A `Float` argument/result crosses as a `double` in an FP register
  (the backends bitcast at the boundary), matching the C ABI — not the integer-register path that
  silently returned wrong values before.
- **C integer widths and `void` are part of the signature.** `I32` (C `int`), `U32`, `I16`, `U16`,
  `I8`, `U8` type-check as `Int`; an argument is truncated to its width (and sign- or zero-extended
  in the register, as the C ABI expects), and a result is sign- or zero-extended back to 64 bits. A
  C function returning `int` leaves the upper half of the register undefined, so declaring it
  `-> Int` reads garbage for every negative result: `creat` failing returns 4294967295, not -1.
  A `()` result is a C `void`: it has no value, so using it as a number is a type error (AX0200)
  rather than arithmetic on whatever the register held (axmpv's audio stopped after every seek
  because a `void` "result" was added into a success flag). One C symbol may be imported at two C
  types (`write` taking a `String` and taking an address); each call uses its own signature.
- **A C function of no arguments is called at each mention.** `foreign "libc.so.6" rand :: I32`
  imports `int rand(void)`: every `rand` in the program is a call, like a mention of an effectful
  top-level value, and `let r = rand` keeps one result (`--emit ffi` lists each mention as a call).
  Write `if on == 1 then srand s else ()` for an effect on one branch only.
- **A C function may fill a struct as its result.** An import whose result type is a `foreign
  struct` (`foreign "libaxrwl_core.so" nextEvent = "axrwl_next_event" :: Int -> Event`) is
  called with the address of a zeroed struct of that type as an extra FIRST argument
  (`int64_t axrwl_next_event(struct Event *out, int64_t mon)`); C fills it, its own result is
  ignored, and the call's value is the struct, read by field name (`kind ev`). The compiler sizes
  the struct, hands C a pointer checked against that size (`bufPtrN`) and keeps the struct alive
  past the call, so neither hazard of a hand-written `bufPtr` below applies. C must write within
  the struct; what it writes is trusted as any FFI result is. Native only (a pointer call), so
  the interpreter refuses it. (Tested by `ffi_struct_return.axi`.)
- **A C function may return a string.** An import whose result type is `String`
  (`foreign "libc.so.6" getenvC = "getenv" :: String -> String`) takes C's `const char*` and
  copies it into a fresh Axión `String` at once (`axion_str_from_cstr`; NULL gives `""`); that
  copy is owned and freed like any other `String`, and C keeps its own buffer, which only has to
  stay valid until the call returns (a static string, one inside the argument — `strchr` —, or a
  buffer C reuses on the next call). A C function returning memory the CALLER must free (`strdup`)
  leaks it: import that as `Ptr` and free it yourself. Before, a `String` result was used as an
  Axión string directly — it has none of the header Axión's strings carry, so freeing it
  crashed. Native only, so the interpreter refuses it. (Tested by `ffi_string_result.axi`.)
- **The interpreter refuses what it cannot run faithfully.** `Foreign::interp_safe` restricts the
  interpreter to all-scalar (`Int`/`Bool`) signatures of arity ≤ 3; a float/pointer/high-arity FFI
  call is refused with an explicit *native-only* error rather than run as a diverging approximation.
  So the three backends never silently disagree on an FFI program.

---

## 3. What is NOT guaranteed, past the boundary

These are the **escape hatches**. Each is sound Axión code that the compiler accepts, but whose
*misuse* is undefined behavior the compiler cannot catch — because the unsafety lives in C, or in a
raw pointer the verifier can no longer track.

- **`bufPtr :: Buffer a -> Int`** and **`bufPtrN :: Buffer a -> Int -> Int`** return the raw data
  address of a buffer for passing to C. Two independent hazards:
  - **Size.** C reads/writes through the pointer however it likes; nothing checks the buffer is big
    enough. `bufPtrN buf minBytes` aborts if the buffer holds fewer than `minBytes` — but the floor
    is **caller-asserted** (you write `128`), so a wrong floor is still wrong. Prefer `bufPtrN` over
    `bufPtr` at every C call, stating the struct size C expects.
  - **Lifetime.** `bufPtr`/`bufPtrN` yield an opaque `Int`; the verifier **cannot tell it aliases
    the buffer**, so if the buffer has no Axión use *after* the FFI call, Auto-Drop may free it
    *before* C reads through the pointer — a use-after-free the verifier cannot see (it is across the
    boundary). **Rule: a buffer passed to C by pointer must have a use after that call** (e.g. a
    `peek` read back), which anchors the drop past the call. (This bit the aximv zoom path: the rect
    buffer was freed before `SDL_RenderCopy` read it → a black frame.)
- **`peekAddrU8/U16/U32/I32/U64 :: Int -> Int -> Int`** (address, byte offset) and
  **`pokeAddrU8/U16/U32/U64 :: Int -> Int -> Int -> Int`** (address, offset, value) read and write
  C memory at an address C handed back — a struct field (`peekAddrU64 frame 304`), an array
  element. Little-endian, any alignment, `I32` sign-extended, a narrow write truncated. Nothing
  checks the address: a wrong offset, a freed object or a too-short object is UB. They are
  effects (never dropped or moved across another call), native-only (the interpreter's buffers
  have no C address, so it refuses them), and `--emit ffi` lists every use. A read through the
  address of a `Buffer` does not count as a use of the buffer: when C writes into one, read the
  result with `peek` on the buffer itself, which is what keeps it alive across the call.
- **`intToPtr :: Int -> Ptr a`** / **`ptrToInt :: Ptr a -> Int`** / **`nullPtr :: Ptr a`** are the
  `Ptr` escape hatches. `intToPtr` fabricates a handle from an arbitrary integer; passing a bogus or
  dangling `Ptr` to C is UB. The type system guarantees only that you do not *mix kinds* — not that a
  handle is live or valid.
- **`Own T` is a caller-asserted contract.** The compiler enforces that *Axión* will not also free an
  `Own` argument; it **trusts your claim** that C takes ownership (and will free it, with the matching
  allocator). A wrong `Own`/`Borrow` annotation produces a leak (if neither side frees) or a
  double-free/bad-free (if both do, or C frees with the wrong allocator) — neither is caught.
- **Returned handles are checked only if you declare them as handles.** A creating FFI whose result
  is `Handle T` gives a linear, must-use value: `check.rs` requires it to be consumed (passed to an
  `Own (Handle T)` destroyer, or moved on as a `%1` argument) **exactly once on every path**, whether
  it is a `%1` parameter or `let`-bound from the creating call — forgetting it is AX0002, destroying it
  twice AX0001, using it after destroy AX0004. (Before 2026-11-12 a handle consumed on only one branch,
  and any `let`-bound handle, slipped through; both are now rejected.) A pointer C returns as `Int` or
  `Ptr a` still has **no lifecycle tracking** at all. What is never checked: that C's destroyer really
  frees it, or that the handle is valid — a NULL from a failing creator is still a handle, so test it
  with `handleAddr h == 0` (a borrow) and still pass it to its destroyer on that path when the
  destroyer accepts NULL (`SDL_FreeSurface`, `IMG_FreeAnimation`), otherwise end the path in a way
  that consumes it.
- **The C callee itself** — whatever `dlopen`/`dlsym` resolves — is entirely trusted. A bug in the
  foreign library is a bug in the program.

---

## 4. Writing FFI safely — the contract

When you cross the boundary, *you* are discharging the proof obligations the verifier normally
discharges. The checklist:

1. **Size every buffer at the call site** with `bufPtrN buf n`, where `n` is the number of bytes C
   reads or writes (the struct size). Never use bare `bufPtr` for a buffer C writes into.
2. **Keep the buffer live across the call.** Give it an Axión use (a `peek`) *after* the FFI call, so
   it is not freed while C still holds the pointer.
3. **Declare `Own` only when C truly takes ownership** and frees with a compatible allocator;
   otherwise leave the argument `Borrow` (the default) so Axión frees it once.
4. **Declare every C resource you must destroy as `Handle T`** (creator returns `Handle T`, destroyer
   takes `Own (Handle T)`, readers `Borrow (Handle T)`), so the compiler enforces one destroy per
   path. Interior pointers owned by another resource (a GIF frame's surface, owned by its
   `IMG_Animation`) stay plain `Int`s: their owner's handle is the one that must be tracked.
5. **Run FFI programs natively.** The interpreter refuses non-scalar FFI by design; `--backend
   cranelift` / `--release` are the faithful executors.
6. **Declare the C types.** `I32` for an `int` result (and `U32`, `U8`, … for the other widths),
   `()` for `void`, `Float` for `double`; `Int` only for 64-bit integers and pointers.
7. **Mark only side-effect-free imports `foreign pure`.** Every other import is an effect: an unused
   `where` binding that calls one (directly or through a wrapper) warns AX0920 because it would
   never run, and no optimization may drop, merge or reorder the call. `pure` lifts that, so it is
   for math like `sqrt`, never for anything that writes, allocates something you must free, or
   reads changing state.
8. **Write a sequence of C calls as a `do` block,** one call per line, `x <- e` for a result that
   is used: `closeDec d = do { avFrameFree (a + 96) ; avPacketFree (a + 24) ; … ; avFree d }`.
   Calls run in the order written on every executor. Chains of `let`s whose names are never used
   (`let f1 = avFrameFree … in`) or results summed to force an order (`setSlot d 8 c + setSlot d
   40 i`) work too, but say the order less plainly (`--check` suggests the `do` form, AX0922).

To review the boundary, run `axionc --emit ffi file.axi`: every import with its C symbol, library,
per-argument `own`/`borrow` and effect status, then every place the file mentions one, with the
enclosing function and whether it is a full call, a partial application or passed as a value. The
list is stable text, so its diff is what changed at the trust boundary. Reads and writes of raw C
memory (`peekAddr*`/`pokeAddr*`) follow, one line per use. `axionc --emit effects file.axi` goes
the other way: each function of the file, `pure` or `effect`, with the chain of calls that reaches
an import not declared `foreign pure` or an effectful built-in (`seekAudio  effect  seekDec ->
avSeekFile (C) at Av.axi:328:3`); the editor shows the same on hover.

`examples/aximv.axi` is the worked example: a real SDL2 viewer that follows this contract (sized
`bufPtrN` at every call, a `peek` read-back that anchors each scratch buffer past its FFI call, and
`Borrow` arguments wherever SDL keeps nothing). Its window, renderer, textures, surfaces and GIF
animations are all `Handle`s, so a missing or doubled destroy on any path — the image change, the
config `!cmd` reload, quit, the NULL-load skip — is a compile error rather than a leak or double-free
at runtime. It remains a *demo of reach*: C itself, and the `Own`/`Borrow` annotations, are trusted.

### Building without FFI

`axionc --no-ffi file.axi`, or the line `{-# NO_FFI #-}` in the main file, refuses the whole
boundary in every file of the program (its imports included; the prelude's own runtime imports are
part of the trusted runtime, not of the program): each `foreign` import and `foreign struct`, each
read or write of C memory at an address (`peekAddr*`/`pokeAddr*`) and each `intToPtr` is AX0008.
It is Axión's `forbid(unsafe_code)`: a program that builds with it runs only code Axión checks,
the runtime aside. `--certified` says which kind of program it stamped: "no FFI", or how many uses
the guarantee stops at.

---

## 5. Relationship to the guarantee, and what would move the boundary

- This boundary is the FFI entry in GUARANTEE.md §5 ("escape hatches and characterized
  incompleteness"). It is an **honest limit of scope**, not a hole in the in-scope claim: the
  theorem never quantified over C behavior.
- The **trusted base** (GUARANTEE.md §4) separately includes the small, documented `unsafe` blocks in
  `axion-rt` (the runtime's own pointer/layout/FFI code), audited under ASan/LSan/TSan — distinct
  from *user* FFI, which is the subject of this document.
- **Pushing the boundary outward** (moving responsibility back to the compiler):
  - *Linear handles* — done: `Handle T` (see §3) makes leak / double-destroy / use-after-destroy of a
    declared handle compile errors on every path.
  - *A scoped pointer bracket* — `borrow buf as p in …` now keeps a buffer live for the whole block
    (aximv's rect uses it); the read-back-after-call rule remains for bare `bufPtrN` calls.
  - *Tracking FFI calls as an effect* — done at declaration level: imports are effects unless
    declared `foreign pure` (§4 item 6), and `--emit ffi` lists every site. Call sites are still
    unmarked in the code itself, and there is no effect type: a call-site keyword or an `IO`-style
    effect would make the boundary visible in the source, at a syntax cost not paid today.
