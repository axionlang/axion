//! Move-or-copy for prelude calls. A prelude function that takes ownership of a list (`reverse`,
//! `dropWhile`, `take`, …) used to forbid touching that list again (AX0001/AX0004), so reading a
//! list after reversing it needed a hand-written read-only scan. Now, when the argument is a
//! variable that the program uses again AFTER the call (on a path where both run), the call gets a
//! copy of it instead: `reverse xs` → `reverse (copy~ xs)`. A PARAMETER is copied on its last use
//! too, so the function only reads it and its caller keeps the list (`startsAt c ls = case
//! dropWhile isBlank ls of …`) — except in a loop handing the list on to the function itself
//! (`go (drop 1 xs)` moves it: copying would make the loop quadratic), where the program wrote
//! `%1`, and where the function owns the parameter for another reason anyway
//! (`unwrap_owned_param_copies`, after consume inference). Any other variable's last use moves it.
//!
//! `copy~ :: a -> a` is a prelude identity no program can name (`~` is not an identifier
//! character). Natively, the R-1 pass-through copy (`normalize_alias_returns`, which treats every
//! `copy~` call as reusing its argument) turns its body into the type's generated deep copier
//! (`axion_copy_<key>`); the interpreter's values are immutable, so there it is the identity it
//! reads as.
//!
//! Only the PRELUDE's consumers are rewritten (`prelude_consumed_params`): a user function keeps
//! the explicit ownership errors, which are part of what the user wrote. The rewrite is a
//! heuristic for WHERE to copy, not a safety argument: copying too often only costs time, and a
//! missed copy leaves the program exactly as strict as before (the linearity checker and the
//! drop-balance verifier still judge the result).

use crate::ast::{self, Body, Expr, Func, Pat, Span};
use crate::diag;
use crate::fxhash::{HashMap, HashSet};
use std::collections::BTreeSet;
/// The prelude identity the rewrite inserts.
pub const COPY_FN: &str = "copy~";

/// Synthetic nodes get in-band offsets from here up: far beyond any source file, still inside a
/// clone band (`CLONE_SPAN_STRIDE`), so a clone shifting the band keeps them distinct.
const SYNTH_OFFSET: usize = 9_000_000;

/// The `if`/`case`/guard alternatives a point sits in, innermost first: each node is (branch node,
/// alternative) and the alternatives around it. Shared, so recording a point's path is a copy of a
/// pointer (a copy of the whole path per occurrence was quadratic in a chain of nested `case`s).
#[derive(Clone, Default)]
struct Path(Option<std::rc::Rc<PathNode>>);

struct PathNode {
    branch: usize,
    alt: usize,
    depth: usize,
    up: Path,
}

impl Path {
    fn depth(&self) -> usize {
        self.0.as_ref().map_or(0, |n| n.depth)
    }

    fn push(&mut self, branch: usize, alt: usize) {
        let up = std::mem::take(self);
        let depth = up.depth() + 1;
        *self = Path(Some(std::rc::Rc::new(PathNode {
            branch,
            alt,
            depth,
            up,
        })));
    }

    fn pop(&mut self) {
        *self = self.0.as_ref().map(|n| n.up.clone()).unwrap_or_default();
    }

    fn up(&self) -> Path {
        self.0.as_ref().map(|n| n.up.clone()).unwrap_or_default()
    }

    fn same(&self, other: &Path) -> bool {
        match (&self.0, &other.0) {
            (Some(a), Some(b)) => std::rc::Rc::ptr_eq(a, b),
            (None, None) => true,
            _ => false,
        }
    }
}

/// One occurrence of a local variable.
struct Occ {
    binder: usize,
    span: Span,
    /// the `if`/`case`/guard alternatives it sits in
    path: Path,
    /// inside a lambda or local function that its binder is outside of: it may run at any time
    deferred: bool,
}

/// A variable argument at a consumed position of a prelude call.
struct Cand {
    occ: usize,
    /// the call runs inside a lambda/local function its argument's binder is outside of
    deferred: bool,
    /// the call is (inside) an argument of a call to the function itself: a loop handing its
    /// list on (`go (drop 1 xs)`), which moves it rather than copying it at every step
    in_self_call: bool,
    /// a constructor's field (`Box a`, `Cons a xs`, `[a, b]`, `(a, b)`, `R { f = a }`): copied only
    /// when the variable is read again later, never on a parameter's last use (a function storing
    /// its parameter owns it, as written)
    con: bool,
    /// a side of a list `++` (also `con`): copied when read again later even when the variable is
    /// handed to several (`first ++ a` … `b ++ first`)
    concat: bool,
}

