#![allow(clippy::pedantic)]
//! Δ — the single linearity judgment over the ANF Core (§ docs/delta-design.md).
//!
//! Phase Δ-1: the checker runs on the annotated Core produced by `insert_drops`
//! and *reports only* — no behavioral change to lowering/codegen. It proves
//! statically, for every fixture: no double-free, no use-after-free, and no
//! silent leak (the resource discipline of the paper, ported to strict ANF).
//!
//! The judgment `Γ; Δ ⊢ t : Δ′`: Δ is the set of live *resources* (heap objects
//! the function owns: `%1` params and `let`-bound heap values), Γ the bound
//! names. A resource is consumed by a moving position (`Drop`, moved call
//! argument, embedding, `UpdateRecord` base, `axion_free`) — after which any
//! use is a type error (use-after-free). A `Drop` of a non-resource, a second
//! `Drop`, or a deep drop after a payload transfer are type errors (double-free).
//!
//! Generated, hand-managed functions:
//!  - `axion_drop_*` (recursive destructors) are verified with the same
//!    judgment: their `%1` parameter is a resource and `axion_free` moves.
//!  - `sess$*` state machines bypass the drop machinery entirely (scheduler
//!    nursery arena) — trusted by construction (§9.4 of the design doc).

use crate::ast::Span;
use crate::core::{Atom, BorrowArgs, CPat, CoreFn, Op, RecordInfo, Rhs, Term, NO_SPAN};
use crate::fxhash::{HashMap, HashSet};
#[derive(Debug)]
pub struct DeltaErr {
    pub func: String,
    pub msg: String,
    /// The source location of the violation, when the Core node carries one
    /// (Δ-5): `Some(span)` for drop-site and position-coherence violations —
    /// rendered `path:line:col` by the CLI; `None` for set-level disagreements
    /// that have no single site.
    pub span: Option<Span>,
}

/// A live resource: its drop key (`Some(k)` = deep-dropable via `axion_drop_k`,
/// `None` = flat free only), and — for a pattern-bound payload — the scrutinee
/// resource it belongs to.
#[derive(Clone, Debug)]
pub struct Res {
    pub key: Option<String>,
    pub parent: Option<String>,
    /// the constructor slot of the parent the payload came from (per-field
    /// ownership, F-1): lets the `(Drop·skip)` rule prove a remainder drop
    /// skips exactly the transferred slots. `None` = the shell itself.
    pub slot: Option<usize>,
}

/// Δ-3, move 1 (docs §6): the **single multiplicity authority**. Every op's
/// effect on its operands and on the env — consumed by the Δ judgment
/// (`Ck::op`), by the drop insertion (`op_produces_heap`, `scan_op_escapes`,
/// the read positions of `fv_op_in`) and by the annotated dump. Replaces the
/// per-position classifications re-derived in `core.rs`.
pub struct DeltaEffect<'a> {
    /// operands that MOVE: their value changes hands to the callee / into the
    /// produced object — the caller may not free it afterwards
    pub moves: Vec<&'a Atom>,
    /// operands that are only BORROWED (read): the caller retains ownership
    /// and must still free the value after the call
    pub borrows: Vec<&'a Atom>,
    /// `Op::Atom`'s operand: the value becomes ALIASED (shared) — it leaves Δ
    /// (the reclamation analysis treats it as escaped: never freed by us)
    pub alias: Option<&'a Atom>,
    /// the `CallClosure` callee: BORROWED (a call reads the closure cell, it does not
    /// consume it — the owner frees the cell once, after its last call), but it may be a
    /// function address (session/runtime entry) rather than a variable — the judgment
    /// reads it non-strictly
    pub nonstrict: Option<&'a Atom>,
    /// the op's owned-heap result: `Some` iff the binder owns a heap object
    /// (the Phase A′ annotation, or an always-heap op — `op_produces_heap`)
    pub produces: Option<Res>,
}

pub fn op_delta_effect<'a>(op: &'a Op, ba: &BorrowArgs) -> DeltaEffect<'a> {
    let mut e = DeltaEffect {
        moves: Vec::new(),
        borrows: Vec::new(),
        alias: None,
        nonstrict: None,
        produces: None,
    };
    match op {
        Op::Atom(a) => e.alias = Some(a),
        Op::Prim(_, a, b) | Op::PrimF(_, a, b) => {
            e.borrows.push(a);
            e.borrows.push(b);
        }
        Op::IntToFloat(a) | Op::FloatToInt(a) | Op::FloatUnary(_, a) => e.borrows.push(a),
        // SIMD operations read plain values (vectors and lanes); nothing is heap.
        Op::Vec(_, _, xs) => e.borrows.extend(xs.iter()),
        Op::CallDirect(g, args, ty) => {
            // borrowed positions (pure-borrow callee args) keep the caller's
            // ownership; everything else moves into the callee. A generated
            // `axion_copy_T` deep-copier (R-5) BORROWS its argument (reads it to
            // build a fresh clone, frees nothing) and PRODUCES a fresh owned value
            // (the `ty` key), so the caller keeps and later frees the original.
            let is_copy = g.starts_with("axion_copy_");
            let bs = ba.get(g);
            for (i, a) in args.iter().enumerate() {
                let borrowed = is_copy || bs.is_some_and(|set| set.contains(&i));
                if borrowed {
                    e.borrows.push(a);
                } else {
                    e.moves.push(a);
                }
            }
            e.produces = ty.clone().map(|k| Res {
                key: Some(k),
                parent: None,
                slot: None,
            });
        }
        Op::CallClosure(f, args, ty) => {
            e.nonstrict = Some(f);
            e.moves.extend(args.iter());
            // the closure ABI: the result is the caller's (a closure returning a capture it
            // borrows returns a copy, `copy_consumed_captures`); keyed when of a heap type
            // (`key_closure_calls`)
            e.produces = ty.clone().map(|k| Res {
                key: Some(k),
                parent: None,
                slot: None,
            });
        }
        Op::MakeClosure {
            captures,
            owns: true,
            ..
        } => {
            // An OWNING closure (one that escapes its scope): its captures are fresh copies made
            // for it, MOVED into the cell and freed by its generated destructor when the closure
            // is dropped (`axion_closure_drop`).
            e.moves.extend(captures.iter());
            e.produces = Some(Res {
                key: Some("Closure".into()),
                parent: None,
                slot: None,
            });
        }
        Op::MakeClosure { captures, .. } => {
            // Captures are BORROWED, not moved: the cell stores their pointers and the lambda
            // reads them on every call, so the enclosing frame keeps ownership and frees each
            // capture once — after the closure's LAST use (Auto-Drop's `borrow_aliases` makes a
            // use of the closure a use of its captures; the verifier's `Val.borrows` checks it).
            // A closure that ESCAPES takes its captures with it: `droppable_vars` marks them
            // escaped, so they are never freed under it. Borrowing (not moving) also lets one
            // var be captured by two closures and consumed once afterwards (`sortBy`'s
            // `\z -> leq z y` twice, then `Cons y`). The cell itself is owned by the binder and
            // freed after its last call (a `CallClosure` borrows its callee) by
            // `axion_closure_drop`, which finds no destructor in it and frees the cell.
            e.borrows.extend(captures.iter());
            e.produces = Some(Res {
                key: Some("Closure".into()),
                parent: None,
                slot: None,
            });
        }
        Op::MakeTuple(args) => {
            e.moves.extend(args.iter());
            e.produces = Some(Res {
                key: None,
                parent: None,
                slot: None,
            });
        }
        Op::MakeCon { args, ty, .. } => {
            e.moves.extend(args.iter());
            e.produces = ty.clone().map(|k| Res {
                key: Some(k),
                parent: None,
                slot: None,
            });
        }
        Op::MakeRecord { fields, ty, .. } => {
            e.moves.extend(fields.iter().map(|(_, a)| a));
            e.produces = ty.clone().map(|k| Res {
                key: Some(k),
                parent: None,
                slot: None,
            });
        }
        Op::UpdateRecord {
            base,
            fields,
            inplace,
            ..
        } => {
            // IN-PLACE: the base's block BECOMES the result — its resources move into
            // the returned record (no separate free). BY-COPY: the base is READ to
            // copy its (non-linear, so safely aliased) fields into a FRESH block, so
            // it is BORROWED here and freed at its own death point — otherwise the
            // source record (and the OLD values of any updated heap slots) leak.
            if *inplace {
                e.moves.push(base);
            } else {
                e.borrows.push(base);
            }
            e.moves.extend(fields.iter().map(|(_, a)| a));
            e.produces = Some(Res {
                key: None,
                parent: None,
                slot: None,
            });
        }
        Op::Field { rec, .. } => e.borrows.push(rec),
        Op::LoadRaw(a, _) => e.borrows.push(a),
        // A raw store (only generated code writes one: a session step parking a live value in its
        // task state, filling a spawned task's parameters, storing its result) hands the stored
        // value over to the block — a move, so a value stored on the suspending path and freed on
        // the path that continues is balanced.
        Op::StoreRaw(p, _, v) => {
            e.borrows.push(p);
            e.moves.push(v);
        }
        Op::FuncAddr(_) => {}
        Op::PutStrLn(a) | Op::PutStr(a) => e.borrows.push(a),
        // `show :: Int -> String` reads its Int and returns a fresh heap String the
        // caller reclaims via the tagged `axion_str_drop` (§tc).
        Op::ShowInt(a) => {
            e.borrows.push(a);
            e.produces = Some(Res {
                key: Some("String".into()),
                parent: None,
                slot: None,
            });
        }
        Op::WithArena { parent, clos } => {
            if let Some(p) = parent {
                e.borrows.push(p);
            }
            e.borrows.push(clos);
        }
        Op::ArenaAlloc(a) | Op::ArenaMark(a) | Op::ArenaRelease(a) => e.borrows.push(a),
        Op::Promote(target, cell) => {
            e.borrows.push(target);
            e.borrows.push(cell);
        }
        // A USER FFI import (§18, Int ABI) BORROWS every arg: C does not own Axión's heap, so a
        // passed `String`/buffer pointer stays owned by the caller (freed once by Auto-Drop) and
        // remains readable after the call (`charAt` over a buffer the C side wrote into). The i64
        // result is an opaque scalar/handle (e.g. an `SDL_Window*`), manually managed via another
        // FFI call — never an auto-dropped owned heap value. This is the sound default for the
        // unsafe FFI island; the runtime `RtCall`s below keep their precise per-func ownership.
        Op::Ffi {
            args,
            arg_kinds,
            ret,
            ..
        } => {
            // a `String` result is C's string copied: a fresh String this frame owns
            if *ret == crate::ast::CTy::CStr {
                e.produces = Some(Res {
                    key: Some("String".into()),
                    parent: None,
                    slot: None,
                });
            }
            // Per-arg ownership (§18): an `Own T` arg transfers ownership to C — it is CONSUMED
            // here (moved, and Axión never frees it), exactly like the runtime-owns rule below;
            // every other arg is BORROWED (the caller keeps it and drops it once). The result is
            // an opaque scalar/handle (or a float), never an auto-dropped owned heap value.
            for (i, a) in args.iter().enumerate() {
                if arg_kinds.get(i).is_some_and(|k| k.own) {
                    e.moves.push(a);
                } else {
                    e.borrows.push(a);
                }
            }
            return e;
        }
        // The ownership of every runtime call comes from one table, checked against the runtime
        // (`builtins::RT_TABLE`). An unlisted call (the drift tests make that a test failure)
        // keeps the conservative reading: it consumes its arguments and returns nothing owned.
        Op::RtCall { func, args, .. } => {
            let (own, out) = crate::builtins::rt_entry(func).map_or(
                (crate::builtins::ArgOwn::Move, crate::builtins::Out::Scalar),
                |r| (r.args, r.out),
            );
            match own {
                crate::builtins::ArgOwn::Borrow => e.borrows.extend(args.iter()),
                crate::builtins::ArgOwn::Move => e.moves.extend(args.iter()),
            }
            e.produces = match out {
                crate::builtins::Out::Scalar => None,
                crate::builtins::Out::Owned(k) => Some(Res {
                    key: Some(k.into()),
                    parent: None,
                    slot: None,
                }),
                crate::builtins::Out::OwnedFlat => Some(Res {
                    key: None,
                    parent: None,
                    slot: None,
                }),
            };
        }
        Op::ArrayNew { len, init, elem_ty } => {
            e.moves.push(len);
            e.moves.push(init);
            e.produces = Some(Res {
                key: elem_ty
                    .clone()
                    .map(|et| format!("Array${et}"))
                    .or_else(|| Some("Array".into())),
                parent: None,
                slot: None,
            });
        }
        Op::Unsupported(_) => {}
    }
    e
}

