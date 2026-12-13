//! Local functions in `let` (`let go k = … in go 3`) become `where`-locals of the enclosing
//! clause, so the native backends compile them like any `where` function (Core lowers only a
//! `let` that binds a value).
//!
//! A `let` function may use variables bound anywhere around it — a `case` binder, a lambda
//! parameter, an earlier `let` — which a `where`-local cannot see. So each one is lifted with
//! those variables as explicit leading parameters (its captures), and every use of it becomes
//! the lifted function applied to them: `go k` → `f$go$let0 h k`. The functions of one `let`
//! share one capture list (the union), so one can call another and pass the captures on.
//!
//! The rewrite runs before type inference and the checks, for every backend: the interpreter
//! runs the same lifted program. A group is left as it was (still interpreter-only) when it
//! cannot be lifted faithfully: a capture name rebound where the function is used, or by the
//! function's own parameters; a `where` inside the local function; or a use as a value or with
//! too few arguments (native code cannot partially apply a `where`-local yet).

use crate::ast::{self, Body, Expr, Func, Pat, Span};
use crate::fxhash::HashMap;
use std::collections::BTreeSet;
/// A local function (a `where` or `let` function) used as a value — handed to a higher-order
/// function (`map mark ys`) or partially applied to variables or literals (`map (add 1) ys`) —
/// becomes a lambda calling it (`map (\eta$0 -> mark eta$0) ys`). The same function in a pure
/// language, and every use of the local is then a complete call: `let` lifting and nested-`where`
/// lifting handle only those, and ownership treats a lambda that only reads its parameter as
/// lending (`lambda_only_reads`), where a local passed by name made the caller own the list (a
/// false AX0004). A name rebound around the use (a parameter, a `case` or lambda binder, a `let`
/// value) is left alone. The lambda's nodes get spans of their own, counted down from the top of
/// the function's span band (inference keys facts by span). A record field's getter passed by
/// name (`map nm ps`) is expanded the same way.
pub fn eta_expand_local_fns(module: &mut ast::Module) {
    type Locals = HashMap<String, usize>;
    struct Eta {
        base: usize,
        ctr: usize,
    }
    impl Eta {
        fn span(&mut self) -> Span {
            self.ctr += 1;
            let s = self.base + crate::diag::CLONE_SPAN_STRIDE - 2 * self.ctr;
            (s, s + 1)
        }
        fn arity(w: &Func) -> Option<usize> {
            let n = w.clauses.first()?.pats.len();
            (n > 0).then_some(n)
        }
        fn shadow(l: &mut Locals, pats: &[Pat]) {
            let mut vs = BTreeSet::new();
            pats.iter().for_each(|p| ast::pat_vars(p, &mut vs));
            for v in vs {
                l.remove(&v);
            }
        }
        fn clause(&mut self, c: &mut ast::Clause, outer: &Locals) {
            let mut l = outer.clone();
            Self::shadow(&mut l, &c.pats);
            for w in &c.wher {
                match Self::arity(w) {
                    Some(n) => l.insert(w.name.clone(), n),
                    None => l.remove(&w.name),
                };
            }
            match &mut c.body {
                Body::Plain(e) => self.expr(e, &l),
                Body::Guarded(arms) => {
                    for (g, r) in arms {
                        self.expr(g, &l);
                        self.expr(r, &l);
                    }
                }
            }
            for w in &mut c.wher {
                for wc in &mut w.clauses {
                    self.clause(wc, &l);
                }
            }
        }
        /// `head args…` with `k - args.len()` more parameters, as a lambda
        fn wrap(&mut self, call: Expr, more: usize) -> Expr {
            let mut names = Vec::with_capacity(more);
            for _ in 0..more {
                self.ctr += 1;
                names.push(format!("eta${}", self.ctr));
            }
            let pats = names
                .iter()
                .map(|n| Pat::Var(n.clone(), self.span()))
                .collect();
            let mut body = call;
            for n in &names {
                let v = Expr::Var(n.clone(), self.span());
                body = Expr::App(Box::new(body), Box::new(v), self.span());
            }
            Expr::Lam(pats, Box::new(body), self.span())
        }
        fn expr(&mut self, e: &mut Expr, l: &Locals) {
            match e {
                Expr::Var(n, _) => {
                    if let Some(&k) = l.get(n.as_str()) {
                        let call = e.clone();
                        *e = self.wrap(call, k);
                    }
                }
                Expr::App(..) => {
                    // the spine's head stays a call; a local applied to fewer arguments than
                    // it takes, all variables or literals (nothing evaluated twice), is wrapped
                    let mut args: Vec<&mut Expr> = Vec::new();
                    let mut cur: &mut Expr = e;
                    let head_local;
                    loop {
                        match cur {
                            Expr::App(f, a, _) => {
                                args.push(a);
                                cur = f;
                            }
                            Expr::Var(n, _) => {
                                head_local = l.get(n.as_str()).copied();
                                break;
                            }
                            other => {
                                head_local = None;
                                self.expr(other, l);
                                break;
                            }
                        }
                    }
                    let n_args = args.len();
                    let atomic = args.iter().all(|a| {
                        matches!(
                            a,
                            Expr::Var(..)
                                | Expr::Int(..)
                                | Expr::Float(..)
                                | Expr::Str(..)
                                | Expr::Con(..)
                        )
                    });
                    for a in args {
                        self.expr(a, l);
                    }
                    if let Some(k) = head_local {
                        if k > n_args && atomic {
                            let call = e.clone();
                            *e = self.wrap(call, k - n_args);
                        }
                    }
                }
                Expr::Int(..) | Expr::Float(..) | Expr::Str(..) | Expr::Con(..) => {}
                Expr::BinOp(_, a, b, _) => {
                    self.expr(a, l);
                    self.expr(b, l);
                }
                Expr::If(c, t, f, _) => {
                    self.expr(c, l);
                    self.expr(t, l);
                    self.expr(f, l);
                }
                Expr::Tuple(xs, _) => xs.iter_mut().for_each(|x| self.expr(x, l)),
                Expr::RecordCon(_, fs, _) => fs.iter_mut().for_each(|(_, x)| self.expr(x, l)),
                Expr::RecordUpd(b, fs, _) => {
                    self.expr(b, l);
                    fs.iter_mut().for_each(|(_, x)| self.expr(x, l));
                }
                Expr::Lam(ps, b, _) => {
                    let mut l2 = l.clone();
                    Self::shadow(&mut l2, ps);
                    self.expr(b, &l2);
                }
                Expr::Case(scr, arms, _) => {
                    self.expr(scr, l);
                    for (p, b) in arms {
                        let mut l2 = l.clone();
                        Self::shadow(&mut l2, std::slice::from_ref(p));
                        self.expr(b, &l2);
                    }
                }
                Expr::Let(fs, b, _) => {
                    let mut l2 = l.clone();
                    for f in fs.iter() {
                        match Self::arity(f) {
                            Some(n) => l2.insert(f.name.clone(), n),
                            None => l2.remove(&f.name),
                        };
                    }
                    for f in fs.iter_mut() {
                        for c in &mut f.clauses {
                            self.clause(c, &l2);
                        }
                    }
                    self.expr(b, &l2);
                }
            }
        }
    }
    // A record field's getter used as a value (`map nm ps`) is a function of one argument too:
    // it becomes `\r -> nm r` (a getter is no top-level function in native code, so passed by
    // name it was an unbound variable there)
    let fn_names: BTreeSet<&str> = module.funcs.iter().map(|f| f.name.as_str()).collect();
    let getters: Locals = module
        .datas
        .iter()
        .flat_map(|d| &d.cons)
        .flat_map(|c| &c.fields)
        .filter(|fl| !fl.name.is_empty() && !fn_names.contains(fl.name.as_str()))
        .map(|fl| (fl.name.clone(), 1))
        .collect();
    // one counter per span band, across its functions: every generated span is distinct
    let mut ctrs: HashMap<usize, usize> = HashMap::default();
    for f in &mut module.funcs {
        let base = (f.span.0 / crate::diag::CLONE_SPAN_STRIDE) * crate::diag::CLONE_SPAN_STRIDE;
        let ctr = ctrs.entry(base).or_default();
        let mut eta = Eta { base, ctr: *ctr };
        // a top-level function's own name is no local: only the getters are in the outer scope
        for c in &mut f.clauses {
            eta.clause(c, &getters);
        }
        *ctr = eta.ctr;
    }
}

