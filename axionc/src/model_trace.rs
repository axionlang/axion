//! `--emit model-trace` — M2 whole-fragment faithfulness bridge (metatheory/bridge.md widening).
//!
//! For each Core function that lies in the **AxionDrop owned-set fragment** (alloc/use/drop/moveOut
//! /branch), this translates its final drop-inserted Core into an `AxionDrop.Expr` term and emits a
//! Lean line
//!
//! ```lean
//! example : AxionDrop.acceptsL (<term>) = <verify-verdict> := by rfl
//! ```
//!
//! `AxionDrop.acceptsL` is the executable checker proven (`AxionDrop.chk_correct`) to decide the
//! relational `accepts`, which `AxionDrop.sound` proves memory-safe + leak-free. Its `brn` compares
//! OWNED-SETS (not full state), matching `verify.rs`'s `merge_vals`, so arms that move out different
//! numbers of temporaries still balance (the `build n = if _ then LNil else LCons n (build (n-1))`
//! shape). So if Lean accepts every emitted `example`, the model's OWN judgment machine-checks to
//! AGREE with the real verifier on every in-fragment function — the whole-fragment upgrade over the
//! 8 curated shapes.
//!
//! A heap-extracting `case` IS in-fragment (both scrutinee kinds), mirroring `verify.rs::bind_pattern`:
//! for an OWNED scrutinee each CONCRETE-heap field transfers OUT as a fresh owned resource (`alloc`;
//! the arm then drops/moves it); for a BORROWED scrutinee each is an interior ALIAS, modeled as an
//! extra `borrowed` (B) cell — use OK, move/drop rejected, never a leak (sound because a borrowed
//! param's owner is never freed in-frame). POLYMORPHIC fields (no concrete drop slot) are left
//! untracked, exactly as the verifier's leak-exempt policy.
//!
//! SOUNDNESS OF THE BRIDGE rests on the fragment classification being HONEST: the translator is
//! CONSERVATIVE — any construct outside its vocabulary (a closure, an interior-`Field` alias, an
//! array/arena/session op, a record update, a borrowed-value ESCAPE (move-out of a borrow), or an
//! owned-tuple pattern) makes the function OUT of fragment (skipped and counted), never
//! mistranslated. A shrinking in-model fraction is a visible finding, not a silent pass.

use crate::core::{Atom, BorrowArgs, CPat, CoreFn, Lowered, Op, RecordInfo, Rhs, Term};
use crate::delta::op_delta_effect;
use crate::fxhash::{HashMap, HashSet};
/// A model op (mirror of `AxionMove.Op`).
#[derive(PartialEq)]
enum MOp {
    Alloc(u32),
    Use(u32),
    Drop(u32),
    MoveOut(u32),
}

/// A model expression (mirror of `AxionMove.Expr`).
enum MExpr {
    Done,
    Op(MOp, Box<MExpr>),
    Brn(Box<MExpr>, Box<MExpr>, Box<MExpr>),
}

/// Same exclusion the verifier uses: hand-written destructors / deep-copiers are not Auto-Drop
/// output, so they are never in the fragment.
fn is_generated(name: &str) -> bool {
    name.starts_with("axion_drop_")
        || name.starts_with("axion_copy_")
        || name.starts_with(crate::core::ARROP)
}

struct Tr<'a> {
    ba: &'a BorrowArgs,
    /// functions whose results the model has shown carry no interior pointer into a borrowed
    /// argument (`clean_callees`): a call to one is NOT alias-suspect.
    clean: &'a HashSet<String>,
    /// this function moves out (returns or embeds) a value that may alias a caller's argument —
    /// so its own result may, and it is not clean.
    leaks_suspect: bool,
    recinfo: &'a RecordInfo,
    /// heap variables currently tracked → their model cell id.
    ids: HashMap<String, u32>,
    /// cell ids of BORROWED heap cells (caller-owned, use-only): borrowed params AND fields extracted
    /// from a borrowed scrutinee (interior aliases — use OK, move/drop rejected, never a leak). They
    /// seed `AxionDrop.acceptsL [B]` as `borrowed`. Moving one OUT is the AxionAlias borrow-return
    /// class, outside this fragment — so it is rejected.
    borrowed: HashSet<u32>,
    /// cell ids bound from a CALL (`CallDirect`/`CallClosure`): a callee may return an interior
    /// alias of an arg (`grabHead xs = Just (head-of-xs)`), which the owned-set model cannot verify
    /// as alias-free. So `case`-extracting fields from a call-result scrutinee is out of fragment
    /// (the `user_alias_borrow` interprocedural double-free). A param or locally-built scrutinee
    /// (foldl's `xs`) is NOT suspect — its ownership is manifest.
    alias_suspect: HashSet<u32>,
    next: u32,
    /// a SEPARATE high id space for borrowed extracted fields, so their ids never collide with the
    /// per-arm-reused owned `next` ids (an id can't be both owned-`alloc`ed and seeded `borrowed`).
    borrow_next: u32,
    /// OWNED scrutinee var → the constructor of the `case` arm being translated. A raw field load
    /// `loadraw s+off` inside the arm is Auto-Drop's per-field drop of a wildcard-discarded heap
    /// field (`emit_per_field_drops`): it extracts that one slot, exactly as a pattern variable
    /// would (`verify.rs::bind_raw_field`), so it translates to the same `alloc` of an owned child.
    arm_con: HashMap<String, String>,
    /// the highest owned id handed out so far, so the code after a join never reuses an id an arm
    /// allocated (arms each restart `next` from the same point).
    hi: u32,
    /// while translating the arms of a `let x = if …`/`let x = case …`: where each arm's result
    /// goes (see `ResultSink`).
    result: Option<ResultSink>,
    /// params the verifier seeds as owning nothing (not `%1`, never freed, no heap key: a generic
    /// `List a` param): a `case` on one binds its heap fields as interior aliases, exactly as a
    /// borrowed scrutinee — so it becomes a borrowed (B) cell when first scrutinized.
    lent_params: HashSet<String>,
    /// each param's container key (`tuple2$String$Int`), as the verifier seeds it.
    keys: HashMap<String, String>,
    /// each OWNED local's reclaim key as the verifier holds it: a produced value's `makes` key,
    /// a field moved out of an owned scrutinee its tagged key (`bind_pattern`). An owned tuple
    /// whose key segments has its heap fields tracked as owned children; one without a key, not.
    own_keys: HashMap<String, String>,
    /// `let x = field r` of a HEAP field: `x` is an interior pointer into `r`'s cell (the verifier's
    /// `alias_target`). While `x` is only READ it is modeled as a second name for that cell: a read
    /// of `x` is a `use` of the cell, so reading it after `r` is freed or moved out is rejected,
    /// exactly as `verify.rs` rejects the dangling read. Dropping or moving `x` (the projection
    /// transfer) is outside the fragment.
    aliases: HashMap<String, u32>,
    /// OWNED scrutinee var → the cells extracted from it in the current `case` arm, with their
    /// field index. A DEEP drop of the scrutinee (`drop p : P skip{…}`) frees every one whose
    /// slot is not skipped, as `verify.rs::do_drop` does (`children`); one already gone makes
    /// that drop a double free, which the model then rejects too.
    children: HashMap<String, Vec<(usize, u32)>>,
    /// the child cells made for heap fields READ out of an owned record (`field name r`), which
    /// the record still owns: see `tr_op`'s `Op::Field`.
    field_kids: HashSet<u32>,
    /// the names of values moved into a record by an update (`_t4` in `u5 = u2 { om = _t4 }`):
    /// their cell is the record's field cell now, and a deep drop of it still frees what was
    /// read out of them (`children`)
    moved_names: HashMap<u32, Vec<String>>,
    /// field cells that left WITH a record holding them (moved whole, returned): alive there
    travelled: HashSet<u32>,
    /// names that may point into memory a CALLER owns without being a tracked cell: the
    /// untracked params (a generic `List a` the caller lends has no heap key) and every field
    /// bound by a `case` on a lent or borrowed scrutinee (a polymorphic one is untracked). The
    /// model cannot see them, so a value built from one is alias-suspect, and moving one out of
    /// the function makes the function not clean (`grabHead xs = case xs of Cons y _ -> Just y`).
    lent_derived: HashSet<String>,
    /// R-1 of the verifier: the parameter positions each function may return WHOLE.
    ret_alias: &'a HashMap<String, HashSet<usize>>,
    /// the variables the code after the op being translated still mentions; `None` = unknown
    /// (every variable counts as still used).
    after: Option<HashSet<String>>,
    /// lent params this function may return whole (`append xs ys` returning `ys`). Callers hand
    /// such an argument over when they never use it again (`verify.rs` R-1: the result then owns
    /// it), so the model treats the param as OWNED: it must end up in the result on every path.
    /// Dropping it would free a value the caller may still use, so that is out of fragment.
    passed_through: HashSet<String>,
    /// borrowed cell → the param it is (or lies inside): returning one WHOLE is a grab of that
    /// param (`getName r = case r of R a _ -> a`), which callers read as an alias of their arg.
    param_of: HashMap<u32, usize>,
    /// each param's position.
    param_index: HashMap<String, usize>,
    /// the params whose interior this function returns whole (on some path).
    grabs: HashSet<usize>,
    /// the number of grabs made so far, and whether some return was NOT a grab (a fresh or
    /// owned value, a literal, a scalar). A function that does both returns an alias on one
    /// path and something else on another; callers can't treat that as either.
    other_ret: bool,
    grab_count: usize,
    /// translating the leaf of a `let`-bound branch: its value goes into the branch's result
    /// cell, not out of the function, so it is no return.
    in_leaf: bool,
    /// each clean function's grabs (`Ctx::grabs`).
    grabs_of: &'a HashMap<String, HashSet<usize>>,
}

