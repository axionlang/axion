//! Evaluation order (`docs/spec.md` §8): two source rewrites, run before every executor, so that
//! the native backends evaluate what the interpreter evaluates, when it evaluates it.
//!
//! - **A `where` value is evaluated at its first use, and kept.** A `where` definition without
//!   parameters (`where h = fibish (n - 1)`) is lowered natively to a function of the enclosing
//!   variables, called at each mention, so `h + h` evaluated it twice and a recursion through it
//!   went exponential. The interpreter keeps the first value. [`share_where_values`] binds the
//!   value at its first use on each path (`case h of h$8 -> …`) and later uses on that path read
//!   the variable. A use in a branch, a guard or a lambda is a path of its own, so the sharing is
//!   not exact there; that only costs time, because a `where` value with an effect must be
//!   mentioned once, outside lambdas and local functions ([`check_where_effects`], AX0706), and
//!   then where it is evaluated is plain.
//! - **The arguments of a partial application are evaluated when it is.** Natively a partial
//!   application `f3 (say 1)` becomes a lambda `\b c -> f3 (say 1) b c`, which evaluated
//!   `say 1` at each call of the closure, after its other arguments. [`bind_partial_args`]
//!   evaluates the arguments first (`case say 1 of ev$8 -> f3 ev$8`) when one of them reaches
//!   an effect, which is what a strict language means and what the interpreter does.
//!
//! Both rewrites only name values the program already computes, in the order it computes them,
//! so on the interpreter they change nothing.

use crate::ast::{self, Body, Expr, Pat, Span};
use crate::diag::{self, Diagnostic, Diagnostics};
use crate::fxhash::{HashMap, HashSet};
/// Runs both rewrites (and AX0706).
pub fn rewrite(module: &mut ast::Module, diags: &mut Diagnostics) {
    // names evaluated at each mention: top-level values (R23) and C functions of no arguments
    let computed: HashSet<String> = module
        .funcs
        .iter()
        .filter(|f| f.clauses.first().is_some_and(|c| c.pats.is_empty()))
        .map(|f| f.name.clone())
        .chain(
            module
                .foreigns
                .iter()
                .filter(|f| !matches!(f.sig, ast::Type::Arrow { .. }))
                .map(|f| f.name.clone()),
        )
        .collect();
    let mut ctr = 0usize;
    share_where_values(module, &computed, &mut ctr, diags);
    bind_partial_args(module, &computed, &mut ctr);
}

/// A fresh name that reads back as `base` in messages (`core::source_name`).
fn fresh(ctr: &mut usize, base: &str) -> String {
    *ctr += 1;
    format!("{base}${}", 80_000 + *ctr)
}

/// `case e1 of v1 -> case e2 of v2 -> … body`: each value evaluated in turn, then the body.
fn wrap(binds: Vec<(String, Expr)>, body: Expr, sp: Span) -> Expr {
    binds.into_iter().rev().fold(body, |acc, (v, e)| {
        let psp = e.span();
        Expr::Case(Box::new(e), vec![(Pat::Var(v, psp), acc)], sp)
    })
}

/// Evaluating it has no effect and gives the same value each time: a literal, a constructor, a
/// lambda, or a variable that is not `computed` (a top-level value, a `where` value, a C function
/// of no arguments: evaluated at each mention).
fn atomic(e: &Expr, computed: &HashSet<String>) -> bool {
    match e {
        Expr::Var(n, _) => !computed.contains(n),
        Expr::Con(..) | Expr::Int(..) | Expr::Float(..) | Expr::Str(..) | Expr::Lam(..) => true,
        _ => false,
    }
}

/// The names of the `where` values (definitions without parameters) of a clause.
fn where_values(c: &ast::Clause) -> impl Iterator<Item = String> + '_ {
    c.wher
        .iter()
        .filter(|w| !w.clauses.is_empty() && w.clauses.iter().all(|wc| wc.pats.is_empty()))
        .map(|w| w.name.clone())
}