/// A copy given to a parameter on its last use, so the function only reads its parameter
/// (`startsAt c ls = case dropWhile isBlank ls of …`). Removed again when the function owns the
/// parameter for another reason anyway (`unwrap_owned_param_copies`).
pub struct ParamCopy {
    func: String,
    index: usize,
    span: Span,
}

struct Walk<'a> {
    consumers: &'a HashMap<String, Vec<usize>>,
    /// name → stack of (binder id, function depth it was bound at)
    env: HashMap<String, Vec<(usize, usize)>>,
    next_binder: usize,
    next_branch: usize,
    path: Path,
    depth: usize,
    occs: Vec<Occ>,
    cands: Vec<Cand>,
    /// the top-level function walked, and how many calls to it enclose the current point
    fname: &'a str,
    self_calls: usize,
    /// binder id → parameter index, for the function's own parameters
    params: HashMap<usize, usize>,
    /// the parameters of local functions holding a lambda (`lambda_local`): their last use is
    /// copied too
    local_params: HashSet<usize>,
    /// `let` values bound to a new String: one given away twice (`[s, s]`) is copied. The
    /// checker counts duplication only for `data` and tuple values (AX0001), never a String's
    string_lets: HashSet<usize>,
    /// the functions (top-level and built-in) returning a `String`, with their arity
    string_fns: &'a HashMap<String, usize>,
    /// binders a list literal shows to be Strings: an element of a list that also holds a
    /// visible String (`[s, "-", s]`), for a function without a signature
    list_strings: HashSet<usize>,
    /// the parameters (by index) of a `List String` type, per function (signature or built-in):
    /// a list literal given there holds Strings
    string_list_params: &'a HashMap<String, Vec<usize>>,
    /// the list literals scanned for that (their `Cons` nodes share the literal's span)
    lists_seen: HashSet<Span>,
}

