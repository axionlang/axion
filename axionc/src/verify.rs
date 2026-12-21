//! Drop-balance verifier — translation validation for memory safety (§soundness).
//!
//! Runs over the FINAL drop-inserted Core (`core::Lowered`) and proves, per function and
//! per path, that every heap resource is freed **exactly once** and is never used after it
//! is freed. It is a soundness *net under Auto-Drop*: a drop-insertion bug can't ship,
//! because the compiler can refuse the output. This is the corruption guarantee (double
//! free / use-after-free), mirroring the ASan gate; leaks are collected but soft (Axión
//! has intentional conservative leaks).
//!
//! Model: each tracked variable carries `owned` (an allocation THIS function must free)
//! and `borrows` (the set of resources it holds an INTERIOR pointer into — a `Field`/`get`
//! alias, transitively through constructors). A value is safe to use iff it and every
//! resource it borrows are still live; a `drop` is safe iff its target is a live *owned*
//! resource. The move/borrow/produce classification is delegated to the single authority
//! `delta::op_delta_effect` (the same one Auto-Drop uses), so the verifier checks the
//! emitted drops against that contract.

use crate::ast::Span;
use crate::core::{Atom, BorrowArgs, CPat, CoreFn, Lowered, Op, RecordInfo, Rhs, Term};
use crate::delta::op_delta_effect;
use crate::fxhash::{HashMap, HashSet};
use std::rc::Rc;

/// The operand a DIRECT interior projection returns a HEAP pointer INTO — reading a HEAP
/// field of a record. Its result aliases that operand's heap, so freeing the operand
/// dangles the result. A SCALAR field read (`field val c :: Int`) is a value copy, not an
/// alias. Array `*_get` yields a scalar element (Int/byte), and a `LoadRaw` either sits in a
/// (skipped) destructor or moves a field OUT of a `case` scrutinee (`bind_raw_field`), so
/// neither aliases here. A call is NOT an alias — a view MOVES
/// its argument instead (ownership transfers), and a normal call returns a fresh value.
fn alias_target<'a>(op: &'a Op, recinfo: &RecordInfo) -> Option<&'a Atom> {
    match op {
        Op::Field { name, rec } if recinfo.named_field_is_heap(name) => Some(rec),
        _ => None,
    }
}

/// The classification of a value produced on EITHER branch of an `if`/`case`: a resource
/// (owned, or holding interior pointers) iff some branch yields one; the borrow sets union.
fn merge_vals(rets: &[Val]) -> Val {
    // a key only if every branch agrees on it (else unknown → not cross-checked).
    let key = rets
        .first()
        .and_then(|v| v.key.clone())
        .filter(|k| rets.iter().all(|v| v.key.as_ref() == Some(k)));
    Val {
        owned: rets.iter().any(|v| v.owned),
        borrows: rets
            .iter()
            .flat_map(|v| v.borrows.iter().cloned())
            .collect(),
        dead: None,
        key,
        moved_in: false,
        share_key: None,
    }
}

/// The value an arm yields with what it borrows from values made in the arm (gone after it:
/// `let t = field hr h in ret field rs t`) followed back to values alive before it (`h`): an
/// alias of an arm-local alias dies with the outer value it points into, not with a name the
/// join forgets.
fn resolve_arm_borrows(mut v: Val, exit: &State, base: &State) -> Val {
    let mut out: HashSet<String> = HashSet::default();
    let mut todo: Vec<String> = v.borrows.iter().cloned().collect();
    let mut seen: HashSet<String> = HashSet::default();
    while let Some(b) = todo.pop() {
        if !seen.insert(b.clone()) {
            continue;
        }
        let local = !base.contains_key(&b);
        match exit.get(&b) {
            Some(bv) if local && !bv.owned && !bv.borrows.is_empty() => {
                todo.extend(bv.borrows.iter().cloned());
            }
            _ => {
                out.insert(b);
            }
        }
    }
    v.borrows = out;
    v
}

/// Arms some of which yield an owned value and others an interior alias (not owned, borrowing):
/// the (least) resource such an alias points into. `None` when the arms agree.
fn mixed_root(rets: &[Val]) -> Option<String> {
    if !rets.iter().any(|v| v.owned) {
        return None;
    }
    rets.iter()
        .filter(|v| !v.owned)
        .flat_map(|v| v.borrows.iter())
        .min()
        .cloned()
}

/// A verifier finding. The corruption categories are the hard guarantee; `Leak` is soft.
#[derive(Clone, Debug)]
pub struct Finding {
    pub cat: Cat,
    pub func: String,
    pub var: String,
    pub span: Span,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Cat {
    /// `drop x` where `x` was already freed on this path.
    DoubleFree,
    /// a value (or a resource it borrows into) used after it was freed / moved out.
    UseAfterFree,
    /// `drop x` where `x` is an interior alias, not an owned allocation.
    DropOfAlias,
    /// two paths reaching a join disagree on which resources are still live.
    Unbalanced,
    /// `drop x` with a reclaimer that does not match `x`'s type — freeing a boxed `Integer`
    /// or `String` with the wrong key (a flat `free` of a bignum/string, or a mismatched
    /// tagged reclaimer) → a bad-free / leak the balance analysis alone can't see.
    WrongDropKey,
    /// one owned (linear) value handed to two owners at once (`tuple x x`, or a generic
    /// `dup x = (x, x)` instantiated at a heap type) — a double free once both are reclaimed.
    /// A program error, not an Auto-Drop one: a heap value cannot be duplicated without a copy.
    Duplicated,
    /// a heap field read from a BORROWED parameter (`field xs s`, an alias of the caller's
    /// value) built into a new value (`Cons v (xs s)`, a tuple, a record, an update): the new value
    /// — returned, stored or freed — owns a piece the caller frees too. Auto-Drop copies such a
    /// read (`copy_embedded_field_reads`); this finds one it did not.
    EmbeddedBorrow,
    /// a value handed to code for another type: an argument whose type key differs from the
    /// callee's parameter key (`copy~$String xss` with `xss : List (List String)`), or a `drop`
    /// whose destructor key differs from the value's own. The value would be copied, read or
    /// freed as the wrong type (the clone-selection class: `map$String` called on a
    /// `List (List String)`), which the balance analysis cannot see.
    TypeMismatch,
    /// an owned resource still live at a `ret` and not returned — a (soft) leak.
    Leak,
}

impl Cat {
    /// The hard guarantee: a corruption finding means Auto-Drop emitted unsafe code.
    pub fn is_corruption(self) -> bool {
        matches!(
            self,
            Cat::DoubleFree
                | Cat::UseAfterFree
                | Cat::DropOfAlias
                | Cat::Unbalanced
                | Cat::WrongDropKey
                | Cat::Duplicated
                | Cat::EmbeddedBorrow
                | Cat::TypeMismatch
        )
    }
}

/// `true` if a leak finding should GATE native compilation — a heap resource nothing frees.
/// Every function is gated, the compiler-synthesized session/parmap state machines (`*$step`)
/// included: their tasks own and reclaim what they create (`SessOwn`), so a leak there is a bug,
/// not a documented residual. (Polymorphic-element leaks are suppressed upstream via
/// `leak_exempt`, so they never reach here.)
pub fn leak_gates(f: &Finding) -> bool {
    f.cat == Cat::Leak
}

/// The type CONSTRUCTOR of a mono/destructor key: the segment before the first `$` argument
/// separator (`List$Int` → `List`, `Either$Int$Int` → `Either`, `Integer` → `Integer`). Used
/// by the drop-key cross-check so generic-vs-mono naming (`List` ↔ `List$Int`) is not treated
/// as a mismatch — only a genuinely different constructor is.
fn ctor_base(key: &str) -> &str {
    key.split_once('$').map_or(key, |(base, _)| base)
}

/// `true` if a container mono key's ELEMENT is a heap resource — `List$Integer`/`List$String`/
/// `List$List$Int` (nested)/`List$tuple$…` yes, `List$Int`/`List$Bool` (scalar) no. Keys with
/// no element separator (a bare `List`, or a scalar `Integer` itself) are conservatively NOT
/// heap-gated (avoids over-flagging when the concrete element is unknown). Used to apply the
/// element-alias double-free check only where a shared element would actually be freed twice.
fn key_elem_is_heap(key: &str) -> bool {
    match key.split_once('$') {
        Some((_, elem)) => !matches!(elem, "Int" | "Float" | "Bool" | "Char"),
        None => false,
    }
}

/// Per-variable resource state.
#[derive(Clone, Default, PartialEq, Eq, Debug)]
struct Val {
    /// this variable names an allocation this function is responsible for freeing.
    owned: bool,
    /// resources it holds an interior pointer into (must outlive every use of it).
    borrows: HashSet<String>,
    /// `Some` once the resource is freed (`DoubleFree` origin) or moved out — using it,
    /// or anything borrowing it, afterwards is a use-after-free.
    dead: Option<Cat>,
    /// the value's DEFINITE reclaim key when known (`Some("Integer")` → `axion_bignum_free`,
    /// `Some("String")` → `axion_str_drop`, a mono destructor key otherwise) — from its producer
    /// (`delta::Res.key`), inherited through aliases, or resolved for a case-extracted field.
    /// Drives the drop-key cross-check (`do_drop`): freeing a value with the wrong reclaimer is a
    /// bad-free / leak the balance analysis alone can't see. `None` = unknown → not cross-checked.
    key: Option<String>,
    /// a heap parameter the caller MOVED in (absent from `ba`, so the caller does not free it)
    /// without a `%1` drop obligation here: this function may hand it on, but only ONCE. A
    /// second move gives two owners the same allocation (a double free).
    moved_in: bool,
    /// the value's full mono type key when known, for the element-SHARING analysis only
    /// (`field_shares`): a field of an owned scrutinee gets it from the scrutinee's key even where
    /// `key` stays `None` (no tagged reclaimer), so sharing is followed through nested values
    /// (`Just p`, then `(x, y)` out of `p`). Never used for reclamation.
    share_key: Option<String>,
}

/// The resource state at a program point: each tracked variable's `Val`.
///
/// A persistent map, so the copy each arm of a `case` is checked on costs nothing, with a log of
/// the names written (shared between copies, newest first), so the join after the arms reconciles
/// only what they changed: a long chain of two-arm cases (`<-?` binds) used to copy and re-merge
/// the whole state at every bind.
///
/// A join also changes values no arm wrote: one owned and freed (or moved) comes out of it not
/// owned (`merge`). So such a value is kept in a layer of its own, `owned_dead`, over its joined
/// form in `map`, and a join drops the whole layer at once: in a chain that frees each bind's
/// value, the values freed so far no longer cost every later join. `owned_live` names the owned
/// values still live, the ones a leak check reads (`leak_check`).
#[derive(Clone, Default)]
struct State {
    map: crate::pmap::PMap<Rc<Val>>,
    owned_dead: crate::pmap::PMap<Rc<Val>>,
    owned_live: crate::pmap::PMap<()>,
    writes: Names,
}

/// A persistent list of names, newest first.
type Names = Option<Rc<NameNode>>;

struct NameNode {
    name: String,
    next: Names,
}

impl State {
    fn new() -> Self {
        Self::default()
    }

    fn get(&self, k: &str) -> Option<&Val> {
        self.owned_dead
            .get(k)
            .or_else(|| self.map.get(k))
            .map(|v| &**v)
    }

    fn contains_key(&self, k: &str) -> bool {
        self.map.contains_key(k)
    }

    fn insert(&mut self, k: String, v: Val) {
        if v.owned && v.dead.is_none() {
            self.owned_live.insert(k.clone(), ());
        } else {
            self.owned_live.remove(&k);
        }
        if v.owned && v.dead.is_some() {
            // its form after a join, which `join_all` reveals
            let joined = Val {
                owned: false,
                ..v.clone()
            };
            self.map.insert(k.clone(), Rc::new(joined));
            self.owned_dead.insert(k.clone(), Rc::new(v));
        } else {
            self.owned_dead.remove(&k);
            self.map.insert(k.clone(), Rc::new(v));
        }
        self.writes = Some(Rc::new(NameNode {
            name: k,
            next: self.writes.take(),
        }));
    }

    /// `k`'s value to change in place: written back (and logged) when the guard goes.
    fn get_mut(&mut self, k: &str) -> Option<ValMut<'_>> {
        let old = self.owned_dead.get(k).or_else(|| self.map.get(k))?.clone();
        let val = (*old).clone();
        Some(ValMut {
            st: self,
            key: k.to_string(),
            old,
            val,
        })
    }

    /// Every binding, in name order.
    fn iter(&self) -> impl Iterator<Item = (&str, &Val)> {
        self.map
            .iter()
            .map(|(k, v)| (k, &**self.owned_dead.get(k).unwrap_or(v)))
    }

    /// What a join does to every value it does not reconcile: an owned value that is dead is no
    /// longer owned.
    fn join_all(&mut self) {
        self.owned_dead = crate::pmap::PMap::default();
    }

    /// The names written in this state since `since` (a state it was copied from), newest first.
    fn written_since<'a>(&'a self, since: &State) -> impl Iterator<Item = &'a str> {
        let stop = since.writes.as_ref().map(Rc::as_ptr);
        let mut cur = self.writes.as_ref();
        std::iter::from_fn(move || {
            let n = cur?;
            if Some(Rc::as_ptr(n)) == stop {
                return None;
            }
            cur = n.next.as_ref();
            Some(n.name.as_str())
        })
    }
}

/// A value of a `State` being changed (`State::get_mut`).
struct ValMut<'a> {
    st: &'a mut State,
    key: String,
    old: Rc<Val>,
    val: Val,
}

impl std::ops::Deref for ValMut<'_> {
    type Target = Val;
    fn deref(&self) -> &Val {
        &self.val
    }
}

impl std::ops::DerefMut for ValMut<'_> {
    fn deref_mut(&mut self) -> &mut Val {
        &mut self.val
    }
}

impl Drop for ValMut<'_> {
    fn drop(&mut self) {
        if *self.old != self.val {
            let val = std::mem::take(&mut self.val);
            self.st.insert(std::mem::take(&mut self.key), val);
        }
    }
}

/// Per-function alias summary: parameter indices whose INTERIOR the function's return
/// holds a pointer into — a PURE interior alias (`grab w = inner w` → `{0}`). A whole-value
/// passthrough (`append xs ys = … ret ys …`) is NOT recorded: it returns ownership, not a
/// borrow, so the caller frees the result once. Consumed at call sites to make a call's
/// result inherit the aliasing of its arguments — the INTERPROCEDURAL alias-escape (`grab`)
/// the per-function analysis can't see alone.
type Summaries = HashMap<String, HashSet<usize>>;

/// Which of the two verifier passes is running, controlling how deeply constructor operands
/// are tracked as interior aliases. `track_fields` = follow a borrowed scrutinee's extracted
/// fields (needed to spot an interior escape); `poly_elem` = additionally propagate borrows
/// through POLYMORPHIC constructors (no concrete drop slot) — used ONLY while computing the
/// element-alias summary, so a generic `take`'s `Cons y ys` records that it embeds a borrowed
/// element. The CHECK pass runs with `poly_elem` off and applies that summary at call sites.
#[derive(Clone, Copy)]
struct PassMode {
    track_fields: bool,
    poly_elem: bool,
}

/// `AXION_LEAK_STRICT=poly` switches off the one remaining leak exemption (a polymorphic field
/// whose type stays unresolved in a generic body): a measurement hook.
fn strict_leaks(class: &str) -> bool {
    std::env::var("AXION_LEAK_STRICT").is_ok_and(|v| v == "all" || v.split(',').any(|c| c == class))
}

fn is_generated(name: &str) -> bool {
    // `axion_drop_*` destructors and `axion_copy_*` deep-copiers (R-5) both manage
    // memory by hand (raw load/store/alloc), outside the Auto-Drop reclamation the
    // verifier checks — so they are skipped, exactly like the hand-written runtime.
    // …and the helpers of an `Array` with heap elements (`axion_arrop_*`), likewise by hand.
    name.starts_with("axion_drop_")
        || name.starts_with("axion_copy_")
        || name.starts_with(crate::core::ARROP)
}

/// Per-function: the param indices the function OWNS-AND-FREES — a `Drop(param, Some key, …)` on a
/// formal parameter anywhere in the body (`insert_drops`' `%1` frees and `reclaim_cond_escape`'s
/// synthesized drops both). `consume` uses this to flag passing a BORROWED container element to a
/// callee that frees it: the owner's later deep-drop of the container then double-frees that
/// element. Keyed on a real free (a `Drop` with a reclaimer), not a move-out (which escapes,
/// never freed), so a callee that merely embeds/returns the arg is not implicated.
pub fn frees_heap_params(fns: &[CoreFn]) -> HashMap<String, HashSet<usize>> {
    fn scan(t: &crate::core::Term, idx: &HashMap<&str, usize>, out: &mut HashSet<usize>) {
        use crate::core::{Rhs, Term};
        let rhs = |r: &Rhs, out: &mut HashSet<usize>| match r {
            Rhs::Op(_) => {}
            Rhs::If(_, a, b) => {
                scan(a, idx, out);
                scan(b, idx, out);
            }
            Rhs::Case(_, arms) => {
                for (_, b) in arms {
                    scan(b, idx, out);
                }
            }
        };
        match t {
            Term::Let(_, r, _, b) => {
                rhs(r, out);
                scan(b, idx, out);
            }
            Term::Drop(v, k, _, _, b) => {
                if k.is_some() {
                    if let Some(&i) = idx.get(v.as_str()) {
                        out.insert(i);
                    }
                }
                scan(b, idx, out);
            }
            Term::Ret(r, _) => rhs(r, out),
        }
    }
    let mut out = HashMap::default();
    for f in fns {
        let idx: HashMap<&str, usize> = f
            .params
            .iter()
            .enumerate()
            .map(|(i, p)| (p.as_str(), i))
            .collect();
        let mut s = HashSet::default();
        scan(&f.body, &idx, &mut s);
        if !s.is_empty() {
            out.insert(f.name.clone(), s);
        }
    }
    out
}

/// Per function, its BORROWED parameters whose pieces (what a `case` takes out of one, at any
/// depth, or a `let` alias of one) it hands to a closure call, directly or through a callee's
/// such position (`zip xs ys = zipWith (\\a b -> (a, b)) xs ys`). A closure owns what it is
/// given (the closure ABI), and the generic body cannot copy a value of unknown type: at a heap
/// element type the closure frees, or keeps, a piece its owner frees too. A clone at the
/// element's type copies it first (`copy_closure_call_params`), so it never appears here.
pub fn closure_lent_params(fns: &[CoreFn], ba: &BorrowArgs) -> HashMap<String, HashSet<usize>> {
    use crate::core::{CPat, Rhs, Term};
    fn bind(p: &CPat, d: &mut HashSet<String>) {
        match p {
            CPat::Var(n) => {
                d.insert(n.clone());
            }
            CPat::Tuple(ps) | CPat::Con(_, ps) => ps.iter().for_each(|q| bind(q, d)),
            CPat::Int(_) | CPat::Wild => {}
        }
    }
    fn op_lends(op: &Op, d: &HashSet<String>, out: &HashMap<String, HashSet<usize>>) -> bool {
        let given = |a: &Atom| matches!(a, Atom::Var(v) if d.contains(v));
        match op {
            Op::CallClosure(_, args, _) => args.iter().any(given),
            Op::CallDirect(g, args, _) => out.get(g).is_some_and(|ps| {
                args.iter()
                    .enumerate()
                    .any(|(j, a)| ps.contains(&j) && given(a))
            }),
            _ => false,
        }
    }
    fn rhs_lends(r: &Rhs, d: &mut HashSet<String>, out: &HashMap<String, HashSet<usize>>) -> bool {
        match r {
            Rhs::Op(op) => op_lends(op, d, out),
            Rhs::If(_, a, b) => lends(a, d, out) | lends(b, d, out),
            Rhs::Case(sc, arms) => {
                let piece = matches!(sc, Atom::Var(v) if d.contains(v));
                let mut hit = false;
                for (p, b) in arms {
                    if piece {
                        bind(p, d);
                    }
                    hit |= lends(b, d, out);
                }
                hit
            }
        }
    }
    fn lends(t: &Term, d: &mut HashSet<String>, out: &HashMap<String, HashSet<usize>>) -> bool {
        match t {
            Term::Let(x, r, _, b) => {
                if let Rhs::Op(Op::Atom(Atom::Var(v))) = r {
                    if d.contains(v) {
                        d.insert(x.clone());
                    }
                }
                rhs_lends(r, d, out) | lends(b, d, out)
            }
            Term::Drop(_, _, _, _, b) => lends(b, d, out),
            Term::Ret(r, _) => rhs_lends(r, d, out),
        }
    }
    let mut out: HashMap<String, HashSet<usize>> = HashMap::default();
    loop {
        let mut changed = false;
        for f in fns {
            let Some(borrowed) = ba.get(&f.name) else {
                continue;
            };
            for (i, p) in f.params.iter().enumerate() {
                if !borrowed.contains(&i) || out.get(&f.name).is_some_and(|s| s.contains(&i)) {
                    continue;
                }
                let mut d: HashSet<String> = HashSet::default();
                d.insert(p.clone());
                if lends(&f.body, &mut d, &out) {
                    out.entry(f.name.clone()).or_default().insert(i);
                    changed = true;
                }
            }
        }
        if !changed {
            return out;
        }
    }
}

/// The borrow name of the heap fields a by-copy update shares with its base `b`.
/// Is the next whole use of `src` in the straight run `t` an update of it replacing the field
/// `name` (`let a = Cons k (xs s2); ret s2 { xs = a }`)? Field reads of it may come between.
fn update_replaces(src: &str, name: &str, t: &Term) -> bool {
    let only = HashSet::from_iter([src.to_string()]);
    let is_src = |a: &Atom| matches!(a, Atom::Var(v) if v == src);
    let replaces = |op: &Op| match op {
        Op::UpdateRecord { base, fields, .. } => {
            is_src(base)
                && fields.iter().any(|(n, _)| n == name)
                && !fields.iter().any(|(_, a)| is_src(a))
        }
        _ => false,
    };
    let mut t = t;
    loop {
        match t {
            Term::Let(_, Rhs::Op(op), _, rest) => {
                if replaces(op) {
                    return true;
                }
                if !matches!(op, Op::Field { rec, .. } if is_src(rec))
                    && crate::core::op_mentions_any(op, &only)
                {
                    return false;
                }
                t = rest;
            }
            Term::Let(_, r, _, rest) => {
                if crate::core::rhs_mentions_any(r, &only) {
                    return false;
                }
                t = rest;
            }
            Term::Drop(d, _, _, _, rest) => {
                if d == src {
                    return false;
                }
                t = rest;
            }
            Term::Ret(Rhs::Op(op), _) => return replaces(op),
            Term::Ret(..) => return false,
        }
    }
}

/// Does one of `borrows` lead, through interior aliases (a field of a field), to a live value
/// owned here? `depth` bounds the walk.
fn owned_root(borrows: &HashSet<String>, st: &State, depth: usize) -> bool {
    borrows.iter().any(|w| {
        st.get(w).is_some_and(|wv| {
            wv.dead.is_none() && (wv.owned || depth > 0 && owned_root(&wv.borrows, st, depth - 1))
        })
    })
}

fn shared_name(b: &str, slot: usize) -> String {
    format!("{b}#shared{slot}")
}

/// Does `v` still share field slot `i` with a record it was updated from (a live `b#sharedI`
/// borrow): then that record's owner, not `v`, frees the slot.
fn shares_slot(st: &State, v: &str, i: usize) -> bool {
    let suffix = format!("#shared{i}");
    st.get(v)
        .is_some_and(|val| val.borrows.iter().any(|w| w.ends_with(&suffix)))
}

/// Is borrow `w` dangling? A `b#sharedI` borrow (field slot I of `b`, not yet released) lives
/// exactly as long as `b`.
fn borrow_dead(st: &State, w: &str) -> bool {
    let target = w.split_once("#shared").map_or(w, |(b, _)| b);
    st.get(target).is_some_and(|v| v.dead.is_some())
}

/// The base variable of a record update (empty for anything else).
fn b_of(op: &Op) -> &str {
    match op {
        Op::UpdateRecord {
            base: Atom::Var(b), ..
        } => b,
        _ => "",
    }
}

/// Verify every function of a lowered module; returns all findings (corruption + leak).
pub fn verify(lowered: &Lowered) -> Vec<Finding> {
    crate::phase_mark("(before the verifier)");
    let r = verify_some(lowered, &|_| true);
    crate::phase_mark("drop verifier");
    r
}

/// [`verify`] over the functions `check` selects (the summaries still read the whole program).
pub fn verify_some(lowered: &Lowered, check: &dyn Fn(&str) -> bool) -> Vec<Finding> {
    // With the signature keys, a borrowed tuple's fields resolve to their types, so a function
    // that returns a SCALAR field (`sndof t = case t of (a, b) -> b`) is not summarized as
    // returning a pointer into its tuple. (The lowering's own summary runs before the keys
    // exist; the difference is only ever a scalar result, which nothing frees.)
    let (summaries, elem_aliases) = compute_summaries(
        &lowered.fns,
        &lowered.borrow_args,
        &lowered.recinfo,
        &lowered.param_keys,
    );
    // R-1/V-1: the whole-value param-return relation, consumed by the CHECK pass so the
    // verifier catches the conditional-param-return alias on its own (a sound net).
    let ret_alias = ret_alias_summary(&lowered.fns);
    let frees_heap = frees_heap_params(&lowered.fns);
    let lent = if std::env::var_os("AXION_NO_CLOSURE_LENT_CHECK").is_none() {
        closure_lent_params(&lowered.fns, &lowered.borrow_args)
    } else {
        HashMap::default()
    };
    CLOSURE_LENT.with(|c| *c.borrow_mut() = lent);
    let mut out = type_mismatches(lowered, check);
    out.extend(returned_captures(lowered, check));
    for f in &lowered.fns {
        if is_generated(&f.name) || !check(&f.name) {
            continue;
        }
        run_fn(
            f,
            &lowered.borrow_args,
            &lowered.recinfo,
            &summaries,
            &elem_aliases,
            &ret_alias,
            &frees_heap,
            &lowered.param_keys,
            &lowered.param_leaf,
            PassMode {
                track_fields: true,
                poly_elem: false,
            },
            Some(&mut out),
            None,
        );
    }
    out
}

/// A closure call's result is its caller's (the closure ABI: the caller frees it), but a closure
/// only borrows its captures (its cell holds them for the next call, or the scope that made it
/// frees them). So a closure that returns a capture whole, or a heap field a `case` took out of
/// one, directly or under a `let` name, hands its caller a value someone else frees too
/// (`\_ -> s`, `\_ -> case b of Box s _ -> s`, where Auto-Drop returns a copy). The captures'
/// keys come from the sites that build the closure (`Lowered::capture_keys`): a scalar is a
/// copied value and fine; with no keys known, every capture returned whole is flagged.
fn returned_captures(lowered: &Lowered, check: &dyn Fn(&str) -> bool) -> Vec<Finding> {
    fn tails(t: &Term, names: &mut HashSet<String>, out: &mut Vec<(String, Span)>) {
        match t {
            Term::Let(x, rhs, _, b) => {
                if let Rhs::Op(Op::Atom(Atom::Var(v))) = rhs {
                    if names.contains(v) {
                        names.insert(x.clone());
                    }
                }
                tails(b, names, out);
            }
            Term::Drop(_, _, _, _, b) => tails(b, names, out),
            Term::Ret(Rhs::Op(Op::Atom(Atom::Var(v))), sp) if names.contains(v) => {
                out.push((v.clone(), *sp));
            }
            Term::Ret(Rhs::Op(_), _) => {}
            Term::Ret(Rhs::If(_, a, b), _) => {
                tails(a, &mut names.clone(), out);
                tails(b, &mut names.clone(), out);
            }
            Term::Ret(Rhs::Case(_, arms), _) => {
                for (_, a) in arms {
                    tails(a, &mut names.clone(), out);
                }
            }
        }
    }
    let mut out = Vec::new();
    for f in &lowered.fns {
        if !f.is_closure || f.captures.is_empty() || !check(&f.name) {
            continue;
        }
        let keys = lowered.capture_keys.get(&f.name);
        let mut names: HashSet<String> = f
            .captures
            .iter()
            .filter(|c| !keys.is_some_and(|k| matches!(k.get(*c), Some(None))))
            .cloned()
            .collect();
        if let Some(keys) = keys {
            let mut heap: HashMap<String, String> = keys
                .iter()
                .filter_map(|(c, k)| Some((c.clone(), k.clone()?)))
                .collect();
            crate::core::interior_binder_keys(&f.body, &lowered.recinfo, &mut heap);
            names.extend(heap.into_keys());
        }
        let mut found = Vec::new();
        tails(&f.body, &mut names, &mut found);
        for (var, span) in found {
            out.push(Finding {
                cat: Cat::DropOfAlias,
                func: f.name.clone(),
                var,
                span,
            });
        }
    }
    out
}