fn pat_names(p: &Pat, out: &mut Vec<String>) {
    match p {
        Pat::Var(n, _) => out.push(n.clone()),
        Pat::Con(_, ps, _) | Pat::Tuple(ps, _) => ps.iter().for_each(|q| pat_names(q, out)),
        Pat::Wild(_) | Pat::Int(..) | Pat::Str(..) => {}
    }
}

/// The application spine `f a b` → (`f`, [(a, span of `f a`), (b, span of `f a b`)]).
fn unspine(e: Expr) -> (Expr, Vec<(Expr, Span)>) {
    let mut args = Vec::new();
    let mut cur = e;
    while let Expr::App(f, a, sp) = cur {
        args.push((*a, sp));
        cur = *f;
    }
    args.reverse();
    (cur, args)
}

fn respine(head: Expr, args: Vec<(Expr, Span)>) -> Expr {
    args.into_iter().fold(head, |acc, (a, sp)| {
        Expr::App(Box::new(acc), Box::new(a), sp)
    })
}

/// Mentions of each name in `e` (scope is ignored: an over-count only lets a name through).
fn count_vars(e: &Expr, out: &mut HashMap<String, usize>) {
    match e {
        Expr::Var(n, _) => *out.entry(n.clone()).or_default() += 1,
        Expr::Int(..) | Expr::Float(..) | Expr::Str(..) | Expr::Con(..) => {}
        Expr::App(a, b, _) | Expr::BinOp(_, a, b, _) => {
            count_vars(a, out);
            count_vars(b, out);
        }
        Expr::If(c, t, f, _) => {
            count_vars(c, out);
            count_vars(t, out);
            count_vars(f, out);
        }
        Expr::Let(bs, b, _) => {
            for f in bs {
                func_count_vars(f, out);
            }
            count_vars(b, out);
        }
        Expr::Case(s, arms, _) => {
            count_vars(s, out);
            arms.iter().for_each(|(_, b)| count_vars(b, out));
        }
        Expr::Tuple(es, _) => es.iter().for_each(|x| count_vars(x, out)),
        Expr::RecordCon(_, fs, _) => fs.iter().for_each(|(_, x)| count_vars(x, out)),
        Expr::RecordUpd(b, fs, _) => {
            count_vars(b, out);
            fs.iter().for_each(|(_, x)| count_vars(x, out));
        }
        Expr::Lam(_, b, _) => count_vars(b, out),
    }
}

fn body_count_vars(b: &Body, out: &mut HashMap<String, usize>) {
    match b {
        Body::Plain(e) => count_vars(e, out),
        Body::Guarded(arms) => arms.iter().for_each(|(g, r)| {
            count_vars(g, out);
            count_vars(r, out);
        }),
    }
}

fn func_count_vars(f: &ast::Func, out: &mut HashMap<String, usize>) {
    for c in &f.clauses {
        body_count_vars(&c.body, out);
        c.wher.iter().for_each(|w| func_count_vars(w, out));
    }
}

/// Applies `step` to each expression of a clause body.
fn map_body(b: &mut Body, mut step: impl FnMut(Expr) -> Expr) {
    let take = |e: &mut Expr| std::mem::replace(e, Expr::Int(0, (0, 0)));
    match b {
        Body::Plain(e) => *e = step(take(e)),
        Body::Guarded(arms) => {
            for (g, r) in arms {
                *g = step(take(g));
                *r = step(take(r));
            }
        }
    }
}

// ---------------------------------------------------------------- `where` values

/// A clause, with its `where` values whose sharing is not exact: (name, definition, why).
type Suspects = (ast::Clause, Vec<(String, Span, String)>);