impl Walk<'_> {
    fn bind(&mut self, names: &BTreeSet<String>) {
        for n in names {
            let id = self.next_binder;
            self.next_binder += 1;
            self.env
                .entry(n.clone())
                .or_default()
                .push((id, self.depth));
        }
    }

    fn unbind(&mut self, names: &BTreeSet<String>) {
        for n in names {
            if let Some(st) = self.env.get_mut(n) {
                st.pop();
            }
        }
    }

    fn pats_vars(ps: &[Pat]) -> BTreeSet<String> {
        let mut vs = BTreeSet::new();
        ps.iter().for_each(|p| ast::pat_vars(p, &mut vs));
        vs
    }

    /// Records a variable occurrence; its index when the name is local.
    fn occ(&mut self, name: &str, span: Span) -> Option<usize> {
        let &(binder, at) = self.env.get(name)?.last()?;
        self.occs.push(Occ {
            binder,
            span,
            path: self.path.clone(),
            deferred: self.depth > at,
        });
        Some(self.occs.len() - 1)
    }

    /// `e` is visibly a new String: a literal, `++` with a String side (`string_side`), or a
    /// complete call of a function whose signature returns `String`.
    fn string_valued(&self, e: &Expr) -> bool {
        match e {
            Expr::Str(..) => true,
            Expr::BinOp(op, l, r, _) => op == "++" && (self.string_side(l) || self.string_side(r)),
            Expr::App(..) => {
                let (head, args) = crate::core::spine(e);
                matches!(head, Expr::Var(f, _)
                    if !self.is_local(f) && self.string_fns.get(f) == Some(&args.len()))
            }
            _ => false,
        }
    }

    /// A side of `++` that shows the result is a String: `string_valued`, or a `let` already known
    /// to hold one (`let s1 = s0 ++ s0` after `let s0 = "ab"`).
    fn string_side(&self, e: &Expr) -> bool {
        match e {
            Expr::Var(n, _) => self
                .env
                .get(n)
                .and_then(|st| st.last())
                .is_some_and(|(b, _)| self.string_lets.contains(b)),
            _ => self.string_valued(e),
        }
    }

    /// `e` a list literal's `Cons` chain: when one element is visibly a String, each variable
    /// element is one too (`list_strings`).
    fn note_list_strings(&mut self, e: &Expr, known: bool) {
        if !matches!(spine(e).0, Expr::Con(c, _) if c == "Cons") {
            return;
        }
        if !self.lists_seen.insert(e.span()) && !known {
            return;
        }
        let mut elems = Vec::new();
        let mut cur = e;
        loop {
            let (head, args) = spine(cur);
            match (head, args.as_slice()) {
                (Expr::Con(c, _), [x, rest]) if c == "Cons" => {
                    elems.push(*x);
                    cur = rest;
                }
                _ => break,
            }
        }
        if !known && !elems.iter().any(|x| self.string_side(x)) {
            return;
        }
        for x in elems {
            if let Expr::Var(n, _) = x {
                if let Some(&(b, _)) = self.env.get(n).and_then(|st| st.last()) {
                    self.list_strings.insert(b);
                }
            }
        }
    }

    fn is_local(&self, name: &str) -> bool {
        self.env.get(name).is_some_and(|s| !s.is_empty())
    }

    /// A value built into a tuple or record field: a variable there is a candidate.
    fn field(&mut self, x: &Expr) {
        if let Expr::Var(n, sp) = x {
            if let Some(o) = self.occ(n, *sp) {
                let deferred = self.occs[o].deferred;
                self.cands.push(Cand {
                    occ: o,
                    deferred,
                    in_self_call: self.self_calls > 0,
                    con: true,
                    concat: false,
                });
            }
        } else {
            self.expr(x);
        }
    }

    fn expr(&mut self, e: &Expr) {
        match e {
            Expr::Int(..) | Expr::Float(..) | Expr::Str(..) | Expr::Con(..) => {}
            Expr::Var(n, sp) => {
                self.occ(n, *sp);
            }
            Expr::App(..) => {
                let (head, args) = spine(e);
                let consumed: &[usize] = match head {
                    Expr::Var(g, _) if !self.is_local(g) => {
                        self.consumers.get(g).map_or(&[], Vec::as_slice)
                    }
                    _ => &[],
                };
                let is_con = matches!(head, Expr::Con(..));
                if matches!(head, Expr::Con(c, _) if c == "Cons") {
                    self.note_list_strings(e, false);
                }
                if let Expr::Var(g, _) = head {
                    if !self.is_local(g) {
                        if let Some(is) = self.string_list_params.get(g) {
                            for &i in is {
                                if let Some(a) = args.get(i) {
                                    self.note_list_strings(a, true);
                                }
                            }
                        }
                    }
                }
                let consumed: Vec<usize> = if is_con {
                    (0..args.len()).collect()
                } else {
                    consumed.to_vec()
                };
                let self_call =
                    matches!(head, Expr::Var(g, _) if g == self.fname && !self.is_local(g));
                self.expr(head);
                self.self_calls += usize::from(self_call);
                for (i, a) in args.iter().enumerate() {
                    match a {
                        Expr::Var(n, sp) if consumed.contains(&i) => {
                            if let Some(o) = self.occ(n, *sp) {
                                let deferred = self.occs[o].deferred;
                                let in_self_call = self.self_calls > 0;
                                self.cands.push(Cand {
                                    occ: o,
                                    deferred,
                                    in_self_call,
                                    con: is_con,
                                    concat: false,
                                });
                            }
                        }
                        _ => self.expr(a),
                    }
                }
                self.self_calls -= usize::from(self_call);
            }
            // a list `++` takes both its lists (the left one's cells are reused, the right one
            // becomes the tail): a side used again after it gets a copy, as a prelude consumer's
            // argument does (`let evs = first ++ more` and then `any p first`). String `++` copies
            // both sides, so it is left alone.
            Expr::BinOp(op, l, r, _)
                if op == "++"
                    && !self.string_side(l)
                    && !self.string_side(r)
                    && std::env::var_os("AXION_NO_CONCAT_COPY").is_none() =>
            {
                for a in [l, r] {
                    match &**a {
                        Expr::Var(n, sp) => {
                            if let Some(o) = self.occ(n, *sp) {
                                let deferred = self.occs[o].deferred;
                                let in_self_call = self.self_calls > 0;
                                self.cands.push(Cand {
                                    occ: o,
                                    deferred,
                                    in_self_call,
                                    // (copied only when read again later, as a field is: a
                                    // parameter's last use still moves it, as written)
                                    con: true,
                                    concat: true,
                                });
                            }
                        }
                        _ => self.expr(a),
                    }
                }
            }
            Expr::BinOp(_, l, r, _) => {
                self.expr(l);
                self.expr(r);
            }
            Expr::If(c, t, el, _) => {
                self.expr(c);
                self.alts(&[t, el]);
            }
            Expr::Case(sc, arms, _) => {
                self.expr(sc);
                let b = self.next_branch;
                self.next_branch += 1;
                // a one-arm `case` (each statement of a `do` block) has no alternative to tell
                // apart (`same_path`): leaving it off the path keeps each occurrence's path from
                // growing with the block (memory quadratic in its length)
                let branching = arms.len() > 1;
                for (i, (p, body)) in arms.iter().enumerate() {
                    if branching {
                        self.path.push(b, i);
                    }
                    let vs = Self::pats_vars(std::slice::from_ref(p));
                    self.bind(&vs);
                    self.expr(body);
                    self.unbind(&vs);
                    if branching {
                        self.path.pop();
                    }
                }
            }
            Expr::Tuple(es, _) => es.iter().for_each(|x| self.field(x)),
            Expr::RecordCon(_, fs, _) => fs.iter().for_each(|(_, x)| self.field(x)),
            Expr::RecordUpd(b, fs, _) => {
                self.expr(b);
                fs.iter().for_each(|(_, x)| self.field(x));
            }
            Expr::Lam(ps, body, _) => {
                self.depth += 1;
                let vs = Self::pats_vars(ps);
                self.bind(&vs);
                self.expr(body);
                self.unbind(&vs);
                self.depth -= 1;
            }
            Expr::Let(binds, body, _) => {
                // a value `let` is not recursive (its right side sees the outer names); a local
                // function sees itself and its siblings, and runs whenever it is called
                let fn_names: BTreeSet<String> = binds
                    .iter()
                    .filter(|f| f.clauses.iter().any(|c| !c.pats.is_empty()))
                    .map(|f| f.name.clone())
                    .collect();
                self.bind(&fn_names);
                for f in binds {
                    let is_fn = fn_names.contains(&f.name);
                    if is_fn {
                        self.depth += 1;
                    }
                    let local = is_fn && lambda_local(f);
                    for c in &f.clauses {
                        self.clause_with(c, false, local);
                    }
                    if is_fn {
                        self.depth -= 1;
                    }
                }
                let vals: BTreeSet<String> = binds
                    .iter()
                    .filter(|f| !fn_names.contains(&f.name))
                    .map(|f| f.name.clone())
                    .collect();
                self.bind(&vals);
                for f in binds.iter().filter(|f| vals.contains(&f.name)) {
                    let string = matches!(f.clauses.as_slice(),
                        [c] if c.pats.is_empty()
                            && matches!(&c.body, Body::Plain(e) if self.string_valued(e)));
                    if let (true, Some(&(id, _))) =
                        (string, self.env.get(&f.name).and_then(|st| st.last()))
                    {
                        self.string_lets.insert(id);
                    }
                }
                self.expr(body);
                self.unbind(&vals);
                self.unbind(&fn_names);
            }
        }
    }

    /// Alternatives of one branch node (an `if`'s two arms).
    fn alts(&mut self, arms: &[&Expr]) {
        let b = self.next_branch;
        self.next_branch += 1;
        for (i, a) in arms.iter().enumerate() {
            self.path.push(b, i);
            self.expr(a);
            self.path.pop();
        }
    }

    /// A clause: its parameters, its `where` functions (which run whenever they are called),
    /// then its body. `top`: the walked function's own clause; `local`: a local function's whose
    /// parameters' last uses are copied (`lambda_local`).
    fn clause_with(&mut self, c: &ast::Clause, top: bool, local: bool) {
        let vs = Self::pats_vars(&c.pats);
        self.bind(&vs);
        if local {
            for n in &vs {
                if let Some(&(id, _)) = self.env.get(n).and_then(|s| s.last()) {
                    self.local_params.insert(id);
                }
            }
        }
        if top {
            for (i, p) in c.pats.iter().enumerate() {
                if let Pat::Var(n, _) = p {
                    if let Some(&(id, _)) = self.env.get(n).and_then(|s| s.last()) {
                        self.params.insert(id, i);
                    }
                }
            }
        }
        let wn: BTreeSet<String> = c.wher.iter().map(|w| w.name.clone()).collect();
        self.bind(&wn);
        for w in &c.wher {
            self.depth += 1;
            let local = lambda_local(w);
            for wc in &w.clauses {
                self.clause_with(wc, false, local);
            }
            self.depth -= 1;
        }
        match &c.body {
            Body::Plain(e) => self.expr(e),
            Body::Guarded(arms) => {
                let b = self.next_branch;
                self.next_branch += 1;
                for (i, (g, r)) in arms.iter().enumerate() {
                    // a guard runs whenever the guards above it failed: on the common path
                    self.expr(g);
                    self.path.push(b, i);
                    self.expr(r);
                    self.path.pop();
                }
            }
        }
        self.unbind(&wn);
        self.unbind(&vs);
    }
}