/// The DUAL of the `consume` finding, as a reusable analysis over ANY Core (pre- or post-drop — the
/// interior-alias tracking is drop-independent): for each function, the param indices that RECEIVE a
/// borrowed container element at some call site anywhere in the module. `reclaim_cond_escape`'s
/// seeding consults this to never reclaim such a param (whose free would double-free the owner's
/// structure — the `axpass show` / `borrowed_list_elem_consume` class), while still reclaiming every
/// genuinely-owned `String` param (accumulators). Runs the same CHECK-mode pass `verify` uses, in a
/// collection sink; `frees_heap` is empty (the collection records every borrowed interior, not only
/// freed ones, so it does not depend on inserted drops).
pub fn borrowed_elem_params(
    fns: &[CoreFn],
    ba: &BorrowArgs,
    recinfo: &RecordInfo,
) -> HashMap<String, HashSet<usize>> {
    borrowed_elem_params_with(fns, ba, recinfo, &alias_summaries(fns, ba, recinfo))
}

/// The alias summaries of a program as `borrow_return_summary` and `borrowed_elem_params` read
/// them, so a caller asking both of the same program computes them once (`cached_summaries`).
#[derive(Clone, PartialEq, Eq, Debug)]
pub struct AliasSummaries {
    sums: Summaries,
    elem: ElemAliases,
}

pub fn alias_summaries(fns: &[CoreFn], ba: &BorrowArgs, recinfo: &RecordInfo) -> AliasSummaries {
    let (sums, elem) = compute_summaries(fns, ba, recinfo, &HashMap::default());
    AliasSummaries { sums, elem }
}

/// The summaries of `fns` and `ba` kept in `cache`, computed when it is empty: the caller empties
/// it whenever it changes either. Debug builds (and AXION_CHECK_SUMMARIES) compute them again and
/// check a kept answer is still the one they give.
pub fn cached_summaries<'a>(
    cache: &'a mut Option<AliasSummaries>,
    fns: &[CoreFn],
    ba: &BorrowArgs,
    recinfo: &RecordInfo,
) -> &'a AliasSummaries {
    if let Some(kept) = cache.as_ref() {
        if check_summaries() {
            assert!(
                *kept == alias_summaries(fns, ba, recinfo),
                "verify: kept alias summaries no longer match the program"
            );
        }
    }
    cache.get_or_insert_with(|| alias_summaries(fns, ba, recinfo))
}

impl AliasSummaries {
    /// The interprocedural alias summary as a REUSABLE analysis over ANY Core (pre- or
    /// post-drop — a function's return classification is drop-independent), keyed to the
    /// functions that actually return a borrow (non-empty entries only). The lowering pass
    /// consumes this to null the ownership annotation on calls to a borrow-returning function,
    /// so Auto-Drop stops freeing a borrowed result (the `grab w = inner w` class); the
    /// verifier then re-derives its own summary from the emitted Core and CHECKS the outcome.
    pub fn borrow_return_summary(&self) -> Summaries {
        let mut sums = self.sums.clone();
        sums.retain(|_, params| !params.is_empty());
        sums
    }
}

/// `borrowed_elem_params` from summaries already computed for `fns` and `ba`.
pub fn borrowed_elem_params_with(
    fns: &[CoreFn],
    ba: &BorrowArgs,
    recinfo: &RecordInfo,
    sums: &AliasSummaries,
) -> HashMap<String, HashSet<usize>> {
    let (summaries, elem_aliases) = (&sums.sums, &sums.elem);
    let ret_alias = ret_alias_summary(fns);
    let no_fh: HashMap<String, HashSet<usize>> = HashMap::default();
    let no_pk: HashMap<String, Vec<Option<String>>> = HashMap::default();
    let mut sink: HashMap<String, HashSet<usize>> = HashMap::default();
    for f in fns {
        if is_generated(&f.name) {
            continue;
        }
        run_fn(
            f,
            ba,
            recinfo,
            summaries,
            elem_aliases,
            &ret_alias,
            &no_fh,
            &no_pk,
            &no_pk,
            PassMode {
                track_fields: true,
                poly_elem: false,
            },
            None,
            Some(&mut sink),
        );
    }
    sink
}

// ---- R-1: whole-value param-return relation (call-site-ownership.md) --------------------
//
// `ret_alias(g)` = the PARAMETER indices whose whole value `g`'s result may BE, on ANY path —
// following var renames, `if`/`case` branches, and direct calls to other alias-returning
// functions (a monotone fixpoint). It is DECOUPLED from ownership: `condRet x = if c then x
// else fresh` → {1} even though the return is "owned" on the fresh branch — the blind spot
// `borrow_return_summary` has via `rv.owned = any(branch owned)` (verify.rs `merge_vals`),
// which is exactly why `condRet` UAF'd but `orDefault` (param-OR-param) did not.
//
// This is the RAW relation (append→{1}, id→{0} are included even though they are consuming
// passthroughs); the call-site pass (R-2) intersects it with caller-side argument LIVENESS to
// copy ONLY on genuine reuse — so an accumulator (never reused) is never copied. R-1 is
// analysis-only: nothing consumes this yet, so it cannot affect codegen (judgment-first).

/// The params a value (an [`Op`]) may BE, given the current per-var alias environment and the
/// in-progress cross-function summary.
fn ra_op(
    op: &Op,
    summary: &HashMap<String, HashSet<usize>>,
    env: &HashMap<String, HashSet<usize>>,
) -> HashSet<usize> {
    match op {
        // a var: whatever it is a param-alias of (a param maps to its own index).
        Op::Atom(Atom::Var(v)) => env.get(v).cloned().unwrap_or_default(),
        // a direct call returns param `i` of ITS args for each `i ∈ ret_alias(callee)`; the
        // result is then whatever THAT arg may be (interprocedural chaining).
        Op::CallDirect(g, args, _) => {
            let mut out = HashSet::default();
            if let Some(callee) = summary.get(g) {
                for &j in callee {
                    if let Some(Atom::Var(a)) = args.get(j) {
                        if let Some(s) = env.get(a) {
                            out.extend(s);
                        }
                    }
                }
            }
            out
        }
        // anything else (fresh producer, constructor, primitive, closure call) is not a
        // whole-value param alias.
        _ => HashSet::default(),
    }
}

/// The params a `Term`'s RESULT may BE. Threads `env` (var → param-alias set) through the
/// `let` spine; unions the branches of a tail/value `if`/`case`.
fn ra_term(
    t: &Term,
    summary: &HashMap<String, HashSet<usize>>,
    env: &mut HashMap<String, HashSet<usize>>,
) -> HashSet<usize> {
    match t {
        Term::Let(x, rhs, _, body) => {
            let xs = ra_rhs(rhs, summary, env);
            env.insert(x.clone(), xs);
            ra_term(body, summary, env)
        }
        Term::Drop(_, _, _, _, body) => ra_term(body, summary, env),
        Term::Ret(rhs, _) => ra_rhs(rhs, summary, env),
    }
}

fn ra_rhs(
    rhs: &Rhs,
    summary: &HashMap<String, HashSet<usize>>,
    env: &mut HashMap<String, HashSet<usize>>,
) -> HashSet<usize> {
    match rhs {
        Rhs::Op(op) => ra_op(op, summary, env),
        Rhs::If(_, a, b) => {
            let mut sa = ra_term(a, summary, env);
            let sb = ra_term(b, summary, env);
            sa.extend(sb);
            sa
        }
        Rhs::Case(_, arms) => {
            let mut out = HashSet::default();
            for (_, arm) in arms {
                out.extend(ra_term(arm, summary, env));
            }
            out
        }
    }
}

thread_local! {
    /// [`closure_lent_params`] of the compilation being checked (set by `verify_some`)
    static CLOSURE_LENT: std::cell::RefCell<HashMap<String, HashSet<usize>>> =
        std::cell::RefCell::new(HashMap::default());
}

thread_local! {
    /// The functions whose declared result is a scalar (`Int`, `Float`, `Bool`, `Char`, `()`, an
    /// enum), set by the lowering (`set_scalar_results`): such a result is a value, never a pointer
    /// into an argument, whatever the body returns (`headOr d xs` over a `List Int` returns an
    /// element of `xs` — a number).
    static SCALAR_RESULTS: std::cell::RefCell<HashSet<String>> =
        std::cell::RefCell::new(HashSet::default());
}

thread_local! {
    /// The start offsets of the expressions whose type inference DEFAULTED (a variable nothing
    /// constrains → `Int`: `let y = Nothing` used at `Maybe (Int, String)`, a clone
    /// `mapDelete$String$Int` building a generalized `let m1`): such a value holds no element of
    /// that variable's type, so its key's arguments say nothing about the value, only its
    /// constructor does (`type_mismatches`).
    static DEFAULTED: std::cell::RefCell<HashSet<usize>> =
        std::cell::RefCell::new(HashSet::default());
}

/// Forgets the defaulted expressions (a new inference starts).
pub fn reset_defaulted() {
    DEFAULTED.with(|s| s.borrow_mut().clear());
}

/// Records an expression (by its span) whose type inference defaulted (see `DEFAULTED`).
pub fn note_defaulted(sp: Span) {
    DEFAULTED.with(|s| s.borrow_mut().insert(sp.0));
}

fn is_defaulted(sp: Span) -> bool {
    DEFAULTED.with(|s| s.borrow().contains(&sp.0))
}

/// Records the functions with a scalar declared result (see `SCALAR_RESULTS`), for the
/// compilation about to be lowered and checked.
pub fn set_scalar_results(names: HashSet<String>) {
    SCALAR_RESULTS.with(|s| *s.borrow_mut() = names);
}

/// Does `f` (or the function it is a compiler-made copy of: `f$own0`, `f$bce`, …) return a scalar?
fn returns_scalar(f: &str) -> bool {
    let base = f.split('$').next().unwrap_or(f);
    SCALAR_RESULTS.with(|s| {
        let s = s.borrow();
        s.contains(f) || s.contains(base)
    })
}

/// R-1 of [`docs/call-site-ownership.md`]: compute `ret_alias` for every function (non-empty
/// entries only), to a monotone fixpoint over the call graph.
pub fn ret_alias_summary(fns: &[CoreFn]) -> HashMap<String, HashSet<usize>> {
    let mut summary: HashMap<String, HashSet<usize>> = HashMap::default();
    loop {
        let mut changed = false;
        for f in fns {
            // a scalar result is a value, not a pointer into an argument
            if is_generated(&f.name) || returns_scalar(&f.name) {
                continue;
            }
            let mut env: HashMap<String, HashSet<usize>> = HashMap::default();
            for (i, p) in f.params.iter().enumerate() {
                env.insert(p.clone(), HashSet::from_iter([i]));
            }
            let res = ra_term(&f.body, &summary, &mut env);
            if !res.is_empty() && summary.get(&f.name) != Some(&res) {
                // grow monotonically (union with any prior entry).
                let e = summary.entry(f.name.clone()).or_default();
                let before = e.len();
                e.extend(res);
                if e.len() != before {
                    changed = true;
                }
            }
        }
        if !changed {
            break;
        }
    }
    summary
}

/// Per-function ELEMENT-alias summary: parameter indices whose heap ELEMENT the function's
/// OWNED result shares — it builds a fresh container but embeds a BORROWED element of the
/// param into it (`take`/`drop`/`filter` over a heap element type: `Cons y …` where `y` is a
/// case-extracted element of the borrowed input). The whole-value alias summary discards
/// this (it only records a NON-owned return), yet dropping BOTH the input and such a result
/// double-frees the shared element — the class AX0912 guards and the verifier used to miss.
type ElemAliases = crate::fxhash::HashMap<String, HashSet<usize>>;

/// The function's return is, on EVERY path, a BARE variable (`ret a`) rather than a freshly
/// built value (`ret Cons y ys`, `ret strAppend …`). This distinguishes a GRAB — the whole
/// result IS a (possibly case-extracted) interior alias of a parameter, a pure borrow-return —
/// from an EMBED — a fresh OWNED container that merely shares a borrowed element. Field-tracking
/// classifies both as non-owned (a poly `Cons y ys` has no concrete key → `owned == false`), so
/// `owned` alone cannot tell them apart; the structural shape can. Only a grab belongs in the
/// PURE summary (which nulls the call's ownership so Auto-Drop stops freeing the borrowed result);
/// an embed stays in the ELEM summary (the AX0912 double-free-of-shared-element guard).
fn ret_is_bare_var(t: &Term) -> bool {
    match t {
        Term::Ret(Rhs::Op(Op::Atom(Atom::Var(_))), _) => true,
        Term::Ret(Rhs::Op(_), _) => false,
        Term::Ret(Rhs::If(_, a, b), _) => ret_is_bare_var(a) && ret_is_bare_var(b),
        Term::Ret(Rhs::Case(_, arms), _) => arms.iter().all(|(_, a)| ret_is_bare_var(a)),
        Term::Let(_, _, _, b) | Term::Drop(_, _, _, _, b) => ret_is_bare_var(b),
    }
}

/// Fixpoint over the call graph: a function returns a PURE interior alias of param `i` when
/// its `ret` is an interior pointer (`owned == false`) that borrows `i` — which may flow
/// through a call to another alias-returning function, so it iterates to a fixed point
/// (findings suppressed during this dry run).
fn compute_summaries(
    fns: &[CoreFn],
    ba: &BorrowArgs,
    recinfo: &RecordInfo,
    param_keys: &HashMap<String, Vec<Option<String>>>,
) -> (Summaries, ElemAliases) {
    let mut sums: Summaries = HashMap::default();
    let mut elem: ElemAliases = HashMap::default();
    let no_elem: ElemAliases = HashMap::default();
    // the whole-value-alias relation is not needed for the summary dry-runs (it only sharpens
    // the CHECK pass); pass an empty map here.
    let no_ret: HashMap<String, HashSet<usize>> = HashMap::default();
    // summary dry-runs never populate `poly_borrowed` (that happens only in the CHECK pass:
    // track_fields && !poly_elem), so `frees_heap` is unused here — an empty map suffices.
    let no_fh: HashMap<String, HashSet<usize>> = HashMap::default();
    let no_pk: HashMap<String, Vec<Option<String>>> = HashMap::default();
    let params_borrowed = |rv: &Val, f: &CoreFn| -> HashSet<usize> {
        f.params
            .iter()
            .enumerate()
            .filter(|(_, p)| rv.borrows.contains(p.as_str()))
            .map(|(i, _)| i)
            .collect()
    };
    // One function's summaries, given the current ones of the functions it calls: (the params its
    // return is a pure interior alias of, the params whose heap elements a fresh return shares).
    let step = |f: &CoreFn,
                sums: &Summaries,
                elem: &ElemAliases|
     -> (HashSet<usize>, HashSet<usize>) {
        // a scalar result is a value: it neither aliases nor shares anything of an argument
        if returns_scalar(&f.name) {
            return (HashSet::default(), HashSet::default());
        }
        // PURE-alias pass: field-tracking OFF + no elem hook → identical to the original
        // analysis, so the summary that feeds core.rs drop insertion is unchanged. A
        // NON-owned return that borrows a param is a pure interior alias (`grab`).
        let pure_mode = PassMode {
            track_fields: false,
            poly_elem: false,
        };
        let rv = run_fn(
            f, ba, recinfo, sums, &no_elem, &no_ret, &no_fh, &no_pk, &no_pk, pure_mode, None, None,
        );
        let pure_borrowed = params_borrowed(&rv, f);
        let orig_pure = if rv.owned {
            HashSet::default()
        } else {
            pure_borrowed.clone()
        };
        // ELEM-alias pass: field-tracking ON so a case-extracted borrowed ELEMENT is seen.
        // The params the return borrows ONLY under element-tracking (`P_elem − P_pure`) are
        // the ones shared via a CONSTRUCTOR embed (`take`: `Cons y …` embeds a borrowed
        // element) — as opposed to a pure interior alias (`grab`, already in P_pure).
        // Dropping BOTH the input and such a result double-frees the shared heap element.
        let elem_mode = PassMode {
            track_fields: true,
            poly_elem: true,
        };
        let rve = run_fn(
            f, ba, recinfo, sums, elem, &no_ret, &no_fh, param_keys, &no_pk, elem_mode, None, None,
        );
        let elem_full = params_borrowed(&rve, f);
        // GRAB-VIA-CASE promotion: the track_fields-OFF pure pass cannot see a case-extracted
        // field (`getName r = case r of R a b -> a`), so it classifies the bare-field return as
        // a fresh OWNED value and records NO pure alias — core.rs then drops the call result,
        // double-freeing the borrowed field (a verifier-blind UAF). Field-tracking (`rve`) sees
        // the return IS a borrowed interior (`owned == false`); if the return is also
        // structurally a bare var (a grab, not an embedding constructor) and the pure pass
        // missed it, promote those borrows into the PURE summary. That makes
        // `borrow_return_summary` null the call's ownership (no stray drop) AND lets the CHECK
        // pass see the alias — closing the hole without touching the embed/AX0912 path. A
        // SINGLE insert of the final pure set keeps the fixpoint monotone (two inserts would
        // oscillate orig↔promoted and never converge).
        let grab_via_case =
            !rve.owned && orig_pure.is_empty() && !elem_full.is_empty() && ret_is_bare_var(&f.body);
        let params = if grab_via_case {
            elem_full.clone()
        } else {
            orig_pure
        };
        // Embed share (ELEM): the borrows a FRESH-container return carries that the pure
        // relation does not. Non-grab: subtract the original pure set (`P_elem − P_pure`,
        // unchanged). Grab: everything was promoted to pure → empty.
        let elem_sub = if grab_via_case {
            &elem_full
        } else {
            &pure_borrowed
        };
        let elem_params: HashSet<usize> = elem_full.difference(elem_sub).copied().collect();
        (params, elem_params)
    };
    // Each summary depends only on those of the functions it calls directly (the verifier reads
    // them at `Op::CallDirect`), so a function is run again only when one of those changed after
    // it last ran: anything else would compute what it already holds. That is the same fixpoint,
    // reached by the same steps, as running every function again each round
    // (`summaries_round_robin`, which debug builds and AXION_CHECK_SUMMARIES compare against).
    let callees: Vec<HashSet<String>> = fns
        .iter()
        .map(|f| {
            let mut out = HashSet::default();
            crate::core::direct_callees(&f.body, &mut out);
            out
        })
        .collect();
    let mut tick = 0u64;
    let mut changed_at: HashMap<&str, u64> = HashMap::default();
    let mut ran_at: Vec<Option<u64>> = vec![None; fns.len()];
    loop {
        let mut changed = false;
        for (i, f) in fns.iter().enumerate() {
            if is_generated(&f.name) {
                continue;
            }
            if let Some(t) = ran_at[i] {
                let stale = callees[i]
                    .iter()
                    .any(|g| changed_at.get(g.as_str()).is_some_and(|&c| c > t));
                if !stale {
                    continue;
                }
            }
            ran_at[i] = Some(tick);
            let (params, elem_params) = step(f, &sums, &elem);
            if sums.get(&f.name) != Some(&params) {
                sums.insert(f.name.clone(), params);
                tick += 1;
                changed_at.insert(&f.name, tick);
                changed = true;
            }
            if elem.get(&f.name) != Some(&elem_params) {
                elem.insert(f.name.clone(), elem_params);
                tick += 1;
                changed_at.insert(&f.name, tick);
                changed = true;
            }
        }
        if !changed {
            break;
        }
    }
    if check_summaries() {
        let reference = summaries_round_robin(fns, &step);
        assert!(
            reference == (sums.clone(), elem.clone()),
            "verify: the summaries computed by callee change differ from the round-robin ones"
        );
    }
    (sums, elem)
}

/// One function's summaries from those of its callees: (pure alias params, element-share params).
type SummaryStep<'a> =
    dyn Fn(&CoreFn, &Summaries, &ElemAliases) -> (HashSet<usize>, HashSet<usize>) + 'a;

/// The summaries by the plain fixpoint: every function again each round until a round changes
/// nothing. `compute_summaries` reaches the same one while skipping the runs that cannot change.
fn summaries_round_robin(fns: &[CoreFn], step: &SummaryStep) -> (Summaries, ElemAliases) {
    let mut sums: Summaries = HashMap::default();
    let mut elem: ElemAliases = HashMap::default();
    loop {
        let mut changed = false;
        for f in fns {
            if is_generated(&f.name) {
                continue;
            }
            let (params, elem_params) = step(f, &sums, &elem);
            if sums.get(&f.name) != Some(&params) {
                sums.insert(f.name.clone(), params);
                changed = true;
            }
            if elem.get(&f.name) != Some(&elem_params) {
                elem.insert(f.name.clone(), elem_params);
                changed = true;
            }
        }
        if !changed {
            break;
        }
    }
    (sums, elem)
}

/// Whether to check the summaries against the round-robin fixpoint: always in debug builds, and
/// with `AXION_CHECK_SUMMARIES` set.
fn check_summaries() -> bool {
    static ON: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    *ON.get_or_init(|| {
        cfg!(debug_assertions) || std::env::var_os("AXION_CHECK_SUMMARIES").is_some()
    })
}

/// How the verifier starts each parameter of `f`: owned (a resource this function must free or
/// hand on), moved in, or neither (borrowed or scalar: present, owning nothing). The one place
/// this is decided: `run_fn` seeds its state from it and `--emit arg-modes` reports it.
fn param_seeds(
    f: &CoreFn,
    ba: &BorrowArgs,
    recinfo: &RecordInfo,
    param_keys: &HashMap<String, Vec<Option<String>>>,
    param_leaf: &HashMap<String, Vec<Option<String>>>,
) -> Vec<(String, Val)> {
    let mut seeds = Vec::new();
    let mut owned: HashSet<&String> = f.owned_params.iter().collect();
    // a param DROPPED anywhere in the body is owned by this function (dropping proves
    // ownership) — this captures the `Many` params `reclaim_cond_escape` made droppable,
    // which are absent from `owned_params` (that lists only `%1` params).
    let dropped = dropped_vars(&f.body);
    for p in &f.params {
        if dropped.contains(p) {
            owned.insert(p);
        }
    }
    let borrowed = ba.get(&f.name);
    // each `%1` param's mono destructor key (`e :: Either Integer Integer` → `Either$Integer$
    // Integer`), so a param scrutinee resolves its extracted fields' reclaimers — extending the
    // drop-key cross-check to fields extracted from a PARAMETER (not just a locally-produced value).
    let param_key: HashMap<&str, &str> = f
        .owned_drop_ty
        .iter()
        .filter_map(|(n, k)| k.as_deref().map(|k| (n.as_str(), k)))
        .collect();
    for (i, p) in f.params.iter().enumerate() {
        if owned.contains(p) && !borrowed.is_some_and(|s| s.contains(&i)) {
            // an owned heap param is a live resource this fn must free.
            seeds.push((
                p.clone(),
                Val {
                    owned: true,
                    key: param_key.get(p.as_str()).map(|k| (*k).to_string()),
                    ..Default::default()
                },
            ));
        } else {
            // a borrowed/scalar param: present (so a `Field` read of it is tracked as an
            // interior alias — needed to detect `grab`-style return-of-a-field), owning and
            // borrowing nothing, so using it is always fine. It carries its CONTAINER mono key
            // (from the signature) so a `case` on a borrowed `List String` param resolves its
            // extracted elements to their concrete type — the poly-erasure fix (`field_tagged_key`
            // needs the scrutinee key; a borrowed param has none from `owned_drop_ty`).
            let key = param_keys
                .get(&f.name)
                .and_then(|ks| ks.get(i))
                .cloned()
                .flatten();
            let moved_in = key.is_some() && !borrowed.is_some_and(|s| s.contains(&i));
            // A MOVED-IN (not borrowed) parameter of a heap LEAF type (`String`, `Integer`,
            // `Buffer`, a closure) belongs to this function: track it as owned, so moving it twice
            // — storing one value in two places (`dup$String x = (x, x)`, a generic body
            // specialized at a heap type) — is a use after move, and neither freeing nor returning
            // it is a leak.
            let leaf = param_leaf
                .get(&f.name)
                .and_then(|ks| ks.get(i))
                .cloned()
                .flatten();
            if let Some(leaf) = leaf.filter(|_| !borrowed.is_some_and(|s| s.contains(&i))) {
                seeds.push((
                    p.clone(),
                    Val {
                        owned: true,
                        key: Some(leaf),
                        ..Default::default()
                    },
                ));
                continue;
            }
            // A moved-in CONTAINER (a `data`/tuple value with heap) is this function's too, as
            // Auto-Drop treats it: owned, so one it neither frees nor hands on is a leak, a second
            // hand-over a use after move, and its drop key is cross-checked. (Tracking it only as
            // `moved_in` missed a use after free once the copies were off: `condUpd` in
            // sharing_regressions.) An unboxed enum is an immediate: nothing to own.
            let imm = key
                .as_deref()
                .is_some_and(|k| recinfo.is_enum_type(k.split('$').next().unwrap_or(k)));
            let own = moved_in && !imm;
            seeds.push((
                p.clone(),
                Val {
                    key,
                    moved_in: moved_in && !own,
                    owned: own,
                    ..Default::default()
                },
            ));
        }
    }
    seeds
}

/// The verifier's starting mode of each parameter of each function, for `--emit arg-modes`:
/// `own` (must be freed or handed on), `moved` (moved in but tracked only as such), `none`
/// (borrowed or untracked).
pub fn param_modes(
    fns: &[CoreFn],
    ba: &BorrowArgs,
    recinfo: &RecordInfo,
    param_keys: &HashMap<String, Vec<Option<String>>>,
    param_leaf: &HashMap<String, Vec<Option<String>>>,
) -> HashMap<String, Vec<&'static str>> {
    fns.iter()
        .map(|f| {
            let seeds: HashMap<String, Val> = param_seeds(f, ba, recinfo, param_keys, param_leaf)
                .into_iter()
                .collect();
            let modes = f
                .params
                .iter()
                .map(|p| match seeds.get(p) {
                    Some(v) if v.owned => "own",
                    Some(v) if v.moved_in => "moved",
                    _ => "none",
                })
                .collect();
            (f.name.clone(), modes)
        })
        .collect()
}

/// Verify one function against the summaries; returns the resource classification of its
/// return value. `out = None` runs it silently (for summary computation).
#[allow(clippy::too_many_arguments)]
fn run_fn(
    f: &CoreFn,
    ba: &BorrowArgs,
    recinfo: &RecordInfo,
    summaries: &Summaries,
    elem_aliases: &ElemAliases,
    ret_alias: &HashMap<String, HashSet<usize>>,
    frees_heap: &HashMap<String, HashSet<usize>>,
    param_keys: &HashMap<String, Vec<Option<String>>>,
    param_leaf: &HashMap<String, Vec<Option<String>>>,
    mode: PassMode,
    out: Option<&mut Vec<Finding>>,
    elem_sink: Option<&mut HashMap<String, HashSet<usize>>>,
) -> Val {
    let mut st = State::new();
    let borrowed = ba.get(&f.name);
    for (p, v) in param_seeds(f, ba, recinfo, param_keys, param_leaf) {
        st.insert(p, v);
    }
    let borrowed_params: HashSet<String> = borrowed
        .map(|s| s.iter().filter_map(|&i| f.params.get(i).cloned()).collect())
        .unwrap_or_default();
    let mut sink = Vec::new();
    let collect = out.is_some();
    let mut v = Verifier {
        join_moveouts: HashSet::default(),
        collect,
        f: &f.name,
        ba,
        recinfo,
        summaries,
        elem_aliases,
        mode,
        out: out.unwrap_or(&mut sink),
        children: HashMap::default(),
        // (A moved-in String/Integer/Buffer/closure parameter is NOT exempt: one the function
        // neither frees nor returns is a leak like any owned value. It used to be exempt because
        // the borrow analysis read some pure reads — a closure capture, an FFI `Borrow` argument,
        // a runtime call the built-in table says borrows — as moves; it now agrees with Auto-Drop.)
        leak_exempt: HashSet::default(),
        projections: HashMap::default(),
        field_decl_keys: HashMap::default(),
        proj_seq: HashMap::default(),
        moved_slots: HashSet::default(),
        moved_must: HashSet::default(),
        heap_inside: HashMap::default(),
        arm_con: HashMap::default(),
        binder_of: HashMap::default(),
        consumed_slots: HashMap::default(),
        slots_log: Vec::new(),
        borrowed_params,
        param_field_reads: HashSet::default(),
        borrowed_binders: HashSet::default(),
        mixed: HashMap::default(),
        last_mixed: None,
        captures: f.captures.iter().cloned().collect(),
        callee_keys: param_keys,
        callee_leaf: param_leaf,
        ret_alias,
        frees_heap,
        poly_borrowed: HashSet::default(),
        replaced_reads: HashSet::default(),
        elem_sink,
        deep_freed: HashSet::default(),
        deep_freed_sharing: HashSet::default(),
        contents_freed: HashSet::default(),
        shares: HashMap::default(),
        took_early: HashSet::default(),
        left_to: HashMap::default(),
        read_slots: HashSet::default(),
        foreign_shares: HashMap::default(),
        tuple_drop_keys: tuple_drop_keys(&f.body),
    };
    // the whole body is in function-EXIT (tail) position: a `ret` reached here is a real
    // return, so a leak check applies; a `ret` reached inside a let-bound `if`/`case` is a
    // VALUE position (bound to the let), not an exit — see `bind`/`term`.
    v.term(&f.body, &mut st, true)
}