/// The arms of a `let`-bound conditional each end in a result. A heap result is the cell `rid`
/// in every arm, so the join compares like for like and the code after it owns `x` = `rid`.
/// `heap` records, per arm leaf, whether that leaf's result is heap; mixed arms are out of
/// fragment (a scalar arm and a heap arm cannot both be modeled as one cell).
struct ResultSink {
    rid: u32,
    heap: Vec<bool>,
    /// some arm's result came from a call (a possible interprocedural alias, as for a `let`).
    suspect: bool,
}

impl Tr<'_> {
    /// May this call's result hold an interior pointer into one of its arguments? A closure call
    /// may; a direct call may unless the callee is clean.
    fn call_suspect(&self, op: &Op) -> bool {
        match op {
            Op::CallDirect(f, ..) => !self.clean.contains(f),
            Op::CallClosure(..) => true,
            _ => false,
        }
    }

    /// A new borrowed (B) cell for `name`, inside the param cell `parent` belongs to.
    fn new_b(&mut self, name: &str, parent: Option<u32>) -> u32 {
        let id = self.borrow_next;
        self.borrow_next += 1;
        self.ids.insert(name.to_string(), id);
        self.borrowed.insert(id);
        if let Some(i) = parent.and_then(|p| self.param_of.get(&p).copied()) {
            self.param_of.insert(id, i);
        }
        id
    }

    /// `v` left WHOLE (moved, returned): the fields a `case` bound out of it and never moved on
    /// travel with it, as `verify.rs::kill_whole` retires them — each still-live child cell (and,
    /// transitively, its own children) leaves the frame too.
    fn move_out_children(&mut self, v: &str, ops: &mut Vec<MOp>) {
        for (_, cid) in self.children.get(v).cloned().unwrap_or_default() {
            let names: Vec<String> = self
                .ids
                .iter()
                .filter(|(_, c)| **c == cid)
                .map(|(n, _)| n.clone())
                .collect();
            if names.is_empty() {
                // a record's field read out and handed on: the record leaving whole takes it
                // again (a double hand-over, rejected), as the verifier refuses it
                if self.field_kids.contains(&cid) {
                    ops.push(MOp::MoveOut(cid));
                    self.travelled.insert(cid);
                }
                continue;
            }
            for n in &names {
                self.ids.remove(n);
            }
            ops.push(MOp::MoveOut(cid));
            self.travelled.insert(cid);
            for n in &names {
                self.move_out_children(n, ops);
            }
        }
    }

    /// `v`'s DEEP drop frees the cells read or bound out of it whose slot is not in `skip`,
    /// and, a deep drop being recursive, theirs in turn (`kst k`, then `cls` of that: `drop k`
    /// frees both). A field cell already gone is dropped again, which the model rejects.
    fn drop_children(&mut self, v: &str, skip: &[usize], ops: &mut Vec<MOp>) {
        // (a second name for a cell an update took a value into: the value's children are the
        // cell's — `_t8 = field om u5` for `u5 = u2 { om = _t4 }`)
        let mut kids = self.children.get(v).cloned().unwrap_or_default();
        if let Some(id) = self.ids.get(v) {
            for n in self.moved_names.get(id).cloned().unwrap_or_default() {
                kids.extend(self.children.get(&n).cloned().unwrap_or_default());
            }
        }
        for (fi, cid) in kids {
            if skip.contains(&fi) || ops.contains(&MOp::Drop(cid)) {
                continue;
            }
            let mut names: Vec<String> = self
                .ids
                .iter()
                .filter(|(_, c)| **c == cid)
                .map(|(n, _)| n.clone())
                .collect();
            names.extend(self.moved_names.remove(&cid).unwrap_or_default());
            self.ids.retain(|_, c| *c != cid);
            ops.push(MOp::Drop(cid));
            for n in &names {
                self.drop_children(n, &[], ops);
            }
        }
    }

    /// The cell of the heap field at `slot` of the owned record `r` (made, as a cell `r` owns,
    /// the first time it is needed — `ops` gets its `alloc`).
    fn field_cell(&mut self, r: &str, slot: usize, ops: &mut Vec<MOp>) -> u32 {
        if let Some(c) = self
            .children
            .get(r)
            .and_then(|k| k.iter().find(|(fi, _)| *fi == slot).map(|(_, c)| *c))
        {
            return c;
        }
        let c = self.fresh();
        self.children
            .entry(r.to_string())
            .or_default()
            .push((slot, c));
        self.field_kids.insert(c);
        ops.push(MOp::Alloc(c));
        c
    }

    /// A by-copy record update `x = b { f = v, … }` (`verify.rs`: the base is read, the values
    /// move in, and the result SHARES the base's heap fields it does not set). In the cell model:
    /// `x` is a fresh cell; each value's cell becomes `x`'s field cell; each shared field is ONE
    /// cell that both `b` and `x` hold — the deep drop that does not skip it frees it, so freeing
    /// it from both (or from neither) is what the model rejects, as the verifier's skip-destructor
    /// bookkeeping does. Returned (`bind` = None), `x` takes its cells out with it.
    fn tr_update(
        &mut self,
        base: &Atom,
        fields: &[(String, Atom)],
        ty: Option<&str>,
        bind: Option<&str>,
    ) -> Result<Vec<MOp>, &'static str> {
        let Atom::Var(b) = base else {
            return Err("record-update of a literal");
        };
        let Some(base_id) = self.ids.get(b).copied() else {
            return Err("record-update of an untracked record");
        };
        if ty.is_none() {
            return Err("record-update of an untyped record");
        }
        let names: Vec<&str> = fields.iter().map(|(n, _)| n.as_str()).collect();
        let shared = self.recinfo.update_shared_fields(&names);
        // a borrowed base is only read when the result shares none of its heap fields (each set
        // anew — the compiler copies them); sharing one would put the caller's memory in `x`
        if self.borrowed.contains(&base_id) && !shared.is_empty() {
            return Err("record-update sharing a borrowed record's fields");
        }
        let mut ops = vec![MOp::Use(base_id)];
        let suspect = self.alias_suspect.contains(&base_id);
        let mut kids: Vec<(usize, u32)> = Vec::new();
        for &slot in &shared {
            let c = self.field_cell(b, slot, &mut ops);
            kids.push((slot, c));
        }
        let mut lent = false;
        for (name, a) in fields {
            let Atom::Var(v) = a else { continue };
            if self.lent_derived.contains(v) {
                lent = true;
            }
            if self.aliases.contains_key(v) {
                return Err("field-alias (borrow)");
            }
            let Some(id) = self.ids.get(v).copied() else {
                continue;
            };
            if self.borrowed.contains(&id) {
                return Err("borrowed-param escape (alias-return)");
            }
            let Some((_, slot)) = self.recinfo.named_field_slot(name) else {
                return Err("record-update of an unknown field");
            };
            self.ids.remove(v);
            if std::env::var_os("AXION_NO_MODEL_MOVED_NAMES").is_none() {
                self.moved_names.entry(id).or_default().push(v.clone());
            }
            self.field_kids.insert(id);
            kids.push((slot, id));
        }
        match bind {
            Some(x) => {
                let id = self.fresh();
                ops.push(MOp::Alloc(id));
                self.ids.insert(x.to_string(), id);
                self.children.insert(x.to_string(), kids);
                if suspect {
                    self.alias_suspect.insert(id);
                }
                if lent {
                    self.lent_derived.insert(x.to_string());
                }
            }
            None => {
                for (_, c) in &kids {
                    ops.push(MOp::MoveOut(*c));
                    self.travelled.insert(*c);
                }
                self.leaks_suspect |= suspect || lent;
                let id = self.fresh();
                ops.push(MOp::Alloc(id));
                ops.push(MOp::MoveOut(id));
            }
        }
        Ok(ops)
    }

    /// The model cell a variable reads: its own, or (a field alias) its owner's.
    fn cell(&self, v: &str) -> Option<u32> {
        self.ids.get(v).or_else(|| self.aliases.get(v)).copied()
    }

    fn fresh(&mut self) -> u32 {
        let n = self.next;
        self.next += 1;
        self.hi = self.hi.max(self.next);
        n
    }

    /// The result of a `let`-bound conditional's arm, in place of a return: a produced heap value,
    /// or an owned variable handed on as the result (`if c then y else …`), becomes the shared
    /// result cell; a scalar result becomes nothing.
    fn tr_result_leaf(&mut self, op: &Op) -> Result<MExpr, &'static str> {
        let e = op_delta_effect(op, self.ba);
        let produced = e.produces.is_some();
        let owned_alias = matches!(e.alias, Some(Atom::Var(v))
            if self.ids.get(v).is_some_and(|id| !self.borrowed.contains(id)));
        // whatever suspect value flows into this leaf flows into the result cell, not out of the
        // function: the cell becomes suspect instead (it escapes later only if the cell does).
        let outer_leak = std::mem::take(&mut self.leaks_suspect);
        self.in_leaf = true;
        let ops = self.tr_op(op, None);
        self.in_leaf = false;
        let suspect = std::mem::replace(&mut self.leaks_suspect, outer_leak);
        let mut ops = ops?;
        let sink = self.result.as_mut().ok_or("result outside a branch")?;
        if produced {
            // `tr_op` emitted `alloc k; moveOut k` for an escaping result: it is `rid` instead.
            match (ops.pop(), ops.pop()) {
                (Some(MOp::MoveOut(a)), Some(MOp::Alloc(b))) if a == b => {}
                _ => return Err("let-bound branch result"),
            }
            ops.push(MOp::Alloc(sink.rid));
            sink.suspect |= suspect;
        } else if owned_alias {
            sink.suspect |= suspect;
            ops.push(MOp::Alloc(sink.rid)); // after `tr_op`'s `moveOut` of the variable
        }
        sink.heap.push(produced || owned_alias);
        Ok(prepend(ops, MExpr::Done))
    }

    /// `let x = <if/case> in k`: the arms, each ending in the result cell, joined, then `k`.
    fn tr_let_branch(&mut self, x: &str, rhs: &Rhs, k: &Term) -> Result<MExpr, &'static str> {
        let rid = self.fresh();
        let outer = self.result.replace(ResultSink {
            rid,
            heap: Vec::new(),
            suspect: false,
        });
        let branch = self.tr_branch(rhs);
        let sink = std::mem::replace(&mut self.result, outer).ok_or("let-bound branch")?;
        let branch = branch?;
        self.next = self.hi;
        match (sink.heap.iter().all(|h| *h), sink.heap.iter().any(|h| *h)) {
            (true, true) => {
                self.ids.insert(x.to_string(), rid);
                if sink.suspect {
                    self.alias_suspect.insert(rid);
                }
            }
            (_, false) => {}
            _ => return Err("let-bound branch with mixed results"),
        }
        let rest = self.tr_term(k)?;
        Ok(seq(branch, rest))
    }

    /// Translate one leaf op. `bind = Some(x)` if the result is `let`-bound to `x`; `None` if it is
    /// the returned/escaping result. Emits operand effects (borrow→use, move/alias→moveOut) then
    /// the produced heap result (alloc). `Err(reason)` if the op is outside the fragment.
    fn tr_op(&mut self, op: &Op, bind: Option<&str>) -> Result<Vec<MOp>, &'static str> {
        // Whitelist: only the pure-data / call / build ops map to alloc/use/moveOut. Everything
        // else is out of the AxionDrop fragment — tagged with a reason for the coverage breakdown.
        match op {
            Op::Atom(_)
            | Op::Prim(..)
            | Op::PrimF(..)
            | Op::IntToFloat(_)
            | Op::FloatToInt(_)
            | Op::FloatUnary(..)
            | Op::Vec(..)
            | Op::CallDirect(..)
            | Op::MakeCon { .. }
            | Op::MakeTuple(_)
            | Op::MakeRecord { .. }
            | Op::ShowInt(_)
            | Op::PutStr(_)
            | Op::PutStrLn(_)
            // A closure CALL moves its args (→ `moveOut`) and BORROWS the closure (→ `use`).
            | Op::CallClosure(..) => {}
            // A closure produces its cell (→ `alloc`), dropped by Auto-Drop after its last call or
            // moved out when it escapes. A closure over a TRACKED heap value borrows it until its
            // last call — an interior borrow the owned-set fragment does not model (AxionAlias).
            Op::MakeClosure { captures, .. } => {
                if captures
                    .iter()
                    .any(|a| matches!(a, Atom::Var(v) if self.cell(v).is_some()))
                {
                    return Err("closure-borrow (alias)");
                }
            }
            Op::Field { name, rec } => {
                let root = match rec {
                    Atom::Var(r) => self.cell(r),
                    _ => None,
                };
                if !self.recinfo.named_field_is_heap(name) {
                    // a scalar field read copies a value: a read of the record, nothing more
                    return Ok(root.map(MOp::Use).into_iter().collect());
                }
                let (Some(root), Some(x)) = (root, bind) else {
                    return Err("field-alias (borrow)");
                };
                // A heap field of a record this frame OWNS is a cell that record owns (as a field
                // a `case` binds out of an owned scrutinee): a second name for it while only read,
                // and the cell itself when handed to a consuming call or built into a new value.
                // The record's deep drop then frees it unless its slot is skipped, and moving or
                // reading the record whole needs it still there: consuming the field while the
                // record is kept (`keep (cs w)` and `w` returned) is a double free the model sees.
                let owner = match rec {
                    Atom::Var(r) if self.ids.contains_key(r) && !self.borrowed.contains(&root) => {
                        Some(r.clone())
                    }
                    _ => None,
                };
                if let (Some(r), Some((_, slot))) = (owner, self.recinfo.named_field_slot(name)) {
                    // (read before through another name for the same cell — `s1` and `_t30`
                    // both `st b` — it is that cell)
                    let known = self
                        .children
                        .get(&r)
                        .and_then(|k| k.iter().find(|(fi, _)| *fi == slot).map(|(_, c)| *c))
                        .or_else(|| {
                            if std::env::var_os("AXION_NO_MODEL_ALIAS_CHILDREN").is_some() {
                                return None;
                            }
                            let id = *self.ids.get(&r)?;
                            let moved = self.moved_names.get(&id).cloned().unwrap_or_default();
                            self.ids
                                .iter()
                                .filter(|(n, c)| **c == id && n.as_str() != r)
                                .map(|(n, _)| n.clone())
                                .chain(moved)
                                .find_map(|n| {
                                    self.children.get(&n).and_then(|k| {
                                        k.iter().find(|(fi, _)| *fi == slot).map(|(_, c)| *c)
                                    })
                                })
                        });
                    let mut ops = vec![MOp::Use(root)];
                    let cid = match known {
                        Some(c) => c,
                        // first read inside an arm of a `let`-bound branch: the cell would exist on
                        // that arm only, and the owned-sets at the join disagree on a cell the
                        // record (not the arm) owns — the fragment has no lazily-made child that
                        // outlives its arm
                        None if self.result.is_some() => {
                            return Err("field of an owned record first read in a branch value")
                        }
                        None => {
                            let c = self.fresh();
                            self.children.entry(r).or_default().push((slot, c));
                            self.field_kids.insert(c);
                            ops.push(MOp::Alloc(c));
                            c
                        }
                    };
                    // a field already handed on (or freed) is read as its cell: a use of it
                    ops.push(MOp::Use(cid));
                    if self.alias_suspect.contains(&root) {
                        self.alias_suspect.insert(cid);
                    }
                    self.ids.insert(x.to_string(), cid);
                    return Ok(ops);
                }
                self.aliases.insert(x.to_string(), root);
                return Ok(vec![MOp::Use(root)]);
            }
            Op::UpdateRecord {
                inplace: true, ..
            } => return Err("record-update (in place)"),
            Op::UpdateRecord {
                base,
                fields,
                ty,
                ..
            } => return self.tr_update(base, fields, ty.as_deref(), bind),
            Op::ArrayNew { .. } => return Err("array"),
            Op::WithArena { .. }
            | Op::ArenaAlloc(_)
            | Op::Promote(..)
            | Op::ArenaMark(_)
            | Op::ArenaRelease(_) => return Err("arena"),
            // Session/socket/concurrency runtime ops model channel/fd state, not heap ownership —
            // genuinely out of the drop fragment. EVERY other rtcall (string/IO/capability builtin:
            // axion_strcat/getenv/read_file/exec/…) has a clean heap-drop effect that
            // `op_delta_effect` already classifies — the SAME authority verify.rs uses — so it
            // translates generically below, exactly like a `CallDirect`.
            Op::RtCall { func, .. }
                if func.starts_with("axion_sess_")
                    || func.starts_with("ax_net_")
                    || func == "axion_par_map" =>
            {
                return Err("session/socket op")
            }
            Op::RtCall { .. } => {}
            Op::Ffi { .. } => return Err("ffi"),
            Op::LoadRaw(..) | Op::StoreRaw(..) | Op::FuncAddr(_) | Op::Unsupported(_) => {
                return Err("raw/unsupported")
            }
        }
        let e = op_delta_effect(op, self.ba);
        // A produced result belonging to a PARENT is a case-extracted payload (AxionKey/Alias
        // territory) — out of the AxionDrop fragment.
        if let Some(res) = &e.produces {
            if res.parent.is_some() {
                return Err("payload-extraction (key)");
            }
        }
        // A call that may return one of its lent arguments WHOLE (`ret_alias`), as `verify.rs`
        // reads it: an argument the code after the call never uses again is handed over (the
        // result owns it from here: `moveOut`); one still used, or not this function's, makes the
        // result a read-only alias of it.
        let mut handed: Vec<(String, u32)> = Vec::new();
        let mut alias_of: Option<u32> = None;
        let mut handed_suspect = false;
        if let Op::CallDirect(g, args, _) = op {
            let lent = self.ba.get(g);
            for &i in self.ret_alias.get(g).into_iter().flatten() {
                if !lent.is_some_and(|s| s.contains(&i)) {
                    continue; // a moved position: already a move
                }
                let Some(Atom::Var(v)) = args.get(i) else {
                    continue;
                };
                let Some(id) = self.cell(v) else {
                    handed_suspect |= self.lent_derived.contains(v);
                    continue;
                };
                let live = self.aliases.contains_key(v)
                    || self.borrowed.contains(&id)
                    || self.after.as_ref().is_none_or(|a| a.contains(v));
                if live {
                    if alias_of.is_some_and(|a| a != id) {
                        return Err("result may alias several arguments");
                    }
                    alias_of = Some(id);
                } else if !handed.iter().any(|(w, _)| w == v) {
                    handed.push((v.clone(), id));
                }
            }
            // a clean callee that grabs: its result is an alias of the grabbed argument
            if self.clean.contains(g) {
                for &i in self.grabs_of.get(g).into_iter().flatten() {
                    let Some(Atom::Var(v)) = args.get(i) else {
                        return Err("grab of a literal");
                    };
                    match self.cell(v) {
                        Some(id) => {
                            if alias_of.is_some_and(|a| a != id) {
                                return Err("result may alias several arguments");
                            }
                            alias_of = Some(id);
                        }
                        None if self.lent_derived.contains(v) => handed_suspect = true,
                        None => return Err("grab of an untracked argument"),
                    }
                }
            }
            if alias_of.is_some() && !handed.is_empty() {
                return Err("result may alias a live argument");
            }
            if let (Some(id), None) = (alias_of, bind) {
                // handing on an alias as this function's own result: a grab, if it points into
                // one of this function's params
                match self.param_of.get(&id) {
                    Some(&i) if !self.in_leaf && self.borrowed.contains(&id) => {
                        self.grabs.insert(i);
                        self.grab_count += 1;
                    }
                    _ => return Err("result may alias a live argument"),
                }
            }
            // the hand-over is sound only if the callee really puts the argument into its
            // result, which the model has shown only for a clean callee
            if !handed.is_empty() && !self.clean.contains(g) {
                return Err("argument handed to an unproven pass-through");
            }
        }
        let mut ops = Vec::new();
        // borrows (and an indirect call's closure) → `use` (heap operands only)
        for a in e.borrows.iter().chain(e.nonstrict.iter()) {
            if let Atom::Var(v) = a {
                if let Some(id) = self.cell(v) {
                    ops.push(MOp::Use(id));
                    // reading a record reads the fields read out of it, unless they left with a
                    // record that holds them (alive there): one handed on by itself (consumed,
                    // built into a value that may be freed) is read as a cell already gone
                    for (_, c) in self.children.get(v).into_iter().flatten() {
                        if self.field_kids.contains(c) && !self.travelled.contains(c) {
                            ops.push(MOp::Use(*c));
                        }
                    }
                }
            }
        }
        for (v, id) in &handed {
            handed_suspect |= self.alias_suspect.contains(id);
            self.ids.remove(v);
            ops.push(MOp::MoveOut(*id));
            self.move_out_children(v, &mut ops);
        }
        // moves + alias → `moveOut` (ownership leaves this frame)
        let mut moved_suspect = handed_suspect;
        if handed_suspect {
            match bind {
                Some(x) => {
                    self.lent_derived.insert(x.to_string());
                }
                None => self.leaks_suspect = true,
            }
        }
        for a in e.moves.iter().chain(e.alias.iter()) {
            if let Atom::Var(v) = a {
                // Returning WHOLE a borrowed cell that is (inside) a param: a grab. The value stays
                // the caller's; reading it here is all this frame does, and callers bind the
                // result as an alias of their argument.
                if bind.is_none() && !self.in_leaf && matches!(op, Op::Atom(_)) {
                    if let Some(i) = self
                        .cell(v)
                        .filter(|id| self.borrowed.contains(id))
                        .and_then(|id| self.param_of.get(&id).copied())
                    {
                        let id = self.cell(v).unwrap_or_default();
                        self.grabs.insert(i);
                        self.grab_count += 1;
                        ops.push(MOp::Use(id));
                        continue;
                    }
                }
                if self.lent_derived.contains(v) {
                    moved_suspect = true;
                    match bind {
                        Some(x) => {
                            self.lent_derived.insert(x.to_string());
                        }
                        None => self.leaks_suspect = true,
                    }
                }
                if self.aliases.contains_key(v) {
                    return Err("field-alias (borrow)");
                }
                if let Some(&id) = self.ids.get(v) {
                    // Moving out a BORROWED param = returning/aliasing a borrow (AxionAlias's
                    // borrow-return class), which this owned-set fragment does not model.
                    if self.borrowed.contains(&id) {
                        return Err("borrowed-param escape (alias-return)");
                    }

                    moved_suspect |= self.alias_suspect.contains(&id);
                    self.leaks_suspect |= self.alias_suspect.contains(&id);
                    self.ids.remove(v);
                    ops.push(MOp::MoveOut(id));
                    self.move_out_children(v, &mut ops);
                }
            }
        }
        // a result that is an alias of an argument (R-1 live arg, or a grab): no new cell
        if let Some(root) = alias_of {
            if let Some(x) = bind {
                self.aliases.insert(x.to_string(), root);
            }
            return Ok(ops);
        }
        // produced heap result (a closure cell included: it is reclaimed like any allocation).
        if e.produces.is_some() {
            match bind {
                Some(x) => {
                    let id = self.fresh();
                    self.ids.insert(x.to_string(), id);
                    ops.push(MOp::Alloc(id));
                    if let Some(k) = e.produces.as_ref().and_then(|r| r.key.clone()) {
                        self.own_keys.insert(x.to_string(), k);
                    }
                    // A call result may carry an interior alias of an arg — mark it so a later `case`
                    // on it does not mistake its extracted fields for owned (the owned-set model
                    // cannot see interprocedural aliasing; the verifier's summaries can). A value
                    // built from a suspect one (`Con x`) holds the same possible alias.
                    if moved_suspect || self.call_suspect(op) {
                        self.alias_suspect.insert(id);
                    }
                }
                None => {
                    // escaping result: allocate then transfer out (returned to caller).
                    self.leaks_suspect |= moved_suspect || self.call_suspect(op);
                    let id = self.fresh();
                    ops.push(MOp::Alloc(id));
                    ops.push(MOp::MoveOut(id));
                }
            }
        }
        Ok(ops)
    }

    fn tr_term(&mut self, t: &Term) -> Result<MExpr, &'static str> {
        match t {
            // a raw load of a field of an owned scrutinee inside its `case` arm: per-slot extraction.
            Term::Let(x, Rhs::Op(Op::LoadRaw(Atom::Var(src), off)), _, k)
                if self.arm_con.contains_key(src) =>
            {
                let con = self.arm_con[src].clone();
                let arity = self.recinfo.con_arity(&con).unwrap_or(0);
                let fi = (0..arity)
                    .find(|&fi| self.recinfo.field_offset(&con, fi) == *off)
                    .ok_or("raw/unsupported")?;
                let mut pre = Vec::new();
                if self.recinfo.field_is_heap(&con, fi) || dropped_within(x, k) {
                    let id = self.fresh();
                    self.ids.insert(x.clone(), id);
                    self.children.entry(src.clone()).or_default().push((fi, id));
                    pre.push(MOp::Alloc(id));
                }
                let rest = self.tr_term(k)?;
                Ok(prepend(pre, rest))
            }
            Term::Let(x, Rhs::Op(op), _, k) => {
                self.after = match op {
                    Op::CallDirect(_, args, _) => Some(
                        args.iter()
                            .filter_map(|a| match a {
                                Atom::Var(v) => Some(v.clone()),
                                _ => None,
                            })
                            .filter(|v| {
                                crate::core::term_mentions_any(k, &HashSet::from_iter([v.clone()]))
                            })
                            .collect(),
                    ),
                    _ => None,
                };
                let ops = self.tr_op(op, Some(x));
                self.after = None;
                let ops = ops?;
                let rest = self.tr_term(k)?;
                Ok(prepend(ops, rest))
            }
            // A conditional/case bound in a `let`: its arms deliver one result cell (`ResultSink`).
            Term::Let(x, rhs @ (Rhs::If(..) | Rhs::Case(..)), _, k) => {
                self.tr_let_branch(x, rhs, k)
            }
            Term::Drop(x, key, skip, _, k) => {
                if self.aliases.contains_key(x) {
                    return Err("field-alias (borrow)");
                }
                if self.passed_through.contains(x) {
                    return Err("drop of a passed-through param");
                }
                let id = self.ids.remove(x).ok_or("drop of untracked var")?;
                let mut ops = vec![MOp::Drop(id)];
                if key.is_some() {
                    self.drop_children(x, skip, &mut ops);
                    // (the cells read out of this one through another name for it — `_t19 =
                    // field xs _t18` with `_t18` and `x` both reads of `st b` — are its children
                    // too: the deep drop frees them)
                    if std::env::var_os("AXION_NO_MODEL_ALIAS_CHILDREN").is_none() {
                        let others: Vec<String> = self
                            .ids
                            .iter()
                            .filter(|(_, c)| **c == id)
                            .map(|(n, _)| n.clone())
                            .collect();
                        for n in others {
                            self.drop_children(&n, skip, &mut ops);
                        }
                    }
                    // (…and those of a value an update took into this cell, under its old name)
                    if std::env::var_os("AXION_NO_MODEL_MOVED_NAMES").is_none() {
                        for n in self.moved_names.remove(&id).unwrap_or_default() {
                            self.drop_children(&n, skip, &mut ops);
                        }
                    }
                }
                let rest = self.tr_term(k)?;
                Ok(prepend(ops, rest))
            }
            Term::Ret(Rhs::Op(op), _) if self.result.is_some() => self.tr_result_leaf(op),
            Term::Ret(Rhs::Op(op), _) => {
                self.after = Some(HashSet::default()); // nothing runs after a return
                let before = self.grab_count;
                let ops = self.tr_op(op, None);
                self.after = None;
                if self.grab_count == before {
                    self.other_ret = true;
                }
                let ops = ops?;
                Ok(prepend(ops, MExpr::Done))
            }
            Term::Ret(rhs, _) => self.tr_branch(rhs),
        }
    }

    fn tr_branch(&mut self, rhs: &Rhs) -> Result<MExpr, &'static str> {
        match rhs {
            Rhs::Op(_) => Err("not a branch"),
            // Tail branch: both arms run from the SAME incoming state (clone the id map per arm);
            // the join continuation is `done`, so post-branch state is irrelevant.
            Rhs::If(_, tt, ee) => {
                let saved = self.ids.clone();
                let saved_kids = self.children.clone();
                let saved_next = self.next;
                let at = self.tr_term(tt)?;
                self.ids = saved.clone();
                self.children = saved_kids.clone();
                self.next = saved_next;
                let ae = self.tr_term(ee)?;
                self.ids = saved;
                self.children = saved_kids;
                Ok(MExpr::Brn(
                    Box::new(at),
                    Box::new(ae),
                    Box::new(MExpr::Done),
                ))
            }
            // A tail `case`. Two in-fragment sub-cases:
            //   (1) all arms NON-EXTRACTING (`Int`/wildcard): pure scalar/tag dispatch → right-nested
            //       `brn` (all arms must reach the same owned-set — the N-way `merge_vals`).
            //   (2) OWNED-scrutinee heap extraction (`case xs of Cons y ys -> …`, `xs` an owned/`%1`
            //       heap value): per `verify.rs::bind_pattern`, each CONCRETE-heap field transfers OUT
            //       as a fresh OWNED resource (a child of the scrutinee) — modeled as `alloc`; the arm
            //       then drops/moves each child and drops the scrutinee shell, exactly balancing.
            //       POLYMORPHIC fields (bare type var, no concrete drop slot) are leak-exempt and left
            //       untracked (matching the verifier). A BORROWED-scrutinee peel makes the fields
            //       interior aliases (`bref`) — that needs `AxionExtract` and stays out of THIS
            //       (AxionDrop owned-set) fragment.
            Rhs::Case(scrut, arms) => {
                if arms.iter().all(|(p, _)| is_trivial_pat(p)) {
                    let saved = self.ids.clone();
                    let saved_kids = self.children.clone();
                    let saved_next = self.next;
                    let mut arm_exprs = Vec::new();
                    for (i, (_, body)) in arms.iter().enumerate() {
                        if i > 0 {
                            self.ids = saved.clone();
                            self.children = saved_kids.clone();
                            self.next = saved_next;
                        }
                        arm_exprs.push(self.tr_term(body)?);
                    }
                    self.ids = saved;
                    self.children = saved_kids;
                    return Ok(nest_arms(arm_exprs));
                }
                // (2) heap extraction. `scrut_borrowed` selects the two field treatments, EXACTLY as
                // `verify.rs::bind_pattern`: an OWNED scrutinee transfers each concrete-heap field out
                // as a fresh OWNED resource (`alloc`); a BORROWED scrutinee makes each an interior
                // ALIAS — modeled as an additional `borrowed` (B) cell (use OK, move/drop rejected,
                // never a leak — sound because a borrowed PARAM's owner is never freed in-frame, so
                // there is no dangling-alias hazard that `bref` would otherwise guard).
                let sid = match scrut {
                    Atom::Var(s) => match self.ids.get(s) {
                        Some(id) => *id,
                        None if self.lent_params.contains(s) => {
                            let id = self.new_b(s, None);
                            if let Some(&i) = self.param_index.get(s) {
                                self.param_of.insert(id, i);
                            }
                            id
                        }
                        None => return Err("case scrutinee not an owned heap value"),
                    },
                    _ => return Err("case scrutinee not a var"),
                };
                // An alias-carrying scrutinee (from a ret-alias call): its extracted fields are
                // interprocedural aliases the owned-set model cannot represent — out of fragment.
                if self.alias_suspect.contains(&sid) {
                    return Err("case on an interprocedural alias");
                }
                let scrut_borrowed = self.borrowed.contains(&sid);
                let saved = self.ids.clone();
                let saved_kids = self.children.clone();
                let saved_next = self.next;
                let mut arm_exprs = Vec::new();
                let mut arm_kids: Vec<Option<Vec<(usize, u32)>>> = Vec::new();
                for (i, (pat, body)) in arms.iter().enumerate() {
                    if i > 0 {
                        self.ids = saved.clone();
                        self.children = saved_kids.clone();
                        self.next = saved_next;
                    }
                    let mut pre = Vec::new();
                    if let Atom::Var(sv) = scrut {
                        self.children.remove(sv);
                    }
                    match pat {
                        CPat::Int(_) | CPat::Wild => {}
                        CPat::Con(con, subs) => {
                            for (fi, sub) in subs.iter().enumerate() {
                                match sub {
                                    CPat::Var(v) => {
                                        let field_heap = self.recinfo.field_is_heap(con, fi);
                                        // a polymorphic field the scrutinee's key resolves to a
                                        // concrete heap type (`Cons kv rest` of a borrowed `List
                                        // (String, Int)`): the verifier tracks it as an interior
                                        // alias with that key (`bind_pattern`), so it is a B cell
                                        let resolved_heap = !field_heap
                                            && match scrut {
                                                Atom::Var(sv) => {
                                                    self.keys.get(sv).is_some_and(|sk| {
                                                        self.recinfo
                                                            .field_full_key(con, fi, sk)
                                                            .is_some_and(|k| {
                                                                matches!(
                                                                    self.recinfo
                                                                        .classify_tuple_elem(&k),
                                                                    Some(Some(_))
                                                                )
                                                            })
                                                    })
                                                }
                                                _ => false,
                                            };
                                        if scrut_borrowed {
                                            // a field holding no heap (`Num n`'s `Int`) is a
                                            // copied value, no pointer into the caller's: the
                                            // verifier does not track it (`bind_pattern`)
                                            let scalar_under = match scrut {
                                                Atom::Var(sv) => {
                                                    self.keys.get(sv).is_some_and(|sk| {
                                                        self.recinfo
                                                            .field_is_scalar_under(con, fi, sk)
                                                    })
                                                }
                                                _ => false,
                                            };
                                            if self.recinfo.field_transfers_heap(con, fi)
                                                && !scalar_under
                                            {
                                                self.lent_derived.insert(v.clone());
                                            }
                                            // interior alias of a borrowed scrutinee → a B cell (high
                                            // id space; accumulated across arms into the final B). A
                                            // borrowed poly field stays untracked (AxionExtract
                                            // territory), as before.
                                            if field_heap || resolved_heap {
                                                self.new_b(v, Some(sid));
                                                if resolved_heap {
                                                    if let Some(k) = match scrut {
                                                        Atom::Var(sv) => {
                                                            self.keys.get(sv).and_then(|sk| {
                                                                self.recinfo
                                                                    .field_full_key(con, fi, sk)
                                                            })
                                                        }
                                                        _ => None,
                                                    } {
                                                        self.keys.insert(v.clone(), k);
                                                    }
                                                }
                                            }
                                        } else if field_heap
                                            && self.result.is_some()
                                            && !dropped_within(v, body)
                                            && !matches!(scrut, Atom::Var(sv) if dropped_within(sv, body))
                                        {
                                            // a TEST `case` bound in a `let` (a clause chain's
                                            // match test: `let t = case p of C _ x -> case x of
                                            // …`) reads its owned scrutinee, which stays live for
                                            // the destructuring `case` after it: nothing is taken
                                            // out, so a binder the arm neither frees nor moves is
                                            // a view (the verifier lets it lapse at the join)
                                            self.new_b(v, Some(sid));
                                        } else if field_heap || dropped_within(v, body) {
                                            // Owned child transferred out of the scrutinee: heap by
                                            // static type, OR a polymorphic field the SPECIALIZED arm
                                            // actually consumes as a concrete heap resource (`drop y :
                                            // Integer`) — exactly what the verifier tracks. A poly
                                            // field instantiated to a SCALAR is not consumed → stays
                                            // untracked (leak-exempt), matching the verifier.
                                            let id = self.fresh();
                                            self.ids.insert(v.clone(), id);
                                            if let Atom::Var(sv) = scrut {
                                                self.children
                                                    .entry(sv.clone())
                                                    .or_default()
                                                    .push((fi, id));
                                                if let Some(k) =
                                                    self.own_keys.get(sv).and_then(|sk| {
                                                        self.recinfo.field_tagged_key(con, fi, sk)
                                                    })
                                                {
                                                    self.own_keys.insert(v.clone(), k);
                                                }
                                            }
                                            pre.push(MOp::Alloc(id));
                                        }
                                    }
                                    // scalar field / unconsumed poly: untracked, like the verifier.
                                    CPat::Wild | CPat::Int(_) => {}
                                    _ => return Err("nested extraction pattern"),
                                }
                            }
                        }
                        // A BORROWED tuple, as `verify.rs::bind_pattern`: when its key segments, each
                        // heap field is an interior alias (a B cell) and a scalar one untracked;
                        // when it does not, every field is tracked as an alias. (An OWNED tuple's
                        // fields are freed by the tuple's deep drop — not modeled here.)
                        CPat::Tuple(subs) if scrut_borrowed => {
                            let field_keys = match scrut {
                                Atom::Var(sv) => self
                                    .keys
                                    .get(sv)
                                    .and_then(|k| self.recinfo.split_tuple_key(k, subs.len())),
                                _ => None,
                            };
                            for (fi, sub) in subs.iter().enumerate() {
                                match sub {
                                    CPat::Var(v) => {
                                        self.lent_derived.insert(v.clone());
                                        let track = field_keys.as_ref().is_none_or(|ks| {
                                            ks.get(fi).is_some_and(|el| {
                                                self.recinfo.classify_tuple_elem(el).is_some()
                                            })
                                        });
                                        if track {
                                            self.new_b(v, Some(sid));
                                        }
                                    }
                                    CPat::Wild => {}
                                    _ => return Err("nested extraction pattern"),
                                }
                            }
                        }
                        // An OWNED tuple, as `verify.rs::bind_pattern`: when its reclaim key segments,
                        // each heap field moves out as an owned child of the scrutinee (its deep drop
                        // frees the slots it does not skip); without a key the fields stay untracked
                        // there — unless they may share an owner's contents, which the owned-set
                        // model cannot hold: refused when the tuple came from anything lent.
                        CPat::Tuple(subs) => {
                            let Atom::Var(sv) = scrut else {
                                return Err("case extraction pattern");
                            };
                            let field_keys = self
                                .own_keys
                                .get(sv)
                                .and_then(|k| self.recinfo.split_tuple_key(k, subs.len()));
                            match field_keys {
                                Some(ks) => {
                                    for (fi, sub) in subs.iter().enumerate() {
                                        match sub {
                                            CPat::Var(v) => {
                                                let Some(cls) = ks.get(fi).and_then(|el| {
                                                    self.recinfo.classify_tuple_elem(el)
                                                }) else {
                                                    continue;
                                                };
                                                let id = self.fresh();
                                                self.ids.insert(v.clone(), id);
                                                self.children
                                                    .entry(sv.clone())
                                                    .or_default()
                                                    .push((fi, id));
                                                if let Some(k) = cls {
                                                    self.own_keys.insert(v.clone(), k);
                                                }
                                                pre.push(MOp::Alloc(id));
                                            }
                                            CPat::Wild => {}
                                            _ => return Err("nested extraction pattern"),
                                        }
                                    }
                                }
                                None => {
                                    if self.lent_derived.contains(sv) {
                                        return Err("case extraction pattern");
                                    }
                                    if subs.iter().any(|p| !matches!(p, CPat::Var(_) | CPat::Wild))
                                    {
                                        return Err("nested extraction pattern");
                                    }
                                }
                            }
                        }
                        _ => return Err("case extraction pattern"),
                    }
                    // the arm's constructor, for raw field loads of an OWNED scrutinee inside it.
                    let raw_ctx = match (scrut, pat) {
                        (Atom::Var(sv), CPat::Con(con, _)) if !scrut_borrowed => {
                            self.arm_con.insert(sv.clone(), con.clone());
                            Some(sv.clone())
                        }
                        _ => None,
                    };
                    let arm_body = self.tr_term(body);
                    if let Some(sv) = raw_ctx {
                        self.arm_con.remove(&sv);
                    }
                    let arm_body = arm_body?;
                    arm_exprs.push(prepend(pre, arm_body));
                    if let Atom::Var(sv) = scrut {
                        arm_kids.push(self.children.get(sv).cloned());
                    }
                }
                self.ids = saved;
                self.children = saved_kids;
                // a `let`-bound `case` on an owned record still used after it (`let n = case r of
                // R a b -> … in … drop r`): the cells its arms bound out of it stay the record's —
                // the same in every arm (the arms number their cells alike) — so its deep drop
                // frees them, and moving it whole takes them with it
                if let (Atom::Var(sv), true, Some(Some(first))) = (
                    scrut,
                    self.result.is_some() && !scrut_borrowed,
                    arm_kids.first(),
                ) {
                    if arm_kids.iter().all(|k| k.as_ref() == Some(first)) {
                        for (_, c) in first {
                            self.field_kids.insert(*c);
                        }
                        self.children.insert(sv.clone(), first.clone());
                    }
                }
                Ok(nest_arms(arm_exprs))
            }
        }
    }
}

