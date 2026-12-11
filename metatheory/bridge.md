# Faithfulness bridge — tying the Lean model to `verify.rs`

`AxionDrop.lean` / `AxionAlias.lean` / `AxionKey.lean` prove a hand-written *model* of the
drop-verifier sound. On their own they guarantee only that the **model** is sound — a beautiful
proof of a model that has drifted from the compiler proves little. The bridge closes that gap: for
each canonical memory-safety shape it checks that the **real verifier's verdict** on a real `.axi`
program equals the verdict the **corresponding Lean theorem proves**.

Two machine-checked halves, linked by a manifest:

- **Lean side** — `metatheory/check.sh` proves each theorem below (every verdict is a proof, not a
  claim), all depending on `[propext]` only, no `sorry`.
- **Code side** — `axionc/tests/bridge.rs` runs `axionc --emit verify` on the paired program and
  asserts the verifier's verdict (and, for rejects, the corruption *kind*) matches the theorem's.
  The `lean_theorem` field of each row is the explicit link.

The unsafe shapes are produced with the same default-off hooks Track 1 used to prove the verifier
is a sound net, so the verifier analyses exactly the Core the model's unsafe rules abstract:

- `AXION_NO_ALIAS_COPY=1` regenerates the conditional-param-return alias Core that R-1…R-5's copy
  removes → the verifier sees the `borrow`-into-a-reused-arg shape (`Cell.bref` in the model).
- `AXION_NAIVE_ELEM_KEY=1` regenerates the multi-param mis-key Core the `cond_elem_key` fix removed
  → the verifier sees the wrong-reclaimer shape (`Op.drop n key`, key ≠ type in the model).

## Correspondence table

| Abstract shape | Lean theorem (proved) | verdict | Real program (`+ hook`) | Verifier verdict |
|---|---|---|---|---|
| balanced linear program | *AxionDrop*: balanced program accepted | accept | `list_heap_reclaim.axi` | clean |
| cond. param-return, copy on (R-5) | `AxionAlias.v1_copy_fixed_accepted` | accept | `alias_return_net.axi` | clean |
| cond. container-return, copy on (R-5) | `AxionAlias.v1_copy_fixed_accepted` | accept | `container_copy_reclaim.axi` | clean |
| multi-param sum, correct key | `AxionKey.correct_key_accepted` | accept | `either_map_reclaim.axi` | clean |
| safe borrow then owner freed | `AxionAlias.safe_borrow_accepted` | accept | `dead_binding_reclaim.axi` | clean |
| cond. param-return alias, copy off (V-1) | `AxionAlias.v1_conditional_alias_return_rejected` | reject | `alias_return_net.axi` `+NO_ALIAS_COPY` | `DropOfAlias` |
| cond. container-return alias, copy off (V-1) | `AxionAlias.v1_conditional_alias_return_rejected` | reject | `container_copy_reclaim.axi` `+NO_ALIAS_COPY` | `DropOfAlias` |
| multi-param sum, wrong key (V-2) | `AxionKey.wrong_key_drop_rejected` | reject | `either_map_reclaim.axi` `+NAIVE_ELEM_KEY` | `WrongDropKey` |

Every row is asserted by `bridge.rs`; the accept/reject verdict *and* (for rejects) the corruption
kind must match. This is the machine-checked statement that the model tracks the code on these
shapes, not merely the prose correspondence tables in each file's header.

## Running

```sh
./metatheory/bridge.sh          # Lean proofs (check.sh) + verifier agreement (cargo test bridge)
```

## Whole-fragment bridge (`--emit model-trace`) — built

Beyond the 8 curated shapes, the heavier `--emit model-trace` widening is now **implemented and
gated** (`metatheory/model-trace.sh`, wired into `bridge.sh`). For every corpus fixture,
`axionc --emit model-trace` translates each function in the **AxionDrop owned-set fragment**
(`alloc`/`use`/`drop`/`moveOut`/branch) into an `AxionDrop.Expr` term — deriving each op's
move/borrow/produce classification from the single authority `delta::op_delta_effect`, the same one
`verify.rs` and Auto-Drop use — and emits

```lean
example : AxionDrop.acceptsL <T> = <verifier-verdict> := by rfl
```