/// The deep-drop key of each tuple literal bound once in `t` (`let t = tuple a b` … `drop t :
/// tuple2$String$String`): the literal carries no key of its own.
fn tuple_drop_keys(t: &Term) -> HashMap<String, String> {
    fn walk(
        t: &Term,
        lets: &mut HashMap<String, (bool, usize)>,
        drops: &mut HashMap<String, Option<String>>,
    ) {
        let rhs = |r: &Rhs,
                   lets: &mut HashMap<String, (bool, usize)>,
                   drops: &mut HashMap<String, Option<String>>| match r {
            Rhs::Op(_) => {}
            Rhs::If(_, a, b) => {
                walk(a, lets, drops);
                walk(b, lets, drops);
            }
            Rhs::Case(_, arms) => arms.iter().for_each(|(_, a)| walk(a, lets, drops)),
        };
        match t {
            Term::Let(x, r, _, b) => {
                let e = lets.entry(x.clone()).or_insert((false, 0));
                e.0 |= matches!(r, Rhs::Op(Op::MakeTuple(_)));
                e.1 += 1;
                rhs(r, lets, drops);
                walk(b, lets, drops);
            }
            Term::Drop(v, Some(k), _, _, b) if k.starts_with("tuple") => {
                let e = drops.entry(v.clone()).or_insert_with(|| Some(k.clone()));
                if e.as_deref() != Some(k.as_str()) {
                    *e = None;
                }
                walk(b, lets, drops);
            }
            Term::Drop(_, _, _, _, b) => walk(b, lets, drops),
            Term::Ret(r, _) => rhs(r, lets, drops),
        }
    }
    let (mut lets, mut drops) = (HashMap::default(), HashMap::default());
    walk(t, &mut lets, &mut drops);
    drops
        .into_iter()
        .filter_map(|(v, k)| {
            let k = k?;
            (lets.get(&v) == Some(&(true, 1))).then_some((v, k))
        })
        .collect()
}

/// Every variable named by a `Drop` node anywhere in the term.
fn dropped_vars(t: &Term) -> HashSet<String> {
    let mut out = HashSet::default();
    fn walk(t: &Term, out: &mut HashSet<String>) {
        match t {
            Term::Drop(v, _, _, _, b) => {
                out.insert(v.clone());
                walk(b, out);
            }
            Term::Let(_, rhs, _, b) => {
                walk_rhs(rhs, out);
                walk(b, out);
            }
            Term::Ret(rhs, _) => walk_rhs(rhs, out),
        }
    }
    fn walk_rhs(rhs: &Rhs, out: &mut HashSet<String>) {
        match rhs {
            Rhs::Op(_) => {}
            Rhs::If(_, th, el) => {
                walk(th, out);
                walk(el, out);
            }
            Rhs::Case(_, arms) => arms.iter().for_each(|(_, b)| walk(b, out)),
        }
    }
    walk(t, &mut out);
    out
}

/// For a share between update result `r` and its base `b`, seen from `x` (one of them): the
/// other one is already FREED — its skip-drop left the shared slots to `x`, which holds them
/// alone now (one moved away, into a list, still shares them)
impl Verifier<'_> {
    /// Does `party` (freed) reach, through the by-copy updates it was made from, a live record
    /// still sharing slot `i` with it?
    fn share_chain_live(&self, st: &State, party: &str, i: usize) -> bool {
        let mut cur = party.to_string();
        for _ in 0..16 {
            let Some((b, idxs)) = self.shares.get(cur.as_str()) else {
                return false;
            };
            if !idxs.contains(&i) {
                return false;
            }
            if st.get(b.as_str()).is_some_and(|v| v.dead.is_none()) {
                return true;
            }
            cur = b.clone();
        }
        false
    }

    /// Does an update made from `party` (freed), or from one of those, still live, share slot
    /// `i` with it?
    fn share_desc_live(&self, st: &State, party: &str, i: usize, depth: usize) -> bool {
        depth < 16
            && self.shares.iter().any(|(r, (b, idxs))| {
                b == party
                    && idxs.contains(&i)
                    && st.contains_key(r.as_str())
                    && (st.get(r.as_str()).is_some_and(|v| v.dead.is_none())
                        || self.share_desc_live(st, r, i, depth + 1))
            })
    }
}

fn freed_other(st: &State, x: &str, r: &str, b: &str) -> bool {
    let other = if r == x { b } else { r };
    other != x && matches!(st.get(other).and_then(|v| v.dead), Some(Cat::DoubleFree))
}

struct Verifier<'a> {
    /// the field reads inside arms of a let-bound branch that move their field out at the join
    /// ([`Verifier::join_moveout_reads`]), promoted when the walk reaches them
    join_moveouts: HashSet<String>,
    /// `tuple_drop_keys` of the function checked
    tuple_drop_keys: HashMap<String, String>,
    /// every function's per-parameter container key and heap-leaf type (from its signature): a
    /// parameter with one that the callee does not borrow is one it OWNS (`consume`)
    callee_keys: &'a HashMap<String, Vec<Option<String>>>,
    callee_leaf: &'a HashMap<String, Vec<Option<String>>>,
    /// values freed by a FULL keyed (deep) drop — not a shell free, not a skip-destructor that
    /// leaves shared slots alone (see the reverse double-free check in `do_drop`)
    deep_freed: HashSet<String>,
    /// the `deep_freed` values that have borrowed something (at the free, or since, by a join):
    /// the only candidates of the reverse double-free check in `do_drop`, which scanned the whole
    /// state at every keyed drop (quadratic in a long `do` block). A value's borrows only grow
    /// where it is bound (once: names are unique in a function) or rebuilt at a join (`merge`).
    deep_freed_sharing: HashSet<String>,
    /// owners part of whose contents a deep drop already freed (a value sharing their elements,
    /// freed in a `case` arm that has since closed): freeing the owner deeply afterwards frees
    /// those elements again. Unlike the per-state `borrows`, it survives the arm's scope.
    contents_freed: HashSet<String>,
    /// by-copy update result → (its base, the field indices they share) — CHECK pass only
    shares: HashMap<String, (String, Vec<usize>)>,
    /// reads that took their slot at the read (`early_moveout_slot`)
    took_early: HashSet<String>,
    /// shared slots (`b#sharedI`) one side of an update freed with a skip-destructor leaving the
    /// slot to the other: the base's skip → the holders it was left to; the result's skip (the
    /// base still live) → the result. The other side skipping the slot too frees it nowhere.
    left_to: HashMap<String, Vec<String>>,
    /// (record, slot) pairs read with `field`: a skip of such a slot may be a move-out, not a leak
    read_slots: HashSet<(String, usize)>,
    /// by-copy update result → the field indices it shares with a base NOT owned here (a field
    /// read, a borrowed parameter or binder): those fields belong to the base's owner, so a deep
    /// free of the result that does not skip them frees memory someone else frees too — CHECK
    /// pass only
    foreign_shares: HashMap<String, Vec<usize>>,
    f: &'a str,
    ba: &'a BorrowArgs,
    recinfo: &'a RecordInfo,
    summaries: &'a Summaries,
    elem_aliases: &'a ElemAliases,
    /// which pass is running — gates how deeply constructor operands are tracked (`PassMode`).
    mode: PassMode,
    out: &'a mut Vec<Finding>,
    /// scrutinee var → the (extracted-field var, slot index) pairs a `case` bound from it.
    /// A DEEP `drop` of the scrutinee frees these fields transitively, so they must NOT be
    /// reported as separately-leaked (and dropping one after the parent's deep drop is a
    /// double free). Populated by `bind_pattern`, consumed by `do_drop`.
    children: HashMap<String, Vec<(String, usize)>>,
    /// extracted fields whose heap-ness is POLYMORPHIC (a type variable, no concrete drop
    /// slot): heap once instantiated to a `data` type, scalar once instantiated to `Int`.
    /// The verifier can't tell which without the monomorphic type, so it still tracks them
    /// as owned (double-free stays sound) but EXEMPTS them from leak reporting — a poly
    /// element leak is exactly Axión's documented conservative-leak class (not gated).
    leak_exempt: HashSet<String>,
    /// projected-field var → (source record var, slot). A direct heap `field` projection
    /// (`let d = field <fld> src`) records the exact slot it aliases, so a MOVE-OUT
    /// skip-destructor of the source (`drop src : T skip{slot}`, §move-out) can transfer
    /// ownership of that slot to `d` — promoting the borrow to an owned value that outlives
    /// the source's shell free, rather than dangling it. Populated by `bind_op`, consumed by
    /// `do_drop`'s skip handling.
    projections: HashMap<String, (String, usize)>,
    /// a field read's declared type key (`found :: Maybe Int` → `Maybe$Int`), for a `case` on
    /// it to tell its scalar binders
    field_decl_keys: HashMap<String, String>,
    /// the order the projections were made in (several may read the same slot: the latest
    /// inherits it on a skip-drop, see `do_drop`)
    proj_seq: HashMap<String, usize>,
    /// The (record, slot) pairs a projection of which was MOVED into a value or a call: that
    /// projection took the field, so a skip-drop of the record hands the slot to no other
    /// projection of it (an earlier read that only borrowed it stays a borrow).
    moved_slots: HashSet<(String, usize)>,
    /// The (record, slot)s taken on EVERY path so far — a projection moved on, or freed itself
    /// (`let f = field ot r; drop f`): `moved_slots` is any path's. What the untaken-skip leak
    /// check in `do_drop` asks (`if c then eatS (ot r) else 0` then `drop r skip{ot}` leaked `ot`
    /// on the `else` path, the `then` arm's move counted for both).
    moved_must: HashSet<(String, usize)>,
    /// For a value built by MOVING owned heap resources into a fresh tuple / constructor /
    /// record (`let t = tuple s 1` with `s` an owned `String`), the slots that hold them; also
    /// for its aliases. Ownership of `s` passes to `t`, so only a DEEP (keyed) drop of `t`
    /// reclaims it; an unkeyed drop is a flat `free` of the cell that leaks `s`, and `do_drop`
    /// reports it as a leak. A slot is cleared when a `case` binds it to a variable (that
    /// variable is then tracked as owned in its own right), or when a raw load inside a `case`
    /// arm reads it (`raw_slot` maps the offset to the slot through the arm's constructor).
    /// Core names are unique per function, so path-insensitive tracking is exact up to `case`
    /// arms, whose clears are unioned (again only an under-report).
    heap_inside: HashMap<String, HashSet<usize>>,
    /// Scrutinee var → the constructor the ENCLOSING `case` arm matched it against (set while that
    /// arm's body is checked). A raw field load `loadraw s+off` inside the arm (Auto-Drop's
    /// per-field drop of a wildcard-discarded heap field, `emit_per_field_drops`) maps its offset to
    /// a slot through it: exactly that slot is cleared from `heap_inside[s]`, and the loaded value
    /// is tracked as an owned child — the same treatment `bind_pattern` gives a named field.
    arm_con: HashMap<String, String>,
    /// A field binder of the `case` arm being checked → (its scrutinee, slot). Scoped to the arm:
    /// binder names are unique along a scope path, not across sibling `case`s.
    binder_of: HashMap<String, (String, usize)>,
    /// Value → the field slots moved out of it or freed separately. A later DEEP drop of the value
    /// that does not skip them frees them a second time (a `case` that did not consume its
    /// scrutinee — it is used after — handing a field to a callee that frees it).
    consumed_slots: HashMap<String, HashSet<usize>>,
    /// The additions to `consumed_slots`, in order (`add_slot`).
    slots_log: Vec<(String, usize)>,
    /// The GENUINELY-borrowed params (in `borrow_args`): the caller retains and drops the
    /// whole structure. Distinct from a MOVED-in param modelled the same way here (a view
    /// like `dropWhile` — not in `borrow_args`). `consume` flags freeing an interior of one
    /// of THESE (the owner double-frees), but not of a moved-in/view param (this fn owns it).
    borrowed_params: HashSet<String>,
    /// heap field reads from a borrowed parameter (or from such a read), and plain renames of
    /// them: aliases of the caller's value that no new value may embed (`Cat::EmbeddedBorrow`)
    param_field_reads: HashSet<String>,
    /// the binders a `case` brought out of a borrowed (not owned) parameter or binder: pieces of
    /// a value the caller frees (`Cons c rest -> … name c`)
    borrowed_binders: HashSet<String>,
    /// A closure's captures (`[env …]`): the closure cell holds them across every call, so the
    /// body only ever borrows them.
    captures: HashSet<String>,
    /// The WHOLE-VALUE param-return relation (R-1, `ret_alias_summary`): `ret_alias[g]` = the
    /// param indices `g`'s result may BE. Consumed at call sites (`classify`) to mark a call's
    /// result as aliasing an argument the callee BORROWS and returns whole — the
    /// conditional-param-return class (`condRet`) the interior-alias `summaries` miss (they
    /// exclude whole-value passthroughs). Empty in the summary dry-runs; the real relation is
    /// supplied only for the CHECK pass, so the verifier catches the alias even if Auto-Drop's
    /// copy-normalization is absent (a sound net, not a codegen-dodge).
    ret_alias: &'a HashMap<String, HashSet<usize>>,
    /// Per-callee param indices the callee OWNS-AND-FREES (`frees_heap_params`). Used by `consume`
    /// to decide whether a POLY borrowed container-element passed to a call is actually freed there
    /// (so the owner's later deep-drop double-frees it) — the heap-ness the element itself can't
    /// carry under polymorphism comes from the callee genuinely dropping a value at that position.
    frees_heap: &'a HashMap<String, HashSet<usize>>,
    /// Case-extracted elements of a BORROWED scrutinee whose heap-ness is POLYMORPHIC (a bare type
    /// variable — a `String` element of a generic `List String`, drop-slot `None`). Tracked as
    /// interior aliases of the scrutinee like concrete fields, but their `consume` flag is gated on
    /// the callee actually freeing a heap value there (`frees_heap`), so a poly element that
    /// instantiates to a scalar (`List Int`) is never falsely flagged. Populated by `bind_pattern`.
    poly_borrowed: HashSet<String>,
    /// Field reads out of an owned record that an update of the record replacing that field
    /// follows (`s2 { xs = Cons k (xs s2) }`): moved out into the new value, so built into one or
    /// handed to a consumer they are no alias of what the owner still frees.
    replaced_reads: HashSet<String>,
    /// Collection sink for `borrowed_elem_params` (None in the normal CHECK/summary passes): at each
    /// `CallDirect(g, args)`, every arg that is a BORROWED interior (an element of a borrowed
    /// container) records `(g, arg-index)` — i.e. the callee params that would double-free if a
    /// drop-pass made them reclaim. `reclaim_cond_escape`'s seeding reads this to SKIP reclaiming
    /// such a param — the precise opposite of `consume`'s flag, from the same detection (one authority).
    elem_sink: Option<&'a mut HashMap<String, HashSet<usize>>>,
    /// Whether anyone reads the findings (`out`): a summary pass discards them, so it does not
    /// build them (at each exit, one per owned value still live).
    collect: bool,
    /// `let`-bound values joined from `if`/`case` arms some of which yield a fresh value this
    /// function owns and others an interior alias of a value it does not own (`let a = case a0 of
    /// Move x y -> Move x 0; _ -> a0` on a borrowed `a0`) → the interior they may be. Owned in one
    /// arm, borrowed in another: whoever frees the value frees, on the alias path, memory its owner
    /// frees too (the non-tail form of `mixed_exit`).
    mixed: HashMap<String, String>,
    /// The mixed root of the last `if`/`case` whose arms were merged (`mixed_root`), for `bind_rhs`.
    last_mixed: Option<String>,
}

