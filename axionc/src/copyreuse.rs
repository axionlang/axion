//! Move-or-copy for prelude calls. A prelude function that takes ownership of a list (`reverse`,
//! `dropWhile`, `take`, …) used to forbid touching that list again (AX0001/AX0004), so reading a
//! list after reversing it needed a hand-written read-only scan. Now, when the argument is a
//! variable that the program uses again AFTER the call (on a path where both run), the call gets a
//! copy of it instead: `reverse xs` → `reverse (copy~ xs)`. When the call is the variable's last
//! use, nothing changes: ownership moves and nothing is copied, so `go (drop 1 xs)` loops keep
//! their cost.
//!
//! `copy~ :: a -> a` is a prelude identity no program can name (`~` is not an identifier
//! character). Natively, the R-1 pass-through copy (`normalize_alias_returns`) turns its body into
//! the type's generated deep copier (`axion_copy_<key>`), since every call site reuses its argument;
//! the interpreter's values are immutable, so there it is the identity it reads as.
//!
//! Only the PRELUDE's consumers are rewritten (`prelude_consumed_params`): a user function keeps
//! the explicit ownership errors, which are part of what the user wrote. The rewrite is a
//! heuristic for WHERE to copy, not a safety argument: copying too often only costs time, and a
//! missed copy leaves the program exactly as strict as before (the linearity checker and the
//! drop-balance verifier still judge the result).

use crate::ast::{self, Body, Expr, Func, Pat, Span};
use crate::diag;
use std::collections::{BTreeSet, HashMap, HashSet};

/// The prelude identity the rewrite inserts.
pub const COPY_FN: &str = "copy~";

/// Synthetic nodes get in-band offsets from here up: far beyond any source file, still inside a
/// clone band (`CLONE_SPAN_STRIDE`), so a clone shifting the band keeps them distinct.
const SYNTH_OFFSET: usize = 9_000_000;

/// One occurrence of a local variable.
struct Occ {
    binder: usize,
    span: Span,
    /// the `if`/`case`/guard alternatives it sits in: (branch node, alternative)
    path: Vec<(usize, usize)>,
    /// inside a lambda or local function that its binder is outside of: it may run at any time
    deferred: bool,
}

/// A variable argument at a consumed position of a prelude call.
struct Cand {
    occ: usize,
    /// the call runs inside a lambda/local function its argument's binder is outside of
    deferred: bool,
}

struct Walk<'a> {
    consumers: &'a HashMap<String, Vec<usize>>,
    /// name → stack of (binder id, function depth it was bound at)
    env: HashMap<String, Vec<(usize, usize)>>,
    next_binder: usize,
    next_branch: usize,
    path: Vec<(usize, usize)>,
    depth: usize,
    occs: Vec<Occ>,
    cands: Vec<Cand>,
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

    fn is_local(&self, name: &str) -> bool {
        self.env.get(name).is_some_and(|s| !s.is_empty())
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
                let consumed = consumed.to_vec();
                self.expr(head);
                for (i, a) in args.iter().enumerate() {
                    match a {
                        Expr::Var(n, sp) if consumed.contains(&i) => {
                            if let Some(o) = self.occ(n, *sp) {
                                let deferred = self.occs[o].deferred;
                                self.cands.push(Cand { occ: o, deferred });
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
                for (i, (p, body)) in arms.iter().enumerate() {
                    self.path.push((b, i));
                    let vs = Self::pats_vars(std::slice::from_ref(p));
                    self.bind(&vs);
                    self.expr(body);
                    self.unbind(&vs);
                    self.path.pop();
                }
            }
            Expr::Tuple(es, _) => es.iter().for_each(|x| self.expr(x)),
            Expr::RecordCon(_, fs, _) => fs.iter().for_each(|(_, x)| self.expr(x)),
            Expr::RecordUpd(b, fs, _) => {
                self.expr(b);
                fs.iter().for_each(|(_, x)| self.expr(x));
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
                    for c in &f.clauses {
                        self.clause(c);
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
            self.path.push((b, i));
            self.expr(a);
            self.path.pop();
        }
    }

    /// A clause: its parameters, its `where` functions (which run whenever they are called),
    /// then its body.
    fn clause(&mut self, c: &ast::Clause) {
        let vs = Self::pats_vars(&c.pats);
        self.bind(&vs);
        let wn: BTreeSet<String> = c.wher.iter().map(|w| w.name.clone()).collect();
        self.bind(&wn);
        for w in &c.wher {
            self.depth += 1;
            for wc in &w.clauses {
                self.clause(wc);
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
                    self.path.push((b, i));
                    self.expr(r);
                    self.path.pop();
                }
            }
        }
        self.unbind(&wn);
        self.unbind(&vs);
    }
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

/// Two occurrences can both run: no `if`/`case`/guard puts them in different alternatives.
fn same_path(a: &[(usize, usize)], b: &[(usize, usize)]) -> bool {
    a.iter()
        .all(|(n, i)| b.iter().all(|(m, j)| n != m || i == j))
}

/// The spans of the arguments to copy in one top-level function.
fn to_copy(f: &Func, consumers: &HashMap<String, Vec<usize>>) -> HashSet<Span> {
    let mut w = Walk {
        consumers,
        env: HashMap::new(),
        next_binder: 0,
        next_branch: 0,
        path: Vec::new(),
        depth: 0,
        occs: Vec::new(),
        cands: Vec::new(),
    };
    for c in &f.clauses {
        w.clause(c);
    }
    let mut out = HashSet::new();
    for c in &w.cands {
        let me = &w.occs[c.occ];
        // evaluation is left to right, so a later occurrence in the source runs after the call;
        // one inside a lambda or local function may run at any time
        let reused = c.deferred
            || w.occs.iter().enumerate().any(|(i, o)| {
                i != c.occ
                    && o.binder == me.binder
                    && (o.deferred || o.span.0 >= me.span.1)
                    && same_path(&o.path, &me.path)
            });
        if reused {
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

fn in_prelude(f: &Func) -> bool {
    f.span.0 / diag::CLONE_SPAN_STRIDE == diag::PRELUDE_SPAN_BAND
}

/// Copies every reused argument of a prelude consumer in the program's own functions (and
/// instance methods). `consumers`: prelude function → its consumed parameter indices.
pub fn copy_reused_prelude_args(module: &mut ast::Module, consumers: &HashMap<String, Vec<usize>>) {
    if !module.funcs.iter().any(|f| f.name == COPY_FN) {
        return;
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
        return;
    }
    let mut ctr = 0usize;
    for f in module.funcs.iter_mut().filter(|f| !in_prelude(f)) {
        let spans = to_copy(f, &live);
        if !spans.is_empty() {
            rewrite_func(f, &spans, &mut ctr);
        }
    }
    for i in &mut module.instances {
        for f in &mut i.methods {
            let spans = to_copy(f, &live);
            if !spans.is_empty() {
                rewrite_func(f, &spans, &mut ctr);
            }
        }
    }
}