/// A `where` inside a local function (`g y = h y + 1 where h z = z * 10`, `g` itself a `where`
/// function) becomes a `let` around that clause's body when it binds only functions, so
/// [`lift_let_functions`] lifts them next to `g` with the variables they use as parameters —
/// the lowering compiles one level of `where`. The same thing: local functions are recursive and
/// run when called, under `where` or `let` alike. A clause with guards (the `where` covers them
/// all) or a nested `where` that binds a value (evaluated at its first use; a `let` would
/// evaluate it at once) is left as it was: native code refuses it (`NotNative::NestedWhere`).
pub fn nested_wheres_to_lets(module: &mut ast::Module) {
    fn local(f: &mut Func) {
        for c in &mut f.clauses {
            for w in &mut c.wher {
                local(w);
            }
            let all_fns = c
                .wher
                .iter()
                .all(|w| w.clauses.iter().all(|wc| !wc.pats.is_empty()));
            if c.wher.is_empty() || !all_fns {
                continue;
            }
            if let Body::Plain(e) = &mut c.body {
                let sp = e.span();
                let body = std::mem::replace(e, Expr::Int(0, sp));
                *e = Expr::Let(std::mem::take(&mut c.wher), Box::new(body), sp);
            }
        }
    }
    for f in &mut module.funcs {
        for c in &mut f.clauses {
            for w in &mut c.wher {
                local(w);
            }
        }
    }
}