/// See the module documentation. Also AX0706: a `where` value with an effect (output, a
/// command, a write, a C call not declared `foreign pure`: [`crate::check::is_effectful`]) whose
/// uses the sharing cannot make exact. Evaluated at its first use and kept (the interpreter),
/// its effect would happen once, at a point that depends on which branch ran first or whether a
/// lambda was called; natively it would happen again. Reported for the file's own functions.
fn share_where_values(
    module: &mut ast::Module,
    computed: &HashSet<String>,
    ctr: &mut usize,
    diags: &mut Diagnostics,
) {
    let mut effects: Option<HashSet<String>> = None;
    let mut found: Vec<Suspects> = Vec::new();
    for f in &mut module.funcs {
        let own = f.span.0 / diag::CLONE_SPAN_STRIDE < diag::STRUCT_SPAN_BAND;
        for c in &mut f.clauses {
            share_in_clause(c, computed, ctr, own, &mut found);
        }
    }
    if found.is_empty() {
        return;
    }
    let global: &HashSet<String> =
        effects.get_or_insert_with(|| crate::check::effect_reasons(module).into_keys().collect());
    for (clause, suspects) in found {
        let eff = effectful_wheres(&clause, global);
        for (name, at, how) in suspects {
            if !eff.contains(&name) {
                continue;
            }
            diags.push(
                Diagnostic::error(
                    "AX0706",
                    format!("`{name}` is a `where` value with an effect, used {how}"),
                )
                .label(at.0, at.1, "this has an effect")
                .with_help(
                    "a `where` value is evaluated at its first use and kept, so here when its \
                     effect happens would depend on the path taken: bind it with `let`, or \
                     `x <- …` in a `do` (evaluated there, once), or make it a function and call \
                     it at each place",
                ),
            );
        }
    }
}

/// The `where` definitions of `c` that have an effect: through their own calls, or a sibling's.
fn effectful_wheres(c: &ast::Clause, global: &HashSet<String>) -> HashSet<String> {
    let mut params = Vec::new();
    c.pats.iter().for_each(|p| pat_names(p, &mut params));
    let siblings: HashSet<&str> = c.wher.iter().map(|w| w.name.as_str()).collect();
    let refs: Vec<(String, Vec<String>)> = c
        .wher
        .iter()
        .map(|w| {
            let mut r = Vec::new();
            crate::check::func_global_refs(w, &mut r);
            let names = r
                .into_iter()
                .map(|(n, _)| n)
                .filter(|n| !params.contains(n))
                .collect();
            (w.name.clone(), names)
        })
        .collect();
    let mut eff: HashSet<String> = HashSet::default();
    loop {
        let before = eff.len();
        for (name, names) in &refs {
            if !eff.contains(name)
                && names.iter().any(|n| {
                    if siblings.contains(n.as_str()) {
                        eff.contains(n)
                    } else {
                        crate::check::is_effectful(n) || global.contains(n)
                    }
                })
            {
                eff.insert(name.clone());
            }
        }
        if eff.len() == before {
            return eff;
        }
    }
}

/// Mentions of the clause's names in its `where` definitions: (count, inside a local function).
fn where_mentions(c: &ast::Clause) -> HashMap<String, (usize, bool)> {
    let mut out: HashMap<String, (usize, bool)> = HashMap::default();
    for w in &c.wher {
        let local_fn = w.clauses.iter().any(|wc| !wc.pats.is_empty());
        let mut counts = HashMap::default();
        func_count_vars(w, &mut counts);
        for (n, k) in counts {
            let e = out.entry(n).or_default();
            e.0 += k;
            e.1 |= local_fn;
        }
    }
    out
}