/// A local function (`where`, or `let` with parameters) holding a lambda: the specializer may
/// leave its higher-order calls alone (a generic local, or the clone of a generic function, calls
/// the owning `map` with `\\xs -> length xs`), so a parameter the local hands on would be
/// consumed where the type checker, seeing a borrowing local, lets the caller keep its argument.
/// Its last use is copied, as a top-level function's is (and the copy is dropped again where
/// the callee turns out to only read it).
fn lambda_local(w: &Func) -> bool {
    fn ex(e: &Expr) -> bool {
        let mut hit = matches!(e, Expr::Lam(..));
        crate::for_each_subexpr(e, &mut |x| hit = hit || ex(x));
        hit
    }
    w.clauses.iter().any(|c| match &c.body {
        Body::Plain(e) => ex(e),
        Body::Guarded(arms) => arms.iter().any(|(g, r)| ex(g) || ex(r)),
    })
}

fn spine(e: &Expr) -> (&Expr, Vec<&Expr>) {
    let mut args = Vec::new();
    let mut cur = e;
    while let Expr::App(f, a, _) = cur {
        args.push(a.as_ref());
        cur = f;
    }
    args.reverse();
    (cur, args)
}

/// Two occurrences can both run: no `if`/`case`/guard puts them in different alternatives. A
/// branch node is entered from one path, so two paths that both go through it share everything
/// above it: they are apart exactly when, just below where they part, they took different
/// alternatives of the same branch node.
fn same_path(a: &Path, b: &Path) -> bool {
    let (mut a, mut b) = (a.clone(), b.clone());
    // the nodes just below where the two paths meet
    let (mut below_a, mut below_b) = (Path::default(), Path::default());
    while a.depth() > b.depth() {
        below_a = a.clone();
        a = a.up();
    }
    while b.depth() > a.depth() {
        below_b = b.clone();
        b = b.up();
    }
    while !a.same(&b) {
        below_a = a.clone();
        below_b = b.clone();
        a = a.up();
        b = b.up();
    }
    match (&below_a.0, &below_b.0) {
        (Some(x), Some(y)) => x.branch != y.branch || x.alt == y.alt,
        _ => true, // one path is the start of the other
    }
}