#[derive(Clone, Debug, Default)]
struct Scope {
    /// all names in scope (resources and ordinary vars) — use-after-free detection
    bound: HashSet<String>,
    /// live resources: variable → its drop key
    res: HashMap<String, Res>,
    /// the function's `%1` heap parameters → their drop key, still unused
    /// (lazy resources: they enter `res` at their first moving use / `Drop`;
    /// a name is removed here once it has entered — a second `Drop` of it is
    /// then caught as "not a live resource")
    owned: HashMap<String, Option<String>>,
    /// resources whose payload was moved out / separately freed: a later deep
    /// drop of them would double-free the escaped payload. Per-field ownership
    /// (F-1): the value is the set of SLOTS of the parent that were transferred
    /// out — the `(Drop·skip)` rule accepts a remainder drop iff its skip set
    /// equals this set exactly.
    split: HashMap<String, HashSet<usize>>,
}

/// The front-end DropPoints of `fname`, split by classification. Shared by
/// `check_drop_coherence` and the `--emit delta` view (Δ-4).
fn drop_sets(drops: &[crate::check::DropPoint], fname: &str) -> (HashSet<String>, HashSet<String>) {
    let never_used = drops
        .iter()
        .filter(|d| d.func == fname && d.reason == "dies at entry (never used)")
        .map(|d| d.var.clone())
        .collect();
    let used = drops
        .iter()
        .filter(|d| d.func == fname && d.reason == "dies after the last read")
        .map(|d| d.var.clone())
        .collect();
    (never_used, used)
}

/// The Δ-3, move 2 classification cross-check for one function: every `%1` heap
/// parameter the front-end classifies as dying (never-used OR used) must be
/// drained from the judgment's `owned` set by the exit — never-used is now
/// reclaimed at entry (Auto-Drop), used is drained at its death. A param still
/// in `owned` at the exit was leaked. Returns the disagreement messages.
fn coherence_violations(
    universe: &HashSet<String>,
    never_used: &HashSet<String>,
    used: &HashSet<String>,
    fin: &Scope,
) -> Vec<String> {
    let mut out = Vec::new();
    // Every `%1` heap param the front-end says dies — never used OR after the last
    // read — must be RECLAIMED by the exit: drained from `owned` by a `Drop`, a
    // move, or a borrow. A never-used param is now dropped at entry (Auto-Drop),
    // just like a used one is drained at its death. If it STAYS in `owned`, the
    // Core leaked it — drift between the two liveness engines.
    for v in never_used.intersection(universe) {
        if fin.owned.contains_key(v) {
            out.push(format!(
                "coherence: `{v}` dies at entry (never used) per the front-end analysis but the Core leaves it owned (leaked, not reclaimed)"
            ));
        }
    }
    for v in used.intersection(universe) {
        if fin.owned.contains_key(v) {
            out.push(format!(
                "coherence: `{v}` dies after the last read per the front-end analysis but the Core never uses it (it never entered Δ)"
            ));
        }
    }
    out
}

/// The `DropPoint` death spans of `fname`, by variable (Δ-5): the source
/// location where the front-end says the resource dies ("dies after the last
/// read" — the last-read mention; "dies at entry" — the binding).
fn drop_death_spans(drops: &[crate::check::DropPoint], fname: &str) -> HashMap<String, Span> {
    drops
        .iter()
        .filter(|d| d.func == fname && d.reason == "dies after the last read")
        .map(|d| (d.var.clone(), d.span))
        .collect()
}

/// The `Drop` anchors of a judged function (structural walk, deterministic):
/// `(var, anchor)` for every drop, where the anchor is the span of the node
/// the drop precedes (Δ-5 — `NO_SPAN` for generated code).
fn collect_drop_anchors(t: &Term, out: &mut Vec<(String, Span)>) {
    match t {
        Term::Drop(v, _, _, sp, body) => {
            out.push((v.clone(), *sp));
            collect_drop_anchors(body, out);
        }
        Term::Let(_, rhs, _, body) => {
            match rhs {
                Rhs::If(_, th, el) => {
                    collect_drop_anchors(th, out);
                    collect_drop_anchors(el, out);
                }
                Rhs::Case(_, arms) => {
                    for (_, b) in arms {
                        collect_drop_anchors(b, out);
                    }
                }
                Rhs::Op(_) => {}
            }
            collect_drop_anchors(body, out);
        }
        Term::Ret(rhs, _) => match rhs {
            Rhs::If(_, th, el) => {
                collect_drop_anchors(th, out);
                collect_drop_anchors(el, out);
            }
            Rhs::Case(_, arms) => {
                for (_, b) in arms {
                    collect_drop_anchors(b, out);
                }
            }
            Rhs::Op(_) => {}
        },
    }
}

/// The Δ-5 **absolute position rule** (calibrated against the fixture set):
/// the drop's anchored node must not END before the front-end death point
/// BEGINS — `anchor.1 > death.0`. A drop anchored at a statement that sits
/// entirely before the last read (a hoist to the head, an earlier statement)
/// freed a value the pipeline still reads; a drop anchored at the death's own
/// statement (the tail-op pattern — the death is an operand of the anchored
/// node) or at a later statement is fine. `NO_SPAN` anchors are skipped by the
/// caller.
fn span_matches(anchor: Span, death: Span) -> bool {
    anchor.1 > death.0
}

/// Δ-5 (docs §6): the position dimension of the coherence cross-check — for a
/// `%1` heap parameter the front-end says "dies after the last read" at a
/// known source span, a Core `Drop` that drains it must be anchored at or
/// after that death point. A drop anchored *before* the last read would free
/// a value the pipeline still reads — a use-after-free the classification
/// check cannot see (the drain still happens at the exit). `NO_SPAN` anchors
/// (generated code) are unverifiable and skipped.
fn position_violations(
    universe: &HashSet<String>,
    used: &HashSet<String>,
    death: &HashMap<String, Span>,
    anchors: &[(String, Span)],
) -> Vec<(String, Span)> {
    let mut out = Vec::new();
    for v in used.intersection(universe) {
        let Some(dsp) = death.get(v) else { continue };
        let own: Vec<Span> = anchors
            .iter()
            .filter(|(n, _)| n == v)
            .map(|(_, a)| *a)
            .collect();
        if own.is_empty() {
            // drained by a move, not a Drop — no position to check
            continue;
        }
        if own.iter().all(|a| *a == NO_SPAN) {
            // unverifiable anchors (generated/lowering gaps) — classification only
            continue;
        }
        if let Some(bad) = own.iter().find(|a| !span_matches(**a, *dsp)) {
            out.push((
                format!(
                    "coherence: the drop of `{v}` is anchored before the front-end death point (the drop precedes the last read — use-after-free)"
                ),
                *bad,
            ));
        }
    }
    out
}

/// Δ-3, move 2 (docs §6): cross-check the judgment's view of `%1` heap
/// parameters against the front-end death analysis (`check.rs` `DropPoint`s —
/// the Auto-Drop plan, print-only in codegen). Core terms carry no spans, so
/// the two analyses cannot share death *positions*; they must agree on the
/// *classification* instead, per `%1` heap parameter of every function:
///  - a DropPoint "dies at entry (never used)" ⇒ the parameter is reclaimed at
///    entry (Auto-Drop) — `owned` must be drained by the exit (a `Drop`);
///  - a DropPoint "dies after the last read" ⇒ the parameter must enter Δ —
///    `owned` must be drained by the exit (a borrow, a `Drop`, or a move).
///
/// Either way, a `%1` heap param the front-end classifies as dying must be
/// drained from `owned`; a param still owned at the exit is a leak (drift).
///
/// A violation is drift between the two liveness engines (the reclamation
/// pipeline frees something the front-end thinks is alive, or vice-versa).
pub fn check_drop_coherence(
    fns: &[CoreFn],
    borrow_args: &BorrowArgs,
    recinfo: &RecordInfo,
    drops: &[crate::check::DropPoint],
) -> Vec<DeltaErr> {
    let mut out = Vec::new();
    for f in fns {
        if f.name.starts_with("sess$")
            || f.name.ends_with("$step")
            || f.name.starts_with("axion_copy_")
            || f.name.starts_with(crate::core::ARROP)
        {
            continue;
        }
        let (never_used, used) = drop_sets(drops, &f.name);
        if never_used.is_empty() && used.is_empty() {
            continue;
        }
        // the judgment's universe: the `%1` heap parameters tracked by the
        // reclamation analysis (let-bound DropPoints are outside Δ's `owned`)
        let universe: HashSet<String> = f.owned_drop_ty.iter().map(|(n, _)| n.clone()).collect();
        let mut ck = Ck {
            borrow_args,
            recinfo,
            errs: Vec::new(),
            transfers: HashSet::default(),
        };
        let fin = ck.check_fn(f);
        out.extend(
            coherence_violations(&universe, &never_used, &used, &fin)
                .into_iter()
                .map(|msg| DeltaErr {
                    func: f.name.clone(),
                    msg,
                    span: None,
                }),
        );
        // Δ-5: the position dimension — the Core drops of a "used" param must
        // be anchored at/after the front-end's death span (same facts and
        // helpers as the `--emit delta` view).
        let mut anchors: Vec<(String, Span)> = Vec::new();
        collect_drop_anchors(&f.body, &mut anchors);
        out.extend(
            position_violations(
                &universe,
                &used,
                &drop_death_spans(drops, &f.name),
                &anchors,
            )
            .into_iter()
            .map(|(msg, sp)| DeltaErr {
                func: f.name.clone(),
                msg,
                span: Some(sp),
            }),
        );
    }
    out
}

/// Δ-2: `core::dump` with the judgment made visible — every `let`/`ret` is
/// annotated with the live-resource env entering it (`; Δ{…}`), the resources
/// moved out by the op (`moves{…}`), and what it produces (`makes …`).
/// Deterministic: all sets sorted. Runs the same `Ck` state machine as the
/// coherence check, but only to render annotations (errors are ignored — this
/// dump is the oracle-locked `--emit core` output, not a soundness verdict).
pub fn dump_annotated(fns: &[CoreFn], borrow_args: &BorrowArgs, recinfo: &RecordInfo) -> String {
    let mut out = String::new();
    // `AXION_DUMP_STEPS=1` also prints the generated session steps (for debugging them; the
    // default output is the oracle-locked one)
    let steps = std::env::var_os("AXION_DUMP_STEPS").is_some();
    for f in fns {
        if (f.name.starts_with("sess$") || f.name.ends_with("$step")) && !steps
            || f.name.starts_with("axion_copy_")
            || f.name.starts_with(crate::core::ARROP)
        {
            continue;
        }
        let hdr = if f.is_closure {
            format!("[env {}]", f.captures.join(" "))
        } else {
            String::new()
        };
        out.push_str(&format!(
            "{} {}{} =\n",
            f.name,
            hdr,
            f.params.iter().map(|p| format!("{p} ")).collect::<String>()
        ));
        let mut ck = Ck {
            borrow_args,
            recinfo,
            errs: Vec::new(),
            transfers: HashSet::default(),
        };
        let mut s = Scope::default();
        for p in &f.params {
            s.bound.insert(p.clone());
        }
        for c in &f.captures {
            s.bound.insert(c.clone());
        }
        s.owned = f.owned_drop_ty.iter().cloned().collect();
        ck.dump_term(&f.body, &s, 1, &mut out);
        out.push('\n');
    }
    out
}

/// The drop sites of a judged function, in a deterministic order (structural
/// walk, arms in source order, then sorted for the summary line).
fn collect_drops(t: &Term, out: &mut Vec<String>) {
    match t {
        Term::Drop(v, _, _, _, body) => {
            out.push(v.clone());
            collect_drops(body, out);
        }
        Term::Let(_, rhs, _, body) => {
            match rhs {
                Rhs::If(_, th, el) => {
                    collect_drops(th, out);
                    collect_drops(el, out);
                }
                Rhs::Case(_, arms) => {
                    for (_, b) in arms {
                        collect_drops(b, out);
                    }
                }
                Rhs::Op(_) => {}
            }
            collect_drops(body, out);
        }
        Term::Ret(rhs, _) => match rhs {
            Rhs::If(_, th, el) => {
                collect_drops(th, out);
                collect_drops(el, out);
            }
            Rhs::Case(_, arms) => {
                for (_, b) in arms {
                    collect_drops(b, out);
                }
            }
            Rhs::Op(_) => {}
        },
    }
}