/// A pattern that binds no heap payload — pure scalar/tag dispatch, safe for the owned-set fragment.
fn is_trivial_pat(p: &CPat) -> bool {
    matches!(p, CPat::Int(_) | CPat::Wild)
}

/// Is `v` FREED by a `drop` somewhere in `t`? A `drop` is Auto-Drop's reclaim of an owned HEAP
/// resource — scalars are NEVER dropped — so a `drop v` is a reliable signal that `v` is an owned
/// heap cell this frame must account for, even when `v`'s STATIC type is polymorphic (`foldl`'s
/// accumulator `b`, a `Cons` element in `List a`) but the SPECIALIZED Core drops it as a concrete
/// heap value (`drop z : Integer`). `field_is_heap` (concrete-only) misses that; the drop does not.
///
/// We deliberately do NOT treat a MOVE as the signal — that was unsound: a SCALAR operand also
/// "moves" into a constructor/recursive call (`Cons lo …`, `range (lo+1) hi`), so keying on moves
/// alloc'd scalars as heap and leaked them on branches that don't re-move them. And an owned heap
/// value that is only moved OUT (never dropped) needs no model cell at all — leaving it untracked is
/// already balanced (no alloc, no free), and `tr_op` skips the move of an untracked var. Sound either
/// way: miss a drop → the later `drop v` bails the function out of fragment (never mistranslated); a
/// spurious alloc → an un-freed cell leaks in the model → the `by rfl` fails and model-trace.sh
/// reports it (never a silent unsound pass).
fn dropped_within(v: &str, t: &Term) -> bool {
    match t {
        Term::Drop(x, _, _, _, k) => x == v || dropped_within(v, k),
        Term::Let(_, rhs, _, k) => rhs_drops(v, rhs) || dropped_within(v, k),
        Term::Ret(rhs, _) => rhs_drops(v, rhs),
    }
}