impl Verifier<'_> {
    fn finding(&mut self, cat: Cat, var: &str, span: Span) {
        if !self.collect {
            return;
        }
        self.out.push(Finding {
            cat,
            func: self.f.to_string(),
            var: var.to_string(),
            span,
        });
    }

    /// Verify a term against the incoming state (mutated to the state at its `ret`), and
    /// return the resource classification of the VALUE the term yields at its `ret` — so a
    /// `let`-bound `if`/`case` binder is a resource only when its branches actually return
    /// one (a branch returning a scalar `Int` is not tracked).
    fn term(&mut self, t: &Term, st: &mut State, tail: bool) -> Val {
        match t {
            Term::Let(x, rhs, sp, body) => {
                if !matches!(rhs, Rhs::Op(_)) {
                    let reads = self.join_moveout_reads(rhs, body, st);
                    self.join_moveouts.extend(reads);
                }
                self.bind(x, rhs, *sp, st);
                // R-1/V-1 (docs/call-site-ownership.md): a call that may return an argument
                // WHOLE (`ret_alias`) whose arg is LIVE after this call makes `x` an alias of
                // that arg — a borrow, not a fresh owned value. Marking it so lets `do_drop` /
                // use-after-free catch the conditional-param-return UAF (`let picked = condRet
                // "" name; … name …` — dropping `picked` frees the still-used `name`). Gated on
                // per-call-site reuse (arg live in `body`): a consumed/never-reused arg
                // (append, a fold accumulator) is untouched, so `x` stays owned — no false
                // positive on the safe corpus. This is what makes the verifier a SOUND NET: it
                // catches the alias even when Auto-Drop's copy-normalization is absent.
                if let Rhs::Op(Op::CallDirect(g, args, _)) = rhs {
                    if let Some(ra) = self.ret_alias.get(g) {
                        let alias: HashSet<String> = ra
                            .iter()
                            .filter_map(|&i| match args.get(i) {
                                Some(Atom::Var(v)) => Some(v.clone()),
                                _ => None,
                            })
                            .filter(|v| {
                                crate::core::term_mentions_any(body, &HashSet::from_iter([v.clone()]))
                                    // …or an arg this function does not own at all: a borrowed
                                    // param or an element of one (`relJoin rel x` with `x` from a
                                    // borrowed list). Its owner frees it later, so a result that
                                    // may BE it is a borrow even if `v` is never used again.
                                    || self.not_owned_here(v, st)
                            })
                            .collect();
                        if !alias.is_empty() {
                            st.insert(
                                x.clone(),
                                Val {
                                    owned: false,
                                    borrows: alias,
                                    dead: None,
                                    key: None,
                                    moved_in: false,
                                    share_key: None,
                                },
                            );
                        }
                    }
                }
                // §move-out at the read: a heap field read out of an OWNED record whose slot the
                // record later leaves to it (`drop src : T skip{slot}`) with nothing reading that
                // slot again in between is the field's owner from the read on — so it may be
                // handed to a consuming call first (`w { cs = change (cs w) }`: the list moves
                // into `change`, `w` frees its shell). Promoted only at the drop, the projection
                // was still a borrow of `src` when consumed, and the call's result one too.
                if let Rhs::Op(Op::Field {
                    name,
                    rec: Atom::Var(src),
                }) = rhs
                {
                    if update_replaces(src, name, body) {
                        self.replaced_reads.insert(x.clone());
                    }
                    let early = self.early_moveout_slot(x, name, src, body, st).or_else(|| {
                        self.join_moveouts
                            .remove(x.as_str())
                            .then(|| self.recinfo.named_field_slot(name).map(|(_, i)| i))
                            .flatten()
                    });
                    if let Some(slot) = early {
                        if let Some(mut v) = st.get_mut(x) {
                            if v.dead.is_none() {
                                v.owned = true;
                                v.borrows.remove(src.as_str());
                                self.took_early.insert(x.clone());
                            }
                        }
                        let _ = slot;
                    }
                }
                self.term(body, st, tail)
            }
            Term::Drop(x, key, skip, sp, body) => {
                self.do_drop(x, key.as_ref(), skip, *sp, st);
                self.term(body, st, tail)
            }
            Term::Ret(rhs, sp) => self.ret(rhs, *sp, st, tail),
        }
    }

    /// For `let x = field name src` (see `term`): the slot of the heap field `name` when `src` is
    /// owned and live, no by-copy update has shared that slot of it, and the straight run `body`
    /// reaches `drop src : T skip{…slot…}` mentioning `src` before only in reads of OTHER fields
    /// and by-copy updates that set `name` anew (`x` read once: a second read of the slot, a
    /// branch or a `ret` first → `None`).
    fn early_moveout_slot(
        &self,
        x: &str,
        name: &str,
        src: &str,
        body: &Term,
        st: &State,
    ) -> Option<usize> {
        if !self.recinfo.named_field_is_heap(name) {
            return None;
        }
        let (_, slot) = self.recinfo.named_field_slot(name)?;
        let v = st.get(src)?;
        if !v.owned || v.dead.is_some() || x == src {
            return None;
        }
        let path_only = std::env::var_os("AXION_NO_PATH_SHARES").is_none();
        // (a result already FREED — its skip-drop leaving the shared slots to `src` — shares
        // nothing any more: `u3 = r { oc = 8 }` dropped, then `od r` moved out. One moved away
        // (into a list) still shares them. AXION_NO_DEAD_SHARES: it still did)
        let dead_ok = std::env::var_os("AXION_NO_DEAD_SHARES").is_none();
        if self.shares.iter().any(|(r, (b, idxs))| {
            (b == src || r == src)
                && idxs.contains(&slot)
                && (!path_only || st.contains_key(r.as_str()))
                && !(dead_ok && freed_other(st, src, r, b))
        }) {
            return None;
        }
        // (a freed base still sharing the slot on down its own chain: not `src`'s to give —
        // AXION_NO_SHARE_CHAIN, as at the skip-drop)
        if std::env::var_os("AXION_NO_SHARE_CHAIN").is_none() {
            if let Some((b, idxs)) = self.shares.get(src) {
                if idxs.contains(&slot)
                    && freed_other(st, src, src, b)
                    && self.share_chain_live(st, b, slot)
                {
                    return None;
                }
            }
        }
        self.moveout_walk(x, name, src, slot, body, false)
    }

    /// The reads `let y = field n src` at the top of an arm of the let-bound `rhs` that move the
    /// field out at the join: the arm's walk from the read reaches its end (no skip-drop in it,
    /// nothing else of the slot), and `body` (after the join) reaches `src`'s skip-drop leaving
    /// that slot — the move inside one branch the lowering evens out across the others
    /// (`core::PathProjSkips::even_arms`: `if c then eatS (ot r) else 0`, then `drop r skip{ot}`).
    /// (AXION_NO_JOIN_MOVEOUT: not seen, a false DropOfAlias.)
    fn join_moveout_reads(&self, rhs: &Rhs, body: &Term, st: &State) -> HashSet<String> {
        let mut out = HashSet::default();
        if std::env::var_os("AXION_NO_JOIN_MOVEOUT").is_some() {
            return out;
        }
        let arms: Vec<&Term> = match rhs {
            Rhs::If(_, a, b) => vec![a.as_ref(), b.as_ref()],
            Rhs::Case(_, arms) => arms.iter().map(|(_, a)| a).collect(),
            Rhs::Op(_) => return out,
        };
        for arm in arms {
            let mut t = arm;
            while let Term::Let(y, r, _, rest) = t {
                if let Rhs::Op(Op::Field {
                    name,
                    rec: Atom::Var(src),
                }) = r
                {
                    if self.recinfo.named_field_is_heap(name)
                        && st
                            .get(src.as_str())
                            .is_some_and(|v| v.owned && v.dead.is_none())
                        && y != src
                    {
                        if let Some((_, slot)) = self.recinfo.named_field_slot(name) {
                            let shared = self.shares.iter().any(|(r, (b, idxs))| {
                                (b == src || r == src)
                                    && idxs.contains(&slot)
                                    && st.contains_key(r.as_str())
                            });
                            if !shared
                                && self.moveout_walk(y, name, src, slot, rest, true) == Some(slot)
                                && self.moveout_walk(y, name, src, slot, body, false) == Some(slot)
                            {
                                out.insert(y.clone());
                            }
                        }
                    }
                }
                t = rest;
            }
        }
        out
    }

    /// Does `t` mention `src` only to read fields of it other than `slot` (no drop, no other use
    /// of the record, in any nested branch either)?
    fn reads_other_slots(&self, t: &Term, src: &str, slot: usize) -> bool {
        let only = HashSet::from_iter([src.to_string()]);
        let rhs_ok = |r: &Rhs| -> bool {
            match r {
                Rhs::Op(Op::Field {
                    name,
                    rec: Atom::Var(s2),
                }) if s2 == src => {
                    self.recinfo.named_field_slot(name).map(|(_, i)| i) != Some(slot)
                }
                Rhs::Op(op) => !crate::core::op_mentions_any(op, &only),
                Rhs::If(c, a, b) => {
                    !matches!(c, Atom::Var(v) if v == src)
                        && self.reads_other_slots(a, src, slot)
                        && self.reads_other_slots(b, src, slot)
                }
                Rhs::Case(sc, arms) => {
                    !matches!(sc, Atom::Var(v) if v == src)
                        && arms
                            .iter()
                            .all(|(_, a)| self.reads_other_slots(a, src, slot))
                }
            }
        };
        let mut t = t;
        loop {
            match t {
                Term::Let(y, r, _, rest) => {
                    if y == src || !rhs_ok(r) {
                        return false;
                    }
                    t = rest;
                }
                Term::Drop(d, _, _, _, rest) => {
                    if d == src {
                        return false;
                    }
                    t = rest;
                }
                Term::Ret(r, _) => return rhs_ok(r),
            }
        }
    }

    /// [`Self::early_moveout_slot`]'s walk from the read on: `Some(slot)` when every path of `t`
    /// reaches a skip-drop of `src` leaving `slot`, mentioning `src` before it only to read other
    /// fields of it, and `x` nowhere in a branch. `to_end`: reaching the end of `t` (a `ret` not
    /// mentioning `src`) counts too — `t` is an arm whose join the caller walks on from.
    fn moveout_walk(
        &self,
        x: &str,
        name: &str,
        src: &str,
        slot: usize,
        body: &Term,
        to_end: bool,
    ) -> Option<usize> {
        let only = HashSet::from_iter([src.to_string()]);
        let mut t = body;
        loop {
            match t {
                Term::Let(y, r, _, rest) => {
                    if y == src {
                        return None;
                    }
                    match r {
                        Rhs::Op(Op::Field {
                            name: n2,
                            rec: Atom::Var(s2),
                        }) if s2 == src => {
                            if self.recinfo.named_field_slot(n2).map(|(_, i)| i) == Some(slot) {
                                return None;
                            }
                        }
                        Rhs::Op(Op::UpdateRecord {
                            base: Atom::Var(b),
                            fields,
                            inplace: false,
                            ..
                        }) if b == src => {
                            if !fields.iter().any(|(n, _)| n == name)
                                || fields
                                    .iter()
                                    .any(|(_, a)| matches!(a, Atom::Var(v) if v == src))
                            {
                                return None;
                            }
                        }
                        Rhs::Op(op) => {
                            if crate::core::op_mentions_any(op, &only) {
                                return None;
                            }
                        }
                        // an `if`/`case` touching `x` nowhere and `src` only to read scalar fields
                        // of it: nothing of them moves in it
                        _ => {
                            let ours = HashSet::from_iter([x.to_string()]);
                            if crate::core::rhs_mentions_any(r, &ours) {
                                return None;
                            }
                            if !crate::core::only_scalar_reads(r, src, self.recinfo) {
                                // …or one each of whose branches reaches the skip-drop itself
                                // (`case fo g4 of Just _ -> drop g4 skip{1}; …`)
                                let arms: Vec<&Term> = match r {
                                    Rhs::If(_, a, b) => vec![a.as_ref(), b.as_ref()],
                                    Rhs::Case(_, arms) => arms.iter().map(|(_, a)| a).collect(),
                                    Rhs::Op(_) => Vec::new(),
                                };
                                // (…or one only reading other fields of `src` in its arms,
                                // never its slot nor the record itself: the slot stays as it
                                // was, walk on past the join — `if c then length (ml (om r))
                                // else 0` after `eatL (od r)`; fuzz seed 20261225 i1838;
                                // AXION_NO_MOVEOUT_ARM_READS)
                                if std::env::var_os("AXION_NO_MOVEOUT_ARM_READS").is_none()
                                    && !arms.is_empty()
                                    && arms.iter().all(|a| self.reads_other_slots(a, src, slot))
                                {
                                    t = rest;
                                    continue;
                                }
                                let all = !arms.is_empty()
                                    && std::env::var_os("AXION_NO_MOVEOUT_THROUGH_DO").is_none()
                                    && arms.iter().all(|a| {
                                        self.moveout_walk(x, name, src, slot, a, false)
                                            == Some(slot)
                                    });
                                return all.then_some(slot);
                            }
                        }
                    }
                    t = rest;
                }
                Term::Drop(d, key, skip, _, rest) => {
                    if d == src {
                        return (key.is_some() && skip.contains(&slot)).then_some(slot);
                    }
                    t = rest;
                }
                // a tail `if`/`case` — the sequencing of a `do` block (`ret case io of _ -> rest`)
                // among them — on neither the record nor the read: each branch reaches the
                // skip-drop (the record's skip-drop after a print was not reached: `g2 = w (lf g)
                // 0` with `g` read again later was refused, a false DropOfAlias)
                Term::Ret(r @ (Rhs::If(Atom::Var(sc), _, _) | Rhs::Case(Atom::Var(sc), _)), _)
                    if sc != src
                        && sc != x
                        && std::env::var_os("AXION_NO_MOVEOUT_THROUGH_DO").is_none() =>
                {
                    let arms: Vec<&Term> = match r {
                        Rhs::If(_, a, b) => vec![a.as_ref(), b.as_ref()],
                        Rhs::Case(_, arms) => arms.iter().map(|(_, a)| a).collect(),
                        Rhs::Op(_) => Vec::new(),
                    };
                    if let [one] = arms[..] {
                        t = one;
                        continue;
                    }
                    let all = !arms.is_empty()
                        && arms.iter().all(|a| {
                            self.moveout_walk(x, name, src, slot, a, to_end) == Some(slot)
                        });
                    return all.then_some(slot);
                }
                Term::Ret(r, _) => {
                    let only = HashSet::from_iter([src.to_string()]);
                    return (to_end && !crate::core::rhs_mentions_any(r, &only)).then_some(slot);
                }
            }
        }
    }

    /// Does some branch of `t` end by handing out a heap field read from a borrowed parameter
    /// (`ret field pd x`, or `ret v` with `v` such a read)? Then the joined value is one too.
    fn tail_reads_param_field(&self, t: &Term, st: &State) -> bool {
        match t {
            Term::Let(_, _, _, b) | Term::Drop(_, _, _, _, b) => self.tail_reads_param_field(b, st),
            Term::Ret(Rhs::If(_, a, b), _) => {
                self.tail_reads_param_field(a, st) || self.tail_reads_param_field(b, st)
            }
            Term::Ret(Rhs::Case(_, arms), _) => {
                arms.iter().any(|(_, a)| self.tail_reads_param_field(a, st))
            }
            Term::Ret(
                Rhs::Op(Op::Field {
                    name,
                    rec: Atom::Var(r),
                }),
                _,
            ) => {
                self.recinfo.named_field_is_heap(name)
                    && (self.param_field_reads.contains(r)
                        || (self.borrowed_params.contains(r) || self.borrowed_binders.contains(r))
                            && !st.get(r).is_some_and(|val| val.owned))
            }
            Term::Ret(Rhs::Op(Op::Atom(Atom::Var(v))), _) => self.param_field_reads.contains(v),
            Term::Ret(..) => false,
        }
    }

    /// A `let x = rhs`: evaluate the rhs's effect on `st`, then classify `x`.
    fn bind(&mut self, x: &str, rhs: &Rhs, sp: Span, st: &mut State) {
        // the value of an `if`/`case` some branch of which is a heap field read from a borrowed
        // parameter is such a read too (`x { dm = if b then pd x else dm x }` built `x`'s list
        // into the new record, freed with both)
        // (checked after the branches, which record their own reads: `let y = field pd x in ret y`)
        self.bind_rhs(x, rhs, sp, st);
        if let Rhs::Op(Op::Atom(Atom::Var(v))) = rhs {
            if let Some(root) = self.mixed.get(v).cloned() {
                self.mixed.insert(x.to_string(), root);
            }
        }
        let joins_field_read = match rhs {
            Rhs::If(_, a, b) => {
                self.tail_reads_param_field(a, st) || self.tail_reads_param_field(b, st)
            }
            Rhs::Case(_, arms) => arms.iter().any(|(_, a)| self.tail_reads_param_field(a, st)),
            Rhs::Op(_) => false,
        };
        if joins_field_read {
            self.param_field_reads.insert(x.to_string());
        }
    }

    fn bind_rhs(&mut self, x: &str, rhs: &Rhs, sp: Span, st: &mut State) {
        match rhs {
            Rhs::Op(op) => self.bind_op(x, op, sp, st),
            Rhs::If(c, th, el) => {
                self.use_atom(c, sp, st);
                // value position (bound to `x`), NOT a function exit → no leak check in the
                // arms: a resource consumed AFTER the join is still live here, not leaked.
                let val = self.branches(&[th.as_ref(), el.as_ref()], sp, st, false);
                if let Some(root) = self.last_mixed.take() {
                    self.mixed.insert(x.to_string(), root);
                }
                if val.owned || !val.borrows.is_empty() {
                    st.insert(x.to_string(), val); // a resource only if the branches yield one
                }
            }
            Rhs::Case(scrut, arms) => {
                let val = self.case(scrut, arms, sp, st, false);
                if let Some(root) = self.last_mixed.take() {
                    self.mixed.insert(x.to_string(), root);
                }
                if val.owned || !val.borrows.is_empty() {
                    st.insert(x.to_string(), val);
                }
            }
        }
    }

    /// Tracks heap field reads from a borrowed parameter, and reports one built into a new value
    /// (see `Cat::EmbeddedBorrow`).
    fn note_param_field_read(&mut self, x: &str, op: &Op, sp: Span, st: &State) {
        let from_param = |v: &str, me: &Self| {
            me.param_field_reads.contains(v)
                || (me.borrowed_params.contains(v) || me.borrowed_binders.contains(v))
                    && !st.get(v).is_some_and(|val| val.owned)
        };
        match op {
            Op::Field {
                name,
                rec: Atom::Var(r),
            } if self.recinfo.named_field_is_heap(name) && from_param(r, self) => {
                self.param_field_reads.insert(x.to_string());
            }
            Op::Atom(Atom::Var(v)) if self.param_field_reads.contains(v) => {
                self.param_field_reads.insert(x.to_string());
            }
            _ => {}
        }
        let embedded: Vec<&Atom> = match op {
            Op::MakeTuple(args) | Op::MakeCon { args, .. } => args.iter().collect(),
            Op::MakeRecord { fields, .. } | Op::UpdateRecord { fields, .. } => {
                fields.iter().map(|(_, a)| a).collect()
            }
            _ => Vec::new(),
        };
        for a in embedded {
            if let Atom::Var(v) = a {
                // a piece of a borrowed parameter bound by a `case` on it (or on a piece of it:
                // `let a = case p of Box _ x -> x` then `case a of C s -> (1, s)`) shares the
                // caller's memory just the same: the new value and the caller both free it
                let interior = std::env::var_os("AXION_NO_EMBEDDED_INTERIOR").is_none()
                    && !self.poly_borrowed.contains(v)
                    && st.get(v).is_some_and(|val| {
                        !val.owned
                            && val.dead.is_none()
                            && val.borrows.iter().any(|b| self.borrowed_params.contains(b))
                    });
                if self.param_field_reads.contains(v) || interior {
                    let v = v.clone();
                    self.finding(Cat::EmbeddedBorrow, &v, sp);
                }
            }
        }
        // …and a by-copy UPDATE of one (or of the borrowed parameter itself) builds every heap
        // field it does not set into the new record: `f2 q = (st q) { items = Nil }` handed its
        // caller a record sharing `q`'s `bs` and `nm`, freed with it while `q` still held them.
        // (The lowering gives such an update its own copies of those fields.)
        if let Op::UpdateRecord {
            base: Atom::Var(b),
            fields,
            inplace: false,
            ..
        } = op
        {
            let names: Vec<&str> = fields.iter().map(|(n, _)| n.as_str()).collect();
            if !self.mode.poly_elem
                && (self.param_field_reads.contains(b) || from_param(b, self))
                && !self.recinfo.update_shared_fields(&names).is_empty()
            {
                let b = b.clone();
                self.finding(Cat::EmbeddedBorrow, &b, sp);
            }
        }
    }

    /// A `let x = op`: check operand liveness, classify the result, then apply the operands'
    /// escapes (moved/aliased operands leave the state). `x` is tracked only if it is a
    /// resource (owns an allocation or holds an interior pointer into one).
    /// Apply a consuming op's escapes: each moved operand (an indirect call only borrows its
    /// closure receiver) leaves the state. CONSUMING an interior alias of a BORROWED
    /// (externally-owned) resource — moving it into a callee's owning argument or embedding it in
    /// a new structure — frees memory the owner still holds, so the owner's later drop
    /// double-frees; flag it (sound-by-rejection). A bare `Atom` move is the value ESCAPING as the
    /// result (a `grab`-style borrow-return), not a consume, so it is exempt.
    fn consume(&mut self, op: &Op, sp: Span, st: &mut State) {
        // Flag a DIRECT call that FREES a borrowed interior: an argument at a position the
        // callee neither BORROWS (`borrow_args`) nor RETURNS AS AN ALIAS (its summary — a
        // view/borrow-return like `dropWhile`) is one the callee reclaims. If that argument is
        // an interior alias of a BORROWED (externally-owned) resource, the owner still holds it
        // and will drop it → double free (the partial-consumer-over-a-heap-element class, which
        // the analysis previously missed). `MakeCon`/closures/views embed-or-return the value
        // rather than free it, so only `CallDirect` is a definite free.
        // a generated deep-copier (`axion_copy_T`) only reads its argument (see `op_delta_effect`)
        let direct = match op {
            Op::CallDirect(g, args, _) if !g.starts_with("axion_copy_") => Some((g, args)),
            _ => None,
        };
        // A closure's capture stays the closure's (the cell holds it for the next call): handing it
        // to a parameter the callee owns — not borrowed, of a heap type — frees what the closure
        // still holds, once per call (`map (\i -> … bump cap …)`, a `let`-bound function called
        // twice). Directly or through a `let` alias of the capture.
        if let Some((g, args)) = direct {
            if !self.captures.is_empty() {
                let borrowed = self.ba.get(g);
                for (i, a) in args.iter().enumerate() {
                    let Atom::Var(v) = a else {
                        continue;
                    };
                    let captured = self.captures.contains(v) && !st.contains_key(v)
                        || st.get(v).is_some_and(|val| {
                            !val.owned && val.borrows.iter().any(|b| self.captures.contains(b))
                        });
                    let owns = !borrowed.is_some_and(|b| b.contains(&i))
                        && (self
                            .callee_leaf
                            .get(g)
                            .and_then(|ps| ps.get(i))
                            .is_some_and(Option::is_some)
                            || self
                                .callee_keys
                                .get(g)
                                .and_then(|ps| ps.get(i))
                                .is_some_and(Option::is_some));
                    if captured && owns {
                        self.finding(Cat::DropOfAlias, v, sp);
                    }
                }
            }
        }
        // a container handed to a callee that gives its elements, borrowed, to a closure
        // (`closure_lent_params`): at a heap element type the closure frees or keeps an element
        // the container's owner frees too (a generic `zipWith`/`any` reached with no clone at
        // the element's type)
        if let (Some((g, args)), true) = (direct, self.collect) {
            let lent = CLOSURE_LENT.with(|c| c.borrow().get(g.as_str()).cloned());
            for j in lent.into_iter().flatten() {
                let Some(Atom::Var(v)) = args.get(j) else {
                    continue;
                };
                let heap_elems = st.get(v).is_some_and(|val| {
                    let key = val.share_key.as_deref().or(val.key.as_deref());
                    key.and_then(|k| self.recinfo.split_mono_key(k))
                        .is_some_and(|(_, es)| {
                            es.iter()
                                .any(|e| self.recinfo.classify_tuple_elem(e).is_some())
                        })
                });
                if heap_elems {
                    self.finding(Cat::DropOfAlias, v, sp);
                }
            }
        }
        if let Some((g, args)) = direct {
            let borrowed_pos = self.ba.get(g);
            let alias_ret = self.summaries.get(g);
            let ret_alias_g = self.ret_alias.get(g);
            let frees_h = self.frees_heap.get(g);
            // one value both lent and handed over to the same call (`apply (\\t -> … cid c …) c`,
            // its lambda's capture made a parameter beside `c`): the callee frees it, then reads
            // what it was lent — a use after free
            if std::env::var_os("AXION_NO_LENT_AND_GIVEN").is_none() {
                let frees_at = |j: usize| {
                    frees_h.is_some_and(|s| s.contains(&j))
                        || (!borrowed_pos.is_some_and(|s| s.contains(&j))
                            && !alias_ret.is_some_and(|s| s.contains(&j))
                            && !ret_alias_g.is_some_and(|s| s.contains(&j)))
                };
                let mut flagged: Vec<String> = Vec::new();
                for (i, a) in args.iter().enumerate() {
                    let Atom::Var(v) = a else { continue };
                    if !borrowed_pos.is_some_and(|s| s.contains(&i))
                        || !st
                            .get(v)
                            .is_some_and(|val| val.owned || !val.borrows.is_empty())
                        || flagged.contains(v)
                    {
                        continue;
                    }
                    let given = args
                        .iter()
                        .enumerate()
                        .any(|(j, b)| j != i && matches!(b, Atom::Var(w) if w == v) && frees_at(j));
                    if given {
                        flagged.push(v.clone());
                    }
                }
                // …and lent through a closure handed to the same call (`foldr (\\x acc -> v) v xs`:
                // the closure borrows `v`, the call takes it as its accumulator — freed by the
                // lambda as `acc` — then calls the closure again, which reads it)
                if std::env::var_os("AXION_NO_LENT_BY_CLOSURE").is_none() {
                    for (i, a) in args.iter().enumerate() {
                        let Atom::Var(c) = a else { continue };
                        let Some(cv) = st.get(c) else { continue };
                        if cv.key.as_deref() != Some("Closure") {
                            continue;
                        }
                        for (j, b) in args.iter().enumerate() {
                            let Atom::Var(w) = b else { continue };
                            // (given at all: the callee owns it from there, and may free it
                            // before it calls the closure — a pass-through to the result, as
                            // `foldr`'s accumulator is, still reaches the lambda that frees it)
                            if j != i
                                && cv.borrows.contains(w)
                                && !borrowed_pos.is_some_and(|s| s.contains(&j))
                                && !flagged.contains(w)
                            {
                                flagged.push(w.clone());
                            }
                        }
                    }
                }
                for v in flagged {
                    self.finding(Cat::UseAfterFree, &v, sp);
                }
            }
            for (i, a) in args.iter().enumerate() {
                if let Atom::Var(v) = a {
                    // a value owned on some paths and an interior alias on others, freed here
                    if self.mixed.contains_key(v)
                        && (frees_h.is_some_and(|s| s.contains(&i))
                            || (!borrowed_pos.is_some_and(|s| s.contains(&i))
                                && !alias_ret.is_some_and(|s| s.contains(&i))
                                && !ret_alias_g.is_some_and(|s| s.contains(&i))))
                    {
                        self.finding(Cat::DoubleFree, v, sp);
                        continue;
                    }
                    let borrowed_interior = st.get(v).is_some_and(|val| {
                        !val.owned && val.borrows.iter().any(|w| self.borrowed_params.contains(w))
                    });
                    // an interior of a value this function OWNS that is not moved out of it
                    // (`early_moveout_slot` would have made it owned): the owner still frees,
                    // or hands back, the piece a freeing callee takes (`keep (cs w)` with `w`
                    // returned whole)
                    let owned_interior = !borrowed_interior
                        && !self.replaced_reads.contains(v)
                        && st.get(v).is_some_and(|val| {
                            !val.owned
                                && !self.poly_borrowed.contains(v)
                                && owned_root(&val.borrows, st, 4)
                        });
                    if owned_interior {
                        let frees = frees_h.is_some_and(|s| s.contains(&i))
                            || (!borrowed_pos.is_some_and(|s| s.contains(&i))
                                && !alias_ret.is_some_and(|s| s.contains(&i))
                                && !ret_alias_g.is_some_and(|s| s.contains(&i)));
                        if frees {
                            self.finding(Cat::DropOfAlias, v, sp);
                        }
                        continue;
                    }
                    if !borrowed_interior {
                        continue;
                    }
                    // Record (callee, param-index) for `borrowed_elem_params`: this position receives
                    // a borrowed container element, so a reclaim pass must NOT make the callee free it.
                    // Collected for EVERY borrowed interior (independent of `frees` below) — the point
                    // is to PREVENT introducing the free, not to confirm an existing one.
                    if let Some(sink) = self.elem_sink.as_deref_mut() {
                        sink.entry(g.clone()).or_default().insert(i);
                    }
                    // The callee FREES this arg here (→ double-free of the owner's structure) iff it
                    // genuinely drops a value at this position (`frees_heap`), OR — for a CONCRETE
                    // element — it neither borrows it, returns it as an interior alias
                    // (`summaries`), nor returns it WHOLE (`ret_alias`). Excluding `ret_alias` is
                    // what stops a whole-value passthrough (`relJoin`/`consume` returning the
                    // element) from being mis-read as a free at the call — that value ESCAPES into
                    // the result; a double-free there is a DROP of the result, not this call. A POLY
                    // element (erased heap-ness) relies on `frees_heap` alone.
                    let frees = frees_h.is_some_and(|s| s.contains(&i))
                        || (!self.poly_borrowed.contains(v)
                            && !borrowed_pos.is_some_and(|s| s.contains(&i))
                            && !alias_ret.is_some_and(|s| s.contains(&i))
                            && !ret_alias_g.is_some_and(|s| s.contains(&i)));
                    if frees {
                        self.finding(Cat::DropOfAlias, v, sp);
                    }
                }
            }
        }
        // A structure frees the closures it holds, so embedding a closure this function does NOT
        // own — a borrowed parameter, an element of a borrowed structure — hands that structure
        // a cell its owner frees too: a double free (`store f = Just f` on a borrowed `f`).
        let embedded: &[Atom] = match op {
            Op::MakeCon { args, .. } | Op::MakeTuple(args) => args,
            _ => &[],
        };
        let rec_embedded: Vec<&Atom> = match op {
            Op::MakeRecord { fields, .. } => fields.iter().map(|(_, a)| a).collect(),
            _ => Vec::new(),
        };
        for a in embedded.iter().chain(rec_embedded) {
            if let Atom::Var(v) = a {
                // a value owned on some paths and an interior alias on others, built into a new
                // value (which frees it)
                if self.mixed.contains_key(v) {
                    self.finding(Cat::DoubleFree, v, sp);
                }
                let not_owned_closure = st.get(v).is_some_and(|val| {
                    !val.owned && !val.moved_in && val.key.as_deref() == Some("Closure")
                });
                if not_owned_closure {
                    self.finding(Cat::DropOfAlias, v, sp);
                }
                // an interior of a value this function owns, not moved out of it, built into a
                // new value: both free it (`strConcat [name m]` and then `Just m`)
                let owned_interior = !self.replaced_reads.contains(v)
                    && st.get(v).is_some_and(|val| {
                        !val.owned
                            && !val.moved_in
                            && !self.poly_borrowed.contains(v)
                            && owned_root(&val.borrows, st, 4)
                    });
                if owned_interior {
                    self.finding(Cat::DropOfAlias, v, sp);
                }
            }
        }
        // moved operands escape → mark them dead (an indirect call's `nonstrict` closure is
        // BORROWED: it survives the call). One op moving the same OWNED value twice (`tuple x
        // x`: one String stored in two slots) hands two owners the same memory — a double free
        // once both are reclaimed.
        let e = op_delta_effect(op, self.ba);
        let mut moved: HashSet<&str> = HashSet::default();
        for a in &e.moves {
            if let Atom::Var(v) = a {
                let owned_live = st.get(v).is_some_and(|val| val.owned && val.dead.is_none());
                if !moved.insert(v.as_str()) && owned_live {
                    self.finding(Cat::Duplicated, v, sp);
                }
                // an update result sharing heap fields with a base not owned here, handed on whole
                // (to a call that owns it, into a structure): its receiver frees those fields under
                // their owner, as a deep drop of it here would (`do_drop`'s `foreign_shares`)
                if owned_live
                    && self
                        .foreign_shares
                        .get(v)
                        .is_some_and(|idxs| !idxs.is_empty())
                    && std::env::var_os("AXION_NO_FOREIGN_SHARE_MOVE").is_none()
                {
                    self.finding(Cat::DoubleFree, v, sp);
                }
            }
        }
        for a in &e.moves {
            if let Atom::Var(v) = a {
                self.note_field_gone(v, st);
                self.kill_whole(v, Cat::UseAfterFree, st);
            }
        }
    }

    /// `v` (owned, live) leaves: if it is a field binder of the current arm, its slot of the
    /// scrutinee is no longer the scrutinee's to free.
    /// What a field taken out of an OWNED scrutinee may share: the owners the scrutinee borrows
    /// from (a call result its callee's summary says embeds an argument's element, `Just v` out of
    /// a generic `lookup`) whose contents include the field's own heap type. A field of a type the
    /// owner does not hold (a fresh error `String` out of a list of `Int` pairs) shares nothing.
    fn field_shares(
        &self,
        fkey: Option<&str>,
        scrut_borrows: &HashSet<String>,
        st: &State,
    ) -> HashSet<String> {
        if self.mode.poly_elem {
            return HashSet::default();
        }
        let Some(fk) = fkey else {
            return HashSet::default();
        };
        let Some(fheap) = self.recinfo.heap_subkeys(fk, false) else {
            return HashSet::default();
        };
        scrut_borrows
            .iter()
            .filter(|w| !w.contains("#shared"))
            .filter(|w| {
                st.get(w.as_str())
                    .and_then(|wv| wv.key.as_deref())
                    .and_then(|k| self.recinfo.heap_subkeys(k, true))
                    .is_some_and(|inner| !inner.is_disjoint(&fheap))
            })
            .cloned()
            .collect()
    }

    fn note_field_gone(&mut self, v: &str, st: &State) {
        if !st.get(v).is_some_and(|val| val.owned && val.dead.is_none()) {
            return;
        }
        if let Some((p, i)) = self.binder_of.get(v).cloned() {
            self.add_slot(p, i);
        }
    }

    /// Records slot `i` of `p` as gone (`consumed_slots`), logged so an arm's additions can be
    /// taken back before the next arm (`take_arm_slots`).
    fn add_slot(&mut self, p: String, i: usize) {
        if self.consumed_slots.entry(p.clone()).or_default().insert(i) {
            self.slots_log.push((p, i));
        }
    }

    /// Takes back the slots added since `mark` (one arm's), returning them: each arm of a branch
    /// starts from the slots gone before it, and the join has those of every arm (`add_slot` on
    /// each of them). The table is not copied per branch, which in a long chain of cases cost
    /// the whole table at every one.
    fn take_arm_slots(&mut self, mark: usize) -> Vec<(String, usize)> {
        let added: Vec<(String, usize)> = self.slots_log.drain(mark..).collect();
        for (p, i) in &added {
            if let Some(set) = self.consumed_slots.get_mut(p) {
                set.remove(i);
                if set.is_empty() {
                    self.consumed_slots.remove(p);
                }
            }
        }
        added
    }

    fn bind_op(&mut self, x: &str, op: &Op, sp: Span, st: &mut State) {
        if let Op::Field {
            name,
            rec: Atom::Var(r),
        } = op
        {
            if let Some((_, i)) = self.recinfo.named_field_slot(name) {
                self.read_slots.insert((r.clone(), i));
            }
        }
        self.note_param_field_read(x, op, sp, st);
        let e = op_delta_effect(op, self.ba);
        for a in e
            .borrows
            .iter()
            .chain(e.moves.iter())
            .chain(e.nonstrict.iter())
        {
            self.use_atom(a, sp, st);
        }
        if let Some(a) = e.alias {
            self.use_atom(a, sp, st);
        }
        let val = self.classify(op, st);
        if let Op::UpdateRecord {
            base: Atom::Var(b),
            fields,
            inplace: false,
            ..
        } = op
        {
            let prefix = format!("{b}#shared");
            if !self.mode.poly_elem && val.borrows.iter().any(|w| w.starts_with(&prefix)) {
                let names: Vec<&str> = fields.iter().map(|(n, _)| n.as_str()).collect();
                let shared = self.recinfo.update_shared_fields(&names);
                self.shares.insert(x.to_string(), (b.clone(), shared));
            }
            if !self.mode.poly_elem && !st.get(b).is_some_and(|v| v.owned) {
                let names: Vec<&str> = fields.iter().map(|(n, _)| n.as_str()).collect();
                let shared = self.recinfo.update_shared_fields(&names);
                if !shared.is_empty() {
                    self.foreign_shares.insert(x.to_string(), shared);
                }
            }
        }
        // which slots of `x` take ownership of a heap resource moved into them (`heap_inside`)?
        let owns = |a: &Atom| {
            matches!(a, Atom::Var(v) if e.moves.iter().any(|m| matches!(m, Atom::Var(w) if w == v))
                && st.get(v).is_some_and(|w| w.owned && w.dead.is_none())
                && !self.leak_exempt.contains(v))
        };
        let slots: HashSet<usize> = match op {
            Op::MakeTuple(args) | Op::MakeCon { args, .. } => args
                .iter()
                .enumerate()
                .filter(|(_, a)| owns(a))
                .map(|(i, _)| i)
                .collect(),
            Op::MakeRecord { fields, .. } => fields
                .iter()
                .filter(|(_, a)| owns(a))
                .map(|(name, _)| {
                    self.recinfo
                        .named_field_slot(name)
                        .map_or(usize::MAX, |(_, slot)| slot)
                })
                .collect(),
            Op::LoadRaw(Atom::Var(src), off) => {
                // a raw load moves ONE slot out: the one at `off` under the arm's constructor. With
                // no known constructor (a load outside a `case` arm on `src`) nothing is moved out
                // of the tracked slots, so they all stay occupied.
                if let Some(fi) = self.raw_slot(src, *off) {
                    if let Some(slots) = self.heap_inside.get_mut(src) {
                        slots.remove(&fi);
                        if slots.is_empty() {
                            self.heap_inside.remove(src);
                        }
                    }
                }
                HashSet::default()
            }
            _ => match e.alias {
                Some(Atom::Var(src)) => self.heap_inside.get(src).cloned().unwrap_or_default(),
                _ => HashSet::default(),
            },
        };
        if !slots.is_empty() {
            self.heap_inside.insert(x.to_string(), slots);
        }
        if let Some(Atom::Var(src)) = e.alias {
            self.kill_whole(src, Cat::UseAfterFree, st);
        }
        // moved operands escape (the call consumes them) — same as `scan_op_escapes` in
        // Auto-Drop; `consume` also flags consuming an interior alias of a borrowed resource.
        self.consume(op, sp, st);
        // a field projection MOVED into a new value (`Cons 5 (xs p)`, a constructor, an update)
        // travels with it: a later skip-drop of its record leaves that field to the new value,
        // not to the projection (promoting the projection would report a false leak)
        for a in &e.moves {
            if let Atom::Var(v) = a {
                if v != x {
                    if let Some(p) = self.projections.remove(v) {
                        self.moved_must.insert(p.clone());
                        self.moved_slots.insert(p);
                    }
                }
            }
        }
        if let Op::Field { name, .. } = op {
            if let Some(k) = self
                .recinfo
                .named_field_slot(name)
                .and_then(|(con, slot)| self.recinfo.field_drop_slot(&con, slot))
            {
                self.field_decl_keys.insert(x.to_string(), k);
            }
        }
        if val.owned || !val.borrows.is_empty() {
            // record a direct heap field projection's exact slot, so a move-out skip-drop
            // of the source can transfer that slot's ownership to `x` (§move-out).
            if let Op::Field {
                name,
                rec: Atom::Var(src),
            } = op
            {
                if self.recinfo.named_field_is_heap(name) {
                    if let Some((_, slot)) = self.recinfo.named_field_slot(name) {
                        self.projections.insert(x.to_string(), (src.clone(), slot));
                        let n = self.proj_seq.len();
                        self.proj_seq.insert(x.to_string(), n);
                    }
                }
            }
            st.insert(x.to_string(), val);
        }
        if let Op::LoadRaw(Atom::Var(src), off) = op {
            self.bind_raw_field(x, src, *off, st);
        }
    }

    /// The field index a raw load `loadraw src+off` reads, under the constructor the enclosing
    /// `case` arm matched `src` against (`arm_con`); `None` when there is no such arm or no field
    /// lives at `off`.
    fn raw_slot(&self, src: &str, off: i32) -> Option<usize> {
        let con = self.arm_con.get(src)?;
        let arity = self.recinfo.con_arity(con).unwrap_or(0);
        (0..arity).find(|&fi| self.recinfo.field_offset(con, fi) == off)
    }

    /// A raw load of a HEAP field of an OWNED scrutinee transfers that field out as an owned
    /// resource (Auto-Drop then frees it): track it exactly as `bind_pattern` tracks a named
    /// field of an owned scrutinee — owned, keyed, a child at its slot, leak-exempt when the
    /// field is polymorphic — so its drop is checked (double-free, wrong key) and a missing drop
    /// is a leak.
    fn bind_raw_field(&mut self, x: &str, src: &str, off: i32, st: &mut State) {
        let Some(fi) = self.raw_slot(src, off) else {
            return;
        };
        let Some(con) = self.arm_con.get(src).cloned() else {
            return;
        };
        if !self.recinfo.field_transfers_heap(&con, fi) {
            return;
        }
        let Some(sv) = st.get(src).filter(|v| v.owned && v.dead.is_none()) else {
            return;
        };
        let fkey = sv
            .key
            .as_deref()
            .and_then(|sk| self.recinfo.field_tagged_key(&con, fi, sk));
        // exempt only a field whose type stays UNRESOLVED (a generic body's bare variable): one
        // the scrutinee's key makes heap is reclaimed like any owned value
        let resolved = sv
            .key
            .as_deref()
            .is_some_and(|sk| self.recinfo.field_heap_under(&con, fi, sk));
        st.insert(
            x.to_string(),
            Val {
                owned: true,
                key: fkey,
                ..Default::default()
            },
        );
        self.children
            .entry(src.to_string())
            .or_default()
            .push((x.to_string(), fi));
        if self.recinfo.field_drop_slot(&con, fi).is_none() && !resolved && !strict_leaks("poly") {
            self.leak_exempt.insert(x.to_string());
        }
    }

    /// Whether a flat free of `x` (owned, of known type) leaves a heap field nobody owns: a heap
    /// slot of its constructor that no `case` bound and no free took. The constructor is the one
    /// the enclosing `case` arm matched, or the type's only one — outside an arm a value of a
    /// type with several could be a field-less one (`Nil`, an immediate), so it is not judged.
    fn flat_free_leaves_heap(&self, x: &str, st: &State) -> bool {
        let Some(key) = st.get(x).and_then(|v| v.key.as_deref()) else {
            return false;
        };
        if matches!(key, "Integer" | "String" | "Buffer" | "Closure") {
            return false;
        }
        let con = match self.arm_con.get(x) {
            Some(c) => c.clone(),
            None => match self.recinfo.type_cons(ctor_base(key)) {
                Some([only]) => only.clone(),
                _ => return false,
            },
        };
        let arity = self.recinfo.con_arity(&con).unwrap_or(0);
        let taken: HashSet<usize> = self
            .children
            .get(x)
            .into_iter()
            .flatten()
            .map(|(_, i)| *i)
            .chain(self.consumed_slots.get(x).into_iter().flatten().copied())
            .collect();
        (0..arity).any(|i| {
            !taken.contains(&i)
                && (self.recinfo.field_is_heap(&con, i)
                    || (self.recinfo.field_is_poly(&con, i)
                        && self.recinfo.field_heap_under(&con, i, key)))
        })
    }

    /// `v` is a value this function holds but does not own: a genuinely borrowed parameter, or an
    /// interior alias (an element / field) of something else.
    fn not_owned_here(&self, v: &str, st: &State) -> bool {
        st.get(v).is_some_and(|val| {
            !val.owned
                && !val.moved_in
                && (self.borrowed_params.contains(v) || !val.borrows.is_empty())
        })
    }

    /// The resource classification of an `Op`'s result (NO state mutation): a whole-value
    /// alias (`let y = x`) inherits its source; a fresh producer is `owned`, inheriting the
    /// interior pointers of its moved-in operands (the `build`/`grab` class); a direct HEAP
    /// field projection borrows its operand; everything else (a scalar `Prim`, a call
    /// returning an immediate/enum) is untracked.
    fn classify(&self, op: &Op, st: &State) -> Val {
        // a call to a function whose SUMMARY says its return is a pure interior alias of
        // some parameters: the result borrows those arguments' interiors (the `grab` class).
        if let Op::CallDirect(g, args, _) = op {
            if let Some(params) = self.summaries.get(g).filter(|p| !p.is_empty()) {
                // transitively: an argument that is itself a borrow (`y` out of a borrowed
                // list, in `fst y`) hands on what IT borrows, so a constructor embedding the
                // result is seen to share the list's element
                let borrows: HashSet<String> = params
                    .iter()
                    .filter_map(|&i| args.get(i))
                    .filter_map(|a| match a {
                        Atom::Var(v) => Some(v),
                        _ => None,
                    })
                    .flat_map(|v| {
                        let inner = st.get(v).map(|val| val.borrows.clone()).unwrap_or_default();
                        inner.into_iter().chain(std::iter::once(v.clone()))
                    })
                    .collect();
                return Val {
                    owned: false,
                    borrows,
                    dead: None,
                    key: None,
                    moved_in: false,
                    share_key: None,
                };
            }
        }
        let e = op_delta_effect(op, self.ba);
        if let Some(Atom::Var(src)) = e.alias {
            // an alias of a closure capture (untracked: the closure holds it) borrows it
            if !st.contains_key(src) && self.captures.contains(src) {
                return Val {
                    owned: false,
                    borrows: HashSet::from_iter([src.clone()]),
                    dead: None,
                    key: None,
                    moved_in: false,
                    share_key: None,
                };
            }
            return st.get(src).cloned().unwrap_or_default();
        }
        // An array write (`setArray`) stores in place and returns the array it was given. The
        // table reads it as handing the array over for a fresh one, which is right for an array
        // this function holds; but a closure's capture (or an alias of one) stays the closure's:
        // the write's result IS that borrowed array, so freeing it frees what the closure still
        // holds and runs again on — a lambda writing an array it captured (`parFor`, `map`).
        if let Op::RtCall { func, args, .. } = op {
            if func == "axion_array_set" || func == "axion_array_set_nobc" {
                if let Some(Atom::Var(a)) = args.first() {
                    let held = st.get(a).is_some_and(|v| v.owned || v.moved_in);
                    let captured = self.captures.contains(a)
                        || st
                            .get(a)
                            .is_some_and(|v| v.borrows.iter().any(|b| self.captures.contains(b)));
                    if captured && !held {
                        let mut borrows = st.get(a).map(|v| v.borrows.clone()).unwrap_or_default();
                        borrows.insert(a.clone());
                        return Val {
                            owned: false,
                            borrows,
                            dead: None,
                            key: None,
                            moved_in: false,
                            share_key: None,
                        };
                    }
                }
            }
        }
        // A BY-COPY record update shares every heap field it does not set with the record it
        // copies (`b { label = … }` keeps `b`'s `onClick` cell): the result borrows that record,
        // so freeing both is a double free. (Auto-Drop sets each such field to a copy.)
        // Recorded in the ELEMENT-share summary pass only, which callers apply: a function that
        // RETURNS such an update hands its caller a record sharing the argument's heap fields.
        // (Within one function Auto-Drop frees the result with a skip-destructor that leaves the
        // shared slots to the base — checked by the drop balance as usual.)
        // The CHECK pass applies the same sharing to an update of a record OWNED here: the result
        // borrows it until the base is freed with a skip-destructor that leaves the shared fields
        // to the result (`do_drop`) — so a full free of the base while the result lives or escapes
        // (`ret r` after `drop p : P`) is a use-after-free, and a full free of the result followed
        // by one of the base a double free (`dbl_rev`).
        let base_owned_here = |b: &str| {
            !self.mode.poly_elem && st.get(b).is_some_and(|v| v.owned && v.dead.is_none())
        };
        if let (
            Op::UpdateRecord {
                base: Atom::Var(b),
                fields,
                inplace: false,
                ..
            },
            true,
        ) = (
            op,
            self.mode.track_fields && (self.mode.poly_elem || base_owned_here(b_of(op))),
        ) {
            let names: Vec<&str> = fields.iter().map(|(n, _)| n.as_str()).collect();
            if self.recinfo.update_shares_heap(&names) {
                // the check pass borrows `b#sharedI` for each field slot I the result shares with
                // `b` — alive while `b` is, until a skip-drop of `b` leaving slot I releases it
                // (`do_drop`). Of `b`'s own slot borrows (`b` = an update of `b0`) only the slots
                // this update shares too are inherited: `b2 = b1 { t = … }` keeps nothing of `t`.
                let now = self.recinfo.update_shared_fields(&names);
                let mut borrows: HashSet<String> = if self.mode.poly_elem {
                    HashSet::from_iter([b.clone()])
                } else {
                    now.iter().map(|&i| shared_name(b, i)).collect()
                };
                if let Some(bv) = st.get(b) {
                    borrows.extend(
                        bv.borrows
                            .iter()
                            .filter(|w| match w.split_once("#shared") {
                                Some((_, i)) if !self.mode.poly_elem => {
                                    i.parse::<usize>().is_ok_and(|i| now.contains(&i))
                                }
                                _ => true,
                            })
                            .cloned(),
                    );
                }
                return Val {
                    owned: true,
                    borrows,
                    dead: None,
                    key: None,
                    moved_in: false,
                    share_key: None,
                };
            }
        }
        // …and an update of a record NOT owned here (a field read `(st c) { n = 1 }`, a borrowed
        // parameter or pattern binder) shares those heap fields with the base's OWNER: the result
        // borrows whatever the base borrows, so freeing that owner while the result is still read
        // is a use-after-free (and a deep free of the result, a double free: `foreign_shares`).
        if let Op::UpdateRecord {
            base: Atom::Var(b),
            fields,
            inplace: false,
            ..
        } = op
        {
            let names: Vec<&str> = fields.iter().map(|(n, _)| n.as_str()).collect();
            if !self.mode.poly_elem
                && self.mode.track_fields
                && !st.get(b).is_some_and(|v| v.owned)
                && self.recinfo.update_shares_heap(&names)
            {
                let mut borrows: HashSet<String> =
                    st.get(b).map(|v| v.borrows.clone()).unwrap_or_default();
                for (_, a) in fields {
                    if let Atom::Var(v) = a {
                        if let Some(val) = st.get(v) {
                            borrows.extend(val.borrows.iter().cloned());
                        }
                    }
                }
                return Val {
                    owned: true,
                    borrows,
                    dead: None,
                    key: None,
                    moved_in: false,
                    share_key: None,
                };
            }
        }
        // A closure owns its cell and BORROWS every capture (the cell holds their pointers, the
        // lambda reads them on each call): freeing a capture while the closure can still be
        // called — or letting the closure escape past the capture's free — is a use-after-free.
        // An OWNING closure (it escapes its scope) moved fresh copies of its captures in: it is an
        // owned value that borrows nothing, freed (with them) by its own destructor.
        if let Op::MakeClosure { owns: true, .. } = op {
            return Val {
                owned: true,
                borrows: HashSet::default(),
                dead: None,
                key: Some("Closure".into()),
                moved_in: false,
                share_key: None,
            };
        }
        if let Op::MakeClosure { captures, .. } = op {
            let mut borrows = HashSet::default();
            for a in captures {
                if let Atom::Var(v) = a {
                    if let Some(val) = st.get(v) {
                        borrows.extend(val.borrows.iter().cloned());
                        if val.owned || val.moved_in || self.borrowed_params.contains(v) {
                            borrows.insert(v.clone());
                        }
                    }
                }
            }
            return Val {
                owned: true,
                borrows,
                dead: None,
                key: Some("Closure".into()),
                moved_in: false,
                share_key: None,
            };
        }
        let mut inherited: HashSet<String> = HashSet::default();
        for a in &e.moves {
            if let Atom::Var(v) = a {
                if let Some(val) = st.get(v) {
                    inherited.extend(val.borrows.iter().cloned());
                    // a moved-in param is TRANSFERRED, not lent: the result does not borrow it.
                    if !val.owned && !val.moved_in {
                        inherited.insert(v.clone());
                    }
                }
            }
        }
        // A constructor EMBEDS every operand into the fresh value — including a BORROWED
        // element (`Cons y ys` where `y` is a case-extracted element of a borrowed input).
        // So the result shares whatever those borrowed operands borrow. `e.moves` above only
        // captured the OWNED (moved-in) operands, not the borrowed embedded ones.
        // Confined to the ELEM-summary pass (`poly_elem`): there it lets a generic `take`'s
        // poly `Cons y ys` propagate the borrowed element so the summary records the share.
        // In the CHECK pass the heap-gated call-site hook below applies that summary directly,
        // so re-deriving borrows through every concrete constructor here would only over-flag
        // scalar builds (a plain `Cons 1 …`) as aliasing — a false positive.
        let con_args: &[Atom] = match op {
            Op::MakeCon { args, .. } | Op::MakeTuple(args) if self.mode.poly_elem => args,
            _ => &[],
        };
        for a in con_args {
            if let Atom::Var(v) = a {
                if let Some(val) = st.get(v) {
                    inherited.extend(val.borrows.iter().cloned());
                    // a moved-in param is TRANSFERRED, not lent: the result does not borrow it.
                    if !val.owned && !val.moved_in {
                        inherited.insert(v.clone());
                    }
                }
            }
        }
        // A call whose ELEMENT-alias summary says its OWNED result shares a heap element of
        // an argument (`take`/`drop` over a heap element type): the result borrows that arg,
        // so dropping BOTH double-frees the shared element (caught in `do_drop`).
        if let Op::CallDirect(g, args, _) = op {
            // Heap-GATED: apply only when the call's CONCRETE result element is heap
            // (`List$Integer` yes, `List$Int` no) — the generic summary is element-agnostic,
            // but the double-free only happens for a heap element, so a scalar `List Int`
            // result stays clean (no false positive, no regression of take-over-List-Int).
            // (…or a plain record with heap fields: `relabel b = b { label = … }` returns a record
            // sharing `b`'s unset heap fields.)
            let heap_elem = e
                .produces
                .as_ref()
                .and_then(|r| r.key.as_deref())
                .is_some_and(|k| {
                    key_elem_is_heap(k) || (!k.contains('$') && self.recinfo.needs_deep_drop(k))
                });
            // In the SUMMARY pass (`poly_elem`) the share is recorded whatever the element type:
            // a generic wrapper (`both xs ys = grabHeads xs ys`) has no concrete key, yet it hands
            // its caller the same shared elements — without this its summary was empty and the
            // caller's double free went unseen. Concrete call sites still apply the heap gate.
            // A returned CLOSURE holds what it captured: any piece of an argument, the spine of a
            // list included (`mk z xs = case xs of Cons y ys -> \v -> … ys …` — the caller freed
            // its list while the closure still read `ys`), not just heap elements.
            let closure_res = std::env::var_os("AXION_NO_VERIFY_CLOSURE_SHARE").is_none()
                && e.produces
                    .as_ref()
                    .is_some_and(|r| r.key.as_deref() == Some("Closure"));
            if heap_elem || closure_res || self.mode.poly_elem {
                if let Some(params) = self.elem_aliases.get(g) {
                    for &i in params {
                        if let Some(Atom::Var(v)) = args.get(i) {
                            // a shared heap value has a type found BOTH inside the argument and in
                            // the result: an argument whose elements hold no heap type the result
                            // has (`List$Int` into `map mkP`; `unzip` over `List$tuple2$Int$Int`,
                            // whose result shares only the `Int`s) shares nothing with it
                            if !self.mode.poly_elem && !closure_res {
                                let arg_heap = st
                                    .get(v)
                                    .and_then(|val| val.key.as_deref())
                                    .and_then(|k| self.recinfo.heap_subkeys(k, true));
                                let res_heap = e
                                    .produces
                                    .as_ref()
                                    .and_then(|r| r.key.as_deref())
                                    .and_then(|k| self.recinfo.heap_subkeys(k, false));
                                // (an argument holding no heap value at all shares nothing,
                                // whatever the result holds)
                                let nothing_shared = match (&arg_heap, &res_heap) {
                                    (Some(a), _) if a.is_empty() => true,
                                    (Some(a), Some(r)) => a.is_disjoint(r),
                                    _ => false,
                                };
                                if nothing_shared {
                                    continue;
                                }
                            }
                            // ONLY when the arg is BORROWED by the call, not MOVED. A moved arg
                            // (`tail`/`last`/`uncons`: `moves{xs}`) transfers ownership to the
                            // callee — the caller no longer frees it, so a result sharing its
                            // interior is a fresh owned transfer, NOT a double-free. The AX0912
                            // class is precisely the BORROWED input (`take`: `Δ{xs}` no move)
                            // that the caller ALSO drops alongside the aliasing result.
                            let moved = e
                                .moves
                                .iter()
                                .any(|m| matches!(m, Atom::Var(mv) if mv == v));
                            if !moved {
                                inherited.insert(v.clone());
                            }
                        }
                    }
                }
            }
        }
        if let Some(Atom::Var(w)) = alias_target(op, self.recinfo) {
            if st.contains_key(w.as_str()) {
                inherited.insert(w.clone());
                return Val {
                    owned: false,
                    borrows: inherited,
                    dead: None,
                    key: None,
                    moved_in: false,
                    share_key: None,
                };
            }
        }
        if let Some(res) = &e.produces {
            return Val {
                owned: true,
                borrows: inherited,
                dead: None,
                key: res.key.clone(),
                moved_in: false,
                share_key: None,
            };
        }
        // A constructor with no concrete produce key (a POLYMORPHIC `Cons y ys` in a generic
        // function) still EMBEDS its borrowed operands — keep the inherited borrows so the
        // element-alias summary sees the share (`take` returns a list embedding a borrowed
        // element). Not owned here (unknown key); the concrete call site supplies ownership.
        // …and so does a CALL whose result type is unresolved here (`ret call go k ps` in a
        // generic wrapper): it hands on the elements its callee's summary says it shares, or a
        // chain of wrappers (`w0` → `w0$go` → `b2`) lost the share at the first link.
        if self.mode.poly_elem
            && !inherited.is_empty()
            && matches!(
                op,
                Op::MakeCon { .. } | Op::MakeTuple(_) | Op::CallDirect(..)
            )
        {
            return Val {
                owned: false,
                borrows: inherited,
                dead: None,
                key: None,
                moved_in: false,
                share_key: None,
            };
        }
        Val::default()
    }

    /// `drop x`: `x` must be a live OWNED resource. `key` is the destructor type (`Some` =
    /// a DEEP drop that recurses into `x`'s fields; `None` = a SHELL free of just the cell,
    /// used when the fields were moved out and reused). `skip` lists the slots a deep drop
    /// does NOT free (moved out via a skip-destructor).
    fn do_drop(&mut self, x: &str, key: Option<&String>, skip: &[usize], sp: Span, st: &mut State) {
        if self.mixed.contains_key(x) {
            self.finding(Cat::DoubleFree, x, sp);
        }
        if key.is_some() && skip.is_empty() {
            if let Some(p) = self.projections.get(x) {
                self.moved_must.insert(p.clone());
            }
        }
        self.note_field_gone(x, st);
        // Both sides of a by-copy update skipping a shared field leak it: the base freed leaving
        // slot I to its only holder, then that holder freed leaving it back (or the other order).
        // Only a single holder is judged (several share the slot among themselves).
        let live_owned = st.get(x).is_some_and(|v| v.owned && v.dead.is_none());
        if !self.mode.poly_elem && key.is_some() && live_owned {
            let holders_of = |name: &str, st: &State| -> Vec<String> {
                st.iter()
                    .filter(|(_, v)| v.dead.is_none() && v.borrows.contains(name))
                    .map(|(k, _)| k.to_string())
                    .collect()
            };
            let mut leaked = false;
            // x a result: its base already left these slots to x alone
            if let Some((b, idxs)) = self.shares.get(x).cloned() {
                let read = |i: usize| self.read_slots.contains(&(x.to_string(), i));
                for &i in idxs.iter().filter(|&&i| skip.contains(&i) && !read(i)) {
                    let name = shared_name(&b, i);
                    let mine = shared_name(x, i);
                    if self
                        .left_to
                        .get(&name)
                        .is_some_and(|h| h.len() == 1 && h[0] == x)
                        && holders_of(&mine, st).is_empty()
                    {
                        leaked = true;
                    }
                    // the base still live, and the slot's owner (not shared from a record before
                    // it): x leaves the slot to it
                    if st.get(&b).is_some_and(|v| v.owned && v.dead.is_none())
                        && !shares_slot(st, &b, i)
                        && holders_of(&name, st) == [x.to_string()]
                        && holders_of(&mine, st).is_empty()
                    {
                        self.left_to.insert(name.clone(), vec![b.clone()]);
                    }
                }
            }
            // x a base: a result skipped these slots, leaving them to x alone
            for &i in skip
                .iter()
                .filter(|&&i| !self.read_slots.contains(&(x.to_string(), i)))
            {
                let name = shared_name(x, i);
                if self
                    .left_to
                    .get(&name)
                    .is_some_and(|h| h.len() == 1 && h[0] == x)
                    && holders_of(&name, st).is_empty()
                {
                    leaked = true;
                }
            }
            if leaked {
                self.finding(Cat::Leak, x, sp);
            }
        }
        // a base freed with a skip-destructor leaves each skipped slot to whoever shares it (a
        // by-copy update's result, and whatever that moved into): those slot borrows are released
        for &i in skip {
            let name = shared_name(x, i);
            let holders: Vec<String> = st
                .iter()
                .filter(|(_, v)| v.borrows.contains(&name))
                .map(|(k, _)| k.to_string())
                .collect();
            // (only when x owns the slot: x a result still sharing it with a record before it —
            // `b2 = b1 {…}` after `b1 = b0 {…}` — leaves it to that one's owner)
            if !self.mode.poly_elem
                && key.is_some()
                && !self.left_to.contains_key(&name)
                && st.get(x).is_some_and(|v| v.owned && v.dead.is_none())
                && !shares_slot(st, x, i)
            {
                let live: Vec<String> = holders
                    .iter()
                    .filter(|h| st.get(h.as_str()).is_some_and(|v| v.dead.is_none()))
                    .cloned()
                    .collect();
                self.left_to.insert(name.clone(), live);
            }
            for h in holders {
                if let Some(mut v) = st.get_mut(&h) {
                    v.borrows.remove(&name);
                }
            }
        }
        // …and a RESULT freed with a skip-destructor leaving a shared slot to its base does not
        // free that field twice, whatever happened to the base
        let own_skip: HashSet<String> = self
            .shares
            .get(x)
            .map(|(b, idxs)| {
                idxs.iter()
                    .filter(|i| skip.contains(i))
                    .map(|&i| shared_name(b, i))
                    .collect()
            })
            .unwrap_or_default();
        // V-2 (docs/call-site-ownership.md): a deep-drop key whose type CONSTRUCTOR is a
        // primitive SCALAR (`Int$Int` → base `Int`) is ALWAYS a bad-free — you never
        // deep-drop an Int/Float/Bool/Char. This catches the multi-param-sum mis-key
        // class (`cond_elem_key`'s naive `$`-split turned `Either$Int$Int`'s Right
        // payload into the bogus container key `Int$Int`, freeing a scalar) INDEPENDENTLY
        // of the value's tracked key — which was `None` (scalar) there, so the tagged
        // cross-check below was skipped and the bad-free slipped through. Checked whether or not
        // `x` is tracked (a field the scrutinee key makes scalar is not bound at all).
        // 0-false-positive: no legitimate destructor key has a scalar base.
        if let Some(dk) = key {
            if matches!(ctor_base(dk), "Int" | "Float" | "Bool" | "Char") {
                self.finding(Cat::WrongDropKey, x, sp);
            }
        }
        // a deep free of an update result that does not skip a field it shares with a base not
        // owned here frees that field under its owner
        if key.is_some()
            && self
                .foreign_shares
                .get(x)
                .is_some_and(|idxs| idxs.iter().any(|i| !skip.contains(i)))
            && st.get(x).is_some_and(|v| v.owned && v.dead.is_none())
        {
            self.finding(Cat::DoubleFree, x, sp);
        }
        match st.get(x) {
            Some(v) if v.dead == Some(Cat::DoubleFree) || v.dead.is_some() => {
                let cat = if v.dead == Some(Cat::UseAfterFree) {
                    // dropping something already moved out.
                    Cat::UseAfterFree
                } else {
                    Cat::DoubleFree
                };
                self.finding(cat, x, sp);
            }
            Some(v) if !v.owned => self.finding(Cat::DropOfAlias, x, sp),
            Some(_) => {
                // An unkeyed (flat) free of a value that owns a heap resource moved into it
                // reclaims only the cell: the moved-in resource leaks.
                // …and so does one of a value whose type owns heap fields that no `case` took
                // out of it (bound to a variable, owned from there) or freed on its own: a flat
                // free of an owned `Box { inner = P … }` whose `inner` was only read leaks it.
                if key.is_none()
                    && skip.is_empty()
                    && (self.heap_inside.contains_key(x) || self.flat_free_leaves_heap(x, st))
                {
                    self.finding(Cat::Leak, x, sp);
                }
                // A deep drop of an OWNED value that shares a heap element with an
                // already-freed resource (its `borrows` name a dead value — the
                // element-alias class, `take`/`drop` over a heap element type) frees that
                // shared element a SECOND time. Deep only (`key.is_some()`): a shell free
                // touches just the cell, not the shared element.
                if key.is_some() {
                    let dbl = st.get(x).is_some_and(|v| {
                        v.borrows
                            .iter()
                            .any(|w| !own_skip.contains(w.as_str()) && borrow_dead(st, w))
                    });
                    // …and the other order: an OWNED value sharing `x`'s contents (a by-copy
                    // record update returned from a call, a `take`-style result) was already
                    // deep-freed, so freeing `x` deeply frees the shared part a second time.
                    let dbl_rev = self.deep_freed_sharing.iter().any(|w| {
                        let Some(wv) = st.get(w) else { return false };
                        w != x
                            && wv.owned
                            && wv.dead == Some(Cat::DoubleFree)
                            && self.deep_freed.contains(w)
                            && (wv.borrows.contains(x)
                                || wv
                                    .borrows
                                    .iter()
                                    .any(|w| w.starts_with(&format!("{x}#shared"))))
                    });
                    let dbl_contents = self.contents_freed.contains(x);
                    if dbl || dbl_rev || dbl_contents {
                        self.finding(Cat::DoubleFree, x, sp);
                    }
                    // freeing `x` deeply frees what it shares with the owners it borrows from
                    if !self.mode.poly_elem {
                        let owners: Vec<String> = st
                            .get(x)
                            .map(|v| {
                                v.borrows
                                    .iter()
                                    .filter(|w| {
                                        !w.contains("#shared") && !own_skip.contains(w.as_str())
                                    })
                                    .filter(|w| {
                                        st.get(w.as_str())
                                            .is_some_and(|wv| wv.owned && wv.dead.is_none())
                                    })
                                    .cloned()
                                    .collect()
                            })
                            .unwrap_or_default();
                        self.contents_freed.extend(owners);
                    }
                }
                // drop-key cross-check: a value KNOWN to be a boxed `Integer`/`String` must be
                // freed by its tagged reclaimer (`Some("Integer")`/`Some("String")`). Any other
                // key — a flat `free` (`None`) of a bignum/string, or a mismatched tag — is a
                // bad-free / leak. Only fires when the value's key is DEFINITELY tagged (from its
                // producer or a resolved poly field), so it is 0-false-positive.
                let vkey = st.get(x).and_then(|v| v.key.clone());
                if let Some(vk) = vkey {
                    // `Integer`/`String` are boxed scalars that MUST be freed by their exact
                    // tagged reclaimer — even a shell free (`None`) leaks limbs/bytes, so any
                    // key other than the tag is a bad-free.
                    let bad = if vk == "Integer" || vk == "String" {
                        key != Some(&vk)
                    } else {
                        // Any other keyed value (a container `List$Int`, `Either$..`, …): a DEEP
                        // drop (`Some`) must name the value's own type CONSTRUCTOR. Compare the
                        // base (before `$`) so generic-vs-mono naming (`List` ↔ `List$Int`) is
                        // NOT a mismatch — only a different constructor (`Wrong` ↔ `List`) is a
                        // real bad-free. A SHELL free (`None`) is legitimate (payload moved out,
                        // cell-only free) and never checked. This stays 0-false-positive.
                        key.is_some_and(|dk| ctor_base(dk) != ctor_base(&vk))
                    };
                    if bad {
                        self.finding(Cat::WrongDropKey, x, sp);
                    }
                }
                if key.is_some() && skip.is_empty() {
                    self.deep_freed.insert(x.to_string());
                    if st.get(x).is_some_and(|v| !v.borrows.is_empty()) {
                        self.deep_freed_sharing.insert(x.to_string());
                    }
                }
                if let Some(mut v) = st.get_mut(x) {
                    v.dead = Some(Cat::DoubleFree);
                }
                // a DEEP drop of `x` (has a destructor key) frees its extracted fields
                // transitively: mark every still-live child whose slot is NOT skipped as
                // freed-via-parent, so it is neither reported as a leak nor droppable again
                // (a later `drop` of it would now be a DoubleFree — a strengthening). A SHELL
                // free (`key = None`) frees only the cell — the fields were moved out and
                // reused (`append`'s `Cons z zs -> drop xs; …`), so it frees no child.
                // a DEEP drop of a value whose fields were already moved out or freed (and are not
                // skipped) frees them again
                if key.is_some() {
                    let gone: Vec<usize> = self
                        .consumed_slots
                        .get(x)
                        .map(|s| s.iter().copied().filter(|i| !skip.contains(i)).collect())
                        .unwrap_or_default();
                    if !gone.is_empty() {
                        self.finding(Cat::DoubleFree, x, sp);
                    }
                }
                let kids = key.and(self.children.get(x)).cloned().unwrap_or_default();
                for (child, slot) in kids {
                    if !skip.contains(&slot)
                        && st
                            .get(&child)
                            .is_some_and(|cv| cv.owned && cv.dead.is_none())
                    {
                        if let Some(mut cv) = st.get_mut(&child) {
                            cv.dead = Some(Cat::DoubleFree);
                        }
                        // a nested field (`case p of (c, n)` under `(a, p)`) goes too
                        self.kill_descendants(&child, Cat::DoubleFree, st);
                    }
                }
                // §move-out: a skipped slot's heap field is MOVED OUT to whoever projected
                // it — transfer ownership so the projection outlives `x`'s shell free (it no
                // longer borrows the now-freed cell; it owns the moved field). Without this
                // the projection would dangle on `x`'s death (a false UseAfterFree).
                if !skip.is_empty() {
                    // (a slot skipped because it is SHARED with a by-copy update's base stays
                    // with that base — it is not moved out to a projection)
                    // (as an update's result, or as the base of one)
                    // (only an update made on THIS path: the table is the function's, and an
                    // update of `s` in a sibling branch kept a projection of `s` here from taking
                    // its skipped slot — a false use after free)
                    let path_only = std::env::var_os("AXION_NO_PATH_SHARES").is_none();
                    let mut shared_slots: Vec<usize> = self
                        .shares
                        .iter()
                        // (a result already freed, its shared slots left to `x`, shares nothing
                        // any more: as in `early_moveout_slot`; AXION_NO_DEAD_SHARES)
                        .filter(|(r, (b, _))| {
                            (r.as_str() == x || b == x)
                                && (!path_only || st.contains_key(r.as_str()))
                                && !(std::env::var_os("AXION_NO_DEAD_SHARES").is_none()
                                    && freed_other(st, x, r, b))
                        })
                        .flat_map(|(_, (_, idxs))| idxs.iter().copied())
                        .collect();
                    // (…unless the freed base itself still shared the slot with a live record of
                    // its own: `b2 = b1 { n }` after `b1 = b0 { t, s }`, `b1` freed — `xs` is
                    // still `b0`'s, so `xs b2` does not take it; AXION_NO_SHARE_CHAIN)
                    if std::env::var_os("AXION_NO_SHARE_CHAIN").is_none() {
                        if let Some((b, idxs)) = self.shares.get(x) {
                            if freed_other(st, x, x, b) {
                                for &i in idxs {
                                    if !shared_slots.contains(&i) && self.share_chain_live(st, b, i)
                                    {
                                        shared_slots.push(i);
                                    }
                                }
                            }
                        }
                        // (…and the other way: a freed update of `x` whose own update, live,
                        // still shares the slot — `u1 = r { ot }`, `u4 = u1 { ot }`, `u1` freed,
                        // then `r`: `om` is `u4`'s; fuzz seed 20261230 i392; AXION_NO_SHARE_DESC)
                        let freed_results: Vec<(String, Vec<usize>)> = self
                            .shares
                            .iter()
                            .filter(|(r, (b, _))| b == x && freed_other(st, x, r, b))
                            .map(|(r, (_, idxs))| (r.clone(), idxs.clone()))
                            .collect();
                        let desc_on = std::env::var_os("AXION_NO_SHARE_DESC").is_none();
                        for (r, idxs) in freed_results.into_iter().filter(|_| desc_on) {
                            for i in idxs {
                                if !shared_slots.contains(&i) && self.share_desc_live(st, &r, i, 0)
                                {
                                    shared_slots.push(i);
                                }
                            }
                        }
                    }
                    // (for the untaken-skip leak check: every share on this path, freed or not —
                    // a slot a freed update left to `x` may still be shared on down a chain of
                    // updates, `b2 = b1 { … }` keeping `b0`'s `t`)
                    let shared_any: Vec<usize> = self
                        .shares
                        .iter()
                        .filter(|(r, (b, _))| {
                            (r.as_str() == x || b == x)
                                && (!path_only || st.contains_key(r.as_str()))
                        })
                        .flat_map(|(_, (_, idxs))| idxs.iter().copied())
                        .collect();
                    let promote: Vec<String> = self
                        .projections
                        .iter()
                        .filter(|(_, (src, slot))| {
                            src == x
                                && skip.contains(slot)
                                && !shared_slots.contains(slot)
                                && !self.moved_slots.contains(&(x.to_string(), *slot))
                        })
                        .map(|(pv, _)| pv.clone())
                        .collect();
                    // a skipped slot nobody took on this path — no read of it here (live, or freed
                    // since), no binder of it, not moved on, not shared with an update — is freed
                    // by nobody: a leak. (A skip copied from a sibling arm that read the field
                    // left it in the arm that did not: `drop r : O skip{1}` beside `field od r`
                    // on the other branch only — fuzz `nested_fields`.)
                    if std::env::var_os("AXION_NO_SKIP_UNTAKEN_LEAK").is_none()
                        && !self.mode.poly_elem
                        && key.is_some()
                        && live_owned
                    {
                        // (only a heap slot needs taking: a skip of a scalar one frees nothing
                        // less; an unknown record type is not judged)
                        let con: Option<String> = key
                            .and_then(|k| self.recinfo.type_cons(ctor_base(k)))
                            .and_then(|cs| (cs.len() == 1).then(|| cs[0].clone()));
                        let taken = |slot: usize| {
                            con.as_deref()
                                .is_none_or(|c| !self.recinfo.field_transfers_heap(c, slot))
                                || shared_any.contains(&slot)
                                || self
                                    .foreign_shares
                                    .get(x)
                                    .is_some_and(|v| v.contains(&slot))
                                || (if std::env::var_os("AXION_NO_MOVED_MUST").is_none() {
                                    self.moved_must.contains(&(x.to_string(), slot))
                                } else {
                                    self.moved_slots.contains(&(x.to_string(), slot))
                                })
                                || self.projections.iter().any(|(pv, (src, sl))| {
                                    src == x && *sl == slot && st.contains_key(pv.as_str())
                                })
                                || self.children.get(x).is_some_and(|cs| {
                                    cs.iter()
                                        .any(|(c, sl)| *sl == slot && st.contains_key(c.as_str()))
                                })
                        };
                        if skip.iter().any(|&i| !taken(i)) {
                            self.finding(Cat::Leak, x, sp);
                        }
                    }
                    // one owner per slot: the latest projection of it (the drop pass reads the field
                    // again right before the skip-drop, the read that is freed later); an earlier
                    // read of the same slot becomes a borrow of that owner. Promoting every one
                    // made an early, dead read look owned and alive on this path only (a false
                    // `Unbalanced` against a branch that keeps the record whole).
                    // (the latest one already owned and gone — it took the slot at its read,
                    // `early_moveout_slot`, and was freed before this drop — is still the owner:
                    // an earlier read is a borrow of it, not left the slot, a false leak when
                    // the record's drop waited for a sharing update; AXION_NO_DEAD_HEIR)
                    let dead_heir = std::env::var_os("AXION_NO_DEAD_HEIR").is_none();
                    let mut owner: HashMap<usize, (usize, String)> = HashMap::default();
                    for pv in &promote {
                        // (one that took the slot at its read and was freed since is no longer
                        // marked owned: it is still the heir — fuzz seed 20261228 i2207;
                        // AXION_NO_EARLY_HEIR)
                        let early_heir = std::env::var_os("AXION_NO_EARLY_HEIR").is_none()
                            && self.took_early.contains(pv.as_str());
                        let live = st.get(pv).is_some_and(|v| {
                            v.dead.is_none()
                                || (dead_heir && (v.owned || early_heir) && !v.borrows.contains(x))
                        });
                        let (Some((_, slot)), true) = (self.projections.get(pv), live) else {
                            continue;
                        };
                        let seq = self.proj_seq.get(pv).copied().unwrap_or(0);
                        let e = owner.entry(*slot).or_insert((seq, pv.clone()));
                        if seq > e.0 {
                            *e = (seq, pv.clone());
                        }
                    }
                    for pv in promote {
                        let Some(&(_, slot)) = self.projections.get(&pv) else {
                            continue;
                        };
                        let Some((_, heir)) = owner.get(&slot).cloned() else {
                            continue;
                        };
                        if let Some(mut pval) = st.get_mut(&pv) {
                            if pval.dead.is_none() {
                                pval.borrows.remove(x);
                                if pv == heir {
                                    pval.owned = true;
                                } else {
                                    pval.borrows.insert(heir.clone());
                                }
                            }
                        }
                    }
                }
            }
            None => {} // dropping an untracked value (a flat free of a non-resource) — inert
        }
        // a field read out of a field `x` frees (`acts (rio r)`, then `drop r : R skip{1}` freeing
        // `rio`): the inner read points into freed memory, so a use of it after is a use after
        // free. (The direct read of the slot is followed as before; the reads out of it, at any
        // depth, were not tracked to `x` at all.)
        // (…and a slot `x` skips because a by-copy update shares it: the direct read of it is a
        // borrow of the freed `x` as before, and so are the reads out of it — `ml (om r)` handed
        // to a consumer after `r`'s drop left `om` to `u1` was freed again by `u1`, unseen;
        // fuzz `nested_fields` seed 20261221; AXION_NO_SHARED_NESTED_KILL)
        if std::env::var_os("AXION_NO_NESTED_PROJECTION_KILL").is_none() {
            let shared_kill = std::env::var_os("AXION_NO_SHARED_NESTED_KILL").is_none();
            let shared_here: HashSet<usize> = self
                .shares
                .iter()
                .filter(|(r, (b, _))| {
                    (r.as_str() == x || b == x)
                        && st.contains_key(r.as_str())
                        // (a sharer already freed — its skip-drop left the slot to `x` — keeps
                        // nothing: the read of the slot is its owner now, not dangling; fuzz seed
                        // 20261230 i792; AXION_NO_DEAD_SHARER_KILL: it was killed)
                        && !(std::env::var_os("AXION_NO_DEAD_SHARER_KILL").is_none()
                            && freed_other(st, x, r, b))
                })
                .flat_map(|(_, (_, idxs))| idxs.iter().copied())
                .collect();
            // (…and of the other reads of the field `x` was read from, made borrows of `x` when
            // it took the field: `_t1 = om r; a1 = ms _t1` then `_t8 = om r` took `om`, freed
            // with `ms` — `a1` was read freed, unseen; fuzz seed 20261227 i1150;
            // AXION_NO_ALIAS_HEIR_KILL)
            let mut froms: HashSet<String> = HashSet::from_iter([x.to_string()]);
            if std::env::var_os("AXION_NO_ALIAS_HEIR_KILL").is_none() {
                if let Some(px) = self.projections.get(x).cloned() {
                    for (pv, pp) in &self.projections {
                        if *pp == px
                            && pv != x
                            && st
                                .get(pv.as_str())
                                .is_some_and(|v| !v.owned && v.borrows.contains(x))
                        {
                            froms.insert(pv.clone());
                        }
                    }
                }
            }
            let freed: Vec<String> = self
                .projections
                .iter()
                .filter(|(_, (src, slot))| {
                    froms.contains(src.as_str())
                        && (!skip.contains(slot) || (shared_kill && shared_here.contains(slot)))
                        && !self.moved_slots.contains(&(x.to_string(), *slot))
                })
                .map(|(pv, _)| pv.clone())
                .collect();
            // (a direct read out of an alias borrows the alias, alive: it dies here too)
            for pv in &freed {
                if self.projections.get(pv).is_some_and(|(src, _)| src != x) {
                    if let Some(mut val) = st.get_mut(pv) {
                        if val.dead.is_none() && !val.owned {
                            val.dead = Some(Cat::UseAfterFree);
                        }
                    }
                }
            }
            let mut seen: HashSet<String> = freed.iter().cloned().collect();
            let mut work = freed;
            while let Some(p) = work.pop() {
                let inner: Vec<String> = self
                    .projections
                    .iter()
                    .filter(|(pv, (src, _))| src == &p && !seen.contains(pv.as_str()))
                    .map(|(pv, _)| pv.clone())
                    .collect();
                for pv in inner {
                    if let Some(mut val) = st.get_mut(&pv) {
                        if val.dead.is_none() && !val.owned {
                            val.dead = Some(Cat::UseAfterFree);
                        }
                    }
                    seen.insert(pv.clone());
                    work.push(pv);
                }
            }
        }
    }

    /// A `ret`: the returned value escapes. Returns its resource classification (so a
    /// `let`-bound `if`/`case` learns whether its value is a resource).
    fn ret(&mut self, rhs: &Rhs, sp: Span, st: &mut State, tail: bool) -> Val {
        match rhs {
            Rhs::Op(op) => {
                // a returned constructor/tuple/record/update embedding a borrowed parameter's field
                self.note_param_field_read("$ret", op, sp, st);
                let e = op_delta_effect(op, self.ba);
                for a in e
                    .borrows
                    .iter()
                    .chain(e.moves.iter())
                    .chain(e.nonstrict.iter())
                {
                    self.use_atom(a, sp, st);
                }
                if let Some(a) = e.alias {
                    self.use_atom(a, sp, st);
                }
                let mut ret_val = self.classify(op, st);
                // a String literal returned from the function is a FRESH heap string the caller
                // owns (and frees) — what `mixed_exit` compares an interior-alias path against
                if tail && matches!(op, Op::Atom(Atom::Str(_))) {
                    ret_val.owned = true;
                }
                if let Some(Atom::Var(src)) = e.alias {
                    self.kill_whole(src, Cat::UseAfterFree, st);
                }
                // returned/consumed resources escape → mark moved so they aren't leaks: the
                // moved operands (an indirect call only borrows its closure).
                // `consume` also flags consuming an interior alias of a borrowed resource.
                self.consume(op, sp, st);
                // a field projection moved into the returned call or value took its slot, as in
                // `bind_op` (an arm's `ret eatS (ot r)` before `drop r skip{ot}` after the join:
                // not recorded, the skip read as a leak). AXION_NO_RET_MOVED_SLOTS: as before.
                if std::env::var_os("AXION_NO_RET_MOVED_SLOTS").is_none() {
                    for a in &e.moves {
                        if let Atom::Var(v) = a {
                            if let Some(p) = self.projections.remove(v) {
                                self.moved_must.insert(p.clone());
                                self.moved_slots.insert(p);
                            }
                        }
                    }
                }
                // a value owned on some paths and an interior alias on others, handed to the
                // caller (who frees it)
                if tail {
                    if let Op::Atom(Atom::Var(v)) = op {
                        if self.mixed.contains_key(v) {
                            self.finding(Cat::DoubleFree, v, sp);
                        }
                    }
                }
                // a leak is only meaningful at a real function EXIT — an internal branch-ret
                // (the value of a let-bound `if`/`case`) has a continuation that may still
                // consume the resource, so it is not a leak point.
                if tail {
                    self.leak_check(sp, st);
                }
                ret_val
            }
            Rhs::If(c, th, el) => {
                self.use_atom(c, sp, st);
                self.branches(&[th.as_ref(), el.as_ref()], sp, st, tail)
            }
            Rhs::Case(scrut, arms) => self.case(scrut, arms, sp, st, tail),
        }
    }

    /// Verify each branch on a clone of `st`, reconcile the live-owned sets at the join
    /// (leaving the merged state in `st`), and return the MERGED classification of the value
    /// the branches yield — owned/alias only if a branch actually returns a resource.
    fn branches(&mut self, arms: &[&Term], sp: Span, st: &mut State, tail: bool) -> Val {
        let base = st.clone();
        let mut exits: Vec<State> = Vec::new();
        let mut rets: Vec<Val> = Vec::new();
        let mark = self.slots_log.len();
        let mut added = Vec::new();
        // each arm sees the moves made before the branch only; after it, any arm's (a stricter
        // view: fewer slots handed over at a later skip-drop)
        let moved_before = self.moved_slots.clone();
        let mut moved_after = moved_before.clone();
        let must_before = self.moved_must.clone();
        let mut must_after: Option<HashSet<(String, usize)>> = None;
        for a in arms {
            let mut s = st.clone();
            self.moved_slots = moved_before.clone();
            self.moved_must = must_before.clone();
            let r = self.term(a, &mut s, tail);
            rets.push(resolve_arm_borrows(r, &s, &base));
            exits.push(s);
            added.extend(self.take_arm_slots(mark));
            moved_after.extend(self.moved_slots.drain());
            let m = std::mem::take(&mut self.moved_must);
            must_after = Some(match must_after {
                None => m,
                Some(prev) => prev.intersection(&m).cloned().collect(),
            });
        }
        self.moved_slots = moved_after;
        self.moved_must = must_after.unwrap_or(must_before);
        for (p, i) in added {
            self.add_slot(p, i);
        }
        self.arm_local_leaks(&base, &exits, sp, tail);
        self.merge(&base, &exits, sp, st);
        self.mixed_exit(&rets, sp, tail);
        self.last_mixed = mixed_root(&rets);
        merge_vals(&rets)
    }

    /// A function EXIT whose paths disagree on what they hand back: one returns an interior of a
    /// value the function does not own (a field of a borrowed parameter — `owned == false` with
    /// borrows), another a fresh value it owns. No caller can reclaim that result correctly: as an
    /// owned value it frees memory the argument's owner frees again (a double free); as a borrow
    /// it leaks the fresh one. The all-interior return (`grab w = inner w`) is a pure borrow
    /// return, summarised for the callers (`borrow_return_summary`); an owned value that shares
    /// fields with a parameter (a record update) is `owned` with borrows, not this.
    fn mixed_exit(&mut self, rets: &[Val], sp: Span, tail: bool) {
        if !tail {
            return;
        }
        if let Some(root) = mixed_root(rets) {
            self.finding(Cat::DoubleFree, &root, sp);
        }
    }

    fn case(
        &mut self,
        scrut: &Atom,
        arms: &[(CPat, Term)],
        sp: Span,
        st: &mut State,
        tail: bool,
    ) -> Val {
        self.use_atom(scrut, sp, st);
        // A slot a `case` binds to a variable is moved out of the value (the variable is tracked
        // as owned from here), so it no longer counts toward `heap_inside`; a wildcard slot stays.
        if let Atom::Var(v) = scrut {
            if let Some(slots) = self.heap_inside.get_mut(v) {
                for (pat, _) in arms {
                    if let CPat::Tuple(subs) | CPat::Con(_, subs) = pat {
                        for (i, sp) in subs.iter().enumerate() {
                            if !matches!(sp, CPat::Wild) {
                                slots.remove(&i);
                            }
                        }
                    }
                }
                if slots.is_empty() {
                    self.heap_inside.remove(v);
                }
            }
        }
        // extracted fields are owned iff the scrutinee is an owned resource (consumed) — the
        // reclamation transfers them out. A BORROWED scrutinee's heap fields are INTERIOR
        // ALIASES of it: reading one is fine, but CONSUMING one (moving it into a callee or a
        // new structure) frees memory the owner still holds — `consume` catches that. `scrut_var`
        // now names any live tracked scrutinee; `scrut_owned` selects the two field treatments.
        let (scrut_var, scrut_owned) = match scrut {
            Atom::Var(n) => match st.get(n) {
                Some(v) if v.dead.is_none() => (Some(n.clone()), v.owned),
                _ => (None, false),
            },
            _ => (None, false),
        };
        // a `case` on a borrowed parameter (or on a piece of one): what it binds is a piece of a
        // value the caller frees — a heap field read from it and built into a new value shares it
        // (`Just (C { name = name c })`, then the caller frees `c`: freed twice)
        if let Atom::Var(sv) = scrut {
            let borrowed = (self.borrowed_params.contains(sv)
                || self.borrowed_binders.contains(sv))
                && !st.get(sv).is_some_and(|v| v.owned);
            if borrowed {
                fn binders(p: &CPat, out: &mut HashSet<String>) {
                    match p {
                        CPat::Var(n) => {
                            out.insert(n.clone());
                        }
                        CPat::Con(_, subs) | CPat::Tuple(subs) => {
                            for q in subs {
                                binders(q, out);
                            }
                        }
                        CPat::Int(_) | CPat::Wild => {}
                    }
                }
                for (pat, _) in arms {
                    binders(pat, &mut self.borrowed_binders);
                }
            }
        }
        // A TAIL `case` with one arm (each statement of a `do` block: `case r of _ -> rest`) has
        // nothing to reconcile: its one exit is the state, which only an enclosing join reads (for
        // the names that existed before it) or the function's end drops. Checking the arm on `st`
        // itself, not a copy merged back, keeps a long `do` block linear (the copy and the merge
        // cost the whole state at every statement).
        if tail {
            if let [(pat, body)] = arms {
                let ret = self.arm(
                    scrut,
                    pat,
                    body,
                    scrut_var.as_deref(),
                    scrut_owned,
                    st,
                    tail,
                );
                self.last_mixed = None;
                return merge_vals(&[ret]);
            }
        }
        let base = st.clone();
        let mut exits: Vec<State> = Vec::new();
        let mut rets: Vec<Val> = Vec::new();
        let mark = self.slots_log.len();
        let mut added = Vec::new();
        // per arm, as in `branches`
        let moved_before = self.moved_slots.clone();
        let mut moved_after = moved_before.clone();
        let must_before = self.moved_must.clone();
        let mut must_after: Option<HashSet<(String, usize)>> = None;
        for (pat, body) in arms {
            let mut s = st.clone();
            self.moved_slots = moved_before.clone();
            self.moved_must = must_before.clone();
            let r = self.arm(
                scrut,
                pat,
                body,
                scrut_var.as_deref(),
                scrut_owned,
                &mut s,
                tail,
            );
            rets.push(resolve_arm_borrows(r, &s, &base));
            added.extend(self.take_arm_slots(mark));
            exits.push(s);
            moved_after.extend(self.moved_slots.drain());
            let m = std::mem::take(&mut self.moved_must);
            must_after = Some(match must_after {
                None => m,
                Some(prev) => prev.intersection(&m).cloned().collect(),
            });
        }
        self.moved_slots = moved_after;
        self.moved_must = must_after.unwrap_or(must_before);
        for (p, i) in added {
            self.add_slot(p, i);
        }
        self.arm_local_leaks(&base, &exits, sp, tail);
        self.merge(&base, &exits, sp, st);
        self.mixed_exit(&rets, sp, tail);
        self.last_mixed = mixed_root(&rets);
        merge_vals(&rets)
    }

    /// One arm of a `case`, checked on `s`: its pattern bound, and its field binders and
    /// constructor known while its body is checked.
    #[allow(clippy::too_many_arguments)]
    fn arm(
        &mut self,
        scrut: &Atom,
        pat: &CPat,
        body: &Term,
        scrut_var: Option<&str>,
        scrut_owned: bool,
        s: &mut State,
        tail: bool,
    ) -> Val {
        self.bind_pattern(pat, scrut_var, scrut_owned, s);
        // the arm's field binders → (scrutinee, slot), while the arm is checked (a tuple's too:
        // a tuple field consumed and the tuple then freed deep without skipping its slot is a
        // double free, which went unseen when only constructor binders were known)
        let mut saved_binders: Vec<(String, Option<(String, usize)>)> = Vec::new();
        if let (Atom::Var(sv), CPat::Con(_, subs) | CPat::Tuple(subs)) = (scrut, pat) {
            for (i, sp) in subs.iter().enumerate() {
                if let CPat::Var(n) = sp {
                    let old = self.binder_of.insert(n.clone(), (sv.clone(), i));
                    saved_binders.push((n.clone(), old));
                }
            }
        }
        // the arm's constructor, for raw field loads of the scrutinee inside it (`raw_slot`).
        let prev = match (scrut, pat) {
            (Atom::Var(v), CPat::Con(con, _)) => {
                Some((v.clone(), self.arm_con.insert(v.clone(), con.clone())))
            }
            _ => None,
        };
        let ret = self.term(body, s, tail);
        // a `case` bound in a `let` that hands back a field of its OWNED scrutinee, still live
        // after the arm (`let a = case t of (x, _) -> x`), takes that slot out of it: freeing the
        // scrutinee later without skipping the slot frees the field again (`fst t ++ snd t` once
        // did: the second `case` freed `t` under the first's result)
        // (a tuple literal's key is known only from its own drop, `tuple_drop_keys`)
        if !tail {
            if let Some(v) = arm_tail_var(body) {
                if let Some((sv, i)) = self.binder_of.get(v).cloned() {
                    let heap_field = s.get(v).is_some_and(|w| w.owned)
                        || match pat {
                            CPat::Tuple(subs) if s.get(v).is_none() => self
                                .tuple_drop_keys
                                .get(&sv)
                                .and_then(|k| self.recinfo.split_tuple_key(k, subs.len()))
                                .and_then(|ks| ks.get(i).cloned())
                                .is_some_and(|el| self.recinfo.classify_tuple_elem(&el).is_some()),
                            _ => false,
                        };
                    if heap_field
                        && scrut_var == Some(sv.as_str())
                        && s.get(&sv).is_some_and(|w| w.owned && w.dead.is_none())
                    {
                        self.add_slot(sv, i);
                    }
                }
            }
        }
        if let Some((v, old)) = prev {
            match old {
                Some(c) => self.arm_con.insert(v, c),
                None => self.arm_con.remove(&v),
            };
        }
        for (n, old) in saved_binders {
            match old {
                Some(o) => self.binder_of.insert(n, o),
                None => self.binder_of.remove(&n),
            };
        }
        ret
    }

    /// Bind a `case` pattern's field variables: a heap field the pattern names is either a
    /// `%1`-owned slot transferred OUT of the scrutinee (an owned resource) or a borrowed
    /// interior alias of the scrutinee.
    fn bind_pattern(
        &mut self,
        pat: &CPat,
        scrut_var: Option<&str>,
        scrut_owned: bool,
        st: &mut State,
    ) {
        let Some(scrut) = scrut_var else {
            return;
        };
        // the scrutinee's own reclaim key (known only when it was locally PRODUCED — a param has
        // no key here), so a poly field can resolve to its tagged reclaimer for the drop-key check.
        let scrut_key = st.get(scrut).and_then(|v| v.key.clone());
        // the key the sharing analysis reads (the reclaim key, else the derived full key)
        let scrut_share = st
            .get(scrut)
            .and_then(|v| v.key.clone().or_else(|| v.share_key.clone()));
        // The scrutinee's OWN borrow set, so an interior field inherits it transitively: a field `h`
        // of a borrowed tuple `p` that is itself an interior of a borrowed param `m` must carry `m`
        // in its borrows, or `consume`'s `borrowed_params` membership test (which only knows the
        // real borrow param `m`, not the intermediate `p`) would miss the double-free. Also closes
        // the same latent limitation for `Con` fields nested under another borrowed extraction.
        let scrut_borrows = st.get(scrut).map(|v| v.borrows.clone()).unwrap_or_default();
        let interior_borrows = || {
            let mut b = scrut_borrows.clone();
            b.insert(scrut.to_string());
            b
        };
        if let CPat::Con(con, subs) = pat {
            for (i, sp) in subs.iter().enumerate() {
                if let CPat::Var(n) = sp {
                    if !self.recinfo.field_transfers_heap(con, i) {
                        continue;
                    }
                    if !scrut_owned {
                        // a field the scrutinee's type makes a scalar (the `Int` of a borrowed
                        // `Maybe$Int` read out of a record) is a copied value, no alias of it:
                        // the record may be freed while it is still read
                        if std::env::var_os("AXION_NO_BORROWED_SCALAR_FIELD").is_none()
                            && scrut_key
                                .as_deref()
                                .or(scrut_share.as_deref())
                                .or(self.field_decl_keys.get(scrut).map(String::as_str))
                                .is_some_and(|sk| self.recinfo.field_is_scalar_under(con, i, sk))
                        {
                            continue;
                        }
                        // BORROWED scrutinee: a CONCRETE heap field is an INTERIOR ALIAS of it —
                        // the owner keeps the whole structure. Reading it is fine; `consume`
                        // flags moving it into a callee that frees it (a double-free of the
                        // owner's memory — the partial-consumer-over-a-heap-element class). A
                        // POLYMORPHIC field (no concrete drop slot) may instantiate to a scalar,
                        // so — like the leak-exempt policy for owned poly fields — it is left
                        // untracked (freeing a scalar is a no-op; only a concrete heap field is a
                        // definite double-free).
                        if self.mode.track_fields {
                            // Resolve the element's CONCRETE type from the scrutinee's mono key
                            // (`List$String` → `String`) — available now that borrowed container
                            // params carry their signature key. A resolved (concrete heap) element is
                            // tracked with its key and NOT marked poly, so `consume` flags it
                            // directly (soundly). Only a genuinely UNRESOLVED element (a truly
                            // polymorphic container, no scrutinee key) falls back to the
                            // `frees_heap`-gated poly path.
                            let fkey = scrut_key
                                .as_deref()
                                .and_then(|sk| self.recinfo.field_tagged_key(con, i, sk));
                            // (its full type too, so a `case` on it can tell its scalar fields:
                            // the `Int` of a `(String, Int)` element shares nothing)
                            let share_key = scrut_share
                                .as_deref()
                                .and_then(|sk| self.recinfo.field_full_key(con, i, sk));
                            st.insert(
                                n.clone(),
                                Val {
                                    owned: false,
                                    borrows: interior_borrows(),
                                    key: fkey.clone(),
                                    share_key,
                                    ..Default::default()
                                },
                            );
                            if fkey.is_none()
                                && !self.mode.poly_elem
                                && self.recinfo.field_drop_slot(con, i).is_none()
                            {
                                self.poly_borrowed.insert(n.clone());
                            }
                        }
                        continue;
                    }
                    // A polymorphic field that the scrutinee's key instantiates to a SCALAR (the
                    // `Int` element of a `List$Int` in a specialized clone) is a copied value, not a
                    // resource: moving it (into a closure call) and using it again is fine. The
                    // scrutinee's full type says it too when it has no reclaim key: the tail of an
                    // owned `List$Int` taken apart again (`Cons a (Cons b _)` on a call's result;
                    // `G b b` was refused as one value stored twice)
                    let scalar_key = if std::env::var_os("AXION_NO_SHARE_KEY_SCALAR").is_some() {
                        scrut_key.as_deref()
                    } else {
                        scrut_key.as_deref().or(scrut_share.as_deref())
                    };
                    if scalar_key.is_some_and(|sk| self.recinfo.field_is_scalar_under(con, i, sk)) {
                        continue;
                    }
                    // OWNED (consumed) scrutinee: the heap field transfers OUT as an owned resource.
                    // A `data` field built from the type parameters is keyed at the instance
                    // (`MkBag`'s `List a` of a `Bag$String` → `List$String`): a drop at the bare
                    // head frees the cells and leaks the elements (setToList's clone, unseen).
                    let fkey = scrut_key.as_deref().and_then(|sk| {
                        self.recinfo.field_tagged_key(con, i, sk).or_else(|| {
                            (std::env::var_os("AXION_NO_FIELD_INST_KEY").is_none())
                                .then(|| self.recinfo.field_inst_drop_key(con, i, sk))
                                .flatten()
                        })
                    });
                    let share_key = scrut_share
                        .as_deref()
                        .and_then(|sk| self.recinfo.field_full_key(con, i, sk));
                    let borrows = self.field_shares(share_key.as_deref(), &scrut_borrows, st);
                    st.insert(
                        n.clone(),
                        Val {
                            owned: true,
                            key: fkey,
                            borrows,
                            share_key,
                            ..Default::default()
                        },
                    );
                    // record the field as a CHILD of its scrutinee at slot `i`: a DEEP
                    // `drop` of the scrutinee frees it transitively (see `do_drop`), so it
                    // is not a separate leak unless the arm moves it out first.
                    self.children
                        .entry(scrut.to_string())
                        .or_default()
                        .push((n.clone(), i));
                    // a POLYMORPHIC field (transfers heap but has NO concrete drop slot —
                    // a bare type variable) may instantiate to a scalar, so exempt it from
                    // leak reporting (see `leak_exempt`); it stays owned for double-free.
                    // …unless the scrutinee's key resolves it to a HEAP type: then its
                    // reclamation is known and a missing drop is a plain leak
                    let resolved = scrut_key
                        .as_deref()
                        .is_some_and(|sk| self.recinfo.field_heap_under(con, i, sk));
                    if self.recinfo.field_drop_slot(con, i).is_none()
                        && !resolved
                        && !strict_leaks("poly")
                    {
                        self.leak_exempt.insert(n.clone());
                    }
                }
            }
        } else if let CPat::Tuple(subs) = pat {
            // Anonymous tuples get the Con arm's BORROWED-scrutinee treatment: a heap field of a
            // borrowed tuple is an INTERIOR ALIAS of it, so `consume` flags moving one into a callee
            // that frees it (the consume-of-borrowed-tuple-field double-free the verifier used to
            // miss — a tuple has no `CPat::Con` so it previously bound NOTHING). Per-field heap-ness
            // and reclaim key come from segmenting the scrutinee's tuple mono-key (`tuple2$String$Int`
            // → ["String","Int"]) rather than a constructor's drop slots. Only the BORROWED case is
            // tracked: an OWNED tuple's fields already reclaim soundly via the Core skip-destructors
            // (the tuple_owned / nested_tuple_extract_escape / tuple_elem_discard fixtures are
            // LSan leak-gated), and tracking them here would risk a scalar-field leak false-positive.
            // …except that a skip-destructor leaves its slot to the binder, which must then be
            // freed or handed on (`let s = case t of (a, _) -> a` once leaked `a` unseen). So an
            // OWNED tuple's heap fields are tracked like a constructor's — owned, children of the
            // scrutinee — when its key segments (a scalar field then is not heap, so no false
            // positive); an unsegmented key leaves them untracked as before.
            if scrut_owned && scrut_key.is_none() && !self.mode.poly_elem {
                // no reclaim key: the fields stay untracked for reclamation, but a field that may
                // share an owner's contents is followed for that (`(x, y)` out of a `Just p` whose
                // `p` came from a generic `lookup`)
                let share_keys = scrut_share
                    .as_deref()
                    .and_then(|k| self.recinfo.split_tuple_key(k, subs.len()));
                if let Some(ks) = share_keys {
                    for (i, sp) in subs.iter().enumerate() {
                        let CPat::Var(n) = sp else { continue };
                        let borrows =
                            self.field_shares(ks.get(i).map(String::as_str), &scrut_borrows, st);
                        if !borrows.is_empty() {
                            st.insert(
                                n.clone(),
                                Val {
                                    owned: true,
                                    borrows,
                                    share_key: ks.get(i).cloned(),
                                    ..Default::default()
                                },
                            );
                            self.leak_exempt.insert(n.clone());
                        }
                    }
                }
            }
            if scrut_owned {
                let field_keys = scrut_key
                    .as_deref()
                    .and_then(|k| self.recinfo.split_tuple_key(k, subs.len()));
                if let Some(ks) = field_keys {
                    for (i, sp) in subs.iter().enumerate() {
                        let CPat::Var(n) = sp else { continue };
                        let Some(cls) = ks
                            .get(i)
                            .and_then(|el| self.recinfo.classify_tuple_elem(el))
                        else {
                            continue;
                        };
                        let share_key = ks.get(i).cloned();
                        let borrows = self.field_shares(share_key.as_deref(), &scrut_borrows, st);
                        st.insert(
                            n.clone(),
                            Val {
                                owned: true,
                                key: cls,
                                borrows,
                                share_key,
                                ..Default::default()
                            },
                        );
                        self.children
                            .entry(scrut.to_string())
                            .or_default()
                            .push((n.clone(), i));
                    }
                }
            }
            if !scrut_owned && self.mode.track_fields {
                // segment the tuple key into per-field keys; `None` ⇒ unknown (no scrut key / arity
                // mismatch) ⇒ fields are tracked CONSERVATIVELY (see `track` below). A tuple taken
                // out of a borrowed container has no reclaim key but its full type (`scrut_share`).
                let field_keys = scrut_share
                    .as_deref()
                    .and_then(|k| self.recinfo.split_tuple_key(k, subs.len()));
                for (i, sp) in subs.iter().enumerate() {
                    if let CPat::Var(n) = sp {
                        // `classify_tuple_elem`: None ⇒ scalar/non-heap; Some(_) ⇒ heap (inner is the
                        // Option reclaimer key). When the key segmented, track ONLY heap fields; when
                        // it did NOT segment, track every field — soundly, because an unresolved field
                        // is marked `poly_borrowed`, so `consume` only fires for it via `frees_heap`
                        // (a heap-param position), which a scalar field can never occupy in well-typed
                        // Core, so no scalar false-positive arises.
                        let cls = field_keys
                            .as_ref()
                            .and_then(|ks| ks.get(i))
                            .and_then(|el| self.recinfo.classify_tuple_elem(el));
                        let track = if field_keys.is_some() {
                            cls.is_some() // segmented → heap iff classified as droppable
                        } else {
                            true // unsegmented → conservative (poly_borrowed-gated below)
                        };
                        if !track {
                            continue;
                        }
                        // the tagged reclaimer key, matching the Con arm's `field_tagged_key`
                        // semantics (only `Integer`/`String` drive the drop-key cross-check).
                        let fkey = cls.flatten().filter(|k| k == "Integer" || k == "String");
                        st.insert(
                            n.clone(),
                            Val {
                                owned: false,
                                borrows: interior_borrows(),
                                key: fkey.clone(),
                                ..Default::default()
                            },
                        );
                        if fkey.is_none() && !self.mode.poly_elem {
                            self.poly_borrowed.insert(n.clone());
                        }
                    }
                }
            }
        }
    }

    /// Reconcile branch exit states into `st`. A resource live (owned, not dead) on one
    /// path but dead on another is `Unbalanced`; the merged state marks it dead so a later
    /// use/drop on the still-live path is caught. Balanced code (every branch leaves the
    /// same live set) merges cleanly with no finding.
    fn merge(&mut self, base: &State, exits: &[State], sp: Span, st: &mut State) {
        // reconcile only the resources that existed BEFORE the branch (arm-local bindings
        // go out of scope at the join, so they never need to agree). A tail case whose
        // arms each terminate has no continuation — differing arm-local state is fine.
        // Of those, only the ones an arm wrote are reconciled one by one: every other one has its
        // `base` value in every exit, which the join leaves as it is (its sharing was recorded
        // when it was freed, and its borrows have not changed since), except that a value owned
        // and dead is no longer owned after it, which `join_all` does to all of them at once.
        let mut seen: HashSet<&str> = HashSet::default();
        let mut names: Vec<&str> = Vec::new();
        for e in exits {
            for n in e.written_since(base) {
                if base.contains_key(n) && seen.insert(n) {
                    names.push(n);
                }
            }
        }
        names.sort_unstable();
        *st = base.clone();
        st.join_all();
        for name in names {
            let vals: Vec<Val> = exits
                .iter()
                .map(|e| e.get(name).cloned().unwrap_or_default())
                .collect();
            let live = |v: &Val| v.owned && v.dead.is_none();
            let any_live = vals.iter().any(live);
            let all_live = vals.iter().all(live);
            let mut merged = vals[0].clone();
            merged.borrows = vals
                .iter()
                .flat_map(|v| v.borrows.iter().cloned())
                .collect();
            if any_live && !all_live {
                // A POLYMORPHIC extracted field (heap-ness unresolved → `leak_exempt`) that is
                // owned on one path and moved out on another can only LEAK on the still-live
                // path — never a double-free (the `dead` marker below still catches a later
                // use/drop as UAF/DoubleFree). Its heap-ness is unknown here, exactly as at
                // `leak_check`, so a branch imbalance of such a field is a (possibly-scalar)
                // leak, not corruption: suppress the Unbalanced report to match the leak-exempt
                // policy (a `%1`-consumed `filter`/`keepFirst` discards its poly element on the
                // else path — reclamation can't drop a bare type variable without a witness, so
                // the imbalance is the expected poly-drop gap, not unsafe code).
                if !self.leak_exempt.contains(name) {
                    self.finding(Cat::Unbalanced, name, sp);
                }
                merged.dead = Some(Cat::Unbalanced); // conservative: catch a later use/drop
            } else if !any_live {
                merged.owned = false;
                merged.dead = vals.iter().find_map(|v| v.dead);
            } else {
                merged.owned = true;
                merged.dead = None;
            }
            if !merged.borrows.is_empty() && self.deep_freed.contains(name) {
                self.deep_freed_sharing.insert(name.to_string());
            }
            if st.get(name) != Some(&merged) {
                st.insert(name.to_string(), merged);
            }
        }
    }

    /// The values an arm of a NON-tail conditional (the value of a `let`-bound `if`/`case`) made
    /// and still owns when it ends: they go out of scope at the join, so no later `ret` sees them —
    /// each is a leak (`let t = case sc of …` inside such an arm, read and never freed: the
    /// verifier passed it while LSan reported it). A tail conditional's arms end in `ret`s, which
    /// `leak_check` already covers.
    fn arm_local_leaks(&mut self, base: &State, exits: &[State], sp: Span, tail: bool) {
        if tail || !self.collect || std::env::var_os("AXION_NO_ARM_LEAK_CHECK").is_some() {
            return;
        }
        // a field a `case` bound out of a value still owned and live at the arm's end is freed
        // with it (its deep drop after the join), not a leak
        let parents: HashMap<&str, Vec<&str>> = {
            let mut m: HashMap<&str, Vec<&str>> = HashMap::default();
            for (p, cs) in &self.children {
                for (c, _) in cs {
                    m.entry(c.as_str()).or_default().push(p.as_str());
                }
            }
            m
        };
        let mut seen: HashSet<String> = HashSet::default();
        for e in exits {
            for (name, ()) in e.owned_live.iter() {
                let key: &str = name;
                let with_parent = parents.get(key).is_some_and(|ps| {
                    ps.iter()
                        .any(|p| e.get(p).is_some_and(|v| v.owned && v.dead.is_none()))
                });
                if !base.contains_key(name)
                    && !with_parent
                    && !self.leak_exempt.contains(name)
                    && seen.insert(name.to_string())
                {
                    self.out.push(Finding {
                        cat: Cat::Leak,
                        func: self.f.to_string(),
                        var: name.to_string(),
                        span: sp,
                    });
                }
            }
        }
    }

    /// Any owned resource still live at a `ret` (and not the returned value) is a leak —
    /// EXCEPT a polymorphic extracted field, whose heap-ness is unresolved here (see
    /// `leak_exempt`); reporting it would false-flag a scalar instantiation.
    fn leak_check(&mut self, sp: Span, st: &State) {
        if !self.collect {
            return;
        }
        for (name, ()) in st.owned_live.iter() {
            if !self.leak_exempt.contains(name) {
                self.out.push(Finding {
                    cat: Cat::Leak,
                    func: self.f.to_string(),
                    var: name.to_string(),
                    span: sp,
                });
            }
        }
    }

    /// Using `atom` (borrow or move position): it and every resource it borrows must be
    /// live. Reports a `UseAfterFree` otherwise.
    fn use_atom(&mut self, atom: &Atom, sp: Span, st: &mut State) {
        let Atom::Var(v) = atom else { return };
        let (dead, borrows) = match st.get(v) {
            Some(val) => (val.dead, val.borrows.clone()),
            None => return,
        };
        if dead.is_some() {
            self.finding(Cat::UseAfterFree, v, sp);
        }
        for w in &borrows {
            if borrow_dead(st, w) {
                self.finding(Cat::UseAfterFree, v, sp); // dangling interior alias
            }
        }
    }

    /// `v` leaves WHOLE (moved, returned, aliased into a result): the fields a `case` bound out
    /// of it and never moved travel with it (`Just s -> a` hands `s` on inside `a`), so they
    /// stop being separate owned values here — as a deep `drop` of `v` retires them.
    fn kill_whole(&mut self, v: &str, cat: Cat, st: &mut State) {
        if st.get(v).is_some_and(|val| val.owned && val.dead.is_none()) {
            let gone = self.consumed_slots.get(v).cloned().unwrap_or_default();
            for (child, slot) in self.children.get(v).cloned().unwrap_or_default() {
                if !gone.contains(&slot) && st.get(&child).is_some_and(|c| c.dead.is_none()) {
                    Self::kill(&child, Cat::UseAfterFree, st);
                    self.kill_descendants(&child, Cat::UseAfterFree, st);
                }
            }
        }
        Self::kill(v, cat, st);
    }

    /// The live fields bound out of `v` (and out of those, transitively) that were not moved
    /// on: they die with `v`, which a deep free or a whole move just retired.
    fn kill_descendants(&self, v: &str, cat: Cat, st: &mut State) {
        let gone = self.consumed_slots.get(v).cloned().unwrap_or_default();
        for (child, slot) in self.children.get(v).cloned().unwrap_or_default() {
            if !gone.contains(&slot) && st.get(&child).is_some_and(|c| c.owned && c.dead.is_none())
            {
                Self::kill(&child, cat, st);
                self.kill_descendants(&child, cat, st);
            }
        }
    }

    /// Mark `v` moved-out/consumed. Only an OWNED resource dies on a move — a scalar is
    /// COPIED and an interior alias is a shared pointer (copying it is fine; its target
    /// still governs its validity), so neither is killed.
    fn kill(v: &str, cat: Cat, st: &mut State) {
        if let Some(mut val) = st.get_mut(v) {
            if (val.owned || val.moved_in) && val.dead.is_none() {
                val.dead = Some(cat);
            }
        }
    }
}