/// Lifts the `let` functions of every top-level function into its clauses' `where` lists.
pub fn lift_let_functions(module: &mut ast::Module) {
    for f in &mut module.funcs {
        let mut ctr = 0usize;
        let fname = f.name.clone();
        for clause in &mut f.clauses {
            let mut lifted = Vec::new();
            let mut scope = BTreeSet::new();
            clause
                .pats
                .iter()
                .for_each(|p| ast::pat_vars(p, &mut scope));
            let mut cx = Cx {
                fname: &fname,
                ctr: &mut ctr,
                lifted: &mut lifted,
            };
            lift_body(&mut clause.body, &mut scope, &mut cx);
            // a `let` inside a `where`-local: its scope is the clause's params and its own
            for w in &mut clause.wher {
                for wc in &mut w.clauses {
                    let mut ws = scope.clone();
                    wc.pats.iter().for_each(|p| ast::pat_vars(p, &mut ws));
                    lift_body(&mut wc.body, &mut ws, &mut cx);
                }
            }
            clause.wher.extend(lifted);
        }
    }
}

struct Cx<'a> {
    fname: &'a str,
    ctr: &'a mut usize,
    lifted: &'a mut Vec<Func>,
}

fn lift_body(b: &mut Body, scope: &mut BTreeSet<String>, cx: &mut Cx) {
    match b {
        Body::Plain(e) => lift_expr(e, scope, cx),
        Body::Guarded(arms) => {
            for (g, r) in arms {
                lift_expr(g, scope, cx);
                lift_expr(r, scope, cx);
            }
        }
    }
}

/// `scope`: the LOCAL names bound around `e` (parameters, `case`/lambda binders, `let`s) — the
/// ones a lifted function must take as captures. Module functions and `where`-locals are not in
/// it: a lifted function, itself a `where`-local of the same clause, sees them directly.
/// Adds the variables `pats` bind to `scope`, returning those it did not hold (for [`unscope`]).
/// The scope grows and shrinks in place: copying it at every `let`, `case` arm and lambda made a
/// long `do` block quadratic in time and memory.
fn scope_pats(scope: &mut BTreeSet<String>, pats: &[Pat]) -> Vec<String> {
    let mut names = BTreeSet::new();
    pats.iter().for_each(|p| ast::pat_vars(p, &mut names));
    names
        .into_iter()
        .filter(|n| scope.insert(n.clone()))
        .collect()
}

fn unscope(scope: &mut BTreeSet<String>, added: Vec<String>) {
    for n in added {
        scope.remove(&n);
    }
}

fn lift_expr(e: &mut Expr, scope: &mut BTreeSet<String>, cx: &mut Cx) {
    match e {
        Expr::Int(..) | Expr::Float(..) | Expr::Str(..) | Expr::Var(..) | Expr::Con(..) => {}
        Expr::App(a, b, _) | Expr::BinOp(_, a, b, _) => {
            lift_expr(a, scope, cx);
            lift_expr(b, scope, cx);
        }
        Expr::If(c, t, el, _) => {
            lift_expr(c, scope, cx);
            lift_expr(t, scope, cx);
            lift_expr(el, scope, cx);
        }
        Expr::Tuple(es, _) => es.iter_mut().for_each(|x| lift_expr(x, scope, cx)),
        Expr::RecordCon(_, fs, _) => fs.iter_mut().for_each(|(_, x)| lift_expr(x, scope, cx)),
        Expr::RecordUpd(b, fs, _) => {
            lift_expr(b, scope, cx);
            fs.iter_mut().for_each(|(_, x)| lift_expr(x, scope, cx));
        }
        // a lambda's parameters are captures of a `let` function inside it
        Expr::Lam(ps, body, _) => {
            let added = scope_pats(scope, ps);
            lift_expr(body, scope, cx);
            unscope(scope, added);
        }
        Expr::Case(scrut, arms, _) => {
            lift_expr(scrut, scope, cx);
            for (p, body) in arms {
                let added = scope_pats(scope, std::slice::from_ref(p));
                lift_expr(body, scope, cx);
                unscope(scope, added);
            }
        }
        Expr::Let(binds, body, _) => {
            // the binds of one `let` see each other (and themselves)
            let added: Vec<String> = binds
                .iter()
                .filter(|b| scope.insert(b.name.clone()))
                .map(|b| b.name.clone())
                .collect();
            // inner `let`s first: a nested local function is lifted with its own captures,
            // which then are ordinary variables of this one
            for b in binds.iter_mut() {
                for c in &mut b.clauses {
                    let inner = scope_pats(scope, &c.pats);
                    lift_body(&mut c.body, scope, cx);
                    unscope(scope, inner);
                }
            }
            lift_expr(body, scope, cx);
            lift_group(e, scope, cx);
            unscope(scope, added);
        }
    }
}