fn rhs_drops(v: &str, rhs: &Rhs) -> bool {
    match rhs {
        Rhs::Op(_) => false,
        Rhs::If(_, tt, ee) => dropped_within(v, tt) || dropped_within(v, ee),
        Rhs::Case(_, arms) => arms.iter().any(|(_, b)| dropped_within(v, b)),
    }
}

/// Fold case arms (each translated from the same incoming state) into a right-nested two-armed
/// `brn`, which requires every arm to reach the same owned-set — the N-way `merge_vals`.
fn nest_arms(arms: Vec<MExpr>) -> MExpr {
    let mut it = arms.into_iter();
    match it.next() {
        None => MExpr::Done,
        Some(first) => {
            let rest: Vec<MExpr> = it.collect();
            if rest.is_empty() {
                first
            } else {
                MExpr::Brn(
                    Box::new(first),
                    Box::new(nest_arms(rest)),
                    Box::new(MExpr::Done),
                )
            }
        }
    }
}

/// `e` then `k` (Lean's `AxionDrop.seq`): `k` replaces `e`'s final `done`, after any join.
fn seq(e: MExpr, k: MExpr) -> MExpr {
    match e {
        MExpr::Done => k,
        MExpr::Op(op, r) => MExpr::Op(op, Box::new(seq(*r, k))),
        MExpr::Brn(t, f, r) => MExpr::Brn(t, f, Box::new(seq(*r, k))),
    }
}