/// Δ-4: the `--emit delta` debug view — the judgment's per-function verdicts
/// plus the resource-life facts the annotated dump cannot show: the drop
/// sites in the judged Core and the `%1` heap parameters that never entered
/// Δ (never used — they must stay in `owned`, the Δ-3, move 2
/// classification). The coherence cross-check (Δ-3, move 2 + Δ-5 position
/// rule) is summarized per run. Deterministic (structural walk, sorted sets).
/// Report-only debug view: the exit code is unaffected. The SOUNDNESS gate is the
/// drop-balance verifier (`--emit verify`); the coherence guard is `--check-coherence`.
/// `lines`/`src` render the violations' anchors (`path:line:col` + the source line, Δ-5).
pub fn dump_delta(
    fns: &[CoreFn],
    borrow_args: &BorrowArgs,
    recinfo: &RecordInfo,
    drops: &[crate::check::DropPoint],
    lines: &crate::lexer::LineMap,
    src: &str,
) -> String {
    let mut out = String::new();
    out.push_str(
        "== Δ: the linearity judgment over the annotated Core (docs/delta-design.md §5)\n",
    );
    out.push_str("   per-function verdicts · drops in the judged Core · never-used %1 params.\n");
    out.push_str("   Report-only debug view: soundness = `--emit verify`, coherence = `--check-coherence`.\n");
    let mut n_ok = 0usize;
    let mut n_viol = 0usize;
    let mut n_skipped = 0usize;
    let mut coh_total = 0usize;
    let mut coh_ok = 0usize;
    for f in fns {
        if f.name.starts_with("sess$")
            || f.name.ends_with("$step")
            || f.name.starts_with("axion_copy_")
            || f.name.starts_with(crate::core::ARROP)
        {
            n_skipped += 1;
            continue;
        }
        let mut ck = Ck {
            borrow_args,
            recinfo,
            errs: Vec::new(),
            transfers: HashSet::default(),
        };
        let fin = ck.check_fn(f);
        // the coherence cross-check totals (Δ-3, move 2 + Δ-5 position rule —
        // same facts and helpers as the `--check-coherence` gate): a disagreement
        // counts as a violation of this function, exactly like `--check-coherence`
        // reports it
        let (never_dp, used_dp) = drop_sets(drops, &f.name);
        let universe: HashSet<String> = f.owned_drop_ty.iter().map(|(n, _)| n.clone()).collect();
        let mut coh_msgs: Vec<(String, Option<Span>)> =
            coherence_violations(&universe, &never_dp, &used_dp, &fin)
                .into_iter()
                .map(|m| (m, None))
                .collect();
        let mut anchors: Vec<(String, Span)> = Vec::new();
        collect_drop_anchors(&f.body, &mut anchors);
        coh_msgs.extend(
            position_violations(
                &universe,
                &used_dp,
                &drop_death_spans(drops, &f.name),
                &anchors,
            )
            .into_iter()
            .map(|(m, sp)| (m, Some(sp))),
        );
        let total =
            never_dp.intersection(&universe).count() + used_dp.intersection(&universe).count();
        coh_total += total;
        coh_ok += total - coh_msgs.len();
        // the `%1` heap params that never entered Δ: `owned` still holds them
        let mut never_used: Vec<String> = fin.owned.keys().cloned().collect();
        never_used.sort();
        let mut fs_drops: Vec<String> = Vec::new();
        collect_drops(&f.body, &mut fs_drops);
        fs_drops.sort();
        let n_violations = ck.errs.len() + coh_msgs.len();
        let mut line = format!("{} {}", f.name, f.params.join(" "));
        if n_violations == 0 {
            line.push_str(" = ok");
            n_ok += 1;
        } else {
            line.push_str(&format!(" = {n_violations} violation(s)"));
            n_viol += 1;
        }
        let mut facts: Vec<String> = Vec::new();
        if !fs_drops.is_empty() {
            facts.push(format!("drops: {}", fs_drops.join(" ")));
        }
        if !never_used.is_empty() {
            facts.push(format!("never-used %1: {}", never_used.join(" ")));
        }
        if !ck.transfers.is_empty() {
            let mut t: Vec<String> = ck.transfers.iter().cloned().collect();
            t.sort();
            facts.push(format!("transferred %1-heap: {}", t.join(" ")));
        }
        if !facts.is_empty() {
            line.push_str(" — ");
            line.push_str(&facts.join(" · "));
        }
        for (msg, sp) in ck.errs.iter().chain(coh_msgs.iter()) {
            line.push_str(&format!("\n      {msg}{}", render_span(sp, lines, src)));
        }
        out.push_str(&line);
        out.push('\n');
    }
    out.push_str(&format!(
        "\n== verdicts: {n_ok} ok · {n_viol} with violations · {n_skipped} skipped (hand-managed generated)\n"
    ));
    if coh_total > 0 {
        out.push_str(&format!(
            "== coherence (Δ-3, move 2): {coh_ok}/{coh_total} `%1` params agree with the front-end DropPoints\n"
        ));
    }
    out
}

/// Δ-5: renders a violation's anchor as `(at {line}:{col}: {source line})`;
/// `None`/`NO_SPAN` (no single site, or generated code) render nothing.
fn render_span(sp: &Option<Span>, lines: &crate::lexer::LineMap, src: &str) -> String {
    match sp {
        Some(s) if *s != NO_SPAN => {
            let (l, c) = lines.pos(s.0);
            let line = src.lines().nth(l.saturating_sub(1)).unwrap_or("");
            format!("  (at {l}:{c}: {line})")
        }
        _ => String::new(),
    }
}

struct Ck<'a> {
    borrow_args: &'a BorrowArgs,
    recinfo: &'a RecordInfo,
    errs: Vec<(String, Option<Span>)>,
    /// the `%1`-heap fields the current function extracted (per-field
    /// ownership, F-1) — surfaced as a `--emit delta` fact. Cleared per
    /// function by `check_fn`.
    transfers: HashSet<String>,
}

/// A case-binding's payload classification (per-field ownership, F-1):
/// `Some` = the binding owns a heap object of the scrutinee; `key` is its drop
/// key (`Some` for a `%1` field of a concrete `data` type — deep-dropable on
/// its own; `None` for the ordinary conservative payloads), `slot` is the
/// constructor slot it came from.
struct Payload {
    key: Option<String>,
    slot: usize,
}