/// A `let` bind that is a function: it takes parameters, or has several clauses or guards.
fn is_function_bind(b: &Func) -> bool {
    !matches!(b.clauses.as_slice(), [c] if c.pats.is_empty() && matches!(c.body, Body::Plain(_)))
}

/// Lifts the function binds of the `let` at `e` (whose binds' names are in `inner`), if it can
/// do so faithfully; otherwise leaves the `let` as it is.
fn lift_group(e: &mut Expr, inner: &BTreeSet<String>, cx: &mut Cx) {
    let Expr::Let(binds, body, _) = e else { return };
    let group: Vec<String> = binds
        .iter()
        .filter(|b| is_function_bind(b))
        .map(|b| b.name.clone())
        .collect();
    if group.is_empty()
        || binds
            .iter()
            .filter(|b| is_function_bind(b))
            .any(|b| b.clauses.iter().any(|c| !c.wher.is_empty()))
    {
        return;
    }
    let group_set: BTreeSet<String> = group.iter().cloned().collect();
    // the captures: the local variables the group's functions use, other than its own names
    let mut caps: BTreeSet<String> = BTreeSet::new();
    for b in binds.iter().filter(|b| group_set.contains(&b.name)) {
        for c in &b.clauses {
            let mut bound = BTreeSet::new();
            c.pats.iter().for_each(|p| ast::pat_vars(p, &mut bound));
            let mut fv = BTreeSet::new();
            body_free_vars(&c.body, &bound, &mut fv);
            caps.extend(
                fv.into_iter()
                    .filter(|n| inner.contains(n) && !group_set.contains(n)),
            );
        }
    }
    let caps: Vec<String> = caps.into_iter().collect();
    // a function's own parameter named like a capture would hide it from the calls it makes
    for b in binds.iter().filter(|b| group_set.contains(&b.name)) {
        for c in &b.clauses {
            let mut own = BTreeSet::new();
            c.pats.iter().for_each(|p| ast::pat_vars(p, &mut own));
            if caps.iter().any(|k| own.contains(k)) {
                return;
            }
        }
    }
    let names: HashMap<String, String> = group
        .iter()
        .map(|g| {
            let n = format!("{}${g}$let{}", cx.fname, *cx.ctr);
            *cx.ctr += 1;
            (g.clone(), n)
        })
        .collect();
    // a local function used as a value (`map addN xs`) or given fewer arguments than it takes
    // would become a partial application of a `where`-local, which native code cannot make yet
    let arity: HashMap<String, usize> = binds
        .iter()
        .filter(|b| group_set.contains(&b.name))
        .map(|b| {
            (
                b.name.clone(),
                b.clauses.first().map_or(0, |c| c.pats.len()),
            )
        })
        .collect();
    let all_saturated = saturated(body, &arity)
        && binds.iter().all(|b| {
            b.clauses.iter().all(|c| {
                let mut own = BTreeSet::new();
                c.pats.iter().for_each(|p| ast::pat_vars(p, &mut own));
                body_saturated(&c.body, &without(&arity, &own))
            })
        });
    if !all_saturated {
        return;
    }
    // rewrite every use, on copies: a capture rebound at a use leaves everything untouched
    let mut new_body = (**body).clone();
    let mut new_binds = binds.clone();
    let mut ok = subst(&mut new_body, &names, &caps);
    for b in &mut new_binds {
        for c in &mut b.clauses {
            // a bind's own parameters shadow a group name they rebind
            let mut own = BTreeSet::new();
            c.pats.iter().for_each(|p| ast::pat_vars(p, &mut own));
            let live: HashMap<String, String> = names
                .iter()
                .filter(|(g, _)| !own.contains(*g))
                .map(|(g, n)| (g.clone(), n.clone()))
                .collect();
            ok &= subst_body(&mut c.body, &live, &caps);
        }
    }
    if !ok {
        return;
    }
    let mut kept = Vec::new();
    for b in new_binds {
        let Some(new_name) = names.get(&b.name) else {
            kept.push(b);
            continue;
        };
        let clauses = b
            .clauses
            .into_iter()
            .map(|c| {
                let mut pats: Vec<Pat> = caps.iter().map(|k| Pat::Var(k.clone(), c.span)).collect();
                pats.extend(c.pats);
                ast::Clause {
                    pats,
                    body: c.body,
                    wher: Vec::new(),
                    span: c.span,
                }
            })
            .collect();
        cx.lifted.push(Func {
            name: new_name.clone(),
            sig: None,
            clauses,
            span: b.span,
            constraints: Vec::new(),
        });
    }
    *e = if kept.is_empty() {
        new_body
    } else {
        let sp = e.span();
        Expr::Let(kept, Box::new(new_body), sp)
    };
}