fn share_in_clause(
    c: &mut ast::Clause,
    computed: &HashSet<String>,
    ctr: &mut usize,
    own: bool,
    found: &mut Vec<Suspects>,
) {
    // nested `where`s first (a `where` function has its own)
    for w in &mut c.wher {
        for wc in &mut w.clauses {
            share_in_clause(wc, computed, ctr, own, found);
        }
    }
    let values: Vec<(String, Span)> = c
        .wher
        .iter()
        .filter(|w| !w.clauses.is_empty() && w.clauses.iter().all(|wc| wc.pats.is_empty()))
        .map(|w| {
            let at = match w.clauses.first().map(|wc| &wc.body) {
                Some(Body::Plain(e)) => e.span(),
                _ => w.span,
            };
            (w.name.clone(), at)
        })
        .collect();
    if values.is_empty() {
        return;
    }
    let mut counts = HashMap::default();
    body_count_vars(&c.body, &mut counts);
    let in_wheres = where_mentions(c);
    let mut params = Vec::new();
    c.pats.iter().for_each(|p| pat_names(p, &mut params));
    let names: HashSet<String> = values
        .iter()
        .map(|(n, _)| n.clone())
        .filter(|n| !params.contains(n))
        .filter(|n| counts.get(n).copied().unwrap_or(0) + in_wheres.get(n).map_or(0, |m| m.0) > 0)
        .collect();
    if names.is_empty() {
        return;
    }
    // the value's binder takes the span of its definition, where messages about it point
    let defs: HashMap<String, Span> = values.iter().cloned().collect();
    let shared: HashSet<String> = names
        .iter()
        .filter(|n| counts.get(*n).copied().unwrap_or(0) >= 2)
        .cloned()
        .collect();
    let mut computed = computed.clone();
    computed.extend(where_values(c));
    let mut cx = Share {
        names,
        shared,
        computed,
        defs,
        ctr,
        lam: 0,
        inexact: HashMap::default(),
    };
    let none = Forced::default();
    match &mut c.body {
        Body::Plain(e) => {
            let (r, _) = cx.go(std::mem::replace(e, Expr::Int(0, (0, 0))), &none);
            *e = r;
        }
        Body::Guarded(arms) => {
            // a guard runs after the guards before it failed; its result after it held
            let mut before = Forced::default();
            for (g, r) in arms {
                let (g2, in_g) = cx.go(std::mem::replace(g, Expr::Int(0, (0, 0))), &before);
                before.maybe.extend(in_g);
                let (r2, _) = cx.go(std::mem::replace(r, Expr::Int(0, (0, 0))), &before);
                *g = g2;
                *r = r2;
            }
        }
    }
    let inexact = std::mem::take(&mut cx.inexact);
    // (only the single mentions of names used once are left for the check below)
    let mut suspects = Vec::new();
    for (name, at) in values {
        let body = counts.get(&name).copied().unwrap_or(0);
        let (wn, wfn) = in_wheres.get(&name).copied().unwrap_or((0, false));
        let how = if let Some(how) = inexact.get(&name) {
            Some(how.clone())
        } else if wfn {
            Some("inside a local function".to_string())
        } else if wn > 0 && body + wn > 1 {
            Some("by another `where` definition and again".to_string())
        } else {
            None
        };
        if let Some(how) = how {
            suspects.push((name, at, how));
        }
    }
    if own && !suspects.is_empty() {
        found.push((c.clone(), suspects));
    }
}

/// The `where` values of the clause that are in scope, and the counter for fresh names.
struct Share<'a> {
    /// The values in scope (mentioned somewhere in the clause).
    names: HashSet<String>,
    /// Those mentioned more than once in the body, which get bound.
    shared: HashSet<String>,
    /// Names evaluated at each mention ([`atomic`]).
    computed: HashSet<String>,
    defs: HashMap<String, Span>,
    ctr: &'a mut usize,
    /// Inside a lambda (its body may run any number of times).
    lam: usize,
    /// The values whose sharing is not exact, and why.
    inexact: HashMap<String, String>,
}

/// What the path so far has evaluated.
#[derive(Clone, Default)]
struct Forced {
    /// `where` name → the variable holding its value.
    vals: HashMap<String, String>,
    /// Evaluated on some of the paths that led here (in a branch that is now closed).
    maybe: HashSet<String>,
}