impl Ck<'_> {
    /// A pattern's bindings: `(name, payload)`. A binding is a *payload* of
    /// the scrutinee (owned heap object, freed by its deep-drop destructor)
    /// when the constructor field transfers heap ownership; a `%1` field of a
    /// `data` type additionally carries the slot's drop key (it owns its own
    /// linear resource — `(Drop·skip)` can reclaim the remainder without it).
    fn pat_binds(&self, pat: &CPat, out: &mut Vec<(String, Option<Payload>)>) {
        match pat {
            CPat::Var(n) => out.push((n.clone(), None)),
            CPat::Int(_) | CPat::Wild => {}
            CPat::Tuple(ps) => ps.iter().for_each(|p| self.pat_binds(p, out)),
            CPat::Con(con, ps) => {
                for (i, p) in ps.iter().enumerate() {
                    if let CPat::Var(n) = p {
                        let payload = if self.recinfo.field_transfers_heap(con, i) {
                            let key = if self.recinfo.field_is_owned(con, i) {
                                self.recinfo.field_drop_slot(con, i)
                            } else {
                                None
                            };
                            Some(Payload { key, slot: i })
                        } else {
                            None
                        };
                        out.push((n.clone(), payload));
                    } else {
                        self.pat_binds(p, out);
                    }
                }
            }
        }
    }

    fn check_fn(&mut self, f: &CoreFn) -> Scope {
        self.transfers.clear();
        let mut s = Scope::default();
        for p in &f.params {
            s.bound.insert(p.clone());
        }
        for c in &f.captures {
            s.bound.insert(c.clone());
        }
        // `%1` heap parameters are potential resources. They enter `res`
        // lazily — at their first moving use (moving use or `Drop`) — so a
        // parameter the body never touches is never a resource: the reclamation
        // analysis doesn't free it either (matches `droppable_vars` minus the
        // escaped and the never-read ones). The front-end's "dies at entry"
        // DropPoint is cross-checked by `check_drop_coherence` (Δ-3, move 2).
        s.owned = f.owned_drop_ty.iter().cloned().collect();
        let (fin, carried) = self.term(&f.body, &s);
        // the function's exit: every resource still live must be carried by the
        // returned value — anything else is a silent leak. Payloads (heap fields
        // of a scrutinee, parented) are not owned here: they are freed by the
        // scrutinee's drop or leak with it (the deferred extracted-field gap).
        for v in fin
            .res
            .iter()
            .filter(|(_, r)| r.parent.is_none())
            .map(|(n, _)| n.clone())
            .collect::<Vec<_>>()
        {
            if !carried.contains(&v) {
                self.err(&format!(
                    "resource `{v}` is live at the return of `{}` — neither consumed nor returned",
                    f.name
                ));
            }
        }
        fin
    }

    fn err(&mut self, msg: &str) {
        self.errs.push((msg.to_string(), None));
    }

    /// An error at a specific Core node's source location (Δ-5): the CLI
    /// renders `path:line:col`.
    fn err_at(&mut self, msg: &str, sp: Option<Span>) {
        self.errs.push((msg.to_string(), sp));
    }

    /// Use of an atom: `mv` = moving position (the resource changes owner /
    /// dies) vs borrowing position (it stays live). The caller updates `s`.
    /// `strict` = the atom must be bound (false for function addresses passed
    /// to `CallClosure`, which are not variables).
    fn use_atom(&mut self, a: &Atom, mv: bool, s: &mut Scope) {
        self.use_atom_in(a, mv, true, s);
    }

    fn use_atom_in(&mut self, a: &Atom, mv: bool, strict: bool, s: &mut Scope) {
        let Atom::Var(n) = a else { return };
        if !s.bound.contains(n) {
            if strict {
                self.err(&format!("use of unbound/consumed variable `{n}`"));
            }
            return;
        }
        if !mv {
            return;
        }
        if let Some(r) = s.res.remove(n) {
            if let Some(p) = r.parent {
                // a payload left the scope (moved out or dropped separately):
                // the scrutinee it belongs to must not be deep-dropped later —
                // the slot that left is recorded (per-field ownership, F-1):
                // a `(Drop·skip)` remainder drop may free the rest of the shell
                // without it. `usize::MAX` = unknown slot (conservative: no
                // skip set can prove the exclusion).
                s.split
                    .entry(p)
                    .or_default()
                    .insert(r.slot.unwrap_or(usize::MAX));
            }
        } else if s.owned.remove(n).is_some() {
            // first moving use of a `%1` parameter: it enters Δ and dies here
            // (removed from `owned` so a later `Drop` of it is a double free)
            s.res.remove(n);
        }
        // a use of an already-consumed name is a double-use — the front-end's
        // linearity judgment (AX0001/AX0004) rejects it before lowering; the
        // Δ judgment verifies the Core as the pipeline emits it.
    }

    /// A `Drop` node: `v` must be a live resource; a deep drop additionally
    /// requires no payload of `v` to have escaped, and kills the payloads that
    /// remain (the destructor frees them). `skip` is the **remainder skip set**
    /// (F-1, always empty in lowering today): a remainder drop
    /// `drop v : T skip {…}` frees the shell and every drop slot EXCEPT the
    /// listed ones — which must be EXACTLY the slots that were transferred out
    /// of `v` (`(Drop·skip)`: a skipped slot that did not leave would be freed
    /// by the destructor while its binder still aliases it — UAF; a transferred
    /// slot not skipped would be freed twice — double free). The skipped slots'
    /// bindings survive the drop as independent resources (their parent died).
    /// `sp` = the drop's anchor (the span of the node it precedes — Δ-5) for
    /// the span-ful diagnostics.
    fn do_drop(
        &mut self,
        v: &str,
        ty: &Option<String>,
        skip: &[usize],
        sp: Option<Span>,
        s: &mut Scope,
    ) {
        // a `%1` parameter dropped before any other use enters `res` here
        if !s.res.contains_key(v) {
            if let Some(k) = s.owned.remove(v) {
                s.res.insert(
                    v.to_string(),
                    Res {
                        key: k,
                        parent: None,
                        slot: None,
                    },
                );
            }
        }
        let (is_flat_payload, parent, r_key, r_slot) = {
            let Some(r) = s.res.get(v) else {
                self.err_at(
                    &format!(
                        "drop of `{v}` which is not a live resource (double free or free of a non-owned value)"
                    ),
                    sp,
                );
                return;
            };
            (
                ty.is_none() && r.parent.is_some(),
                r.parent.clone(),
                r.key.clone(),
                r.slot,
            )
        };
        if let (Some(k), Some(k2)) = (ty, &r_key) {
            if k != k2 {
                self.err_at(
                    &format!(
                        "drop of `{v}` with destructor `axion_drop_{k}` but the value is a `{k2}`"
                    ),
                    sp,
                );
            }
        }
        let transferred = s.split.get(v).cloned().unwrap_or_default();
        if ty.is_some() {
            let skip_set: HashSet<usize> = skip.iter().copied().collect();
            if skip_set.is_empty() {
                // a full deep drop: nothing may have been transferred out
                if !transferred.is_empty() {
                    self.err_at(
                        &format!(
                            "deep drop of `{v}` after one of its payloads was moved out / freed separately (double free)"
                        ),
                        sp,
                    );
                }
            } else if transferred != skip_set {
                let mut skipped: Vec<String> = skip_set.iter().map(|i| i.to_string()).collect();
                skipped.sort();
                let mut moved: Vec<String> = transferred.iter().map(|i| i.to_string()).collect();
                moved.sort();
                self.err_at(
                    &format!(
                        "remainder drop of `{v}` skips {{{}}} but the transferred slots are {{{}}} (the skip set must equal the moved-out slots)",
                        skipped.join(" "),
                        moved.join(" "),
                    ),
                    sp,
                );
                return;
            }
        }
        s.res.remove(v);
        if ty.is_some() {
            let skip_set: HashSet<usize> = skip.iter().copied().collect();
            // the destructor frees the shell and every non-skipped slot: the
            // payload bindings of those slots die with it; the skipped slots'
            // bindings survive — they own the moved-out values, now detached
            // from the (dead) parent.
            let mut kept: HashMap<String, Res> =
                HashMap::with_capacity_and_hasher(s.res.len(), Default::default());
            for (n, q) in s.res.drain() {
                if q.parent.as_ref().is_some_and(|p| p == v) {
                    if q.slot.is_some_and(|i| skip_set.contains(&i)) {
                        kept.insert(
                            n,
                            Res {
                                key: q.key,
                                parent: None,
                                slot: q.slot,
                            },
                        );
                    }
                } else {
                    kept.insert(n, q);
                }
            }
            s.res = kept;
            s.split.remove(v);
        } else if is_flat_payload {
            // flat drop of a payload: it is freed separately from the shell —
            // a deep drop of the shell afterwards would free it twice.
            if let Some(p) = parent {
                s.split
                    .entry(p)
                    .or_default()
                    .insert(r_slot.unwrap_or(usize::MAX));
            }
        }
    }

    /// The live resources the return value carries: a bare variable (a live
    /// resource returned as-is). Everything else returns fresh/ordinary values.
    fn ret_carries(rhs: &Rhs, s: &Scope) -> Vec<String> {
        match rhs {
            Rhs::Op(Op::Atom(Atom::Var(n))) if s.res.contains_key(n) => vec![n.clone()],
            _ => Vec::new(),
        }
    }

    /// A `Term`. Returns the scope after it (the resources the enclosing context
    /// still owns) and the resources carried by the function's exit `Ret` (the
    /// empty list for the branch-internal `Ret`s — those are not the exit).
    fn term(&mut self, t: &Term, s: &Scope) -> (Scope, Vec<String>) {
        match t {
            Term::Let(x, rhs, _, body) => {
                let mut s1 = s.clone();
                match rhs {
                    Rhs::Op(op) => {
                        let produced = self.op(op, &mut s1);
                        if let Some(res) = produced {
                            s1.res.insert(x.clone(), res);
                        }
                    }
                    Rhs::If(c, th, el) => {
                        self.use_atom(c, false, &mut s1);
                        let (sth, _) = self.term(th, &s1);
                        let (sel, _) = self.term(el, &s1);
                        if !Self::same_res(&sth, &sel) {
                            self.err("branches of `if` leave different live resources");
                        }
                        s1 = sth;
                    }
                    Rhs::Case(sc, arms) => {
                        self.case(sc, arms, &mut s1);
                    }
                }
                s1.bound.insert(x.clone());
                self.term(body, &s1)
            }
            Term::Drop(v, ty, skip, sp, body) => {
                let mut s1 = s.clone();
                self.do_drop(v, ty, skip, Some(*sp), &mut s1);
                self.term(body, &s1)
            }
            Term::Ret(rhs, _) => {
                let mut s1 = s.clone();
                match rhs {
                    Rhs::Op(op) => {
                        // the value leaves the function: not a bound resource —
                        // the caller owns it (the produced annotation of its
                        // `CallDirect`, or nothing for scalars)
                        self.op(op, &mut s1);
                    }
                    Rhs::If(c, th, el) => {
                        self.use_atom(c, false, &mut s1);
                        let (sth, _) = self.term(th, &s1);
                        let (sel, _) = self.term(el, &s1);
                        if !Self::same_res(&sth, &sel) {
                            self.err("branches of `if` leave different live resources");
                        }
                        s1 = sth;
                    }
                    Rhs::Case(sc, arms) => {
                        self.case(sc, arms, &mut s1);
                    }
                }
                let carried = Self::ret_carries(rhs, &s1);
                (s1, carried)
            }
        }
    }

    /// Branch/arm balancing: the same *outer* resources must stay live in every
    /// branch (names are the enclosing scope's). Payloads are deliberately not
    /// balanced: they are the scrutinee's sub-objects, freed by its drop (or
    /// leaked with it) — the reclamation analysis never drops a payload on its
    /// own, so a payload alive at the exit of one arm only is not an error.
    fn same_res(a: &Scope, b: &Scope) -> bool {
        let outer_a: HashSet<&String> = a
            .res
            .iter()
            .filter(|(_, r)| r.parent.is_none())
            .map(|(n, _)| n)
            .collect();
        let outer_b: HashSet<&String> = b
            .res
            .iter()
            .filter(|(_, r)| r.parent.is_none())
            .map(|(n, _)| n)
            .collect();
        outer_a == outer_b
    }

    /// A `case` scrutinee is an atom (ANF): the pattern bindings are
    /// Δ-variables — the scrutinee's payloads — and the scrutinee itself is the
    /// implicit case binder (usable/borrowable in every arm, consumed by the
    /// arm's trailing `Drop`, if any). All arms must end with the same live
    /// resources (branch balancing).
    fn case(&mut self, sc: &Atom, arms: &[(CPat, Term)], s: &mut Scope) {
        let sv = match sc {
            Atom::Var(n) => Some(n.clone()),
            _ => None,
        };
        // an owned `%1` scrutinee enters Δ here (it is the implicit case
        // binder, borrowed in every arm): payload tracking and the arm's
        // trailing `Drop` both depend on it being a live resource
        if let Some(n) = &sv {
            if !s.res.contains_key(n) {
                if let Some(k) = s.owned.remove(n) {
                    s.res.insert(
                        n.clone(),
                        Res {
                            key: k,
                            parent: None,
                            slot: None,
                        },
                    );
                }
            }
        }
        let scrut_res = sv.as_ref().and_then(|n| s.res.get(n).cloned());
        let finals: Vec<Scope> = arms
            .iter()
            .map(|(pat, body)| {
                let mut sa = s.clone();
                let mut binds = Vec::new();
                self.pat_binds(pat, &mut binds);
                for (n, payload) in binds {
                    sa.bound.insert(n.clone());
                    if let Some(pl) = payload {
                        if scrut_res.is_some() {
                            let owned = pl.key.is_some();
                            sa.res.insert(
                                n.clone(),
                                Res {
                                    key: pl.key,
                                    parent: sv.clone(),
                                    slot: Some(pl.slot),
                                },
                            );
                            if owned {
                                self.transfers.insert(n.clone());
                                if let Some(ref sv) = sv {
                                    sa.split.entry(sv.clone()).or_default().insert(pl.slot);
                                }
                            }
                        }
                    }
                }
                self.term(body, &sa).0
            })
            .collect();
        for f in finals.iter().skip(1) {
            if !Self::same_res(&finals[0], f) {
                self.err("arms of `case` leave different live resources");
                break;
            }
        }
        if let Some(f) = finals.first() {
            *s = f.clone();
        }
    }

    /// The axiom table (Δ §5): each `Op` consumes (moves) some atoms and
    /// produces a resource (the heap value the binder owns), or not.
    /// Returns `Some(res)` when the op's value is a heap object the binder owns.
    fn op(&mut self, op: &Op, s: &mut Scope) -> Option<Res> {
        if matches!(op, Op::Unsupported(_)) {
            self.err("Unsupported op in the Core — cannot validate");
            return None;
        }
        let e = op_delta_effect(op, self.borrow_args);
        if let Some(Atom::Var(n)) = e.alias {
            // alias: the resource becomes ordinary (freely duplicable) —
            // the reclamation analysis never drops an aliased value
            if s.res.remove(n).is_some() {
                s.bound.insert(n.clone());
                s.owned.remove(n);
            }
        }
        for a in &e.moves {
            self.use_atom(a, true, s);
        }
        for a in &e.borrows {
            self.use_atom(a, false, s);
        }
        if let Some(f) = e.nonstrict {
            // the `CallClosure` callee is BORROWED (the closure survives the call) and may be
            // a function address (a session/runtime entry — not a variable): read non-strictly
            self.use_atom_in(f, false, false, s);
        }
        // (Field·owned) — per-field ownership, F-1: a selector read of a `%1`
        // HEAP field of a live record transfers that slot's ownership. The
        // binder owns the moved-out value (a payload of the record, with the
        // slot's drop key — deep-dropable on its own), and the record is split
        // at that slot: a later full deep drop would double-free it, so the
        // pipeline must free the remainder via `(Drop·skip)` (F-2) instead.
        // Borrowed (non-resource) records and non-`%1`/scalar fields are
        // unchanged — the ordinary borrow read.
        if let Op::Field {
            name,
            rec: Atom::Var(rn),
        } = op
        {
            // the record must be a live resource (%1 owned or entered)
            // for the (Field·owned) rule to fire — promotion is only
            // needed when it fires, not for every field read
            if let Some((con, idx)) = self.recinfo.named_field_slot(name) {
                if self.recinfo.field_is_owned(&con, idx)
                    && self.recinfo.field_transfers_heap(&con, idx)
                {
                    let promoted = if s.res.contains_key(rn) {
                        true
                    } else {
                        s.owned.remove(rn).is_some_and(|k| {
                            s.res.insert(
                                rn.clone(),
                                Res {
                                    key: k,
                                    parent: None,
                                    slot: None,
                                },
                            );
                            true
                        })
                    };
                    if promoted {
                        s.split.entry(rn.clone()).or_default().insert(idx);
                        self.transfers.insert(name.clone());
                        let key = self.recinfo.field_drop_slot(&con, idx);
                        return Some(Res {
                            key,
                            parent: Some(rn.clone()),
                            slot: Some(idx),
                        });
                    }
                }
            }
        }
        e.produces
    }

    /// Sorted rendering of a set (deterministic dump output).
    fn sorted<'x>(v: impl Iterator<Item = &'x String>) -> String {
        let mut v: Vec<&String> = v.collect();
        v.sort();
        v.iter().map(|s| s.as_str()).collect::<Vec<_>>().join(" ")
    }

    /// The annotation on a `let`/`ret` line: the live-resource env (Δ) entering
    /// the node, the names moved out by the op, and what it produces.
    fn annot(
        &self,
        delta: &HashSet<String>,
        moved: &HashSet<String>,
        produced: &Option<Res>,
        out: &mut String,
    ) {
        out.push_str(&format!("  ; Δ{{{}}}", Self::sorted(delta.iter())));
        if !moved.is_empty() {
            out.push_str(&format!(" · moves{{{}}}", Self::sorted(moved.iter())));
        }
        if let Some(r) = produced {
            let key = r.key.as_deref().unwrap_or("heap");
            if let Some(p) = &r.parent {
                out.push_str(&format!(
                    " · makes {key} ^{p}[{}]",
                    r.slot.map_or("-".to_string(), |i| i.to_string())
                ));
            } else {
                match &r.key {
                    Some(k) => out.push_str(&format!(" · makes {k}")),
                    None => out.push_str(" · makes heap"),
                }
            }
        }
    }

    /// Δ-2: the annotated Core dump — `core::dump` with the judgment made
    /// visible. Every `let`/`ret` carries the live-resource env (Δ) entering
    /// it, the resources moved out, and the produced value. The judgment state
    /// transitions exactly as in `term`/`case`/`op` (report-only; no errors are
    /// collected — the annotated dump is oracle-locked, not a verdict channel).
    #[allow(clippy::many_single_char_names)]
    fn dump_term(
        &mut self,
        t: &Term,
        s: &Scope,
        n: usize,
        out: &mut String,
    ) -> (Scope, Vec<String>) {
        let mut s1 = s.clone();
        match t {
            Term::Let(x, rhs, _, body) => match rhs {
                Rhs::Op(op) => {
                    let before: HashSet<String> = s1.res.keys().cloned().collect();
                    let produced = self.op(op, &mut s1);
                    let after: HashSet<String> = s1.res.keys().cloned().collect();
                    let moved: HashSet<String> = before.difference(&after).cloned().collect();
                    crate::core::indent(n, out);
                    out.push_str(&format!("let {x} = {}", crate::core::dump_op(op)));
                    self.annot(&before, &moved, &produced, out);
                    out.push('\n');
                    if let Some(res) = produced {
                        s1.res.insert(x.clone(), res);
                    }
                    s1.bound.insert(x.clone());
                    self.dump_term(body, &s1, n, out)
                }
                Rhs::If(c, th, el) => {
                    self.use_atom(c, false, &mut s1);
                    let before: HashSet<String> = s1.res.keys().cloned().collect();
                    crate::core::indent(n, out);
                    out.push_str(&format!("let {x} = if {} then\n", crate::core::atom(c)));
                    self.annot(&before, &HashSet::default(), &None, out);
                    out.push('\n');
                    let (sth, _) = self.dump_term(th, &s1, n + 1, out);
                    crate::core::indent(n, out);
                    out.push_str("else\n");
                    let (sel, _) = self.dump_term(el, &s1, n + 1, out);
                    if !Self::same_res(&sth, &sel) {
                        self.err("branches of `if` leave different live resources");
                    }
                    s1 = sth;
                    s1.bound.insert(x.clone());
                    self.dump_term(body, &s1, n, out)
                }
                Rhs::Case(sc, arms) => {
                    let before: HashSet<String> = s1.res.keys().cloned().collect();
                    crate::core::indent(n, out);
                    out.push_str(&format!("let {x} = case {} of\n", crate::core::atom(sc)));
                    self.annot(&before, &HashSet::default(), &None, out);
                    out.push('\n');
                    self.dump_case(sc, arms, &mut s1, n + 1, out);
                    s1.bound.insert(x.clone());
                    self.dump_term(body, &s1, n, out)
                }
            },
            Term::Drop(v, ty, skip, sp, body) => {
                self.do_drop(v, ty, skip, Some(*sp), &mut s1);
                crate::core::indent(n, out);
                match ty {
                    Some(t) if !skip.is_empty() => {
                        let mut s: Vec<String> = skip.iter().map(|i| i.to_string()).collect();
                        s.sort();
                        out.push_str(&format!("drop {v} : {t} skip{{{}}}\n", s.join(" ")))
                    }
                    Some(t) => out.push_str(&format!("drop {v} : {t}\n")),
                    None => out.push_str(&format!("drop {v}\n")),
                }
                self.dump_term(body, &s1, n, out)
            }
            Term::Ret(rhs, _) => match rhs {
                Rhs::Op(op) => {
                    let before: HashSet<String> = s1.res.keys().cloned().collect();
                    let produced = self.op(op, &mut s1);
                    let after: HashSet<String> = s1.res.keys().cloned().collect();
                    let moved: HashSet<String> = before.difference(&after).cloned().collect();
                    crate::core::indent(n, out);
                    out.push_str(&format!("ret {}", crate::core::dump_op(op)));
                    self.annot(&before, &moved, &produced, out);
                    out.push('\n');
                    let carried = Self::ret_carries(rhs, &s1);
                    (s1, carried)
                }
                Rhs::If(c, th, el) => {
                    self.use_atom(c, false, &mut s1);
                    let before: HashSet<String> = s1.res.keys().cloned().collect();
                    crate::core::indent(n, out);
                    out.push_str(&format!("ret if {} then\n", crate::core::atom(c)));
                    self.annot(&before, &HashSet::default(), &None, out);
                    out.push('\n');
                    let (sth, _) = self.dump_term(th, &s1, n + 1, out);
                    crate::core::indent(n, out);
                    out.push_str("else\n");
                    let (sel, _) = self.dump_term(el, &s1, n + 1, out);
                    if !Self::same_res(&sth, &sel) {
                        self.err("branches of `if` leave different live resources");
                    }
                    s1 = sth;
                    let carried = Self::ret_carries(rhs, &s1);
                    (s1, carried)
                }
                Rhs::Case(sc, arms) => {
                    let before: HashSet<String> = s1.res.keys().cloned().collect();
                    crate::core::indent(n, out);
                    out.push_str(&format!("ret case {} of\n", crate::core::atom(sc)));
                    self.annot(&before, &HashSet::default(), &None, out);
                    out.push('\n');
                    self.dump_case(sc, arms, &mut s1, n + 1, out);
                    let carried = Self::ret_carries(rhs, &s1);
                    (s1, carried)
                }
            },
        }
    }

    fn dump_case(
        &mut self,
        sc: &Atom,
        arms: &[(CPat, Term)],
        s: &mut Scope,
        n: usize,
        out: &mut String,
    ) {
        let sv = match sc {
            Atom::Var(n) => Some(n.clone()),
            _ => None,
        };
        if let Some(n) = &sv {
            if !s.res.contains_key(n) {
                if let Some(k) = s.owned.remove(n) {
                    s.res.insert(
                        n.clone(),
                        Res {
                            key: k,
                            parent: None,
                            slot: None,
                        },
                    );
                }
            }
        }
        let scrut_res = sv.as_ref().and_then(|n| s.res.get(n).cloned());
        let finals: Vec<Scope> = arms
            .iter()
            .map(|(pat, body)| {
                let mut sa = s.clone();
                let mut binds = Vec::new();
                self.pat_binds(pat, &mut binds);
                for (n, payload) in binds {
                    sa.bound.insert(n.clone());
                    if let Some(pl) = payload {
                        if scrut_res.is_some() {
                            let owned = pl.key.is_some();
                            sa.res.insert(
                                n.clone(),
                                Res {
                                    key: pl.key,
                                    parent: sv.clone(),
                                    slot: Some(pl.slot),
                                },
                            );
                            if owned {
                                self.transfers.insert(n.clone());
                                if let Some(ref sv) = sv {
                                    sa.split.entry(sv.clone()).or_default().insert(pl.slot);
                                }
                            }
                        }
                    }
                }
                crate::core::indent(n, out);
                out.push_str(&format!("{} ->\n", crate::core::cpat(pat)));
                self.dump_term(body, &sa, n + 1, out).0
            })
            .collect();
        for f in finals.iter().skip(1) {
            if !Self::same_res(&finals[0], f) {
                self.err("arms of `case` leave different live resources");
                break;
            }
        }
        if let Some(f) = finals.first() {
            *s = f.clone();
        }
    }
}