/// The lifted function applied to its captures, at the span of the use it replaces.
fn applied(new_name: &str, caps: &[String], sp: Span) -> Expr {
    caps.iter()
        .fold(Expr::Var(new_name.to_string(), sp), |acc, k| {
            Expr::App(Box::new(acc), Box::new(Expr::Var(k.clone(), sp)), sp)
        })
}

/// Replaces each free use of a group name (`names`) in `e` by its lifted function applied to
/// `caps`. `false` when a capture is rebound around such a use (the captured variable would
/// not be the one the function saw): the caller then keeps the `let` as it was.
fn subst(e: &mut Expr, names: &HashMap<String, String>, caps: &[String]) -> bool {
    if names.is_empty() {
        return true;
    }
    match e {
        Expr::Var(n, sp) => {
            if let Some(new) = names.get(n.as_str()) {
                *e = applied(new, caps, *sp);
            }
            true
        }
        Expr::Int(..) | Expr::Float(..) | Expr::Str(..) | Expr::Con(..) => true,
        Expr::App(a, b, _) | Expr::BinOp(_, a, b, _) => {
            subst(a, names, caps) & subst(b, names, caps)
        }
        Expr::If(c, t, el, _) => {
            subst(c, names, caps) & subst(t, names, caps) & subst(el, names, caps)
        }
        Expr::Tuple(es, _) => es.iter_mut().fold(true, |ok, x| subst(x, names, caps) & ok),
        Expr::RecordCon(_, fs, _) => fs
            .iter_mut()
            .fold(true, |ok, (_, x)| subst(x, names, caps) & ok),
        Expr::RecordUpd(b, fs, _) => {
            let ok = subst(b, names, caps);
            fs.iter_mut()
                .fold(ok, |ok, (_, x)| subst(x, names, caps) & ok)
        }
        Expr::Lam(ps, body, _) => {
            let mut bound = BTreeSet::new();
            ps.iter().for_each(|p| ast::pat_vars(p, &mut bound));
            under_binders(body, &bound, names, caps)
        }
        Expr::Case(scrut, arms, _) => {
            let mut ok = subst(scrut, names, caps);
            for (p, body) in arms {
                let mut bound = BTreeSet::new();
                ast::pat_vars(p, &mut bound);
                ok &= under_binders(body, &bound, names, caps);
            }
            ok
        }
        Expr::Let(binds, body, _) => {
            let bound: BTreeSet<String> = binds.iter().map(|b| b.name.clone()).collect();
            let inner = narrowed(names, &bound);
            let rebinds_cap = caps.iter().any(|k| bound.contains(k));
            let mentions = uses_any(body, &inner)
                || binds
                    .iter()
                    .any(|b| b.clauses.iter().any(|c| body_uses_any(&c.body, &inner)));
            if rebinds_cap && mentions {
                return false;
            }
            let mut ok = true;
            for b in binds.iter_mut() {
                for c in &mut b.clauses {
                    let mut own = BTreeSet::new();
                    c.pats.iter().for_each(|p| ast::pat_vars(p, &mut own));
                    if caps.iter().any(|k| own.contains(k)) && body_uses_any(&c.body, &inner) {
                        return false;
                    }
                    ok &= subst_body(&mut c.body, &narrowed(&inner, &own), caps);
                }
            }
            ok & subst(body, &inner, caps)
        }
    }
}

/// [`subst`] under binders `bound`: they hide the group names they rebind, and rebinding a
/// capture around a use of the group is a conflict.
fn under_binders(
    body: &mut Expr,
    bound: &BTreeSet<String>,
    names: &HashMap<String, String>,
    caps: &[String],
) -> bool {
    let inner = narrowed(names, bound);
    if caps.iter().any(|k| bound.contains(k)) && uses_any(body, &inner) {
        return false;
    }
    subst(body, &inner, caps)
}

fn subst_body(b: &mut Body, names: &HashMap<String, String>, caps: &[String]) -> bool {
    match b {
        Body::Plain(e) => subst(e, names, caps),
        Body::Guarded(arms) => arms.iter_mut().fold(true, |ok, (g, r)| {
            subst(g, names, caps) & subst(r, names, caps) & ok
        }),
    }
}

/// `names` without the ones `bound` rebinds.
fn narrowed(names: &HashMap<String, String>, bound: &BTreeSet<String>) -> HashMap<String, String> {
    names
        .iter()
        .filter(|(g, _)| !bound.contains(*g))
        .map(|(g, n)| (g.clone(), n.clone()))
        .collect()
}