impl Share<'_> {
    /// A new evaluation context (a branch, a lambda body, a `let` body): what it forces is
    /// bound inside it. Also returns the names it may have evaluated.
    fn go(&mut self, e: Expr, forced: &Forced) -> (Expr, HashSet<String>) {
        let sp = e.span();
        let mut f = forced.clone();
        let mut binds = Vec::new();
        let r = self.lift(e, &mut f, &mut binds);
        let mut inside: HashSet<String> = f
            .vals
            .keys()
            .filter(|n| !forced.vals.contains_key(*n))
            .cloned()
            .collect();
        inside.extend(f.maybe.difference(&forced.maybe).cloned());
        (wrap(binds, r, sp), inside)
    }

    /// [`Self::go`] for a branch: what it may evaluate is "maybe" on the path after it.
    fn branch(&mut self, e: Expr, forced: &mut Forced) -> Expr {
        let base = forced.clone();
        let (r, inside) = self.go(e, &base);
        forced.maybe.extend(inside);
        r
    }

    /// Like [`Self::branch`], with `bound` (pattern or `let` binders) shadowing `where` values.
    fn branch_under(&mut self, bound: &[String], e: Expr, forced: &mut Forced) -> Expr {
        let hidden: Vec<String> = bound
            .iter()
            .filter(|n| self.names.remove(n.as_str()))
            .cloned()
            .collect();
        let mut f = forced.clone();
        for n in bound {
            f.vals.remove(n);
            f.maybe.remove(n);
        }
        let (r, inside) = self.go(e, &f);
        forced.maybe.extend(inside);
        self.names.extend(hidden);
        r
    }

    /// Operands evaluated left to right. When one of them binds a value, the operands before
    /// it are bound first, so they are still evaluated before it.
    fn seq(
        &mut self,
        es: Vec<Expr>,
        forced: &mut Forced,
        binds: &mut Vec<(String, Expr)>,
    ) -> Vec<Expr> {
        let mut out: Vec<Expr> = Vec::with_capacity(es.len());
        for e in es {
            let mut inner = Vec::new();
            let r = self.lift(e, forced, &mut inner);
            if !inner.is_empty() {
                for prev in &mut out {
                    if !atomic(prev, &self.computed) {
                        let sp = prev.span();
                        let v = fresh(self.ctr, "ev");
                        let old = std::mem::replace(prev, Expr::Var(v.clone(), sp));
                        binds.push((v, old));
                    }
                }
                binds.extend(inner);
            }
            out.push(r);
        }
        out
    }

    /// Rewrites `e` into values to bind first (`binds`, in order) and what remains to evaluate.
    fn lift(&mut self, e: Expr, forced: &mut Forced, binds: &mut Vec<(String, Expr)>) -> Expr {
        match e {
            Expr::Var(n, sp) => {
                if let Some(v) = forced.vals.get(&n) {
                    return Expr::Var(v.clone(), sp);
                }
                if !self.names.contains(&n) {
                    return Expr::Var(n, sp);
                }
                if self.lam > 0 {
                    self.inexact
                        .entry(n.clone())
                        .or_insert_with(|| "inside a lambda".to_string());
                    return Expr::Var(n, sp);
                }
                if !self.shared.contains(&n) {
                    return Expr::Var(n, sp);
                }
                if forced.maybe.contains(&n) {
                    self.inexact
                        .entry(n.clone())
                        .or_insert_with(|| "in a branch and again after it".to_string());
                }
                let v = fresh(self.ctr, &n);
                let at = self.defs.get(&n).copied().unwrap_or(sp);
                binds.push((v.clone(), Expr::Var(n.clone(), at)));
                forced.vals.insert(n, v.clone());
                Expr::Var(v, sp)
            }
            Expr::Int(..) | Expr::Float(..) | Expr::Str(..) | Expr::Con(..) => e,
            e @ Expr::App(..) => {
                let (head, args) = unspine(e);
                let spans: Vec<Span> = args.iter().map(|(_, s)| *s).collect();
                let mut all = vec![head];
                all.extend(args.into_iter().map(|(a, _)| a));
                let mut out = self.seq(all, forced, binds).into_iter();
                let head = out.next().unwrap_or(Expr::Int(0, (0, 0)));
                respine(head, out.zip(spans).collect())
            }
            Expr::BinOp(op, l, r, sp) => {
                let mut out = self.seq(vec![*l, *r], forced, binds).into_iter();
                match (out.next(), out.next()) {
                    (Some(l), Some(r)) => Expr::BinOp(op, Box::new(l), Box::new(r), sp),
                    _ => Expr::Int(0, sp),
                }
            }
            Expr::If(c, t, f, sp) => {
                let c = self.lift(*c, forced, binds);
                let base = forced.clone();
                let mut ft = base.clone();
                let t = self.branch(*t, &mut ft);
                let mut ff = base;
                let f = self.branch(*f, &mut ff);
                forced.maybe.extend(ft.maybe);
                forced.maybe.extend(ff.maybe);
                Expr::If(Box::new(c), Box::new(t), Box::new(f), sp)
            }
            Expr::Case(s, arms, sp) => {
                let s = self.lift(*s, forced, binds);
                let base = forced.clone();
                let mut after = HashSet::default();
                let arms = arms
                    .into_iter()
                    .map(|(p, b)| {
                        let mut bound = Vec::new();
                        pat_names(&p, &mut bound);
                        let mut fa = base.clone();
                        let b = self.branch_under(&bound, b, &mut fa);
                        after.extend(fa.maybe);
                        (p, b)
                    })
                    .collect();
                forced.maybe.extend(after);
                Expr::Case(Box::new(s), arms, sp)
            }
            Expr::Let(mut fs, body, sp) => {
                let bound: Vec<String> = fs.iter().map(|f| f.name.clone()).collect();
                if bound
                    .iter()
                    .any(|n| self.names.contains(n) || forced.vals.contains_key(n))
                {
                    // a `let` that rebinds a `where` name: left as it is
                    return Expr::Let(fs, body, sp);
                }
                // the first value is evaluated first, so what it forces is bound before the
                // `let`; the other values and the body are contexts of their own after it
                let mut first = true;
                for f in &mut fs {
                    let value = f.clauses.len() == 1 && f.clauses[0].pats.is_empty();
                    if !value {
                        // a local function: its body runs at each call, like a lambda's
                        self.lam += 1;
                        for c in &mut f.clauses {
                            let mut fx = forced.clone();
                            map_body(&mut c.body, |e| self.branch(e, &mut fx));
                        }
                        self.lam -= 1;
                        continue;
                    }
                    if first {
                        first = false;
                        let mut inner = Vec::new();
                        map_body(&mut f.clauses[0].body, |e| self.lift(e, forced, &mut inner));
                        binds.extend(inner);
                    } else {
                        map_body(&mut f.clauses[0].body, |e| self.branch(e, forced));
                    }
                }
                let body = self.branch(*body, forced);
                Expr::Let(fs, Box::new(body), sp)
            }
            Expr::Tuple(es, sp) => Expr::Tuple(self.seq(es, forced, binds), sp),
            Expr::RecordCon(c, fs, sp) => {
                let (names, es): (Vec<String>, Vec<Expr>) = fs.into_iter().unzip();
                let es = self.seq(es, forced, binds);
                Expr::RecordCon(c, names.into_iter().zip(es).collect(), sp)
            }
            Expr::RecordUpd(b, fs, sp) => {
                let (names, es): (Vec<String>, Vec<Expr>) = fs.into_iter().unzip();
                let mut all = vec![*b];
                all.extend(es);
                let mut out = self.seq(all, forced, binds).into_iter();
                let b = out.next().unwrap_or(Expr::Int(0, sp));
                Expr::RecordUpd(Box::new(b), names.into_iter().zip(out).collect(), sp)
            }
            Expr::Lam(ps, body, sp) => {
                let mut bound = Vec::new();
                ps.iter().for_each(|p| pat_names(p, &mut bound));
                self.lam += 1;
                let mut fl = forced.clone();
                let body = self.branch_under(&bound, *body, &mut fl);
                self.lam -= 1;
                Expr::Lam(ps, Box::new(body), sp)
            }
        }
    }
}