These are appended to a copy of `AxionDrop.lean` and type-checked. `AxionDrop.acceptsL` is the
**executable** checker proven (`AxionDrop.chk_correct`) to decide the relational `accepts`, which
`AxionDrop.sound` proves memory-safe + leak-free. So each `by rfl` that holds is one function on
which the model's own judgment **equals** the real verifier's verdict — machine-checked on both
sides. `AxionDrop`'s `moveOut` (owned-set semantics, added for this) covers functions that return
or embed owned values; its `brn` compares **owned-sets** (matching `verify.rs`'s `merge_vals`), so
arms that move out different numbers of temporaries still balance (the
`build n = if _ then LNil else LCons n (build (n-1))` shape).

`AxionDrop` also models **borrowed params** (a fixed ambient set `B`: `use` admits a borrowed cell,
`alloc`/`drop`/`moveOut` do not; borrowed cells are the caller's, so they are not leaks) — so a
function that only *reads* a heap parameter it does not own is in-fragment. A borrowed param that
*escapes* (is returned/aliased — the AxionAlias borrow-return class) is still out of fragment.

A **non-extracting `case`** (arms with `Int`/wildcard patterns that bind no heap payload — pure
scalar/tag dispatch) is in-fragment too: it desugars to a right-nested two-armed `brn` (which
enforces the N-way `merge_vals`). A `Con`/`Var`/`Tuple` pattern binds vars that may be heap payloads
extracted from the scrutinee (an owned move OR a borrowed alias — AxionKey/AxionAlias territory) and
stays out of fragment.

Current coverage: **2655 of 3059 corpus functions in-fragment (86.8%), zero disagreements**
(`model-trace.sh` fails below a floor of 85%, so coverage cannot shrink unnoticed). The widenings,
each reusing the existing `alloc`/`use`/`drop`/`moveOut`/`brn` vocabulary (no new Lean):
1. heap-extracting `case` (owned + borrowed peel, `AxionExtract.lean`);
2. **capability/string rtcalls** — a `strcat`/`getEnv`/`readFile`/`exec`/… call has a clean
   heap-drop effect (`op_delta_effect`, the same authority `verify.rs` uses: borrow the String args,
   produce a fresh reclaimable heap String), so it translates like a `CallDirect`; only genuine
   **session/socket** rtcalls (`axion_sess_*`, `ax_net_*`, `axion_par_map` — channel/fd state, not
   heap ownership) stay out;
3. **closures** — `op_delta_effect` BORROWS the captures (→ `use`; the frame frees each at its real
   consumer) and produces the closure cell (→ `alloc`), which Auto-Drop then `drop`s (a local
   closure) or which is moved out (an escaping one) — both balance; a closure CALL moves its args;
4. **`let`-bound `if`/`case`** — each arm ends in one shared result cell (`alloc rid` in place of
   the escaping `alloc k; moveOut k`, or after the `moveOut` of an owned variable it hands on), the
   arms join at a `brn` whose continuation is the rest of the function (`AxionDrop.seq`); arms
   with a heap result on one path and a scalar on another stay out;
5. **functions without a signature** (lifted lambdas, generated workers): params are seeded exactly
   as `verify.rs` seeds them without a key — owned iff `%1` or freed in the body and not lent by the
   caller, otherwise untracked (owning and borrowing nothing);
6. **generic and tuple scrutinees** — a `case` on a param that owns nothing (`length`'s `List a`)
   binds interior aliases like a borrowed scrutinee; a borrowed tuple's fields are B cells (heap
   fields only when its key segments, every field when it does not), as `bind_pattern` does;
7. **fields of an owned record are its cells** (2026-12-11) — `let x = field f r` on a record this
   frame owns names the cell `r` holds at that slot (made the first time it is read): consuming or
   embedding `x` moves the cell out, and `r`'s deep drop (unless that slot is skipped), moving `r`
   whole, or reading `r` afterwards then meets a cell already gone — the model rejects it, as the
   verifier refuses a field consumed while its record is kept (DropOfAlias). A deep drop frees the
   cells read out of the cells it frees too (a field of a field). A cell that left with a record
   holding it (moved whole, returned) is alive there, so reading another record sharing it is not
   a use of a freed cell;
8. **by-copy record updates** (2026-12-11) — `x = b { f = v }` on an owned `b`: `x` is a fresh cell,
   each value's cell becomes `x`'s, and each heap field `x` shares with `b` is ONE cell both hold:
   the deep drop that does not skip it frees it, so freeing it from both, or from neither, is what
   the model rejects — the verifier's skip-destructor bookkeeping (`b#sharedI`), checked by the
   same `alloc`/`use`/`drop`/`moveOut`. An in-place update (2 functions in the corpus) and an
   update of a borrowed record stay out;
9. **a `let`-bound `case` on an owned record still used after it** keeps the cells its arms bound
   out of it as that record's (the same in every arm), so its later deep drop frees them.

The largest remaining exclusions (`--emit model-trace` lists each excluded function and why):
"raw/unsupported" (84, the hand-managed session/worker state machines — out regardless), `case` on
the result of a call that may alias an argument (74), field aliases (54) and borrowed-param escapes
(49) — the interior-alias slice, which needs the `AxionAlias` model given an executable checker —
and owned-tuple patterns (24), whose fields the tuple's deep drop frees.

## Scope & honesty

- **Conservative fragment, not mistranslation.** The translator (`axionc/src/model_trace.rs`) is
  conservative: any construct outside the `alloc`/`use`/`drop`/`moveOut` vocabulary — an
  interior-`Field` alias of a record this frame does not own, an array/arena/**session or socket**
  op, an in-place record update or one of a borrowed record, a non-owned
  heap-extracting `case` on a call result, an owned-tuple pattern, or a borrowed heap param that
  escapes — puts the function OUT of fragment (skipped and counted in the coverage report), never
  mistranslated. (Capability/string rtcalls AND closures ARE in-fragment — see above.) A shrinking in-model fraction is a visible finding. Interior aliases and reclaimer
  keys (the `AxionAlias`/`AxionKey` slices) are not yet given executable checkers, so functions
  using them are out of this fragment.
- **Leak rejection is not paired.** By design no natural `.axi` fires the AX0911 leak gate (leaks
  are safe false-negatives, reclaimed by Auto-Drop); the Lean `no_leak` theorems correspond to the
  gate itself, whose only firing is synthetic. There is thus no real leak-reject program to pair.