/// The known type key of each parameter of `f` (signature keys: a container's mono key, a heap
/// leaf's `String`/`Integer`/…), aligned with `params` (a lifted local's leading captures have
/// none). `None` where the type is generic, scalar or unknown.
fn sig_param_keys(lowered: &Lowered, f: &str, n_params: usize) -> Vec<Option<String>> {
    // a local function has no signature: its inferred parameter types stand in
    if !lowered.param_keys.contains_key(f) && !lowered.param_leaf.contains_key(f) {
        if let Some(ks) = lowered.local_param_keys.get(f) {
            let mut out = ks.clone();
            out.resize(n_params, None);
            return out;
        }
    }
    let keys = lowered.param_keys.get(f);
    let leaf = lowered.param_leaf.get(f);
    let n = keys.map_or(0, Vec::len).max(leaf.map_or(0, Vec::len));
    let mut out = vec![None; n_params.saturating_sub(n)];
    for i in 0..n {
        let k = keys
            .and_then(|v| v.get(i).cloned().flatten())
            .or_else(|| leaf.and_then(|v| v.get(i).cloned().flatten()));
        out.push(k);
    }
    out.truncate(n_params);
    out
}

/// Two type keys that may name the same type: equal, or one a bare constructor whose arguments
/// are unknown (`List` against `List$String`, the key a generic callee's result carries).
fn keys_agree(a: &str, b: &str) -> bool {
    if a == b {
        return true;
    }
    let (short, long) = if a.len() < b.len() { (a, b) } else { (b, a) };
    !short.contains('$') && long.split('$').next() == Some(short)
}