fn prepend(ops: Vec<MOp>, tail: MExpr) -> MExpr {
    let mut e = tail;
    for op in ops.into_iter().rev() {
        e = MExpr::Op(op, Box::new(e));
    }
    e
}

/// Translate a whole function, or `Err(reason)` if it is outside the fragment. Returns the model
/// expression AND the borrowed-param set `B` (cell ids of the heap parameters the caller owns).
/// Owned (`%1`) heap params enter as pre-allocated live cells (they must be dropped or moved out by
/// exit); BORROWED heap params enter in `B` (readable, never freed by this frame — `AxionDrop`'s
/// borrowed-cell modelling, sound by `AxionDrop.sound`).
fn tr_fn(
    f: &CoreFn,
    lowered: &Lowered,
    ctx: &Ctx,
    pass_through: bool,
) -> Result<Translated, &'static str> {
    let clean = &ctx.clean;
    if is_generated(&f.name) {
        return Err("generated");
    }
    let pkeys = lowered.param_keys.get(&f.name);
    let owned: HashSet<&String> = f.owned_params.iter().collect();
    let mut tr = Tr {
        ba: &lowered.borrow_args,
        clean,
        leaks_suspect: false,
        recinfo: &lowered.recinfo,
        ids: HashMap::default(),
        borrowed: HashSet::default(),
        alias_suspect: HashSet::default(),
        next: 0,
        borrow_next: 1_000_000,
        arm_con: HashMap::default(),
        hi: 0,
        result: None,
        lent_params: HashSet::default(),
        keys: HashMap::default(),
        own_keys: HashMap::default(),
        aliases: HashMap::default(),
        children: HashMap::default(),
        field_kids: HashSet::default(),
        moved_names: HashMap::default(),
        travelled: HashSet::default(),
        lent_derived: HashSet::default(),
        ret_alias: &ctx.ret_alias,
        after: None,
        passed_through: HashSet::default(),
        param_of: HashMap::default(),
        param_index: f
            .params
            .iter()
            .enumerate()
            .map(|(i, p)| (p.clone(), i))
            .collect(),
        grabs: HashSet::default(),
        other_ret: false,
        grab_count: 0,
        in_leaf: false,
        grabs_of: &ctx.grabs,
    };
    let mut param_ops = Vec::new();
    // lent params this function may return whole: owned here (see `Tr::passed_through`)
    if pass_through {
        let lent = lowered.borrow_args.get(&f.name);
        for &i in ctx.ret_alias.get(&f.name).into_iter().flatten() {
            if let Some(p) = f.params.get(i) {
                if lent.is_some_and(|s| s.contains(&i)) && !tr.ids.contains_key(p) {
                    let id = tr.fresh();
                    tr.ids.insert(p.clone(), id);
                    tr.passed_through.insert(p.clone());
                    param_ops.push(MOp::Alloc(id));
                }
            }
        }
    }
    if pkeys.is_none() {
        // No signature (a lifted lambda, a generated worker): the verifier then knows no param's
        // type, and seeds a param as an OWNED resource iff it is `%1` or freed in the body, and
        // the caller does not lend it (`verify.rs` param seeding); any other param owns and
        // borrows nothing, so any use of it is fine — modeled by leaving it untracked.
        let lent = lowered.borrow_args.get(&f.name);
        for (i, p) in f.params.iter().enumerate() {
            let owns = f.owned_params.contains(p) || dropped_within(p, &f.body);
            if owns && !lent.is_some_and(|s| s.contains(&i)) && !tr.ids.contains_key(p) {
                let id = tr.fresh();
                tr.ids.insert(p.clone(), id);
                param_ops.push(MOp::Alloc(id));
            }
        }
    }
    if let Some(keys) = pkeys {
        for (p, k) in f.params.iter().zip(keys) {
            if let Some(k) = k {
                tr.keys.insert(p.clone(), k.clone());
            }
        }
        let lent_pos = lowered.borrow_args.get(&f.name);
        let leaves = lowered.param_leaf.get(&f.name);
        for (i, p) in f.params.iter().enumerate() {
            if tr.passed_through.contains(p) {
                continue;
            }
            let key = keys.get(i).cloned().flatten();
            let is_heap = key.is_some();
            // The verifier's three parameter modes (`verify.rs::run_fn`): a param callers LEND
            // (`borrow_args`) is borrowed; any other `%1` param, heap leaf (`String`, a closure)
            // or keyed container is MOVED IN — this function's to free or hand on, like an owned
            // one. (An unboxed enum is an immediate: nothing to own.)
            let lent = lent_pos.is_some_and(|s| s.contains(&i));
            let leaf = leaves.and_then(|l| l.get(i)).is_some_and(|l| l.is_some());
            let imm = key.as_deref().is_some_and(|k| {
                lowered
                    .recinfo
                    .is_enum_type(k.split('$').next().unwrap_or(k))
            });
            let moved_in = !lent && (leaf || (is_heap && (owned.contains(p) || !imm)));
            if moved_in {
                let id = tr.fresh();
                tr.ids.insert(p.clone(), id);
                param_ops.push(MOp::Alloc(id)); // owned: starts live, must be freed/moved out
            } else if is_heap {
                let id = tr.fresh();
                tr.ids.insert(p.clone(), id);
                tr.borrowed.insert(id); // borrowed: caller-owned, use-only, not a leak
                tr.param_of.insert(id, i);
            } else if dropped_within(p, &f.body) {
                // A POLYMORPHIC param (static key erased to a type variable — `foldl`'s accumulator
                // `b`) that the SPECIALIZED body consumes as a concrete heap resource (`drop z :
                // Integer`, or moves it out) is an OWNED heap param, exactly as the verifier treats
                // it. A poly param instantiated to a scalar is not consumed → stays untracked. Sound
                // by the same self-gating as the field case: a mis-guess makes the emitted `by rfl`
                // fail, never a silent pass.
                let id = tr.fresh();
                tr.ids.insert(p.clone(), id);
                param_ops.push(MOp::Alloc(id));
            }
        }
    }
    // a param declared a scalar (`Int`, an enum) holds no pointer: not lent, nothing derives
    let scalar = lowered.param_scalar.get(&f.name);
    for (i, p) in f.params.iter().enumerate() {
        if !tr.ids.contains_key(p) && !owned.contains(p) && !dropped_within(p, &f.body) {
            if scalar.is_some_and(|s| s.len() == f.params.len() && s[i]) {
                continue;
            }
            tr.lent_params.insert(p.clone());
            tr.lent_derived.insert(p.clone());
        }
    }
    let body = tr.tr_term(&f.body)?;
    // The FINAL borrowed set = borrowed params + any fields extracted from a borrowed scrutinee
    // (accumulated during translation) — all seed `AxionDrop.acceptsL [B]` as `borrowed`.
    let mut borrowed: Vec<u32> = tr.borrowed.iter().copied().collect();
    borrowed.sort_unstable();
    if tr.other_ret && !tr.grabs.is_empty() {
        // an alias of a param on one path and an owned value on another: the conditional
        // param-return the verifier reports in this function (V-1)
        return Err("alias returned on some paths only");
    }
    Ok(Translated {
        e: prepend(param_ops, body),
        b: borrowed,
        leaks: tr.leaks_suspect,
        grabs: tr.grabs,
    })
}