/// `true` if `e` mentions any of `names` (conservatively: shadowing not considered).
fn uses_any(e: &Expr, names: &HashMap<String, String>) -> bool {
    if names.is_empty() {
        return false;
    }
    let mut fv = BTreeSet::new();
    free_vars(e, &BTreeSet::new(), &mut fv);
    fv.iter().any(|n| names.contains_key(n))
}

fn body_uses_any(b: &Body, names: &HashMap<String, String>) -> bool {
    match b {
        Body::Plain(e) => uses_any(e, names),
        Body::Guarded(arms) => arms
            .iter()
            .any(|(g, r)| uses_any(g, names) || uses_any(r, names)),
    }
}

fn body_free_vars(b: &Body, bound: &BTreeSet<String>, out: &mut BTreeSet<String>) {
    match b {
        Body::Plain(e) => free_vars(e, bound, out),
        Body::Guarded(arms) => {
            for (g, r) in arms {
                free_vars(g, bound, out);
                free_vars(r, bound, out);
            }
        }
    }
}

/// The variables `e` uses that are not bound inside it (nor in `bound`).
fn free_vars(e: &Expr, bound: &BTreeSet<String>, out: &mut BTreeSet<String>) {
    match e {
        Expr::Var(n, _) => {
            if !bound.contains(n) {
                out.insert(n.clone());
            }
        }
        Expr::Int(..) | Expr::Float(..) | Expr::Str(..) | Expr::Con(..) => {}
        Expr::App(a, b, _) | Expr::BinOp(_, a, b, _) => {
            free_vars(a, bound, out);
            free_vars(b, bound, out);
        }
        Expr::If(c, t, el, _) => {
            free_vars(c, bound, out);
            free_vars(t, bound, out);
            free_vars(el, bound, out);
        }
        Expr::Tuple(es, _) => es.iter().for_each(|x| free_vars(x, bound, out)),
        Expr::RecordCon(_, fs, _) => fs.iter().for_each(|(_, x)| free_vars(x, bound, out)),
        Expr::RecordUpd(b, fs, _) => {
            free_vars(b, bound, out);
            fs.iter().for_each(|(_, x)| free_vars(x, bound, out));
        }
        Expr::Lam(ps, body, _) => {
            let mut b2 = bound.clone();
            ps.iter().for_each(|p| ast::pat_vars(p, &mut b2));
            free_vars(body, &b2, out);
        }
        Expr::Case(scrut, arms, _) => {
            free_vars(scrut, bound, out);
            for (p, body) in arms {
                let mut b2 = bound.clone();
                ast::pat_vars(p, &mut b2);
                free_vars(body, &b2, out);
            }
        }
        Expr::Let(binds, body, _) => {
            let mut b2 = bound.clone();
            b2.extend(binds.iter().map(|b| b.name.clone()));
            for b in binds {
                for c in &b.clauses {
                    let mut b3 = b2.clone();
                    c.pats.iter().for_each(|p| ast::pat_vars(p, &mut b3));
                    body_free_vars(&c.body, &b3, out);
                }
            }
            free_vars(body, &b2, out);
        }
    }
}

/// `ar` without the names `bound` rebinds.
fn without(ar: &HashMap<String, usize>, bound: &BTreeSet<String>) -> HashMap<String, usize> {
    ar.iter()
        .filter(|(g, _)| !bound.contains(*g))
        .map(|(g, n)| (g.clone(), *n))
        .collect()
}

/// `true` if every use in `e` of a function in `ar` (name → arity) is a call with at least
/// that many arguments.
fn saturated(e: &Expr, ar: &HashMap<String, usize>) -> bool {
    if ar.is_empty() {
        return true;
    }
    match e {
        Expr::Var(n, _) => ar.get(n).is_none_or(|&k| k == 0),
        Expr::Int(..) | Expr::Float(..) | Expr::Str(..) | Expr::Con(..) => true,
        Expr::App(..) => {
            let mut args = Vec::new();
            let mut head = e;
            while let Expr::App(f, a, _) = head {
                args.push(a.as_ref());
                head = f;
            }
            let head_ok = match head {
                Expr::Var(n, _) => ar.get(n).is_none_or(|&k| args.len() >= k),
                other => saturated(other, ar),
            };
            head_ok && args.iter().all(|a| saturated(a, ar))
        }
        Expr::BinOp(_, a, b, _) => saturated(a, ar) && saturated(b, ar),
        Expr::If(c, t, el, _) => saturated(c, ar) && saturated(t, ar) && saturated(el, ar),
        Expr::Tuple(es, _) => es.iter().all(|x| saturated(x, ar)),
        Expr::RecordCon(_, fs, _) => fs.iter().all(|(_, x)| saturated(x, ar)),
        Expr::RecordUpd(b, fs, _) => saturated(b, ar) && fs.iter().all(|(_, x)| saturated(x, ar)),
        Expr::Lam(ps, body, _) => {
            let mut bound = BTreeSet::new();
            ps.iter().for_each(|p| ast::pat_vars(p, &mut bound));
            saturated(body, &without(ar, &bound))
        }
        Expr::Case(scrut, arms, _) => {
            saturated(scrut, ar)
                && arms.iter().all(|(p, body)| {
                    let mut bound = BTreeSet::new();
                    ast::pat_vars(p, &mut bound);
                    saturated(body, &without(ar, &bound))
                })
        }
        Expr::Let(binds, body, _) => {
            let bound: BTreeSet<String> = binds.iter().map(|b| b.name.clone()).collect();
            let inner = without(ar, &bound);
            saturated(body, &inner)
                && binds.iter().all(|b| {
                    b.clauses.iter().all(|c| {
                        let mut own = BTreeSet::new();
                        c.pats.iter().for_each(|p| ast::pat_vars(p, &mut own));
                        body_saturated(&c.body, &without(&inner, &own))
                    })
                })
        }
    }
}