/// The type-key check: every value handed to a direct call has the callee's parameter type, and
/// every `drop x : K` frees `x` with its own type's destructor, wherever both keys are known.
/// A clone chosen at the wrong type (`map$String` on a `List (List String)`) balances its frees
/// perfectly, so the drop analysis passes it; this catches it.
pub fn type_mismatches(lowered: &Lowered, check: &dyn Fn(&str) -> bool) -> Vec<Finding> {
    let n_params: HashMap<&str, usize> = lowered
        .fns
        .iter()
        .map(|f| (f.name.as_str(), f.params.len()))
        .collect();
    let mut out = Vec::new();
    for f in &lowered.fns {
        if is_generated(&f.name) || !check(&f.name) {
            continue;
        }
        let mut env: TyEnv = HashMap::default();
        for (p, k) in f
            .params
            .iter()
            .zip(sig_param_keys(lowered, &f.name, f.params.len()))
        {
            if let Some(k) = k {
                env.insert(p.clone(), (k, false));
            }
        }
        let cx = TyCx {
            lowered,
            n_params: &n_params,
            func: &f.name,
        };
        cx.term(&f.body, &mut env, &mut out);
    }
    out
}

/// Each variable's type key, and whether it came from a defaulted expression (only its
/// constructor is then known: see `DEFAULTED`).
type TyEnv = HashMap<String, (String, bool)>;