/// The spans of the arguments to copy in one top-level function, and which of them are copies
/// of a parameter on its last use.
fn to_copy(
    f: &Func,
    consumers: &HashMap<String, Vec<usize>>,
    string_fns: &HashMap<String, usize>,
    string_list_params: &HashMap<String, Vec<usize>>,
    params: &mut Vec<ParamCopy>,
) -> HashSet<Span> {
    let mut w = Walk {
        consumers,
        env: HashMap::default(),
        next_binder: 0,
        next_branch: 0,
        path: Path::default(),
        depth: 0,
        occs: Vec::new(),
        cands: Vec::new(),
        fname: &f.name,
        self_calls: 0,
        params: HashMap::default(),
        local_params: HashSet::default(),
        string_lets: HashSet::default(),
        string_fns,
        list_strings: HashSet::default(),
        lists_seen: HashSet::default(),
        string_list_params,
    };
    let written_one: Vec<bool> = f.sig.as_ref().map_or_else(Vec::new, |t| {
        t.param_mults()
            .iter()
            .map(|m| *m == ast::Mult::One)
            .collect()
    });
    // parameters the signature gives a String or Integer: placed twice in one value
    // (`strConcat [s, "-", s]`) they are copied for each field but the last, as a String `let`
    // is; `%1` ones stay the program's to give away once
    let copied_scalar_heap: Vec<bool> = f.sig.as_ref().map_or_else(Vec::new, |t| {
        t.param_types()
            .iter()
            .zip(t.param_mults())
            .map(|(ty, m)| {
                m != ast::Mult::One
                    && matches!(ty, ast::Type::Con(n) if n == "String" || n == "Integer")
            })
            .collect()
    });
    for c in &f.clauses {
        w.clause_with(c, true, false);
    }
    // how many times each variable is given away (to a constructor or a prelude consumer): one
    // given away twice (`Two xs xs`, `(x, x)`) is a duplication the checker reports (AX0001), so
    // its constructor fields are not copied
    let mut given: HashMap<usize, usize> = HashMap::default();
    for c in &w.cands {
        *given.entry(w.occs[c.occ].binder).or_default() += 1;
    }
    let mut out = HashSet::default();
    for c in &w.cands {
        let me = &w.occs[c.occ];
        if c.con {
            // a `%1` parameter is given away on purpose: its reuse is the checker's error
            let linear = w
                .params
                .get(&me.binder)
                .is_some_and(|&i| written_one.get(i).copied().unwrap_or(false));
            let dup = given.get(&me.binder).copied().unwrap_or(0) > 1;
            let string_param = w.params.get(&me.binder).is_some_and(|&i| {
                copied_scalar_heap.get(i).copied().unwrap_or(false)
                    || (f.sig.is_none() && w.list_strings.contains(&me.binder))
            });
            // (a String parameter's `++` copies it anyway)
            if linear
                || (c.concat && (string_param || w.string_lets.contains(&me.binder)))
                || (dup && !c.concat && !w.string_lets.contains(&me.binder) && !string_param)
            {
                continue;
            }
        }
        // evaluation is left to right, so a later occurrence in the source runs after the call;
        // one inside a lambda or local function may run at any time
        // a constructor field only counts later occurrences: a lambda made before it that
        // captures the variable is lowered as a closure of its own (and one built inside a lambda
        // is the checker's matter)
        let reused = (c.deferred && !c.con)
            || w.occs.iter().enumerate().any(|(i, o)| {
                i != c.occ
                    && o.binder == me.binder
                    && (if c.con {
                        o.span.0 >= me.span.1
                    } else {
                        o.deferred || o.span.0 >= me.span.1
                    })
                    && same_path(&o.path, &me.path)
            });
        if reused {
            out.insert(me.span);
        } else if c.con {
            // a constructor's field moves on its last use
        } else if let Some(&i) = w.params.get(&me.binder) {
            // a parameter's last use: copy it, so the function only reads its parameter — not
            // in a loop handing the list on, and not when the program wrote `%1` (it gives the
            // parameter away on purpose)
            if !c.in_self_call && f.sig.is_some() && !written_one.get(i).copied().unwrap_or(false) {
                out.insert(me.span);
                params.push(ParamCopy {
                    func: f.name.clone(),
                    index: i,
                    span: me.span,
                });
            }
        } else if w.local_params.contains(&me.binder) && !c.in_self_call {
            out.insert(me.span);
        }
    }
    out
}