// --- `--emit ownership`: the final Core's ownership decisions, per source variable ---

/// Who an ownership event is about, as the programmer would name it.
#[derive(Clone, Debug)]
pub enum Who {
    /// a source variable (or parameter)
    Name(String),
    /// an unnamed intermediate value: the source expression at this span (the `u32` numbers the
    /// temporaries: several share a statement's span, and only the last one IS that expression)
    Expr(Span, u32),
    /// a copy the compiler made of another value
    CopyOf(Box<Who>),
    /// an unnamed value described by what made it: `the result of `g``, `a new tuple`
    Made(String),
}

/// What happened to a heap value at one point of a function.
#[derive(Clone, Debug)]
pub enum OwnKind {
    /// a parameter: `owned` = the function receives it and must free it (or pass it on);
    /// otherwise it is borrowed (the caller keeps it and frees it)
    Param { owned: bool },
    /// a new heap value, owned here (its drop key, when known)
    New { ty: Option<String> },
    /// a copy made by the compiler, with the reason
    Copy { why: &'static str },
    /// ownership leaves: given to a function, a closure call, stored in a new value, renamed
    Moved { to: MoveTo },
    /// read by a function that does not keep it (the owner still frees it)
    Lent { to: String },
    /// returned to the caller (the caller now owns it)
    Returned,
    /// taken out of a value's field, owned on its own from here (`slot` = the field)
    FieldOut { from: Who, slot: usize },
    /// freed; `skip` = fields left alone (moved out or shared with another value)
    Freed {
        ty: Option<String>,
        skip: Vec<usize>,
    },
}

#[derive(Clone, Debug)]
pub enum MoveTo {
    Callee(String),
    ClosureCall,
    StoredIn(Who),
    Renamed(String),
}

#[derive(Clone, Debug)]
pub struct OwnEvent {
    /// the source span the event happens at (`NO_SPAN` only when the whole function has none)
    pub span: Span,
    /// the branches it sits in, outermost first: `then`, `else`, or a `case` pattern
    pub branch: Vec<String>,
    pub who: Who,
    pub kind: OwnKind,
}

#[derive(Clone, Debug)]
pub struct OwnFn {
    pub name: String,
    pub params: Vec<String>,
    pub events: Vec<OwnEvent>,
}

/// Why the compiler made a copy, from the name the pass gave it (`core.rs`).
fn copy_reason(name: &str) -> Option<&'static str> {
    let reasons: [(&str, &'static str); 8] = [
        ("$clomv", "given away here but used again later"),
        (
            "$clargcopy",
            "a closure call takes ownership of its argument",
        ),
        ("$clocopy", "stored in a value that owns its own copy"),
        ("$clocp", "stored in a value that owns its own copy"),
        (
            "$aliascopy",
            "a borrowed value is returned: the caller gets its own",
        ),
        (
            "$fieldcopy",
            "a field is returned while its record stays with its owner",
        ),
        ("$borrowcopy", "a borrowed value is stored or given away"),
        ("$updfield", "a record update copies the field it keeps"),
    ];
    reasons
        .iter()
        .find(|(p, _)| name.starts_with(p))
        .map(|(_, r)| *r)
}

/// The value a copy op copies, if `op` is one: a runtime copier or a generated deep copier.
fn copy_source(op: &Op) -> Option<&str> {
    match op {
        Op::RtCall { func, args, .. } if func.ends_with("_copy") => match args.first() {
            Some(Atom::Var(v)) => Some(v),
            _ => None,
        },
        // a String copy: `strcat s ""`
        Op::RtCall { func, args, .. } if func == "axion_strcat" => match args.as_slice() {
            [Atom::Var(v), Atom::Str(e)] if e.is_empty() => Some(v),
            _ => None,
        },
        Op::CallDirect(g, args, _) if g.starts_with("axion_copy_") => match args.first() {
            Some(Atom::Var(v)) => Some(v),
            _ => None,
        },
        _ => None,
    }
}

/// The ownership trace of every function in `fns` (in order), from the same Δ judgment the
/// verifier cross-checks: what each heap value is, where it moves, is lent, copied, returned and
/// freed. Report-only; the caller filters to the user's functions and renders spans.
pub fn ownership_trace(
    fns: &[CoreFn],
    borrow_args: &BorrowArgs,
    recinfo: &RecordInfo,
) -> Vec<OwnFn> {
    let mut out = Vec::new();
    for f in fns {
        let mut ck = Ck {
            borrow_args,
            recinfo,
            errs: Vec::new(),
            transfers: HashSet::default(),
        };
        let mut s = Scope::default();
        for p in &f.params {
            s.bound.insert(p.clone());
        }
        for c in &f.captures {
            s.bound.insert(c.clone());
        }
        s.owned = f.owned_drop_ty.iter().cloned().collect();
        let borrowed: HashSet<String> = borrow_args
            .get(&f.name)
            .map(|set| {
                set.iter()
                    .filter_map(|i| f.params.get(*i).cloned())
                    .collect()
            })
            .unwrap_or_default();
        let mut tr = Tracer {
            who: HashMap::default(),
            borrowed,
            at: first_span(&f.body),
            branch: Vec::new(),
            events: Vec::new(),
            let_located: true,
            temps: 0,
            outer: HashMap::default(),
        };
        // every parameter the caller does not keep is this function's: a `%1` one, and one the
        // caller moves in because the body hands it on (not in `borrow_args`) — both read
        // "owned", as the verifier tracks them
        let mut moved_in: HashSet<String> = HashSet::default();
        for p in &f.params {
            let owned = !tr.borrowed.contains(p);
            if owned && !f.owned_params.contains(p) {
                moved_in.insert(p.clone());
            }
            tr.push(Who::Name(p.clone()), OwnKind::Param { owned });
        }
        ck.trace_term(&f.body, &s, &mut tr);
        // a borrowed or moved-in parameter is listed only if the body treats it as a heap value
        // (both sets also hold scalars)
        let mut used: HashSet<String> = HashSet::default();
        for e in &tr.events {
            if !matches!(e.kind, OwnKind::Param { .. }) {
                who_names(&e.who, &mut used);
                if let OwnKind::FieldOut { from, .. } = &e.kind {
                    who_names(from, &mut used);
                }
            }
        }
        // a temporary that is not its statement's outermost value has no source text of its own
        let outer = std::mem::take(&mut tr.outer);
        let inner = |w: &mut Who| {
            if let Who::Expr(sp, id) = w {
                if outer.get(sp) != Some(id) {
                    *w = Who::Made("an intermediate value".into());
                }
            }
        };
        for e in &mut tr.events {
            inner(&mut e.who);
            if let OwnKind::Moved {
                to: MoveTo::StoredIn(w),
            } = &mut e.kind
            {
                inner(w);
            }
        }
        tr.events.retain(|e| match (&e.kind, &e.who) {
            (OwnKind::Param { owned: false }, Who::Name(n)) => used.contains(n),
            (OwnKind::Param { owned: true }, Who::Name(n)) if moved_in.contains(n) => {
                used.contains(n)
            }
            _ => true,
        });
        out.push(OwnFn {
            name: f.name.clone(),
            params: f.params.clone(),
            events: tr.events,
        });
    }
    out
}

/// A span that locates real source text: not `NO_SPAN`, and not the zero-length span of a
/// synthesized name (an eta-expansion's lambda).
pub fn usable_span(sp: Span) -> bool {
    sp != NO_SPAN && sp.0 < sp.1
}

fn who_names(w: &Who, out: &mut HashSet<String>) {
    match w {
        Who::Name(n) => {
            out.insert(n.clone());
        }
        Who::CopyOf(inner) => who_names(inner, out),
        Who::Expr(..) | Who::Made(_) => {}
    }
}

/// The first usable source span in a body (`NO_SPAN` if it has none).
pub fn first_span(t: &Term) -> Span {
    let sp = crate::core::term_span(t);
    if usable_span(sp) {
        return sp;
    }
    match t {
        Term::Let(_, rhs, _, body) => {
            let inner = match rhs {
                Rhs::If(_, th, el) => [first_span(th), first_span(el)]
                    .into_iter()
                    .find(|s| usable_span(*s)),
                Rhs::Case(_, arms) => arms
                    .iter()
                    .map(|(_, b)| first_span(b))
                    .find(|s| usable_span(*s)),
                Rhs::Op(_) => None,
            };
            inner.unwrap_or_else(|| first_span(body))
        }
        Term::Drop(_, _, _, _, body) => first_span(body),
        Term::Ret(rhs, _) => match rhs {
            Rhs::If(_, th, el) => {
                let a = first_span(th);
                if usable_span(a) {
                    a
                } else {
                    first_span(el)
                }
            }
            Rhs::Case(_, arms) => arms
                .iter()
                .map(|(_, b)| first_span(b))
                .find(|s| usable_span(*s))
                .unwrap_or(NO_SPAN),
            Rhs::Op(_) => NO_SPAN,
        },
    }
}

struct Tracer {
    /// how each Core name reads in the source
    who: HashMap<String, Who>,
    /// the function's borrowed parameters (heap values it reads but does not own)
    borrowed: HashSet<String>,
    /// the current source span (a node without one inherits the previous)
    at: Span,
    branch: Vec<String>,
    events: Vec<OwnEvent>,
    /// did the current `let` carry a usable span of its own?
    let_located: bool,
    /// numbers the temporaries
    temps: u32,
    /// per span, the last temporary numbered at it: the one that IS that span's expression
    outer: HashMap<Span, u32>,
}

/// `idG$Closure` → `` `idG` ``, `axion_str_copy` → `the runtime`, `lam$2` → `a lambda`.
pub fn fn_label(g: &str) -> String {
    if g.starts_with("lam$") {
        return "a lambda".into();
    }
    if g.starts_with("axion_") {
        return "the runtime".into();
    }
    format!("`{}`", g.split('$').next().unwrap_or(g))
}

impl Tracer {
    fn name(&self, v: &str) -> Who {
        self.who.get(v).cloned().unwrap_or_else(|| {
            if Self::is_temp(v) {
                Who::Made("an intermediate value".into())
            } else {
                Who::Name(v.to_string())
            }
        })
    }