// ---------------------------------------------------------------- partial applications

/// See the module documentation.
fn bind_partial_args(module: &mut ast::Module, computed: &HashSet<String>, ctr: &mut usize) {
    let mut arity: HashMap<String, usize> = HashMap::default();
    for (b, n) in crate::infer::builtin_arities() {
        arity.insert(b, n);
    }
    for d in &module.datas {
        for c in &d.cons {
            arity.insert(c.name.clone(), c.fields.len());
        }
    }
    for f in &module.funcs {
        let n = f.clauses.first().map_or(0, |c| {
            // `add = \x -> \y -> …` takes its lambdas' parameters (`core::absorb_lambda_caf`)
            let mut n = c.pats.len();
            if let Body::Plain(body) = &c.body {
                let mut e = body;
                while let Expr::Lam(ps, b, _) = e {
                    n += ps.len();
                    e = b;
                }
            }
            n
        });
        arity.insert(f.name.clone(), n);
    }
    // the effect analysis runs only for a module with a partial application to rewrite
    let mut cx = Partial {
        arity: &arity,
        impure: None,
        computed: computed.clone(),
        ctr,
    };
    let mut any = false;
    for f in &module.funcs {
        cx.scan_func(f, &mut any);
    }
    if !any {
        return;
    }
    cx.impure = Some(
        crate::check::reasons_with(module, crate::pure::impure_primitive)
            .into_keys()
            .collect(),
    );
    for f in &mut module.funcs {
        cx.func(f);
    }
}