/// Wraps each listed argument occurrence: `x` → `copy~ x`, the new application and `x` keeping
/// the argument's span (a diagnostic or an ownership note about it still points at it).
fn rewrite(e: &mut Expr, spans: &HashSet<Span>, ctr: &mut usize) {
    match e {
        Expr::Var(n, sp) if spans.contains(sp) => {
            let band = sp.0 / diag::CLONE_SPAN_STRIDE * diag::CLONE_SPAN_STRIDE;
            let o = band + SYNTH_OFFSET + *ctr;
            *ctr += 1;
            // the argument and the application share the argument's span (and its type); only
            // the `copy~` name, whose type is an arrow, needs a span of its own
            let arg = Expr::Var(n.clone(), *sp);
            *e = Expr::App(
                Box::new(Expr::Var(COPY_FN.to_string(), (o, o + 1))),
                Box::new(arg),
                *sp,
            );
        }
        Expr::Int(..) | Expr::Float(..) | Expr::Str(..) | Expr::Con(..) | Expr::Var(..) => {}
        Expr::App(a, b, _) | Expr::BinOp(_, a, b, _) => {
            rewrite(a, spans, ctr);
            rewrite(b, spans, ctr);
        }
        Expr::If(c, t, el, _) => {
            rewrite(c, spans, ctr);
            rewrite(t, spans, ctr);
            rewrite(el, spans, ctr);
        }
        Expr::Case(sc, arms, _) => {
            rewrite(sc, spans, ctr);
            arms.iter_mut().for_each(|(_, b)| rewrite(b, spans, ctr));
        }
        Expr::Tuple(es, _) => es.iter_mut().for_each(|x| rewrite(x, spans, ctr)),
        Expr::RecordCon(_, fs, _) => fs.iter_mut().for_each(|(_, x)| rewrite(x, spans, ctr)),
        Expr::RecordUpd(b, fs, _) => {
            rewrite(b, spans, ctr);
            fs.iter_mut().for_each(|(_, x)| rewrite(x, spans, ctr));
        }
        Expr::Lam(_, b, _) => rewrite(b, spans, ctr),
        Expr::Let(binds, b, _) => {
            binds.iter_mut().for_each(|f| rewrite_func(f, spans, ctr));
            rewrite(b, spans, ctr);
        }
    }
}