    /// How the binder of `op` reads in the source, when it is a compiler temporary.
    fn temp_who(&mut self, op: &Op) -> Who {
        self.temps += 1;
        self.outer.insert(self.at, self.temps);
        match op {
            // the copy a reused prelude argument is given (`copyreuse`)
            Op::CallDirect(g, args, _) if g.starts_with(crate::copyreuse::COPY_FN) => {
                match args.first() {
                    Some(Atom::Var(v)) => Who::CopyOf(Box::new(self.name(v))),
                    _ => Who::Made("a copy".into()),
                }
            }
            Op::CallDirect(g, ..) => Who::Made(format!("the result of {}", fn_label(g))),
            Op::CallClosure(..) => Who::Made("the result of a closure call".into()),
            Op::MakeTuple(_) => Who::Made("a new tuple".into()),
            Op::MakeCon { con, .. } => Who::Made(format!("a new `{con}`")),
            Op::MakeRecord { .. } | Op::UpdateRecord { .. } => Who::Made("a new record".into()),
            Op::MakeClosure { .. } => Who::Made("a closure".into()),
            Op::Field {
                name,
                rec: Atom::Var(r),
            } => {
                let rec = match self.name(r) {
                    Who::Name(n) => format!("`{n}`"),
                    _ => "a record".into(),
                };
                Who::Made(format!("field `{name}` of {rec}"))
            }
            _ => Who::Expr(self.at, self.temps),
        }
    }
    fn push(&mut self, who: Who, kind: OwnKind) {
        self.events.push(OwnEvent {
            span: self.at,
            branch: self.branch.clone(),
            who,
            kind,
        });
    }
    fn locate(&mut self, sp: Span) {
        if usable_span(sp) {
            self.at = sp;
        }
    }
    /// is `x` a compiler temporary (shown as its source expression)?
    fn is_temp(x: &str) -> bool {
        x.starts_with('_')
            || (x.contains('$') && crate::core::source_name(x) == x)
            || x.starts_with("satclo")
    }
}

impl Ck<'_> {
    /// The ownership events of one `let x = op` / `ret op` (`x` = `None` for a `ret`).
    fn trace_op(
        &mut self,
        x: Option<&str>,
        op: &Op,
        s: &mut Scope,
        tr: &mut Tracer,
    ) -> Option<Res> {
        let heap = |s: &Scope, n: &str| s.res.contains_key(n) || s.owned.contains_key(n);
        let e = op_delta_effect(op, self.borrow_args);
        // the moves and lends, judged on the scope BEFORE the op
        let mut evs: Vec<(Who, OwnKind)> = Vec::new();
        let copy_of = copy_source(op);
        // how the binder reads: a copy, an alias of a temp, a temp described by its op, a name
        let xwho: Option<Who> = x.map(|x| {
            if let Some(src) = copy_of {
                Who::CopyOf(Box::new(tr.name(src)))
            } else if !Tracer::is_temp(x) {
                Who::Name(x.to_string())
            } else if let Some(Atom::Var(n)) = e.alias {
                tr.name(n)
            } else {
                tr.temp_who(op)
            }
        });
        if let (Some(x), Some(w)) = (x, &xwho) {
            if Tracer::is_temp(x) {
                tr.who.insert(x.to_string(), w.clone());
            }
        }
        if copy_of.is_none() {
            let to = match (op, &xwho) {
                (Op::CallDirect(g, ..), _) => Some(MoveTo::Callee(g.clone())),
                (Op::RtCall { func, .. }, _) => Some(MoveTo::Callee(func.clone())),
                (Op::CallClosure(..), _) => Some(MoveTo::ClosureCall),
                (_, Some(w)) => Some(MoveTo::StoredIn(w.clone())),
                (_, None) => None,
            };
            for a in &e.moves {
                if let (Atom::Var(n), Some(to)) = (a, &to) {
                    if heap(s, n) {
                        evs.push((tr.name(n), OwnKind::Moved { to: to.clone() }));
                    }
                }
            }
            if let Op::CallDirect(g, ..) = op {
                for a in &e.borrows {
                    if let Atom::Var(n) = a {
                        if heap(s, n) || tr.borrowed.contains(n) {
                            evs.push((tr.name(n), OwnKind::Lent { to: g.clone() }));
                        }
                    }
                }
            }
            if let (Some(Atom::Var(n)), Some(x)) = (e.alias, x) {
                if heap(s, n) && !Tracer::is_temp(x) {
                    evs.push((
                        tr.name(n),
                        OwnKind::Moved {
                            to: MoveTo::Renamed(x.to_string()),
                        },
                    ));
                }
            }
        }
        let produced = self.op(op, s);
        for (w, k) in evs {
            tr.push(w, k);
        }
        if let (Some(x), Some(who)) = (x, xwho) {
            if copy_of.is_some() {
                let why = copy_reason(x).unwrap_or("needs its own value");
                tr.push(who, OwnKind::Copy { why });
            } else if let Some(r) = &produced {
                // a named binding whose own span is synthetic: the renderer finds `x`'s binding
                let at = tr.at;
                if !Tracer::is_temp(x) && !tr.let_located {
                    tr.at = NO_SPAN;
                }
                let kind = match (&r.parent, r.slot) {
                    (Some(p), Some(slot)) => OwnKind::FieldOut {
                        from: tr.name(p),
                        slot,
                    },
                    _ => OwnKind::New { ty: r.key.clone() },
                };
                tr.push(who, kind);
                tr.at = at;
            }
        }
        produced
    }

    fn trace_term(&mut self, t: &Term, s: &Scope, tr: &mut Tracer) -> Scope {
        let mut s1 = s.clone();
        match t {
            Term::Let(x, rhs, sp, body) => {
                tr.locate(*sp);
                tr.let_located = usable_span(*sp);
                match rhs {
                    Rhs::Op(op) => {
                        if let Some(res) = self.trace_op(Some(x), op, &mut s1, tr) {
                            s1.res.insert(x.clone(), res);
                        }
                    }
                    Rhs::If(c, th, el) => {
                        self.use_atom(c, false, &mut s1);
                        s1 = self.trace_if(th, el, &s1, tr);
                    }
                    Rhs::Case(sc, arms) => self.trace_case(sc, arms, &mut s1, tr),
                }
                s1.bound.insert(x.clone());
                self.trace_term(body, &s1, tr)
            }
            Term::Drop(v, ty, skip, sp, body) => {
                // a free sits right after the value's last use: keep that use's position (the
                // drop's own anchor is the next node, often a whole `do` block)
                let mut sk = skip.clone();
                sk.sort_unstable();
                tr.push(
                    tr.name(v),
                    OwnKind::Freed {
                        ty: ty.clone(),
                        skip: sk,
                    },
                );
                self.do_drop(v, ty, skip, Some(*sp), &mut s1);
                self.trace_term(body, &s1, tr)
            }
            Term::Ret(rhs, sp) => {
                tr.locate(*sp);
                match rhs {
                    Rhs::Op(Op::Atom(Atom::Var(n)))
                        if s1.res.contains_key(n) || s1.owned.contains_key(n) =>
                    {
                        tr.push(tr.name(n), OwnKind::Returned);
                        self.op(&Op::Atom(Atom::Var(n.clone())), &mut s1);
                    }
                    Rhs::Op(op) => {
                        self.trace_op(None, op, &mut s1, tr);
                    }
                    Rhs::If(c, th, el) => {
                        self.use_atom(c, false, &mut s1);
                        s1 = self.trace_if(th, el, &s1, tr);
                    }
                    Rhs::Case(sc, arms) => self.trace_case(sc, arms, &mut s1, tr),
                }
                s1
            }
        }
    }

    fn trace_if(&mut self, th: &Term, el: &Term, s: &Scope, tr: &mut Tracer) -> Scope {
        let at = tr.at;
        tr.branch.push("then".into());
        let sth = self.trace_term(th, s, tr);
        tr.branch.pop();
        tr.at = at;
        tr.branch.push("else".into());
        self.trace_term(el, s, tr);
        tr.branch.pop();
        tr.at = at;
        sth
    }