struct TyCx<'a> {
    lowered: &'a Lowered,
    n_params: &'a HashMap<&'a str, usize>,
    func: &'a str,
}

impl TyCx<'_> {
    fn atom_key(env: &TyEnv, a: &Atom) -> Option<(String, bool)> {
        match a {
            Atom::Var(v) => env.get(v).cloned(),
            Atom::Str(_) => Some(("String".to_string(), false)),
            _ => None,
        }
    }

    /// The keys agree; for a value from a defaulted expression, their constructors do.
    fn agree(k: &str, (ka, poly): &(String, bool)) -> bool {
        keys_agree(k, ka) || (*poly && ctor_base(k) == ctor_base(ka))
    }

    fn finding(&self, var: &str, span: Span, out: &mut Vec<Finding>) {
        out.push(Finding {
            cat: Cat::TypeMismatch,
            func: self.func.to_string(),
            var: var.to_string(),
            span,
        });
    }

    /// Checks an operation and returns the key of its result, when known.
    fn op(
        &self,
        op: &Op,
        span: Span,
        env: &TyEnv,
        out: &mut Vec<Finding>,
    ) -> Option<(String, bool)> {
        let poly = is_defaulted(span);
        match op {
            Op::Atom(a) => Self::atom_key(env, a),
            Op::CallDirect(g, args, ty) => {
                let n = self.n_params.get(g.as_str()).copied().unwrap_or(args.len());
                if n == args.len() {
                    for (a, k) in args.iter().zip(sig_param_keys(self.lowered, g, n)) {
                        let (Some(k), Some(ka)) = (k, Self::atom_key(env, a)) else {
                            continue;
                        };
                        if !Self::agree(&k, &ka) {
                            let v = match a {
                                Atom::Var(v) => v.as_str(),
                                _ => g.as_str(),
                            };
                            self.finding(v, span, out);
                        }
                    }
                }
                // a result typed as one of the parameters has that argument's key, when the
                // call knows only the bare constructor (`append` of two `List$Msg`)
                let from_arg = self
                    .lowered
                    .ret_as_param
                    .get(g.as_str())
                    .and_then(|&i| args.get(i))
                    .and_then(|a| Self::atom_key(env, a))
                    .filter(|(ka, p)| !p && ka.contains('$'));
                match (ty, from_arg) {
                    (Some(k), Some((ka, _))) if !k.contains('$') && keys_agree(k, &ka) => {
                        Some((ka, poly))
                    }
                    _ => ty.clone().map(|k| (k, poly)),
                }
            }
            Op::MakeCon { ty, .. } | Op::MakeRecord { ty, .. } => ty.clone().map(|k| (k, poly)),
            _ => None,
        }
    }

    fn rhs(
        &self,
        rhs: &Rhs,
        span: Span,
        env: &mut TyEnv,
        out: &mut Vec<Finding>,
    ) -> Option<(String, bool)> {
        match rhs {
            Rhs::Op(op) => self.op(op, span, env, out),
            Rhs::If(_, t, e) => {
                self.term(t, &mut env.clone(), out);
                self.term(e, &mut env.clone(), out);
                None
            }
            Rhs::Case(sc, arms) => {
                let sk = match Self::atom_key(env, sc) {
                    Some((k, false)) if k.contains('$') => Some(k),
                    _ => None,
                };
                for (p, t) in arms {
                    let mut e = env.clone();
                    // a `data` field built from the type parameters has the scrutinee's instance
                    // (`MkBag m` of a `Bag$String` → `m : List$String`): a drop of it at the bare
                    // head (`List`) frees none of its elements
                    if let (Some(sk), CPat::Con(con, subs)) = (&sk, p) {
                        for (fi, sp) in subs.iter().enumerate() {
                            if let CPat::Var(n) = sp {
                                match (std::env::var_os("AXION_NO_FIELD_INST_KEY").is_none())
                                    .then(|| self.lowered.recinfo.field_inst_drop_key(con, fi, sk))
                                    .flatten()
                                {
                                    Some(k) => e.insert(n.clone(), (k, false)),
                                    None => e.remove(n),
                                };
                            }
                        }
                    }
                    self.term(t, &mut e, out);
                }
                None
            }
        }
    }

    fn term(&self, t: &Term, env: &mut TyEnv, out: &mut Vec<Finding>) {
        match t {
            Term::Let(x, rhs, sp, rest) => {
                match self.rhs(rhs, *sp, env, out) {
                    Some(k) => {
                        env.insert(x.clone(), k);
                    }
                    None => {
                        env.remove(x);
                    }
                }
                self.term(rest, env, out);
            }
            Term::Drop(x, Some(k), _, sp, rest) => {
                // (a bare constructor key on a value whose full key is known frees its cells and
                // none of its elements: `drop r : List` of a `List$Msg`)
                let bare_of_known = |kx: &(String, bool)| {
                    !kx.1 && !k.contains('$') && kx.0.contains('$') && kx.0 != *k
                };
                if env
                    .get(x)
                    .is_some_and(|kx| !Self::agree(k, kx) || bare_of_known(kx))
                {
                    self.finding(x, *sp, out);
                }
                self.term(rest, env, out);
            }
            Term::Drop(_, None, _, _, rest) => self.term(rest, env, out),
            Term::Ret(rhs, sp) => {
                self.rhs(rhs, *sp, env, out);
            }
        }
    }
}