fn body_saturated(b: &Body, ar: &HashMap<String, usize>) -> bool {
    match b {
        Body::Plain(e) => saturated(e, ar),
        Body::Guarded(arms) => arms
            .iter()
            .all(|(g, r)| saturated(g, ar) && saturated(r, ar)),
    }
}

/// Renames every binder that shadows a parameter a `where`-local captures, inside the clause's
/// body and its `where`s: `bump y = y + k` captures `k`, and a native call to it passes the
/// variable named `k` at the call site, which a `case` binder or lambda parameter `k` there
/// would otherwise be. Only names change (spans stay), so every backend runs the same program.
pub fn rename_capture_shadows(module: &mut ast::Module) {
    let mut ctr = 0usize;
    for f in &mut module.funcs {
        for clause in &mut f.clauses {
            if clause.wher.is_empty() {
                continue;
            }
            let mut params = BTreeSet::new();
            clause
                .pats
                .iter()
                .for_each(|p| ast::pat_vars(p, &mut params));
            let mut captured = BTreeSet::new();
            for w in &clause.wher {
                let mut fv = BTreeSet::new();
                for c in &w.clauses {
                    let mut own = BTreeSet::new();
                    c.pats.iter().for_each(|p| ast::pat_vars(p, &mut own));
                    body_free_vars(&c.body, &own, &mut fv);
                }
                captured.extend(fv.into_iter().filter(|n| params.contains(n)));
            }
            if captured.is_empty() {
                continue;
            }
            let ren = HashMap::default();
            let mut cx = Shadow {
                captured: &captured,
                ctr: &mut ctr,
            };
            rename_body(&mut clause.body, &ren, &mut cx);
            for w in &mut clause.wher {
                for c in &mut w.clauses {
                    let r = cx.bind_pats(&mut c.pats, &ren);
                    rename_body(&mut c.body, &r, &mut cx);
                }
            }
        }
    }
}

/// Renames the local binders (parameters, `let`, lambda and `case` binders) of a function that
/// also calls the top-level function of the same name: in `f x = (\\say -> say + 9) x + say x`
/// the lowering would take the second `say` for the lambda's (an indirect call of a variable
/// that is not bound there). A function that does not mix the two is left alone, so ordinary
/// programs do not change. Only names change (spans stay).
pub fn rename_global_shadows(module: &mut ast::Module) {
    let globals: BTreeSet<String> = module
        .funcs
        .iter()
        .map(|f| f.name.clone())
        .chain(module.foreigns.iter().map(|f| f.name.clone()))
        .collect();
    let mut ctr = 0usize;
    for f in &mut module.funcs {
        let mut bound = BTreeSet::new();
        crate::check::binder_names(f, &mut bound);
        let mut used = Vec::new();
        crate::check::func_global_refs(f, &mut used);
        let captured: BTreeSet<String> = used
            .into_iter()
            .map(|(n, _)| n)
            .filter(|n| globals.contains(n) && bound.contains(n))
            .collect();
        if captured.is_empty() {
            continue;
        }
        let mut cx = Shadow {
            captured: &captured,
            ctr: &mut ctr,
        };
        let top = HashMap::default();
        for clause in &mut f.clauses {
            let r = cx.bind_pats(&mut clause.pats, &top);
            rename_body(&mut clause.body, &r, &mut cx);
            for w in &mut clause.wher {
                for c in &mut w.clauses {
                    let inner = cx.bind_pats(&mut c.pats, &r);
                    rename_body(&mut c.body, &inner, &mut cx);
                }
            }
        }
    }
}