    fn trace_case(&mut self, sc: &Atom, arms: &[(CPat, Term)], s: &mut Scope, tr: &mut Tracer) {
        let sv = match sc {
            Atom::Var(n) => Some(n.clone()),
            _ => None,
        };
        if let Some(n) = &sv {
            if !s.res.contains_key(n) {
                if let Some(k) = s.owned.remove(n) {
                    s.res.insert(
                        n.clone(),
                        Res {
                            key: k,
                            parent: None,
                            slot: None,
                        },
                    );
                }
            }
        }
        let scrut_res = sv.as_ref().and_then(|n| s.res.get(n).cloned());
        let at = tr.at;
        let mut first: Option<Scope> = None;
        for (pat, body) in arms {
            let mut sa = s.clone();
            let mut binds = Vec::new();
            self.pat_binds(pat, &mut binds);
            let branchy = arms.len() > 1;
            if branchy {
                tr.branch.push(crate::core::cpat_source(pat));
            }
            for (n, payload) in binds {
                sa.bound.insert(n.clone());
                let Some(pl) = payload else { continue };
                if scrut_res.is_none() {
                    continue;
                }
                let owned = pl.key.is_some();
                sa.res.insert(
                    n.clone(),
                    Res {
                        key: pl.key,
                        parent: sv.clone(),
                        slot: Some(pl.slot),
                    },
                );
                if owned {
                    if let Some(p) = &sv {
                        sa.split.entry(p.clone()).or_default().insert(pl.slot);
                        tr.push(
                            Who::Name(n.clone()),
                            OwnKind::FieldOut {
                                from: tr.name(p),
                                slot: pl.slot,
                            },
                        );
                    }
                }
            }
            let fin = self.trace_term(body, &sa, tr);
            if branchy {
                tr.branch.pop();
                tr.at = at;
            }
            first.get_or_insert(fin);
        }
        if let Some(f) = first {
            *s = f;
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::core::lower_with;
    use crate::diag::Diagnostics;

    #[test]
    fn all_prelude_view_functions_are_auto_moved() {
        // View-soundness invariant: after the borrow analysis auto-moves view params
        // (`compute_borrow_args`), NO borrowed param may still be a view (a function
        // returning a suffix that aliases a borrowed list — which double-frees natively).
        // Lowering any program injects the whole prelude, so this checks every prelude
        // function; it should be empty by construction (the auto-move removes them), so a
        // failure means the auto-move missed one. (Pure detection; no codegen change.)
        let mut diags = Diagnostics::default();
        let (module, analysis) = crate::compile_front("main :: Int\nmain = 0\n", ".", &mut diags);
        let module = module.expect("front-end must compile");
        let inplace: HashSet<(usize, usize)> = analysis.inplace.iter().map(|ip| ip.span).collect();
        let l = lower_with(
            &module,
            &inplace,
            &analysis.makecon_tys,
            &analysis.array_tys,
            &analysis.integer_lits,
            &analysis.consume_native_exempt,
            &analysis.where_ret_tys,
            &analysis.where_param_tys,
            &analysis.arrows,
            false,
        );
        let con_rec = crate::core::con_recursive_fields(&module.datas);
        let still_borrowed = crate::core::unregistered_views(&l.fns, &l.borrow_args, &con_rec);
        assert!(
            still_borrowed.is_empty(),
            "borrowed VIEW functions (aliased-suffix return on a BORROWED param → native \
             double-free) — the auto-move in `compute_borrow_args` should have moved these: \
             {still_borrowed:?}"
        );
    }

    /// Front-end (lex → layout → parse → check → infer) + Core lowering.
    pub(super) fn pipeline(src: &str) -> crate::core::Lowered {
        let mut diags = Diagnostics::default();
        let (module, analysis) = crate::compile_front(src, ".", &mut diags);
        let module = module.expect("front-end must compile");
        let inplace: HashSet<(usize, usize)> = analysis.inplace.iter().map(|ip| ip.span).collect();
        lower_with(
            &module,
            &inplace,
            &analysis.makecon_tys,
            &analysis.array_tys,
            &analysis.integer_lits,
            &analysis.consume_native_exempt,
            &analysis.where_ret_tys,
            &analysis.where_param_tys,
            &analysis.arrows,
            false,
        )
    }

    /// Δ-3 coherence cross-check with the front-end's DropPoints (`src` fresh).
    fn coherence_src(src: &str) -> Vec<DeltaErr> {
        let mut diags = Diagnostics::default();
        let (module, analysis) = crate::compile_front(src, ".", &mut diags);
        let module = module.expect("front-end must compile");
        let inplace: HashSet<(usize, usize)> = analysis.inplace.iter().map(|ip| ip.span).collect();
        let l = lower_with(
            &module,
            &inplace,
            &analysis.makecon_tys,
            &analysis.array_tys,
            &analysis.integer_lits,
            &analysis.consume_native_exempt,
            &analysis.where_ret_tys,
            &analysis.where_param_tys,
            &analysis.arrows,
            false,
        );
        check_drop_coherence(&l.fns, &l.borrow_args, &l.recinfo, &analysis.drops)
    }

    /// Coherence over a tampered Core (the DropPoints stay the front-end's).
    fn coherence_tampered(src: &str, tamper: impl FnOnce(&mut Vec<CoreFn>)) -> Vec<DeltaErr> {
        let mut diags = Diagnostics::default();
        let (module, analysis) = crate::compile_front(src, ".", &mut diags);
        let module = module.expect("front-end must compile");
        let inplace: HashSet<(usize, usize)> = analysis.inplace.iter().map(|ip| ip.span).collect();
        let l = lower_with(
            &module,
            &inplace,
            &analysis.makecon_tys,
            &analysis.array_tys,
            &analysis.integer_lits,
            &analysis.consume_native_exempt,
            &analysis.where_ret_tys,
            &analysis.where_param_tys,
            &analysis.arrows,
            false,
        );
        let mut fns = l.fns.clone();
        tamper(&mut fns);
        check_drop_coherence(&fns, &l.borrow_args, &l.recinfo, &analysis.drops)
    }

    fn msgs(errs: &[DeltaErr]) -> Vec<String> {
        errs.iter()
            .map(|e| format!("{}: {}", e.func, e.msg))
            .collect()
    }

    /// Bottom-up walk over every `Term` (through `Let`/`Drop` bodies and the
    /// `If`/`Case` branches of every `Rhs`), then `f` on each term.
    fn map_term(t: &mut Term, f: &mut impl FnMut(&mut Term)) {
        match t {
            Term::Let(_, _, _, b) | Term::Drop(_, _, _, _, b) => map_term(b, f),
            Term::Ret(rhs, _) => match rhs {
                Rhs::Op(_) => {}
                Rhs::If(_, th, el) => {
                    map_term(th, f);
                    map_term(el, f);
                }
                Rhs::Case(_, arms) => {
                    for (_, b) in arms {
                        map_term(b, f);
                    }
                }
            },
        }
        f(t);
    }

    const OWNED_POLY: &str = include_str!("../tests/fixtures/land_owned_poly.axi");
    const DROP_OK: &str = include_str!("../tests/fixtures/drop_ok.axi");
    const LINEAR_MOVE: &str = include_str!("../tests/fixtures/linear_move.axi");

    // --- verify.rs tamper coverage over realistic lowered Core ---
    //
    // These re-run the genuine-bug tampers that the retired `check_all` guards used, now
    // asserting the drop-balance verifier (`verify.rs`) — the SOLE soundness judgment — flags
    // each over REAL pipeline-lowered Core (richer than verify.rs's own hand-built CoreFns).
    // In Δ-consolidation Step 0 (docs/delta-consolidation-plan.md) these ran through BOTH
    // judgments to PROVE verify ⊇ check_all across the five memory-safety rules (double-free,
    // deep-drop-after-move, leak-at-exit, unbalanced-arms leak, drop-key mismatch) BEFORE
    // `check_all` was retired (Step 3); they now stand as verify regression tests. (check_all's
    // two structural rules — drop-of-non-resource, use-of-unbound-var — were front-end-
    // guaranteed and out of scope.)

    /// Run the verifier over a tampered, pipeline-lowered Core (fresh pipeline, one tamper).
    fn verify_tampered(
        src: &str,
        tamper: impl FnOnce(&mut Vec<CoreFn>),
    ) -> Vec<crate::verify::Finding> {
        let l = pipeline(src);
        let mut fns = l.fns.clone();
        tamper(&mut fns);
        let lw = crate::core::Lowered {
            fns,
            borrow_args: l.borrow_args,
            recinfo: l.recinfo,
            param_keys: l.param_keys,
            param_leaf: crate::fxhash::HashMap::default(),
            not_native: crate::fxhash::HashMap::default(),
            local_param_keys: crate::fxhash::HashMap::default(),
            param_scalar: crate::fxhash::HashMap::default(),
            capture_keys: crate::fxhash::HashMap::default(),
            ret_as_param: crate::fxhash::HashMap::default(),
        };
        crate::verify::verify(&lw)
    }

    /// The verifier must flag a corruption or a gate-worthy leak on the tampered Core.
    fn assert_verify_catches(src: &str, what: &str, tamper: impl FnOnce(&mut Vec<CoreFn>)) {
        let verify = verify_tampered(src, tamper);
        let fires = verify
            .iter()
            .any(|f| f.cat.is_corruption() || crate::verify::leak_gates(f));
        assert!(
            fires,
            "{what}: verify.rs must flag the injected bug, got: {verify:?}"
        );
    }

    #[test]
    fn verify_catches_double_drop() {
        assert_verify_catches(OWNED_POLY, "double-drop", |fns| {
            let f = fns.iter_mut().find(|f| f.name == "sum").unwrap();
            map_term(&mut f.body, &mut |t| {
                if let Term::Drop(v, ty, _, _, body) = t {
                    let inner = std::mem::replace(
                        body,
                        Box::new(Term::Ret(Rhs::Op(Op::Atom(Atom::Int(0))), NO_SPAN)),
                    );
                    *t = Term::Drop(
                        v.clone(),
                        ty.clone(),
                        Vec::new(),
                        NO_SPAN,
                        Box::new(Term::Drop(
                            v.clone(),
                            ty.clone(),
                            Vec::new(),
                            NO_SPAN,
                            inner,
                        )),
                    );
                }
            });
        });
    }

    #[test]
    fn verify_catches_deep_drop_after_payload_move() {
        assert_verify_catches(OWNED_POLY, "deep-drop-after-move", |fns| {
            let f = fns.iter_mut().find(|f| f.name == "sum").unwrap();
            map_term(&mut f.body, &mut |t| {
                if let Term::Drop(v, None, _, _, body) = t {
                    if let Term::Let(x, rhs, _, rest) = body.as_mut() {
                        let (x2, rhs2) = (x.clone(), rhs.clone());
                        let rest2 = std::mem::replace(
                            rest,
                            Box::new(Term::Ret(Rhs::Op(Op::Atom(Atom::Int(0))), NO_SPAN)),
                        );
                        *t = Term::Let(
                            x2,
                            rhs2,
                            NO_SPAN,
                            Box::new(Term::Drop(
                                v.clone(),
                                Some("List$Int".into()),
                                Vec::new(),
                                NO_SPAN,
                                rest2,
                            )),
                        );
                    }
                }
            });
        });
    }

    #[test]
    fn verify_catches_leak_at_return() {
        assert_verify_catches(OWNED_POLY, "leak-at-return", |fns| {
            let f = fns.iter_mut().find(|f| f.name == "sum").unwrap();
            map_term(&mut f.body, &mut |t| {
                if let Term::Drop(_, Some(_), _, _, body) = t {
                    let body = std::mem::replace(
                        body,
                        Box::new(Term::Ret(Rhs::Op(Op::Atom(Atom::Int(0))), NO_SPAN)),
                    );
                    *t = *body;
                }
            });
        });
    }

    #[test]
    fn verify_catches_unbalanced_arms() {
        assert_verify_catches(OWNED_POLY, "unbalanced-arms", |fns| {
            let f = fns.iter_mut().find(|f| f.name == "sum").unwrap();
            let mut seen = false;
            map_term(&mut f.body, &mut |t| {
                if let Term::Drop(_, Some(_), _, _, body) = t {
                    if !seen {
                        seen = true;
                        let body = std::mem::replace(
                            body,
                            Box::new(Term::Ret(Rhs::Op(Op::Atom(Atom::Int(0))), NO_SPAN)),
                        );
                        *t = *body;
                    }
                }
            });
        });
    }

    #[test]
    fn verify_catches_drop_key_mismatch() {
        assert_verify_catches(OWNED_POLY, "drop-key-mismatch", |fns| {
            let f = fns.iter_mut().find(|f| f.name == "sum").unwrap();
            map_term(&mut f.body, &mut |t| {
                if let Term::Drop(v, Some(_), _, _, body) = t {
                    let body = std::mem::replace(
                        body,
                        Box::new(Term::Ret(Rhs::Op(Op::Atom(Atom::Int(0))), NO_SPAN)),
                    );
                    *t = Term::Drop(v.clone(), Some("Wrong".into()), Vec::new(), NO_SPAN, body);
                }
            });
        });
    }

    // --- raw field loads (`loadraw s+off`): Auto-Drop's per-field drop of a heap field a `case`
    //     arm leaves as `_` (`grabBox`: `Box x _ -> x` loads slot 1 and frees it). The verifier
    //     maps the offset to ONE slot through the arm's constructor and tracks the load as an owned
    //     child — so each tamper below, invisible while a raw load cleared every slot and went
    //     untracked, is now caught. ---

    const CASE_EXTRACT_ESCAPE: &str = include_str!("../tests/fixtures/case_extract_escape.axi");

    /// Apply `edit` to the `let tmp = loadraw …` in `grabBox` (it receives the load's offset and
    /// the term after the `let`).
    fn tamper_raw_load(fns: &mut [CoreFn], edit: &mut impl FnMut(&mut i32, &mut Box<Term>)) {
        let f = fns.iter_mut().find(|f| f.name == "grabBox").unwrap();
        let mut hit = false;
        map_term(&mut f.body, &mut |t| {
            if let Term::Let(_, Rhs::Op(Op::LoadRaw(_, off)), _, body) = t {
                edit(off, body);
                hit = true;
            }
        });
        assert!(hit, "grabBox no longer has a raw field load");
    }

    #[test]
    fn verify_accepts_untampered_raw_field_load() {
        let fs = verify_tampered(CASE_EXTRACT_ESCAPE, |_| {});
        assert!(fs.is_empty(), "expected clean, got {fs:?}");
    }

    #[test]
    fn verify_catches_raw_loaded_field_never_freed() {
        assert_verify_catches(CASE_EXTRACT_ESCAPE, "raw-load leak", |fns| {
            tamper_raw_load(fns, &mut |_, body| {
                if let Term::Drop(_, _, _, _, rest) = body.as_mut() {
                    let rest = std::mem::replace(
                        rest,
                        Box::new(Term::Ret(Rhs::Op(Op::Atom(Atom::Int(0))), NO_SPAN)),
                    );
                    *body = rest;
                }
            });
        });
    }

    #[test]
    fn verify_catches_raw_loaded_field_freed_twice() {
        assert_verify_catches(CASE_EXTRACT_ESCAPE, "raw-load double free", |fns| {
            tamper_raw_load(fns, &mut |_, body| {
                if let Term::Drop(v, k, _, _, rest) = body.as_mut() {
                    let inner = std::mem::replace(
                        rest,
                        Box::new(Term::Ret(Rhs::Op(Op::Atom(Atom::Int(0))), NO_SPAN)),
                    );
                    **rest = Term::Drop(v.clone(), k.clone(), Vec::new(), NO_SPAN, inner);
                }
            });
        });
    }

    /// The `grabBox` shape over `String` fields (boxed scalars rather than `data`).
    const RAW_LOAD_STRINGS: &str = "data Pair = Pair String String\n\
        grabBox :: Int -> String\n\
        grabBox n = case Pair (showInt n) (showInt 9) of\n  Pair x _ -> x\n\
        main :: Int\nmain = strLen (grabBox 7)\n";

    /// Loading the WRONG slot (0, already moved out to `x`) leaves slot 1 occupied, so the
    /// scrutinee's flat free strands it — a leak. A load at an offset no field has moves nothing
    /// out either. (Clearing every slot on any load used to hide both.)
    #[test]
    fn verify_catches_raw_load_of_the_wrong_slot() {
        for src in [CASE_EXTRACT_ESCAPE, RAW_LOAD_STRINGS] {
            let fs = verify_tampered(src, |_| {});
            assert!(fs.is_empty(), "expected clean, got {fs:?}");
            for bad in [0, 24] {
                assert_verify_catches(src, "raw-load wrong slot", |fns| {
                    tamper_raw_load(fns, &mut |off, _| *off = bad);
                });
            }
        }
    }

    // --- Δ-2: the annotated dump locks the format (the oracle gate sorts
    //     lines, so it cannot see an annotation on the wrong line) ---

    #[test]
    fn annotated_dump_locks_format() {
        // a program that REACHES the `reverse` kernel (DCE keeps only what's used,
        // and it monomorphizes to `reverse$Int`/`reverseOnto$Int` here) — a body rich in the move/Δ
        // annotations whose PLACEMENT this test locks. The oracle sorts lines, so it
        // cannot see an annotation on the wrong line; this asserts the invariant
        // directly: annotations ride `let`/`ret` value lines, never `drop`s or headers.
        let l = pipeline("main :: Int\nmain = sum (reverse (range 1 3))\n");
        let d1 = super::dump_annotated(&l.fns, &l.borrow_args, &l.recinfo);
        let d2 = super::dump_annotated(&l.fns, &l.borrow_args, &l.recinfo);
        assert_eq!(d1, d2, "dump_annotated must be deterministic");
        // the move/Δ annotations the reverse kernel produces are present…
        assert!(d1.contains("· moves{"), "got:\n{d1}");
        assert!(d1.contains("· makes List"), "got:\n{d1}");
        assert!(
            d1.contains("call reverseOnto$Int ys") && d1.contains("con Cons y acc"),
            "got:\n{d1}"
        );
        // …and they land ONLY on value lines: never on a `drop` or a header (`… =`),
        // the exact thing the line-sorting oracle gate cannot catch.
        for line in d1.lines() {
            let t = line.trim_start();
            assert!(
                !(t.starts_with("drop ") && line.contains("; Δ")),
                "drop line carries an annotation: {line:?}"
            );
            assert!(
                !(line.trim_end().ends_with('=') && line.contains("; Δ")),
                "header carries an annotation: {line:?}"
            );
        }
        assert!(d1.contains("reverse$Int xs  =\n"), "got:\n{d1}");
    }

    // --- Δ-3, move 2: the coherence cross-check against the front-end's
    //     DropPoints (the two liveness engines must classify %1 params alike) ---

    #[test]
    fn coherence_accepts_never_used_param() {
        // `makeAndDrop b = 0`: check.rs says "dies at entry (never used)"; Δ agrees
        // — `b` is reclaimed at entry (Auto-Drop) so it is drained from `owned`.
        assert_eq!(msgs(&coherence_src(DROP_OK)), Vec::<String>::new());
    }

    #[test]
    fn coherence_accepts_borrowed_param() {
        // `sum xs = case xs of …`: check.rs says "dies after the last read";
        // Δ agrees — the Nil arm's deep drop (or the Cons shell free) drains
        // `owned` before the exit
        assert_eq!(msgs(&coherence_src(OWNED_POLY)), Vec::<String>::new());
    }

    #[test]
    fn coherence_accepts_core_reclaiming_entry_dead_param() {
        // make the Core move `b` (the front-end said it is never used):
        // `ret 0` → `ret call makeAndDrop b`. `b` still leaves `owned` (moved into
        // the call), so it IS reclaimed — coherent, like the Auto-Drop at entry.
        // (Only a param LEFT owned at the exit is a leak/drift — see the tests
        // below.)
        let errs = coherence_tampered(DROP_OK, |fns| {
            let f = fns.iter_mut().find(|f| f.name == "makeAndDrop").unwrap();
            f.body = Term::Ret(
                Rhs::Op(Op::CallDirect(
                    "makeAndDrop".into(),
                    vec![Atom::Var("b".into())],
                    None,
                )),
                NO_SPAN,
            );
        });
        assert_eq!(msgs(&errs), Vec::<String>::new());
    }

    #[test]
    fn coherence_rejects_param_never_reclaimed() {
        // a `%1` record param read only via a field selector: check.rs says it
        // "dies after the last read" and the pipeline emits `drop r : Rec`;
        // removing the drop leaves a param that never enters Δ (a field read
        // borrows without pre-inserting) — the engines now disagree
        let src = "data Rec = Rec { f :: Int }\ntakeF :: Rec %1 -> Int\ntakeF r = f r\nmain :: Int\nmain = takeF (Rec 3)\n";
        let errs = coherence_tampered(src, |fns| {
            let f = fns.iter_mut().find(|f| f.name == "takeF").unwrap();
            map_term(&mut f.body, &mut |t| {
                if let Term::Drop(_, _, _, _, body) = t {
                    let body = std::mem::replace(
                        body,
                        Box::new(Term::Ret(Rhs::Op(Op::Atom(Atom::Int(0))), NO_SPAN)),
                    );
                    *t = *body;
                }
            });
        });
        let m = msgs(&errs);
        assert!(
            m.iter().any(|s| s.contains(
                "dies after the last read per the front-end analysis but the Core never uses it"
            )),
            "got: {m:?}"
        );
    }

    // --- Δ-5: the position dimension — a `%1` drain drop must be anchored at
    //     or after the front-end death point (per-statement spans) ---

    #[test]
    fn position_accepts_drop_anchored_after_last_read() {
        // `take b = val b` in linear_move.axi: check.rs says `b` dies after the
        // last read; the pipeline anchors the drain drop at the `val b` read —
        // whose per-statement span covers the argument, so the drop sits after
        // the death point. (This used to fail while `core.rs::expr` rebuilt app
        // exprs with `head.span()`: the anchor ended before the argument, a
        // use-after-free-shaped rejection of a valid program.)
        let errs = coherence_src(LINEAR_MOVE);
        let m = msgs(&errs);
        assert!(m.is_empty(), "got: {m:?}");
    }

    #[test]
    fn position_rejects_anchor_collapsed_to_head_span() {
        // simulate the collapsed-span bug: shrink the anchored drain drop's
        // span to a 1-char window at the statement start — it now ends before
        // the death point (`b` at the end of `val b`) and the position rule
        // fires (use-after-free the classification check cannot see)
        let errs = coherence_tampered(LINEAR_MOVE, |fns| {
            let f = fns.iter_mut().find(|f| f.name == "take").unwrap();
            map_term(&mut f.body, &mut |t| {
                if let Term::Drop(v, _, _, sp, _) = t {
                    if v == "b" && *sp != NO_SPAN {
                        *sp = (sp.0, sp.0 + 1);
                    }
                }
            });
        });
        let m = msgs(&errs);
        assert!(
            m.iter()
                .any(|s| s.contains("anchored before the front-end death point")),
            "got: {m:?}"
        );
    }

    #[test]
    fn position_rule_is_strictly_after_the_death() {
        assert!(span_matches((100, 108), (103, 106)));
        assert!(!span_matches((100, 105), (106, 107)));
        assert!(!span_matches((100, 105), (105, 106)));
    }

    // --- Δ-4: the `--emit delta` debug view ---

    /// The `--emit delta` view over `src` (fresh pipeline + DropPoints).
    fn delta_view(src: &str) -> String {
        let mut diags = Diagnostics::default();
        let (module, analysis) = crate::compile_front(src, ".", &mut diags);
        let module = module.expect("front-end must compile");
        let inplace: HashSet<(usize, usize)> = analysis.inplace.iter().map(|ip| ip.span).collect();
        let l = lower_with(
            &module,
            &inplace,
            &analysis.makecon_tys,
            &analysis.array_tys,
            &analysis.integer_lits,
            &analysis.consume_native_exempt,
            &analysis.where_ret_tys,
            &analysis.where_param_tys,
            &analysis.arrows,
            false,
        );
        let lines = crate::lexer::LineMap::new(src);
        super::dump_delta(
            &l.fns,
            &l.borrow_args,
            &l.recinfo,
            &analysis.drops,
            &lines,
            src,
        )
    }

    #[test]
    fn delta_view_reports_verdicts_and_facts() {
        let v = delta_view(DROP_OK);
        // the judgment's per-function conclusions, incl. the resource-life
        // facts the annotated dump cannot show
        // `makeAndDrop b = 0` now reclaims the never-used `%1` param at entry
        // (Auto-Drop) rather than leaking it — a `drops: b` fact, not `never-used`.
        assert!(v.contains("makeAndDrop b = ok — drops: b\n"), "got:\n{v}");
        assert!(v.contains("axion_drop_List _p = ok\n"), "got:\n{v}");
        // Since DCE, the view holds only what `drop_ok.axi` reaches (its user fn +
        // the destructors it needs) — NOT the whole prelude, so the counts are small
        // and stable across prelude growth.
        assert!(
            v.contains(
                "== verdicts: 3 ok · 0 with violations · 0 skipped (hand-managed generated)\n"
            ),
            "got:\n{v}"
        );
        // `makeAndDrop`'s owned `%1` param agrees with the front-end DropPoints.
        assert!(
            v.contains(
                "== coherence (Δ-3, move 2): 1/1 `%1` params agree with the front-end DropPoints\n"
            ),
            "got:\n{v}"
        );
    }

    #[test]
    fn delta_view_is_deterministic_and_locked() {
        let v = delta_view(DROP_OK);
        assert_eq!(delta_view(DROP_OK), v, "dump_delta must be deterministic");
        // every function line carries the verdict shape `… = ok` (or violations)
        for line in v.lines().filter(|l| l.contains(" = ok")) {
            let body = line.split('=').next().unwrap().trim();
            assert!(body.contains(' '), "verdict line lacks params: {line:?}");
        }
    }

    #[test]
    fn delta_view_borrowed_param_enters_delta() {
        // `sum xs`: the borrowed `%1` param enters Δ (the Nil-arm drop drains
        // `owned`) — so it is NOT never-used, and coherence counts it as used
        let v = delta_view(OWNED_POLY);
        assert!(!v.contains("never-used %1:"), "got:\n{v}");
        // Since DCE, the owned-`%1` count tracks only the functions this fixture
        // reaches (its own consumer) — not the whole prelude — so it is small and
        // stable; all agree with the front-end DropPoints.
        assert!(
            v.contains(
                "== coherence (Δ-3, move 2): 1/1 `%1` params agree with the front-end DropPoints\n"
            ),
            "got:\n{v}"
        );
    }

    #[test]
    fn delta_view_surfaces_coherence_violations() {
        // the Δ-3 tamper that makes the Core LEAK an entry-dead param (`ret 0`
        // drops the Auto-Drop of `b`, leaving it owned at the exit): the view must
        // surface the disagreement as a violation, in sync with `--check-coherence`
        let mut diags = Diagnostics::default();
        let (module, analysis) = crate::compile_front(DROP_OK, ".", &mut diags);
        let module = module.expect("front-end must compile");
        let inplace: HashSet<(usize, usize)> = analysis.inplace.iter().map(|ip| ip.span).collect();
        let l = lower_with(
            &module,
            &inplace,
            &analysis.makecon_tys,
            &analysis.array_tys,
            &analysis.integer_lits,
            &analysis.consume_native_exempt,
            &analysis.where_ret_tys,
            &analysis.where_param_tys,
            &analysis.arrows,
            false,
        );
        let mut fns = l.fns.clone();
        let f = fns.iter_mut().find(|f| f.name == "makeAndDrop").unwrap();
        // leak the never-used `%1` param `b`: drop its Auto-Drop so it stays owned.
        f.body = Term::Ret(Rhs::Op(Op::Atom(Atom::Int(0))), NO_SPAN);
        let v = super::dump_delta(
            &fns,
            &l.borrow_args,
            &l.recinfo,
            &analysis.drops,
            &crate::lexer::LineMap::new(DROP_OK),
            DROP_OK,
        );
        assert!(v.contains("makeAndDrop b = 1 violation(s)"), "got:\n{v}");
        assert!(
            v.contains(
                "coherence: `b` dies at entry (never used) per the front-end analysis but the Core leaves it owned"
            ),
            "got:\n{v}"
        );
        assert!(
            v.contains("== verdicts: 2 ok · 1 with violations · 0 skipped"),
            "got:\n{v}"
        );
        assert!(
            v.contains("== coherence (Δ-3, move 2): 0/1 `%1` params agree"),
            "got:\n{v}"
        );
    }

    // --- F-1: per-field ownership (judgment-first) ---

    const OWNED_HEAP_FIELD: &str = "\
data Box = Box { v :: Int }
data P = P { a :: Box %1, b :: Box %1 }
takeA :: P %1 -> Int
takeA p = v (a p)
main :: Int
main = takeA (P { a = Box { v = 1 }, b = Box { v = 2 } })
";

    #[test]
    fn owned_field_read_delta_view_facts() {
        // the `--emit delta` view prints a `transferred %1-heap: …` fact
        // for the function that reads a `%1` heap field via selector.
        let v = delta_view(OWNED_HEAP_FIELD);
        assert!(v.contains("transferred %1-heap: a\n"), "got:\n{v}");
    }
}