fn rewrite_func(f: &mut Func, spans: &HashSet<Span>, ctr: &mut usize) {
    for c in &mut f.clauses {
        match &mut c.body {
            Body::Plain(e) => rewrite(e, spans, ctr),
            Body::Guarded(arms) => arms.iter_mut().for_each(|(g, r)| {
                rewrite(g, spans, ctr);
                rewrite(r, spans, ctr);
            }),
        }
        c.wher.iter_mut().for_each(|w| rewrite_func(w, spans, ctr));
    }
}

pub fn in_prelude(f: &Func) -> bool {
    f.span.0 / diag::CLONE_SPAN_STRIDE == diag::PRELUDE_SPAN_BAND
}

/// Copies every reused argument of a prelude consumer in the program's own functions (and
/// instance methods). `consumers`: prelude function → its consumed parameter indices.
pub fn copy_reused_prelude_args(
    module: &mut ast::Module,
    consumers: &HashMap<String, Vec<usize>>,
) -> Vec<ParamCopy> {
    let mut params = Vec::new();
    if !module.funcs.iter().any(|f| f.name == COPY_FN) {
        return params;
    }
    // a name the program redefines is its own function, not the prelude's
    let live: HashMap<String, Vec<usize>> = consumers
        .iter()
        .filter(|(n, _)| {
            module
                .funcs
                .iter()
                .filter(|f| &f.name == *n)
                .all(in_prelude)
        })
        .map(|(n, v)| (n.clone(), v.clone()))
        .collect();
    if live.is_empty() {
        return params;
    }
    // the functions returning a String, by their signatures (the program's, the prelude's and
    // the built-ins')
    let mut string_fns: HashMap<String, usize> = HashMap::default();
    let returns_string = |t: &ast::Type| {
        let mut r = t;
        while let ast::Type::Arrow { to, .. } = r {
            r = to;
        }
        matches!(r, ast::Type::Con(n) if n == "String")
    };
    for (n, t) in crate::infer::builtin_sigs() {
        if returns_string(&t) {
            string_fns.insert(n, t.param_types().len());
        }
    }
    for f in &module.funcs {
        if let Some(t) = f.sig.as_ref().filter(|t| returns_string(t)) {
            string_fns.insert(f.name.clone(), t.param_types().len());
        }
    }
    let string_lists = |t: &ast::Type| -> Vec<usize> {
        t.param_types()
            .iter()
            .enumerate()
            .filter(|(_, p)| match p {
                ast::Type::App(h, args) => {
                    matches!(&**h, ast::Type::Con(l) if l == "List")
                        && matches!(&**args, ast::Type::Con(s) if s == "String")
                }
                _ => false,
            })
            .map(|(i, _)| i)
            .collect()
    };
    let mut string_list_params: HashMap<String, Vec<usize>> = HashMap::default();
    for (n, t) in crate::infer::builtin_sigs() {
        let is = string_lists(&t);
        if !is.is_empty() {
            string_list_params.insert(n, is);
        }
    }
    for f in &module.funcs {
        if let Some(is) = f.sig.as_ref().map(string_lists).filter(|is| !is.is_empty()) {
            string_list_params.insert(f.name.clone(), is);
        }
    }
    let mut ctr = 0usize;
    for f in module.funcs.iter_mut().filter(|f| !in_prelude(f)) {
        let spans = to_copy(f, &live, &string_fns, &string_list_params, &mut params);
        if !spans.is_empty() {
            rewrite_func(f, &spans, &mut ctr);
        }
    }
    for i in &mut module.instances {
        for f in &mut i.methods {
            // (a method's parameter copies are not tracked: its signature is the class's)
            let spans = to_copy(f, &live, &string_fns, &string_list_params, &mut Vec::new());
            if !spans.is_empty() {
                rewrite_func(f, &spans, &mut ctr);
            }
        }
    }
    params
}