/// Renames the free references to the top-level names `map` gives in `funcs` (a reference a local
/// binder shadows stays): an imported module's own calls follow its definitions when the import
/// renames them (a qualified import's prefix, or a name the importing file defines too).
pub fn rename_globals(funcs: &mut [ast::Func], map: &HashMap<String, String>) {
    if map.is_empty() {
        return;
    }
    let captured = BTreeSet::new();
    let mut ctr = 0usize;
    let mut cx = Shadow {
        captured: &captured,
        ctr: &mut ctr,
    };
    for f in funcs {
        for clause in &mut f.clauses {
            // a `where` function of the same name is the clause's own
            let mut top = map.clone();
            for w in &clause.wher {
                top.remove(w.name.as_str());
            }
            let r = cx.bind_pats(&mut clause.pats, &top);
            rename_body(&mut clause.body, &r, &mut cx);
            for w in &mut clause.wher {
                for c in &mut w.clauses {
                    let inner = cx.bind_pats(&mut c.pats, &r);
                    rename_body(&mut c.body, &inner, &mut cx);
                }
            }
        }
    }
}

struct Shadow<'a> {
    captured: &'a BTreeSet<String>,
    ctr: &'a mut usize,
}

impl Shadow<'_> {
    /// Renames the captured names `pats` bind; returns the scope inside them.
    fn bind_pats(
        &mut self,
        pats: &mut [Pat],
        ren: &HashMap<String, String>,
    ) -> HashMap<String, String> {
        let mut r = ren.clone();
        pats.iter_mut().for_each(|p| self.bind_pat(p, &mut r));
        r
    }
    fn bind_pat(&mut self, p: &mut Pat, r: &mut HashMap<String, String>) {
        match p {
            Pat::Var(n, _) => {
                if self.captured.contains(n.as_str()) {
                    // `k$N`: reads back as `k` in messages (`core::source_name`)
                    let fresh = format!("{n}${}", 90_000 + *self.ctr);
                    *self.ctr += 1;
                    r.insert(n.clone(), fresh.clone());
                    *n = fresh;
                } else {
                    r.remove(n.as_str());
                }
            }
            Pat::Con(_, ps, _) | Pat::Tuple(ps, _) => {
                ps.iter_mut().for_each(|q| self.bind_pat(q, r));
            }
            Pat::Wild(_) | Pat::Int(..) | Pat::Str(..) => {}
        }
    }
}

fn rename_body(b: &mut Body, ren: &HashMap<String, String>, cx: &mut Shadow) {
    match b {
        Body::Plain(e) => rename_expr(e, ren, cx),
        Body::Guarded(arms) => arms.iter_mut().for_each(|(g, r)| {
            rename_expr(g, ren, cx);
            rename_expr(r, ren, cx);
        }),
    }
}

fn rename_expr(e: &mut Expr, ren: &HashMap<String, String>, cx: &mut Shadow) {
    match e {
        Expr::Var(n, _) => {
            if let Some(to) = ren.get(n.as_str()) {
                *n = to.clone();
            }
        }
        Expr::Int(..) | Expr::Float(..) | Expr::Str(..) | Expr::Con(..) => {}
        Expr::App(a, b, _) | Expr::BinOp(_, a, b, _) => {
            rename_expr(a, ren, cx);
            rename_expr(b, ren, cx);
        }
        Expr::If(c, t, el, _) => {
            rename_expr(c, ren, cx);
            rename_expr(t, ren, cx);
            rename_expr(el, ren, cx);
        }
        Expr::Tuple(es, _) => es.iter_mut().for_each(|x| rename_expr(x, ren, cx)),
        Expr::RecordCon(_, fs, _) => fs.iter_mut().for_each(|(_, x)| rename_expr(x, ren, cx)),
        Expr::RecordUpd(b, fs, _) => {
            rename_expr(b, ren, cx);
            fs.iter_mut().for_each(|(_, x)| rename_expr(x, ren, cx));
        }
        Expr::Lam(ps, body, _) => {
            let r = cx.bind_pats(ps, ren);
            rename_expr(body, &r, cx);
        }
        Expr::Case(scrut, arms, _) => {
            rename_expr(scrut, ren, cx);
            for (p, body) in arms {
                let r = cx.bind_pats(std::slice::from_mut(p), ren);
                rename_expr(body, &r, cx);
            }
        }
        Expr::Let(binds, body, _) => {
            // the binds of one `let` see each other
            let mut r = ren.clone();
            for b in binds.iter_mut() {
                let mut p = Pat::Var(b.name.clone(), b.span);
                cx.bind_pat(&mut p, &mut r);
                if let Pat::Var(n, _) = p {
                    b.name = n;
                }
            }
            for b in binds.iter_mut() {
                for c in &mut b.clauses {
                    let inner = cx.bind_pats(&mut c.pats, &r);
                    rename_body(&mut c.body, &inner, cx);
                }
            }
            rename_expr(body, &r, cx);
        }
    }
}