/// One function in the model.
struct Translated {
    e: MExpr,
    /// the borrowed cells (`acceptsL`'s `B`).
    b: Vec<u32>,
    /// it may hand the caller a value that aliases something the caller keeps (not clean).
    leaks: bool,
    /// the params whose interior it returns whole (on every path).
    grabs: HashSet<usize>,
}

impl Translated {
    /// Its result is fresh, owned, or (on every path) a pointer into the `grabs` params: what
    /// callers rely on for a clean callee.
    fn clean(&self) -> bool {
        !self.leaks && accepts(&self.b, &self.e)
    }
}

/// What translating one function needs to know about the others.
struct Ctx {
    /// functions whose results the model trusts to carry no interior pointer into an argument
    /// the caller keeps (`clean_callees`).
    clean: HashSet<String>,
    /// the verifier's R-1 relation: the param positions each function may return whole.
    ret_alias: HashMap<String, HashSet<usize>>,
    /// for each clean function, the params whose interior its result points into (a getter's
    /// field): callers bind such a result as an alias of their argument, never as owned.
    grabs: HashMap<String, HashSet<usize>>,
}

/// The functions whose result provably carries no interior pointer into an argument the caller
/// keeps: those that are in the fragment, accepted by the model AND the verifier, and never move
/// out a value that may alias (a suspect call result, or anything read out of a lent argument) —
/// ASSUMING every function in the set has the property. In the fragment a borrowed cell can never
/// be moved out, so such a function can only return fresh cells, cells it owned (a lent param it
/// passes through is one: see `Tr::passed_through`), or results of calls into the set.
///
/// It is the GREATEST such set (start from every function, remove any that fails under the
/// current assumption, until nothing changes), so mutually recursive functions (`parseVal` ↔
/// `parseArr`) can get in. That is sound by induction on the length of a run, not on the
/// definitions: a call that returns finishes in fewer steps than its caller, so its result is
/// alias-free by the induction hypothesis; a call that never returns has no result to alias.
fn context(lowered: &Lowered, reject: &HashSet<String>) -> Ctx {
    let mut ctx = Ctx {
        clean: lowered
            .fns
            .iter()
            .filter(|f| !is_generated(&f.name) && !reject.contains(&f.name))
            .map(|f| f.name.clone())
            .collect(),
        ret_alias: crate::verify::ret_alias_summary(&lowered.fns),
        grabs: HashMap::default(),
    };
    // The clean set only shrinks and the grab sets only grow, so this ends; at the end every
    // clean function's translation, under exactly these assumptions, has exactly these grabs.
    loop {
        let mut out = Vec::new();
        let mut grew = Vec::new();
        for f in lowered.fns.iter().filter(|f| ctx.clean.contains(&f.name)) {
            match tr_fn(f, lowered, &ctx, true) {
                Ok(t) if t.clean() => {
                    let known = ctx.grabs.get(&f.name);
                    if !t.grabs.iter().all(|i| known.is_some_and(|k| k.contains(i))) {
                        grew.push((f.name.clone(), t.grabs));
                    }
                }
                _ => out.push(f.name.clone()),
            }
        }
        if out.is_empty() && grew.is_empty() {
            return ctx;
        }
        for f in out {
            ctx.clean.remove(&f);
        }
        for (f, g) in grew {
            ctx.grabs.entry(f).or_default().extend(g);
        }
    }
}