/// After consume inference: a parameter the function owns anyway (it stores it, returns it,
/// hands it to one of the program's owning calls) gains nothing from its last-use copies, so
/// they are unwrapped and the list moves as written.
pub fn unwrap_owned_param_copies(module: &mut ast::Module, copies: &[ParamCopy]) {
    if copies.is_empty() {
        return;
    }
    for f in &mut module.funcs {
        let Some(sig) = &f.sig else { continue };
        let mults = sig.param_mults();
        let spans: HashSet<Span> = copies
            .iter()
            .filter(|c| c.func == f.name && mults.get(c.index) == Some(&ast::Mult::One))
            .map(|c| c.span)
            .collect();
        if !spans.is_empty() {
            unwrap_func(f, &spans);
        }
    }
}

fn unwrap(e: &mut Expr, spans: &HashSet<Span>) {
    if let Expr::App(h, a, sp) = e {
        if spans.contains(sp) && matches!(&**h, Expr::Var(n, _) if n == COPY_FN) {
            let arg = std::mem::replace(&mut **a, Expr::Int(0, *sp));
            *e = arg;
            return;
        }
    }
    match e {
        Expr::Int(..) | Expr::Float(..) | Expr::Str(..) | Expr::Con(..) | Expr::Var(..) => {}
        Expr::App(a, b, _) | Expr::BinOp(_, a, b, _) => {
            unwrap(a, spans);
            unwrap(b, spans);
        }
        Expr::If(c, t, el, _) => {
            unwrap(c, spans);
            unwrap(t, spans);
            unwrap(el, spans);
        }
        Expr::Case(sc, arms, _) => {
            unwrap(sc, spans);
            arms.iter_mut().for_each(|(_, b)| unwrap(b, spans));
        }
        Expr::Tuple(es, _) => es.iter_mut().for_each(|x| unwrap(x, spans)),
        Expr::RecordCon(_, fs, _) => fs.iter_mut().for_each(|(_, x)| unwrap(x, spans)),
        Expr::RecordUpd(b, fs, _) => {
            unwrap(b, spans);
            fs.iter_mut().for_each(|(_, x)| unwrap(x, spans));
        }
        Expr::Lam(_, b, _) => unwrap(b, spans),
        Expr::Let(binds, b, _) => {
            binds.iter_mut().for_each(|f| unwrap_func(f, spans));
            unwrap(b, spans);
        }
    }
}

fn unwrap_func(f: &mut Func, spans: &HashSet<Span>) {
    for c in &mut f.clauses {
        match &mut c.body {
            Body::Plain(e) => unwrap(e, spans),
            Body::Guarded(arms) => arms.iter_mut().for_each(|(g, r)| {
                unwrap(g, spans);
                unwrap(r, spans);
            }),
        }
        c.wher.iter_mut().for_each(|w| unwrap_func(w, spans));
    }
}