struct Partial<'a> {
    arity: &'a HashMap<String, usize>,
    /// The functions that reach an effect (`None` while scanning).
    impure: Option<HashSet<String>>,
    /// Names evaluated at each mention ([`atomic`]), with the enclosing clauses' `where` values.
    computed: HashSet<String>,
    ctr: &'a mut usize,
}

impl Partial<'_> {
    fn func(&mut self, f: &mut ast::Func) {
        for c in &mut f.clauses {
            let added: Vec<String> = where_values(c)
                .filter(|n| self.computed.insert(n.clone()))
                .collect();
            map_body(&mut c.body, |e| self.expr(e));
            for w in &mut c.wher {
                self.func(w);
            }
            for n in added {
                self.computed.remove(&n);
            }
        }
    }

    /// An argument to evaluate before the partial application is made: not a plain value, and
    /// it reaches an effect or mentions a name evaluated at each mention.
    fn to_bind(&self, a: &Expr) -> bool {
        if atomic(a, &self.computed) {
            return false;
        }
        let mut names = HashMap::default();
        count_vars(a, &mut names);
        self.effectful(a) || names.keys().any(|n| self.computed.contains(n))
    }

    /// Mentions a function or built-in that reaches an effect.
    fn effectful(&self, e: &Expr) -> bool {
        let mut names = HashMap::default();
        count_vars(e, &mut names);
        names.keys().any(|n| {
            crate::pure::impure_primitive(n) || self.impure.as_ref().is_some_and(|s| s.contains(n))
        })
    }

    /// The head's arity is more than the arguments given.
    fn partial(&self, head: &Expr, nargs: usize) -> bool {
        match head {
            Expr::Var(n, _) | Expr::Con(n, _) => self.arity.get(n).is_some_and(|k| nargs < *k),
            _ => false,
        }
    }

    /// Whether some partial application has an argument that is not a plain value.
    fn scan_func(&mut self, f: &ast::Func, any: &mut bool) {
        for c in &f.clauses {
            let added: Vec<String> = where_values(c)
                .filter(|n| self.computed.insert(n.clone()))
                .collect();
            match &c.body {
                Body::Plain(e) => self.scan(e, any),
                Body::Guarded(arms) => arms.iter().for_each(|(g, r)| {
                    self.scan(g, any);
                    self.scan(r, any);
                }),
            }
            c.wher.iter().for_each(|w| self.scan_func(w, any));
            for n in added {
                self.computed.remove(&n);
            }
        }
    }

    fn scan(&mut self, e: &Expr, any: &mut bool) {
        if *any {
            return;
        }
        match e {
            Expr::App(..) => {
                let (head, args) = crate::core::spine(e);
                if self.partial(head, args.len()) && args.iter().any(|a| !atomic(a, &self.computed))
                {
                    *any = true;
                    return;
                }
                self.scan(head, any);
                args.iter().for_each(|a| self.scan(a, any));
            }
            Expr::BinOp(_, a, b, _) => {
                self.scan(a, any);
                self.scan(b, any);
            }
            Expr::If(c, t, f, _) => {
                self.scan(c, any);
                self.scan(t, any);
                self.scan(f, any);
            }
            Expr::Let(fs, b, _) => {
                fs.iter().for_each(|f| self.scan_func(f, any));
                self.scan(b, any);
            }
            Expr::Case(s, arms, _) => {
                self.scan(s, any);
                arms.iter().for_each(|(_, b)| self.scan(b, any));
            }
            Expr::Tuple(es, _) => es.iter().for_each(|x| self.scan(x, any)),
            Expr::RecordCon(_, fs, _) => fs.iter().for_each(|(_, x)| self.scan(x, any)),
            Expr::RecordUpd(b, fs, _) => {
                self.scan(b, any);
                fs.iter().for_each(|(_, x)| self.scan(x, any));
            }
            Expr::Lam(_, b, _) => self.scan(b, any),
            Expr::Var(..) | Expr::Con(..) | Expr::Int(..) | Expr::Float(..) | Expr::Str(..) => {}
        }
    }

    fn expr(&mut self, e: Expr) -> Expr {
        match e {
            e @ Expr::App(..) => {
                let (head, args) = unspine(e);
                let head = match head {
                    h @ (Expr::Var(..) | Expr::Con(..)) => h,
                    h => self.expr(h),
                };
                let args: Vec<(Expr, Span)> =
                    args.into_iter().map(|(a, sp)| (self.expr(a), sp)).collect();
                if !self.partial(&head, args.len()) || !args.iter().any(|(a, _)| self.to_bind(a)) {
                    return respine(head, args);
                }
                let sp = args.last().map_or(head.span(), |(_, s)| *s);
                let mut binds = Vec::new();
                let args = args
                    .into_iter()
                    .map(|(a, asp)| {
                        if atomic(&a, &self.computed) {
                            (a, asp)
                        } else {
                            let v = fresh(self.ctr, "ev");
                            let vsp = a.span();
                            binds.push((v.clone(), a));
                            (Expr::Var(v, vsp), asp)
                        }
                    })
                    .collect();
                wrap(binds, respine(head, args), sp)
            }
            Expr::BinOp(op, l, r, sp) => {
                Expr::BinOp(op, Box::new(self.expr(*l)), Box::new(self.expr(*r)), sp)
            }
            Expr::If(c, t, f, sp) => Expr::If(
                Box::new(self.expr(*c)),
                Box::new(self.expr(*t)),
                Box::new(self.expr(*f)),
                sp,
            ),
            Expr::Let(mut fs, b, sp) => {
                for f in &mut fs {
                    self.func(f);
                }
                Expr::Let(fs, Box::new(self.expr(*b)), sp)
            }
            Expr::Case(s, arms, sp) => Expr::Case(
                Box::new(self.expr(*s)),
                arms.into_iter().map(|(p, b)| (p, self.expr(b))).collect(),
                sp,
            ),
            Expr::Tuple(es, sp) => Expr::Tuple(es.into_iter().map(|x| self.expr(x)).collect(), sp),
            Expr::RecordCon(c, fs, sp) => Expr::RecordCon(
                c,
                fs.into_iter().map(|(n, x)| (n, self.expr(x))).collect(),
                sp,
            ),
            Expr::RecordUpd(b, fs, sp) => Expr::RecordUpd(
                Box::new(self.expr(*b)),
                fs.into_iter().map(|(n, x)| (n, self.expr(x))).collect(),
                sp,
            ),
            Expr::Lam(ps, b, sp) => Expr::Lam(ps, Box::new(self.expr(*b)), sp),
            e => e,
        }
    }
}