/// The translation of `f` to check: with its passed-through params owned (what callers rely on)
/// when the model's verdict on that matches the verifier's; otherwise the plain one, where such a
/// param is borrowed and returning it is out of fragment. (A function that reads a passed-through
/// param after handing it on, or drops it, is safe but not expressible as owned.)
fn translate(
    f: &CoreFn,
    lowered: &Lowered,
    ctx: &Ctx,
    verifier_accepts: bool,
) -> Result<(MExpr, Vec<u32>), &'static str> {
    if let Ok(t) = tr_fn(f, lowered, ctx, true) {
        if accepts(&t.b, &t.e) == verifier_accepts {
            return Ok((t.e, t.b));
        }
    }
    tr_fn(f, lowered, ctx, false).map(|t| (t.e, t.b))
}

fn mop_lean(op: &MOp) -> String {
    match op {
        MOp::Alloc(n) => format!(".alloc {n}"),
        MOp::Use(n) => format!(".use {n}"),
        MOp::Drop(n) => format!(".drop {n}"),
        MOp::MoveOut(n) => format!(".moveOut {n}"),
    }
}

fn mexpr_lean(e: &MExpr) -> String {
    match e {
        MExpr::Done => ".done".to_string(),
        MExpr::Op(op, k) => format!(".op ({}) ({})", mop_lean(op), mexpr_lean(k)),
        MExpr::Brn(t, e, k) => format!(
            ".brn ({}) ({}) ({})",
            mexpr_lean(t),
            mexpr_lean(e),
            mexpr_lean(k)
        ),
    }
}

// ---------------------------------------------------------------------------------------------
// The executable model checker, transcribed from `metatheory/AxionDrop.lean` (`stepChkL`, `chkL`,
// `acceptsL`). Lean proves `acceptsL B e = true ↔ accepts B e` (`chk_correct`) and that `accepts`
// is memory-safe and leak-free (`sound`). This is a line-for-line copy over the same finite
// representation (owned-set as a list, `memb`/`rm`/`seteqL`), so `--certified` can re-check every
// in-fragment function with the PROVEN judgment, independently of `verify.rs`. `model-trace.sh`
// ties the copy to the Lean definition: on every corpus function Lean evaluates `acceptsL` and must
// get the same verdict as this copy (a disagreement is printed as `-- DISAGREE` and fails it).
// ---------------------------------------------------------------------------------------------