/// The variable a straight-line arm hands back (`… ret v`), if it ends in a bare variable.
fn arm_tail_var(t: &Term) -> Option<&String> {
    match t {
        Term::Let(_, _, _, b) | Term::Drop(_, _, _, _, b) => arm_tail_var(b),
        Term::Ret(Rhs::Op(Op::Atom(Atom::Var(v))), _) => Some(v),
        Term::Ret(..) => None,
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::core::RecordInfo;

    fn one(f: CoreFn) -> Vec<Finding> {
        verify(&Lowered {
            fns: vec![f],
            borrow_args: BorrowArgs::default(),
            recinfo: RecordInfo::default(),
            param_keys: crate::fxhash::HashMap::default(),
            param_leaf: crate::fxhash::HashMap::default(),
            not_native: crate::fxhash::HashMap::default(),
            local_param_keys: crate::fxhash::HashMap::default(),
            param_scalar: crate::fxhash::HashMap::default(),
            capture_keys: crate::fxhash::HashMap::default(),
            ret_as_param: crate::fxhash::HashMap::default(),
        })
    }

    fn fn_body(body: Term) -> CoreFn {
        CoreFn {
            name: "t".into(),
            params: vec![],
            captures: vec![],
            is_closure: false,
            owned_params: vec![],
            owned_drop_ty: vec![],
            body,
        }
    }

    /// The verifier CATCHES a double-free (the other half of its validation: the fixture
    /// gate proves no false positives, this proves it isn't vacuously silent).
    #[test]
    fn flags_double_free() {
        // let x = (1, 2);  drop x;  drop x;  ret 0
        let body = Term::Let(
            "x".into(),
            Rhs::Op(Op::MakeTuple(vec![Atom::Int(1), Atom::Int(2)])),
            (0, 0),
            Box::new(Term::Drop(
                "x".into(),
                None,
                vec![],
                (0, 0),
                Box::new(Term::Drop(
                    "x".into(),
                    None,
                    vec![],
                    (0, 0),
                    Box::new(Term::Ret(Rhs::Op(Op::Atom(Atom::Int(0))), (0, 0))),
                )),
            )),
        );
        let fs = one(fn_body(body));
        assert!(
            fs.iter().any(|f| f.cat == Cat::DoubleFree),
            "expected a DoubleFree finding, got {fs:?}"
        );
    }

    /// The verifier CATCHES using a value after it is dropped.
    #[test]
    fn flags_use_after_free() {
        // let x = (1, 2);  drop x;  ret (x)   -- x used after free
        let body = Term::Let(
            "x".into(),
            Rhs::Op(Op::MakeTuple(vec![Atom::Int(1), Atom::Int(2)])),
            (0, 0),
            Box::new(Term::Drop(
                "x".into(),
                None,
                vec![],
                (0, 0),
                Box::new(Term::Ret(Rhs::Op(Op::Atom(Atom::Var("x".into()))), (0, 0))),
            )),
        );
        let fs = one(fn_body(body));
        assert!(
            fs.iter().any(|f| f.cat == Cat::UseAfterFree),
            "expected a UseAfterFree finding, got {fs:?}"
        );
    }

    /// A closure borrows its captures: freeing one before the closure's call is a
    /// use-after-free (the old Auto-Drop placement), and freeing it after is clean — as is
    /// calling the closure twice (a call borrows the closure).
    #[test]
    fn closure_capture_must_outlive_its_calls() {
        let sp = (0, 0);
        let clo = |rest: Term| {
            Term::Let(
                "s".into(),
                Rhs::Op(Op::ShowInt(Atom::Int(7))),
                sp,
                Box::new(Term::Let(
                    "g".into(),
                    Rhs::Op(Op::MakeClosure {
                        func: "lam".into(),
                        captures: vec![Atom::Var("s".into())],
                        owns: false,
                    }),
                    sp,
                    Box::new(rest),
                )),
            )
        };
        let call = |x: &str, rest: Term| {
            Term::Let(
                x.into(),
                Rhs::Op(Op::CallClosure(
                    Atom::Var("g".into()),
                    vec![Atom::Int(1)],
                    None,
                )),
                sp,
                Box::new(rest),
            )
        };
        let drop = |v: &str, key: Option<&str>, rest: Term| {
            Term::Drop(
                v.into(),
                key.map(str::to_string),
                vec![],
                sp,
                Box::new(rest),
            )
        };
        let ret = || Term::Ret(Rhs::Op(Op::Atom(Atom::Var("r".into()))), sp);
        // drop s; call g  → UAF
        let early = clo(drop("s", Some("String"), call("r", drop("g", None, ret()))));
        let fs = one(fn_body(early));
        assert!(
            fs.iter()
                .any(|f| f.cat == Cat::UseAfterFree && f.var == "g"),
            "expected a UseAfterFree of the closure, got {fs:?}"
        );
        // call g twice; drop g; drop s  → clean
        let ok = clo(call(
            "q",
            call("r", drop("g", None, drop("s", Some("String"), ret()))),
        ));
        let fs = one(fn_body(ok));
        assert!(fs.is_empty(), "expected no findings, got {fs:?}");
    }

    /// `let s = show 7; let t = (s, 1); <tail on t>; ret 0` — `s` (an owned heap String) is
    /// moved into the tuple, so only a keyed (deep) drop of `t` reclaims it.
    fn string_in_tuple(drop_key: Option<String>, destructure_first: bool) -> CoreFn {
        let ret0 = || Box::new(Term::Ret(Rhs::Op(Op::Atom(Atom::Int(0))), (0, 0)));
        let drop_t = Term::Drop("t".into(), drop_key, vec![], (0, 0), ret0());
        let after_t = if destructure_first {
            // case t of (a, b) -> drop a : String ; drop t ; ret 0   (field moved out first)
            Term::Ret(
                Rhs::Case(
                    Atom::Var("t".into()),
                    vec![(
                        CPat::Tuple(vec![CPat::Var("a".into()), CPat::Var("b".into())]),
                        Term::Drop(
                            "a".into(),
                            Some("String".into()),
                            vec![],
                            (0, 0),
                            Box::new(drop_t),
                        ),
                    )],
                ),
                (0, 0),
            )
        } else {
            drop_t
        };
        fn_body(Term::Let(
            "s".into(),
            Rhs::Op(Op::ShowInt(Atom::Int(7))),
            (0, 0),
            Box::new(Term::Let(
                "t".into(),
                Rhs::Op(Op::MakeTuple(vec![Atom::Var("s".into()), Atom::Int(1)])),
                (0, 0),
                Box::new(after_t),
            )),
        ))
    }

    /// `case t of (a, b) -> drop a ; drop t : tuple2$String$Int` frees `a` twice: the tuple's
    /// field binders were not tied to their slots (`binder_of` held constructor binders only),
    /// so the deep drop of a tuple whose field was already consumed went unseen. With the slot
    /// skipped (`skip{0}`) it is the correct shape.
    #[test]
    fn flags_deep_drop_of_tuple_after_its_field_was_freed() {
        // f t = case t of (a, b) -> drop a : String ; drop t : tuple2$String$Int{skip} ; ret 0,
        // `t` an owned (`%1`) parameter, as in an owning clone
        let key = "tuple2$String$Int".to_string();
        let f = |skip: Vec<usize>| CoreFn {
            name: "f".into(),
            params: vec!["t".into()],
            captures: vec![],
            is_closure: false,
            owned_params: vec!["t".into()],
            owned_drop_ty: vec![("t".into(), Some(key.clone()))],
            body: Term::Ret(
                Rhs::Case(
                    Atom::Var("t".into()),
                    vec![(
                        CPat::Tuple(vec![CPat::Var("a".into()), CPat::Var("b".into())]),
                        Term::Drop(
                            "a".into(),
                            Some("String".into()),
                            vec![],
                            (0, 0),
                            Box::new(Term::Drop(
                                "t".into(),
                                Some(key.clone()),
                                skip,
                                (0, 0),
                                Box::new(Term::Ret(Rhs::Op(Op::Atom(Atom::Int(0))), (0, 0))),
                            )),
                        ),
                    )],
                ),
                (0, 0),
            ),
        };
        let check = |skip: Vec<usize>| {
            verify(&Lowered {
                fns: vec![f(skip)],
                borrow_args: BorrowArgs::default(),
                recinfo: RecordInfo::default(),
                param_keys: [("f".to_string(), vec![Some(key.clone())])]
                    .into_iter()
                    .collect(),
                param_leaf: crate::fxhash::HashMap::default(),
                not_native: crate::fxhash::HashMap::default(),
                local_param_keys: crate::fxhash::HashMap::default(),
                param_scalar: crate::fxhash::HashMap::default(),
                capture_keys: crate::fxhash::HashMap::default(),
                ret_as_param: crate::fxhash::HashMap::default(),
            })
        };
        let fs = check(vec![]);
        assert!(
            fs.iter().any(|f| f.cat == Cat::DoubleFree && f.var == "t"),
            "expected a DoubleFree on `t`, got {fs:?}"
        );
        let fs = check(vec![0]);
        assert!(fs.is_empty(), "the skipping drop must be clean, got {fs:?}");
    }

    #[test]
    fn flags_tuple_freed_after_a_let_case_handed_out_its_field() {
        // let a = strcat "a" "b"; let b = strcat "x" "y"; let t = tuple a b
        // let r = case t of (x, _) -> ret x      (`fst t`, the field handed out, `t` still live)
        // drop t : tuple2$String$String{skip}; drop r : String; ret 0
        let key = "tuple2$String$String".to_string();
        let s = |a: &str, b: &str| {
            Rhs::Op(Op::RtCall {
                func: "axion_strcat".into(),
                args: vec![Atom::Str(a.into()), Atom::Str(b.into())],
                returns: true,
            })
        };
        let body = |skip: Vec<usize>| {
            let tail = Term::Drop(
                "t".into(),
                Some(key.clone()),
                skip,
                (0, 0),
                Box::new(Term::Drop(
                    "r".into(),
                    Some("String".into()),
                    vec![],
                    (0, 0),
                    Box::new(Term::Ret(Rhs::Op(Op::Atom(Atom::Int(0))), (0, 0))),
                )),
            );
            let r = Term::Let(
                "r".into(),
                Rhs::Case(
                    Atom::Var("t".into()),
                    vec![(
                        CPat::Tuple(vec![CPat::Var("x".into()), CPat::Wild]),
                        Term::Ret(Rhs::Op(Op::Atom(Atom::Var("x".into()))), (0, 0)),
                    )],
                ),
                (0, 0),
                Box::new(tail),
            );
            let t = Term::Let(
                "t".into(),
                Rhs::Op(Op::MakeTuple(vec![
                    Atom::Var("a".into()),
                    Atom::Var("b".into()),
                ])),
                (0, 0),
                Box::new(r),
            );
            let b = Term::Let("b".into(), s("x", "y"), (0, 0), Box::new(t));
            Term::Let("a".into(), s("a", "b"), (0, 0), Box::new(b))
        };
        let check = |skip: Vec<usize>| {
            verify(&Lowered {
                fns: vec![CoreFn {
                    name: "main".into(),
                    params: vec![],
                    captures: vec![],
                    is_closure: false,
                    owned_params: vec![],
                    owned_drop_ty: vec![],
                    body: body(skip),
                }],
                borrow_args: BorrowArgs::default(),
                recinfo: RecordInfo::default(),
                param_keys: crate::fxhash::HashMap::default(),
                param_leaf: crate::fxhash::HashMap::default(),
                not_native: crate::fxhash::HashMap::default(),
                local_param_keys: crate::fxhash::HashMap::default(),
                param_scalar: crate::fxhash::HashMap::default(),
                capture_keys: crate::fxhash::HashMap::default(),
                ret_as_param: crate::fxhash::HashMap::default(),
            })
        };
        let fs = check(vec![]);
        assert!(
            fs.iter().any(|f| f.cat == Cat::DoubleFree && f.var == "t"),
            "expected a DoubleFree on `t`, got {fs:?}"
        );
        let fs = check(vec![0]);
        assert!(
            fs.is_empty(),
            "skipping the handed-out slot must be clean, got {fs:?}"
        );
    }

    /// A flat (unkeyed) free of a tuple that owns a moved-in String frees only the cell: the
    /// String leaks. The verifier used to accept this (LSan caught it, the verifier did not).
    #[test]
    fn flags_flat_free_of_value_owning_moved_in_heap() {
        let fs = one(string_in_tuple(None, false));
        assert!(
            fs.iter().any(|f| f.cat == Cat::Leak && f.var == "t"),
            "expected a leak on `t`, got {fs:?}"
        );
        // the keyed drop reclaims the String: clean
        let fs = one(string_in_tuple(Some("tuple2$String$Int".into()), false));
        assert!(fs.is_empty(), "keyed drop must be clean, got {fs:?}");
        // a shell free after the field was moved out by a `case` is correct: clean
        let fs = one(string_in_tuple(None, true));
        assert!(
            !fs.iter().any(|f| f.cat == Cat::Leak && f.var == "t"),
            "shell free after move-out flagged: {fs:?}"
        );
    }

    /// `twice xs = let a = call sink xs; let b = call sink xs; ret 0`, where `sink` owns its
    /// argument (frees it) and `twice`'s `xs` is not borrowed (its caller moved it in). Handing
    /// `xs` to `sink` twice frees it twice; the verifier used to accept it because `xs` has no
    /// `%1` and so was treated as a borrow.
    #[test]
    fn flags_a_moved_in_param_handed_over_twice() {
        let ret0 = || Box::new(Term::Ret(Rhs::Op(Op::Atom(Atom::Int(0))), (0, 0)));
        let call = |v: &str, k: Box<Term>| {
            Box::new(Term::Let(
                v.into(),
                Rhs::Op(Op::CallDirect(
                    "sink".into(),
                    vec![Atom::Var("xs".into())],
                    None,
                )),
                (0, 0),
                k,
            ))
        };
        let sink = CoreFn {
            name: "sink".into(),
            params: vec!["xs".into()],
            captures: vec![],
            is_closure: false,
            owned_params: vec!["xs".into()],
            owned_drop_ty: vec![("xs".into(), Some("List$String".into()))],
            body: Term::Drop(
                "xs".into(),
                Some("List$String".into()),
                vec![],
                (0, 0),
                ret0(),
            ),
        };
        let twice = |n: usize| CoreFn {
            name: "twice".into(),
            params: vec!["xs".into()],
            captures: vec![],
            is_closure: false,
            owned_params: vec![],
            owned_drop_ty: vec![],
            body: if n == 2 {
                *call("a", call("b", ret0()))
            } else {
                *call("a", ret0())
            },
        };
        let run = |n: usize| {
            verify(&Lowered {
                fns: vec![sink.clone(), twice(n)],
                borrow_args: BorrowArgs::default(),
                recinfo: RecordInfo::default(),
                param_keys: [("twice".to_string(), vec![Some("List$String".to_string())])]
                    .into_iter()
                    .collect(),
                param_leaf: crate::fxhash::HashMap::default(),
                not_native: crate::fxhash::HashMap::default(),
                local_param_keys: crate::fxhash::HashMap::default(),
                param_scalar: crate::fxhash::HashMap::default(),
                capture_keys: crate::fxhash::HashMap::default(),
                ret_as_param: crate::fxhash::HashMap::default(),
            })
        };
        let fs = run(2);
        assert!(
            fs.iter()
                .any(|f| f.cat == Cat::UseAfterFree && f.var == "xs"),
            "expected the second hand-over of `xs` flagged, got {fs:?}"
        );
        let fs = run(1);
        assert!(
            fs.is_empty(),
            "a single hand-over must be clean, got {fs:?}"
        );
    }

    /// `let s1 = show 1; let s2 = show 2; let t = (s1, s2); case t of (a, <second>) -> drop a :
    /// String; [drop b : String;] drop t; ret 0` — the shell's flat free is correct only once
    /// BOTH slots were moved out.
    fn two_strings(bind_second: bool) -> CoreFn {
        let ret0 = || Box::new(Term::Ret(Rhs::Op(Op::Atom(Atom::Int(0))), (0, 0)));
        let s_drop = |v: &str, k: Box<Term>| {
            Box::new(Term::Drop(
                v.into(),
                Some("String".into()),
                vec![],
                (0, 0),
                k,
            ))
        };
        let drop_t = Box::new(Term::Drop("t".into(), None, vec![], (0, 0), ret0()));
        let (second, arm) = if bind_second {
            (CPat::Var("b".into()), s_drop("a", s_drop("b", drop_t)))
        } else {
            (CPat::Wild, s_drop("a", drop_t))
        };
        let show = |v: &str, n: i64, k: Term| {
            Term::Let(
                v.into(),
                Rhs::Op(Op::ShowInt(Atom::Int(n))),
                (0, 0),
                Box::new(k),
            )
        };
        fn_body(show(
            "s1",
            1,
            show(
                "s2",
                2,
                Term::Let(
                    "t".into(),
                    Rhs::Op(Op::MakeTuple(vec![
                        Atom::Var("s1".into()),
                        Atom::Var("s2".into()),
                    ])),
                    (0, 0),
                    Box::new(Term::Ret(
                        Rhs::Case(
                            Atom::Var("t".into()),
                            vec![(CPat::Tuple(vec![CPat::Var("a".into()), second]), *arm)],
                        ),
                        (0, 0),
                    )),
                ),
            ),
        ))
    }

    /// A `case` that leaves a heap slot as `_` does not move it out: the shell's flat free then
    /// leaks it. Binding every heap slot (each then freed on its own) makes the flat free correct.
    #[test]
    fn flat_free_after_partial_move_out_is_a_leak() {
        let fs = one(two_strings(false));
        assert!(
            fs.iter().any(|f| f.cat == Cat::Leak && f.var == "t"),
            "expected a leak on `t`, got {fs:?}"
        );
        let fs = one(two_strings(true));
        assert!(
            fs.is_empty(),
            "every slot moved out: expected clean, got {fs:?}"
        );
    }

    fn bignum(name: &str, dropkey: Option<String>, body_tail: Term) -> CoreFn {
        // let x = rtcall axion_bignum_from_i64 8 ; drop x [dropkey] ; <tail>
        let body = Term::Let(
            name.into(),
            Rhs::Op(Op::RtCall {
                func: "axion_bignum_from_i64".into(),
                args: vec![Atom::Int(8)],
                returns: true,
            }),
            (0, 0),
            Box::new(Term::Drop(
                name.into(),
                dropkey,
                vec![],
                (0, 0),
                Box::new(body_tail),
            )),
        );
        fn_body(body)
    }

    /// The drop-key cross-check CATCHES a boxed `Integer` freed with the wrong reclaimer —
    /// a flat `free` (`key = None`) instead of `axion_bignum_free` (`Some("Integer")`). This
    /// is the class the multi-param bad-free belonged to; freeing a bignum as a plain cell
    /// leaks its limbs / bad-frees a tagged value.
    #[test]
    fn flags_wrong_drop_key_on_integer() {
        let ret0 = Term::Ret(Rhs::Op(Op::Atom(Atom::Int(0))), (0, 0));
        let fs = one(bignum("x", None, ret0));
        assert!(
            fs.iter().any(|f| f.cat == Cat::WrongDropKey),
            "expected WrongDropKey for a flat-freed Integer, got {fs:?}"
        );
    }

    /// The dual: freeing the same boxed `Integer` with its CORRECT tagged key is clean — the
    /// cross-check is not vacuously firing.
    #[test]
    fn correct_integer_drop_key_is_ok() {
        let ret0 = Term::Ret(Rhs::Op(Op::Atom(Atom::Int(0))), (0, 0));
        let fs = one(bignum("x", Some("Integer".into()), ret0));
        assert!(
            !fs.iter().any(|f| f.cat == Cat::WrongDropKey),
            "a correctly-keyed Integer drop must not flag, got {fs:?}"
        );
    }

    /// The type-key check: a clone chosen at the wrong type (`lens$String` calling `map$String` on
    /// its `List (List String)`) balances every free, so only the keys show it. A `List (List
    /// String)` handed to a `String` parameter is flagged; the same call at the right type, or
    /// with a bare `List` key (element unknown), is not.
    #[test]
    fn flags_argument_of_another_type() {
        let mk = |caller_key: &str| {
            let g_fn = CoreFn {
                name: "g".into(),
                params: vec!["s".into()],
                captures: vec![],
                is_closure: false,
                owned_params: vec![],
                owned_drop_ty: vec![],
                body: Term::Ret(Rhs::Op(Op::Atom(Atom::Int(0))), (0, 0)),
            };
            let f_fn = CoreFn {
                name: "f".into(),
                params: vec!["xss".into()],
                captures: vec![],
                is_closure: false,
                owned_params: vec![],
                owned_drop_ty: vec![],
                body: Term::Ret(
                    Rhs::Op(Op::CallDirect(
                        "g".into(),
                        vec![Atom::Var("xss".into())],
                        None,
                    )),
                    (0, 0),
                ),
            };
            let mut param_keys = crate::fxhash::HashMap::default();
            param_keys.insert("f".to_string(), vec![Some(caller_key.to_string())]);
            let mut param_leaf = crate::fxhash::HashMap::default();
            param_leaf.insert("g".to_string(), vec![Some("String".to_string())]);
            verify(&Lowered {
                fns: vec![g_fn, f_fn],
                borrow_args: BorrowArgs::default(),
                recinfo: RecordInfo::default(),
                param_keys,
                param_leaf,
                not_native: crate::fxhash::HashMap::default(),
                local_param_keys: crate::fxhash::HashMap::default(),
                param_scalar: crate::fxhash::HashMap::default(),
                capture_keys: crate::fxhash::HashMap::default(),
                ret_as_param: crate::fxhash::HashMap::default(),
            })
        };
        let bad = mk("List$List$String");
        assert!(
            bad.iter()
                .any(|f| f.cat == Cat::TypeMismatch && f.var == "xss"),
            "expected TypeMismatch, got {bad:?}"
        );
        assert!(keys_agree("List", "List$String"));
        assert!(!keys_agree("List$String", "List$List$String"));
        assert!(!keys_agree("String", "List$String"));
    }

    /// The drop-key check reaches a PARAMETER's key too (seeded from `owned_drop_ty`): a `%1`
    /// `Integer` param flat-freed (`key = None`) is a bad-free. Guards the param-key seeding that
    /// extends the cross-check to fields extracted from a param (proven end-to-end on either_discard).
    #[test]
    fn flags_wrong_drop_key_on_integer_param() {
        let f = CoreFn {
            name: "t".into(),
            params: vec!["x".into()],
            captures: vec![],
            is_closure: false,
            owned_params: vec!["x".into()],
            owned_drop_ty: vec![("x".into(), Some("Integer".into()))],
            // drop x (flat free) ; ret 0
            body: Term::Drop(
                "x".into(),
                None,
                vec![],
                (0, 0),
                Box::new(Term::Ret(Rhs::Op(Op::Atom(Atom::Int(0))), (0, 0))),
            ),
        };
        let fs = one(f);
        assert!(
            fs.iter().any(|f| f.cat == Cat::WrongDropKey),
            "expected WrongDropKey for a flat-freed Integer param, got {fs:?}"
        );
    }

    /// A flat free must not leave a heap field behind. `Box` owns a `P`; a function owning a `Box`
    /// that only reads `inner` and then frees the `Box` flat (`drop x`, no key) leaks the `P`
    /// (an owning clone with no drop key for its parameter once did exactly this, and only the
    /// sanitizer saw it). Freed with its destructor, or flat after a `case` took `inner` out and
    /// freed it, it is clean.
    #[test]
    fn a_flat_free_that_leaves_a_heap_field_is_a_leak() {
        let src = "data P = P { a :: Int, b :: Int }\n\
                   data Box = Box { inner :: P, tag :: Int }\n\
                   main :: Int\nmain = 0\n";
        let tokens = crate::lexer::lex(src).unwrap();
        let lines = crate::lexer::LineMap::new(src);
        let module = crate::parser::parse_module(&crate::layout::layout(&tokens, &lines)).unwrap();
        let ret = |v: &str| Term::Ret(Rhs::Op(Op::Atom(Atom::Var(v.into()))), (0, 0));
        let owning = |body: Term| CoreFn {
            name: "t".into(),
            params: vec!["x".into()],
            captures: vec![],
            is_closure: false,
            owned_params: vec!["x".into()],
            owned_drop_ty: vec![("x".into(), Some("Box".into()))],
            body,
        };
        let check = |f: CoreFn| {
            verify(&Lowered {
                fns: vec![f],
                borrow_args: BorrowArgs::default(),
                recinfo: RecordInfo::build(&module),
                param_keys: crate::fxhash::HashMap::default(),
                param_leaf: crate::fxhash::HashMap::default(),
                not_native: crate::fxhash::HashMap::default(),
                local_param_keys: crate::fxhash::HashMap::default(),
                param_scalar: crate::fxhash::HashMap::default(),
                capture_keys: crate::fxhash::HashMap::default(),
                ret_as_param: crate::fxhash::HashMap::default(),
            })
        };
        // let t = field tag x; drop x (flat); ret t
        let read_then = |key: Option<String>| {
            owning(Term::Let(
                "t".into(),
                Rhs::Op(Op::Field {
                    name: "tag".into(),
                    rec: Atom::Var("x".into()),
                }),
                (0, 0),
                Box::new(Term::Drop(
                    "x".into(),
                    key,
                    vec![],
                    (0, 0),
                    Box::new(ret("t")),
                )),
            ))
        };
        let fs = check(read_then(None));
        assert!(
            fs.iter().any(|f| f.cat == Cat::Leak && f.var == "x"),
            "expected a leak for the flat free, got {fs:?}"
        );
        let fs = check(read_then(Some("Box".into())));
        assert!(fs.is_empty(), "the destructor frees `inner` too: {fs:?}");
        // case x of Box i t -> drop x (flat); drop i : P; ret t
        let taken = owning(Term::Ret(
            Rhs::Case(
                Atom::Var("x".into()),
                vec![(
                    CPat::Con(
                        "Box".into(),
                        vec![CPat::Var("i".into()), CPat::Var("t".into())],
                    ),
                    Term::Drop(
                        "x".into(),
                        None,
                        vec![],
                        (0, 0),
                        Box::new(Term::Drop(
                            "i".into(),
                            Some("P".into()),
                            vec![],
                            (0, 0),
                            Box::new(ret("t")),
                        )),
                    ),
                )],
            ),
            (0, 0),
        ));
        let fs = check(taken);
        assert!(fs.is_empty(), "`inner` was taken out and freed: {fs:?}");
    }

    /// A well-balanced function (allocate, use, drop once) produces no corruption finding.
    #[test]
    fn clean_alloc_drop_is_ok() {
        // let x = (1, 2);  drop x;  ret 0
        let body = Term::Let(
            "x".into(),
            Rhs::Op(Op::MakeTuple(vec![Atom::Int(1), Atom::Int(2)])),
            (0, 0),
            Box::new(Term::Drop(
                "x".into(),
                None,
                vec![],
                (0, 0),
                Box::new(Term::Ret(Rhs::Op(Op::Atom(Atom::Int(0))), (0, 0))),
            )),
        );
        let fs = one(fn_body(body));
        assert!(
            !fs.iter().any(|f| f.cat.is_corruption()),
            "unexpected corruption finding: {fs:?}"
        );
    }

    /// The verifier CATCHES a leak (an owned resource live at the exit, never freed nor
    /// returned) and it is GATE-WORTHY (`leak_gates`) in ordinary code.
    #[test]
    fn flags_gate_worthy_leak() {
        // let x = (1, 2);  ret 0     -- x allocated, never dropped, not returned → leak
        let body = Term::Let(
            "x".into(),
            Rhs::Op(Op::MakeTuple(vec![Atom::Int(1), Atom::Int(2)])),
            (0, 0),
            Box::new(Term::Ret(Rhs::Op(Op::Atom(Atom::Int(0))), (0, 0))),
        );
        let fs = one(fn_body(body));
        let leak = fs.iter().find(|f| f.cat == Cat::Leak);
        assert!(leak.is_some(), "expected a Leak finding, got {fs:?}");
        assert!(
            leak_gates(leak.unwrap()),
            "the leak should gate native compilation"
        );
    }

    /// A leak inside a compiler-synthesized session/parmap state machine (`*$step`) gates like
    /// any other: its tasks reclaim what they own, so nothing there is a tolerated residual.
    #[test]
    fn synthetic_worker_leak_gates() {
        let body = Term::Let(
            "x".into(),
            Rhs::Op(Op::MakeTuple(vec![Atom::Int(1), Atom::Int(2)])),
            (0, 0),
            Box::new(Term::Ret(Rhs::Op(Op::Atom(Atom::Int(0))), (0, 0))),
        );
        let mut f = fn_body(body);
        f.name = "worker$step".into();
        let fs = one(f);
        let leak = fs.iter().find(|f| f.cat == Cat::Leak);
        assert!(leak.is_some(), "the leak is still detected/reported");
        assert!(leak_gates(leak.unwrap()), "a $step worker leak must gate");
    }
}