fn memb(q: u32, l: &[u32]) -> bool {
    l.contains(&q)
}

fn rm(q: u32, l: &[u32]) -> Vec<u32> {
    l.iter().copied().filter(|&x| x != q).collect()
}

fn seteq(a: &[u32], b: &[u32]) -> bool {
    a.iter().all(|&x| memb(x, b)) && b.iter().all(|&x| memb(x, a))
}

/// `stepChkL`.
fn step_chk(b: &[u32], o: Vec<u32>, op: &MOp) -> Option<Vec<u32>> {
    match *op {
        MOp::Alloc(n) => {
            if memb(n, &o) || memb(n, b) {
                None
            } else {
                let mut o = o;
                o.insert(0, n);
                Some(o)
            }
        }
        MOp::Use(n) => (memb(n, &o) || memb(n, b)).then_some(o),
        MOp::Drop(n) | MOp::MoveOut(n) => memb(n, &o).then(|| rm(n, &o)),
    }
}

/// `chkL`.
fn chk(b: &[u32], o: Vec<u32>, e: &MExpr) -> Option<Vec<u32>> {
    match e {
        MExpr::Done => Some(o),
        MExpr::Op(a, k) => chk(b, step_chk(b, o, a)?, k),
        MExpr::Brn(t, f, k) => {
            let ot = chk(b, o.clone(), t)?;
            let of = chk(b, o, f)?;
            if seteq(&ot, &of) {
                chk(b, ot, k)
            } else {
                None
            }
        }
    }
}

/// `acceptsL`.
fn accepts(b: &[u32], e: &MExpr) -> bool {
    chk(b, Vec::new(), e).is_some_and(|o| o.is_empty())
}

/// The model's re-check of a whole program, for `--certified`.
pub struct ModelCheck {
    /// functions (excluding generated destructors/copiers) in the program.
    pub total: usize,
    /// functions inside the model's fragment, each re-checked by the model.
    pub in_model: usize,
    /// in-fragment functions on which the model's verdict differs from `verify.rs`'s.
    pub disagree: Vec<String>,
}

/// Re-check every in-fragment function with the model and compare with the verifier's verdict.
/// (`skip`: the functions that never run — one the verifier refuses is left out, as the build
/// does not gate it either)
pub fn model_check(lowered: &Lowered, skip: &HashSet<String>) -> ModelCheck {
    let reject = verifier_rejects(lowered);
    let ctx = context(lowered, &reject);
    let mut mc = ModelCheck {
        total: 0,
        in_model: 0,
        disagree: Vec::new(),
    };
    for f in &lowered.fns {
        if is_generated(&f.name) || skip.contains(&f.name) && reject.contains(&f.name) {
            continue;
        }
        mc.total += 1;
        if let Ok((e, b)) = translate(f, lowered, &ctx, !reject.contains(&f.name)) {
            mc.in_model += 1;
            if accepts(&b, &e) == reject.contains(&f.name) {
                mc.disagree.push(f.name.clone());
            }
        }
    }
    mc
}

/// The functions among those `check` selects that the verifier refuses, and those inside the model's fragment it would refuse
/// under `--certified` (where its verdict differs from the verifier's): what the owning clones
/// (`core::specialize_owning_calls`) must not introduce.
pub fn refused(lowered: &Lowered, check: &dyn Fn(&str) -> bool) -> HashSet<String> {
    let mut out: HashSet<String> = crate::verify::verify_some(lowered, check)
        .into_iter()
        .filter(|f| f.cat.is_corruption() || crate::verify::leak_gates(f))
        .map(|f| f.func)
        .collect();
    let ctx = context(lowered, &out);
    let mut disagree = Vec::new();
    for f in &lowered.fns {
        if is_generated(&f.name) || !check(&f.name) {
            continue;
        }
        if let Ok((e, b)) = translate(f, lowered, &ctx, !out.contains(&f.name)) {
            if accepts(&b, &e) == out.contains(&f.name) {
                disagree.push(f.name.clone());
            }
        }
    }
    out.extend(disagree);
    out
}

fn verifier_rejects(lowered: &Lowered) -> HashSet<String> {
    crate::verify::verify(lowered)
        .into_iter()
        .filter(|f| f.cat.is_corruption() || crate::verify::leak_gates(f))
        .map(|f| f.func)
        .collect()
}

/// Emit the Lean bridge examples for every in-fragment function, plus a coverage summary. The
/// output is appended (by `bridge.sh`) to a copy of `metatheory/AxionMove.lean` and type-checked:
/// every `by rfl` that holds is one function on which the executable model verdict equals the real
/// verifier's verdict.
/// (`skip`: the functions that never run — one the verifier refuses is left out, as the build
/// does not gate it either)
pub fn emit_model_trace(lowered: &Lowered, skip: &HashSet<String>) -> String {
    let reject = verifier_rejects(lowered);
    let ctx = context(lowered, &reject);

    let mut body = String::new();
    let mut reasons: HashMap<&'static str, usize> = HashMap::default();
    let mut total = 0usize;
    let mut inmodel = 0usize;

    for f in &lowered.fns {
        if is_generated(&f.name) || skip.contains(&f.name) && reject.contains(&f.name) {
            continue;
        }
        total += 1;
        match translate(f, lowered, &ctx, !reject.contains(&f.name)) {
            Ok((mexpr, borrowed)) => {
                inmodel += 1;
                let accept = !reject.contains(&f.name);
                if accepts(&borrowed, &mexpr) != accept {
                    // the Rust copy of `acceptsL` and the verifier differ: Lean decides which one
                    // is wrong, but either way the bridge must fail.
                    body.push_str(&format!(
                        "-- DISAGREE: `{}`: the Rust model copy says {}\n",
                        f.name,
                        if accept { "reject" } else { "accept" }
                    ));
                }
                let blist = borrowed
                    .iter()
                    .map(|b| b.to_string())
                    .collect::<Vec<_>>()
                    .join(", ");
                body.push_str(&format!(
                    "-- fn `{}`: verifier = {}\n",
                    f.name,
                    if accept { "accept" } else { "reject" }
                ));
                body.push_str(&format!(
                    "example : AxionDrop.acceptsL [{}] ({}) = {} := by rfl\n",
                    blist,
                    mexpr_lean(&mexpr),
                    if accept { "true" } else { "false" }
                ));
            }
            Err(reason) => {
                *reasons.entry(reason).or_insert(0) += 1;
                body.push_str(&format!("-- out of fragment: `{}`: {reason}\n", f.name));
            }
        }
    }

    let mut out = String::new();
    out.push_str(&format!(
        "-- model-trace coverage: {inmodel} in-model of {total} corpus function(s)\n"
    ));
    let mut cl: Vec<&String> = ctx.clean.iter().collect();
    cl.sort();
    out.push_str(&format!(
        "-- results trusted alias-free (clean callees): {}\n",
        cl.iter().map(|s| s.as_str()).collect::<Vec<_>>().join(", ")
    ));
    if !reasons.is_empty() {
        let mut rs: Vec<_> = reasons.into_iter().collect();
        rs.sort_by_key(|&(_, n)| std::cmp::Reverse(n));
        out.push_str("-- out of fragment by reason (honestly excluded, not mistranslated):\n");
        for (reason, n) in rs {
            out.push_str(&format!("--   {n:>4}  {reason}\n"));
        }
    }
    out.push_str(&body);
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    fn op(o: MOp, k: MExpr) -> MExpr {
        MExpr::Op(o, Box::new(k))
    }
    fn brn(t: MExpr, e: MExpr, k: MExpr) -> MExpr {
        MExpr::Brn(Box::new(t), Box::new(e), Box::new(k))
    }

    /// The same verdicts `AxionDrop.lean` computes for these shapes (its `example`s).
    #[test]
    fn the_model_copy_decides_like_the_lean_checker() {
        use MExpr::Done;
        use MOp::*;
        // alloc; drop — balanced
        assert!(accepts(&[], &op(Alloc(0), op(Drop(0), Done))));
        // alloc only — a leak
        assert!(!accepts(&[], &op(Alloc(0), Done)));
        // double free
        assert!(!accepts(&[], &op(Alloc(0), op(Drop(0), op(Drop(0), Done)))));
        // use after free
        assert!(!accepts(&[], &op(Alloc(0), op(Drop(0), op(Use(0), Done)))));
        // moved out: not a leak, but no longer usable
        assert!(accepts(&[], &op(Alloc(0), op(MoveOut(0), Done))));
        assert!(!accepts(
            &[],
            &op(Alloc(0), op(MoveOut(0), op(Use(0), Done)))
        ));
        // a borrowed cell: readable, never freed, never moved out
        assert!(accepts(&[5], &op(Use(5), Done)));
        assert!(!accepts(&[5], &op(Drop(5), Done)));
        assert!(!accepts(&[5], &op(MoveOut(5), Done)));
        assert!(!accepts(&[5], &op(Alloc(5), op(Drop(5), Done))));
        // both arms free: balanced join
        assert!(accepts(
            &[],
            &op(Alloc(0), brn(op(Drop(0), Done), op(MoveOut(0), Done), Done))
        ));
        // one arm frees, the other does not: unbalanced join
        assert!(!accepts(
            &[],
            &op(Alloc(0), brn(op(Drop(0), Done), Done, Done))
        ));
        // the join's continuation runs from the merged state
        assert!(accepts(
            &[],
            &op(Alloc(0), brn(Done, op(Use(0), Done), op(Drop(0), Done)))
        ));
    }
}
