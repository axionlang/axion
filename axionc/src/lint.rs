//! Advisory lints (hints: `--check` and the editor show them, a run does not): patterns that
//! work but have a simpler spelling in Axion today.
//! They change nothing in what a program means or compiles to; they keep workarounds from
//! outliving the limitation that made them necessary.
//!
//! * AX0925 — `0 - 5`: a negative literal is written `-5` (or `(-5)` as an argument); `0 - x`
//!   is `-x`.
//! * AX0926 — `if x == 1 then … else if x == 2 then … else if x == 3 then …`: an `if` chain
//!   testing one variable against three or more integer literals is a `case` on it.
//! * AX0927 — a hand-written list walk that is a prelude function: `any`, `all`, `find`,
//!   `filter`, `map`, `length`, `sum`, `product`, `foldr` (the walk only threads the list; every
//!   other argument is passed on unchanged) or `foldl` (one other argument, the accumulator,
//!   changes from call to call and is the result at the end).
//! * AX0928 — a `case` arm that builds again exactly what it matched (`Cons y rest -> Cons y
//!   rest` in `case xs of …`): that value is the scrutinee, `xs`, and rebuilding it allocates.
//!
//! Only the program's own functions are checked (and their `where` functions). Like AX0921 it
//! reads the syntax only, so the editor engine runs it as is.

use crate::ast::{Body, Expr, Func, Module, Pat};
use crate::diag::{Diagnostic, Diagnostics};
use crate::fxhash::HashSet;

pub fn warn_simpler_forms(module: &Module, user: &HashSet<String>, diags: &mut Diagnostics) {
    let ctx = Ctx {
        effects: crate::check::Effects::of(module),
        same_type: same_type_cons(module),
    };
    for f in &module.funcs {
        if user.contains(&f.name) {
            check_func(f, &ctx, diags);
        }
    }
}

struct Ctx {
    effects: crate::check::Effects,
    /// constructors whose value has the type of any value they were matched out of: every type
    /// parameter of their data type occurs in their fields (`Cons y rest` is the `List a` it came
    /// from; `Left e` may be another `Either e b`)
    same_type: HashSet<String>,
}

/// The state of one clause's walk.
struct Walk<'a> {
    seen: HashSet<(usize, usize)>,
    same_type: &'a HashSet<String>,
}

fn same_type_cons(module: &Module) -> HashSet<String> {
    fn vars(t: &crate::ast::Type, out: &mut HashSet<String>) {
        use crate::ast::Type;
        match t {
            Type::Var(v) => {
                out.insert(v.clone());
            }
            Type::App(a, b) => {
                vars(a, out);
                vars(b, out);
            }
            Type::Arrow { from, to, .. } => {
                vars(from, out);
                vars(to, out);
            }
            Type::Tuple(ts) => ts.iter().for_each(|t| vars(t, out)),
            Type::Con(_) | Type::Unit => {}
        }
    }
    let mut out = HashSet::default();
    for d in &module.datas {
        for c in &d.cons {
            let mut seen = HashSet::default();
            c.fields.iter().for_each(|f| vars(&f.ty, &mut seen));
            if d.params.iter().all(|p| seen.contains(p)) {
                out.insert(c.name.clone());
            }
        }
    }
    out
}

fn check_func(f: &Func, ctx: &Ctx, diags: &mut Diagnostics) {
    for c in &f.clauses {
        let mut w = Walk {
            seen: HashSet::default(),
            same_type: &ctx.same_type,
        };
        match &c.body {
            Body::Plain(e) => walk(e, diags, &mut w),
            Body::Guarded(gs) => gs.iter().for_each(|(g, e)| {
                walk(g, diags, &mut w);
                walk(e, diags, &mut w);
            }),
        }
        for wf in &c.wher {
            check_func(wf, ctx, diags);
        }
    }
    list_walk(f, &ctx.effects, diags);
}

/// AX0925 and AX0926 over every sub-expression.
fn walk(e: &Expr, diags: &mut Diagnostics, seen: &mut Walk) {
    match e {
        Expr::BinOp(op, l, r, sp) => {
            if op == "-" {
                match (l.as_ref(), r.as_ref()) {
                    (Expr::Int(0, _), Expr::Int(n, _)) if *n > 0 => {
                        diags.push(
                            Diagnostic::hint("AX0925", format!("`0 - {n}` is the literal `-{n}`"))
                                .label(
                                    sp.0,
                                    sp.1,
                                    format!("write `-{n}` (`(-{n})` as an argument)"),
                                ),
                        );
                    }
                    // `0 - x` written out (a prefix `-x` is this with an EMPTY-span zero)
                    (Expr::Int(0, zs), Expr::Var(x, _)) if zs.0 != zs.1 => {
                        diags.push(
                            Diagnostic::hint("AX0925", format!("`0 - {x}` is `-{x}`")).label(
                                sp.0,
                                sp.1,
                                format!("write `-{x}` (`(-{x})` as an argument)"),
                            ),
                        );
                    }
                    _ => {}
                }
            }
            walk(l, diags, seen);
            walk(r, diags, seen);
        }
        Expr::If(..) => {
            if_chain(e, diags, &mut seen.seen);
            if let Expr::If(c, t, el, _) = e {
                walk(c, diags, seen);
                walk(t, diags, seen);
                walk(el, diags, seen);
            }
        }
        Expr::App(g, a, _) => {
            walk(g, diags, seen);
            walk(a, diags, seen);
        }
        Expr::Let(binds, body, _) => {
            for b in binds {
                for c in &b.clauses {
                    match &c.body {
                        Body::Plain(x) => walk(x, diags, seen),
                        Body::Guarded(gs) => gs.iter().for_each(|(g, x)| {
                            walk(g, diags, seen);
                            walk(x, diags, seen);
                        }),
                    }
                }
            }
            walk(body, diags, seen);
        }
        Expr::Case(s, arms, _) => {
            // (a `case` whose every arm builds the constructor it matched is a copy, written to
            // get a fresh value: `copyNode n = case n of NFun a b -> NFun a b; …`)
            let copy = arms.iter().all(|(p, a)| match (p, head(a)) {
                (Pat::Con(c, ..), Expr::Con(c2, _)) => c == c2,
                _ => false,
            });
            if let (Expr::Var(v, _), false) = (s.as_ref(), copy) {
                for (p, a) in arms {
                    // only an arm using its pattern's variables in the rebuild alone: one that
                    // also reads or hands them on elsewhere moves them out of the scrutinee, and
                    // handing the scrutinee on whole beside them is not compiled natively
                    if pattern_vars_used_once(p, a) {
                        rebuilt_in(v, p, a, seen.same_type, diags);
                    }
                }
            }
            walk(s, diags, seen);
            arms.iter().for_each(|(_, a)| walk(a, diags, seen));
        }
        Expr::Tuple(es, _) => es.iter().for_each(|x| walk(x, diags, seen)),
        Expr::RecordCon(_, fs, _) => fs.iter().for_each(|(_, x)| walk(x, diags, seen)),
        Expr::RecordUpd(b, fs, _) => {
            walk(b, diags, seen);
            fs.iter().for_each(|(_, x)| walk(x, diags, seen));
        }
        Expr::Lam(_, b, _) => walk(b, diags, seen),
        Expr::Int(..) | Expr::Float(..) | Expr::Str(..) | Expr::Var(..) | Expr::Con(..) => {}
    }
}

/// AX0928 anywhere in the arm `p -> body` (`if c then rest else Cons y rest`), not under a
/// binder that could rename a pattern variable.
fn rebuilt_in(v: &str, p: &Pat, e: &Expr, same: &HashSet<String>, diags: &mut Diagnostics) {
    if matches!(p, Pat::Con(c, ..) if same.contains(c)) {
        rebuilt_arm(v, p, e, diags);
    }
    match e {
        Expr::If(c, t, el, _) => {
            rebuilt_in(v, p, c, same, diags);
            rebuilt_in(v, p, t, same, diags);
            rebuilt_in(v, p, el, same, diags);
        }
        Expr::App(g, a, _) => {
            // the rebuild itself is one application chain: look inside its arguments only
            if !matches!(head(e), Expr::Con(..)) {
                rebuilt_in(v, p, g, same, diags);
            }
            rebuilt_in(v, p, a, same, diags);
        }
        Expr::BinOp(_, l, r, _) => {
            rebuilt_in(v, p, l, same, diags);
            rebuilt_in(v, p, r, same, diags);
        }
        Expr::Tuple(es, _) => es.iter().for_each(|x| rebuilt_in(v, p, x, same, diags)),
        Expr::RecordCon(_, fs, _) => fs
            .iter()
            .for_each(|(_, x)| rebuilt_in(v, p, x, same, diags)),
        _ => {}
    }
}

/// Each variable `p` binds occurs once in `e`.
fn pattern_vars_used_once(p: &Pat, e: &Expr) -> bool {
    let Pat::Con(_, sub, _) = p else {
        return false;
    };
    sub.iter().all(|q| match q {
        Pat::Var(n, _) => occurrences(e, n) == 1,
        _ => true,
    })
}

/// How many times `e` mentions the variable `v`.
fn occurrences(e: &Expr, v: &str) -> usize {
    match e {
        Expr::Var(n, _) => usize::from(n == v),
        Expr::Int(..) | Expr::Float(..) | Expr::Str(..) | Expr::Con(..) => 0,
        Expr::App(a, b, _) | Expr::BinOp(_, a, b, _) => occurrences(a, v) + occurrences(b, v),
        Expr::If(a, b, c, _) => occurrences(a, v) + occurrences(b, v) + occurrences(c, v),
        Expr::Let(binds, body, _) => {
            occurrences(body, v)
                + binds
                    .iter()
                    .flat_map(|b| &b.clauses)
                    .map(|c| match &c.body {
                        Body::Plain(x) => occurrences(x, v),
                        Body::Guarded(gs) => gs
                            .iter()
                            .map(|(g, x)| occurrences(g, v) + occurrences(x, v))
                            .sum(),
                    })
                    .sum::<usize>()
        }
        Expr::Case(s, arms, _) => {
            occurrences(s, v) + arms.iter().map(|(_, a)| occurrences(a, v)).sum::<usize>()
        }
        Expr::Tuple(es, _) => es.iter().map(|x| occurrences(x, v)).sum(),
        Expr::RecordCon(_, fs, _) => fs.iter().map(|(_, x)| occurrences(x, v)).sum(),
        Expr::RecordUpd(b, fs, _) => {
            occurrences(b, v) + fs.iter().map(|(_, x)| occurrences(x, v)).sum::<usize>()
        }
        Expr::Lam(_, b, _) => occurrences(b, v),
    }
}

/// The function an application chain applies.
fn head(e: &Expr) -> &Expr {
    let mut h = e;
    while let Expr::App(g, _, _) = h {
        h = g;
    }
    h
}

/// AX0928: `Con a b -> Con a b` (every field named, in order) in a `case` on the variable `v`.
fn rebuilt_arm(v: &str, p: &Pat, body: &Expr, diags: &mut Diagnostics) {
    let Pat::Con(c, sub, _) = p else {
        return;
    };
    if sub.is_empty() {
        return; // a nullary constructor is no allocation
    }
    let names: Option<Vec<&str>> = sub
        .iter()
        .map(|q| match q {
            Pat::Var(n, _) => Some(n.as_str()),
            _ => None,
        })
        .collect();
    let Some(names) = names else {
        return;
    };
    let mut args = Vec::new();
    let mut h = body;
    while let Expr::App(g, a, _) = h {
        args.push(a.as_ref());
        h = g;
    }
    args.reverse();
    let Expr::Con(c2, sp) = h else {
        return;
    };
    let same = c2 == c
        && args.len() == names.len()
        && args
            .iter()
            .zip(&names)
            .all(|(a, n)| matches!(a, Expr::Var(x, _) if x == n));
    if same {
        let end = match body {
            Expr::App(_, _, s) => s.1,
            _ => sp.1,
        };
        diags.push(
            Diagnostic::hint(
                "AX0928",
                format!("this builds again the `{c}` it matched: it is `{v}`"),
            )
            .label(sp.0, end, format!("write `{v}`"))
            .with_help("the scrutinee is the same value; building it again allocates a copy"),
        );
    }
}

/// `x == <int>` (either side): the variable and the literal.
fn eq_test(c: &Expr) -> Option<(&str, i64)> {
    let Expr::BinOp(op, l, r, _) = c else {
        return None;
    };
    if op != "==" {
        return None;
    }
    match (l.as_ref(), r.as_ref()) {
        (Expr::Var(v, _), Expr::Int(n, _)) | (Expr::Int(n, _), Expr::Var(v, _)) => {
            Some((v.as_str(), *n))
        }
        _ => None,
    }
}

/// AX0926: the outermost `if` of a chain testing one variable against 3+ distinct literals.
fn if_chain(e: &Expr, diags: &mut Diagnostics, seen: &mut HashSet<(usize, usize)>) {
    let Expr::If(c, _, _, sp) = e else {
        return;
    };
    if seen.contains(&(sp.0, sp.1)) {
        return;
    }
    let Some((var, _)) = eq_test(c) else {
        return;
    };
    let mut lits: Vec<i64> = Vec::new();
    let mut cur = e;
    while let Expr::If(c, _, el, s) = cur {
        match eq_test(c) {
            Some((v, n)) if v == var && !lits.contains(&n) => {
                lits.push(n);
                seen.insert((s.0, s.1));
                cur = el;
            }
            _ => break,
        }
    }
    // (`c == 1 || c == 2 || c == 3` is such a chain once `||` is desugared, every branch
    // `True`: a set of values, not a dispatch — a `case` is no clearer)
    let mut all_true = true;
    let mut cur = e;
    for _ in 0..lits.len() {
        if let Expr::If(_, t, el, _) = cur {
            all_true &= matches!(t.as_ref(), Expr::Con(c, _) if c == "True");
            cur = el;
        }
    }
    if lits.len() >= 3 && !all_true {
        diags.push(
            Diagnostic::hint(
                "AX0926",
                format!(
                    "this `if` chain tests `{var}` against {} integers: it is a `case`",
                    lits.len()
                ),
            )
            .label(
                sp.0,
                sp.1,
                format!("`case {var} of {} -> …; …; _ -> …`", lits[0]),
            )
            .with_help(
                "a `case` on integer literals names each value once and is checked for repeats",
            ),
        );
    }
}

/// AX0927: `f … xs … = case xs of Nil -> A; Cons y rest -> B` where B recurses on `rest` with
/// every other argument unchanged, in the shape of a prelude function.
fn list_walk(f: &Func, effects: &crate::check::Effects, diags: &mut Diagnostics) {
    let [c] = f.clauses.as_slice() else {
        return;
    };
    let Body::Plain(Expr::Case(scrut, arms, sp)) = &c.body else {
        return;
    };
    let Expr::Var(xs, _) = scrut.as_ref() else {
        return;
    };
    let params: Vec<&str> = c
        .pats
        .iter()
        .map(|p| match p {
            Pat::Var(n, _) => Some(n.as_str()),
            _ => None,
        })
        .collect::<Option<_>>()
        .unwrap_or_default();
    let Some(pos) = params.iter().position(|p| p == xs) else {
        return;
    };
    let (mut nil, mut cons) = (None, None);
    for (p, a) in arms {
        match p {
            Pat::Con(n, sub, _) if n == "Nil" && sub.is_empty() => nil = Some(a),
            Pat::Con(n, sub, _) if n == "Cons" && sub.len() == 2 => {
                match (&sub[0], &sub[1]) {
                    (Pat::Var(y, _), Pat::Var(rest, _)) => {
                        cons = Some((y.as_str(), rest.as_str(), a));
                    }
                    // an element never read (`length`)
                    (Pat::Wild(_), Pat::Var(rest, _)) => cons = Some(("", rest.as_str(), a)),
                    _ => {}
                }
            }
            _ => return,
        }
    }
    let (Some(nil), Some((y, rest, body))) = (nil, cons) else {
        return;
    };
    // the recursive call: `f` with `rest` at the list's place and the other params unchanged
    let is_rec = |e: &Expr| -> bool {
        let mut args = Vec::new();
        let mut h = e;
        while let Expr::App(g, a, _) = h {
            args.push(a.as_ref());
            h = g;
        }
        args.reverse();
        matches!(h, Expr::Var(n, _) if n == &f.name)
            && args.len() == params.len()
            && args.iter().enumerate().all(|(i, a)| match a {
                Expr::Var(v, _) if i == pos => v == rest,
                Expr::Var(v, _) => v == params[i],
                _ => false,
            })
    };
    let con = |e: &Expr, n: &str| matches!(e, Expr::Con(c, _) if c == n);
    let int = |e: &Expr, n: i64| matches!(e, Expr::Int(v, _) if *v == n);
    let var = |e: &Expr, v: &str| matches!(e, Expr::Var(x, _) if x == v);
    let mentions_rest = |e: &Expr| mentions(e, rest);
    // `h op f rest` (or `f rest op h` for `+`/`*`): the element `h`, folded from the right
    let folded = match body {
        Expr::BinOp(op, l, r, _) if op != "||" && op != "&&" => {
            if is_rec(r) && !mentions_rest(l) {
                Some((op.as_str(), l.as_ref()))
            } else if (op == "+" || op == "*") && is_rec(l) && !mentions_rest(r) {
                Some((op.as_str(), r.as_ref()))
            } else {
                None
            }
        }
        _ => None,
    };
    let fold_shape = folded.and_then(|(op, h)| {
        if op == "+" && int(nil, 0) && int(h, 1) && !mentions(body, y) {
            Some("length")
        } else if op == "+" && int(nil, 0) && var(h, y) {
            Some("sum")
        } else if op == "*" && int(nil, 1) && var(h, y) {
            Some("product")
        } else if mentions(h, y) && !mentions_effect(h, effects) {
            // (an effect in the element would run after the rest's under `foldr`, which
            // evaluates its arguments first: an effectful walk is not one)
            Some("foldr")
        } else {
            None
        }
    });
    // `f … acc … xs = case xs of Nil -> acc; Cons y rest -> f … (g acc y) … rest`
    let foldl = || -> bool {
        let Expr::Var(acc, _) = nil else {
            return false;
        };
        let Some(ai) = params.iter().position(|p| p == acc) else {
            return false;
        };
        if ai == pos {
            return false;
        }
        let mut args = Vec::new();
        let mut h = body;
        while let Expr::App(g, a, _) = h {
            args.push(a.as_ref());
            h = g;
        }
        args.reverse();
        matches!(h, Expr::Var(n, _) if n == &f.name)
            && args.len() == params.len()
            && args.iter().enumerate().all(|(i, a)| {
                if i == pos {
                    var(a, rest)
                } else if i == ai {
                    mentions(a, acc) && !mentions_rest(a) && !var(a, acc)
                } else {
                    var(a, params[i])
                }
            })
    };
    let shape = match body {
        _ if fold_shape.is_some() => fold_shape,
        _ if foldl() => Some("foldl"),
        // P || f rest
        Expr::BinOp(op, p, r, _)
            if op == "||" && con(nil, "False") && is_rec(r) && !mentions_rest(p) =>
        {
            Some("any")
        }
        // P && f rest
        Expr::BinOp(op, p, r, _)
            if op == "&&" && con(nil, "True") && is_rec(r) && !mentions_rest(p) =>
        {
            Some("all")
        }
        Expr::If(p, t, el, _) if !mentions_rest(p) => {
            if con(nil, "False") && con(t, "True") && is_rec(el) {
                Some("any")
            } else if con(nil, "True") && is_rec(t) && con(el, "False") {
                Some("all")
            } else if con(nil, "Nothing") && is_rec(el) && is_just_var(t, y) {
                Some("find")
            } else if con(nil, "Nil") && is_rec(el) && is_cons_of(t, y, &is_rec) {
                Some("filter")
            } else {
                None
            }
        }
        // Cons (g y) (f rest)
        _ if con(nil, "Nil") => match cons_parts(body) {
            Some((h, t)) if is_rec(t) && !mentions_rest(h) && mentions(h, y) => Some("map"),
            _ => None,
        },
        _ => None,
    };
    if let Some(prelude) = shape {
        let (what, call) = match prelude {
            "length" | "sum" | "product" => (String::new(), format!("`{prelude} {xs}`")),
            "foldr" => (
                " with a function of the element and the rest's result".to_string(),
                format!("`foldr (\\{y} r -> …) … {xs}`"),
            ),
            "foldl" => (
                " with a function of the accumulator and the element".to_string(),
                format!("`foldl (\\acc {y} -> …) … {xs}`"),
            ),
            _ => (
                " with a function of the element".to_string(),
                format!("`{prelude} (\\{y} -> …) {xs}`"),
            ),
        };
        diags.push(
            Diagnostic::hint(
                "AX0927",
                format!(
                    "`{}` walks its list as the prelude's `{prelude}` does",
                    f.name
                ),
            )
            .label(sp.0, sp.1, format!("this is `{prelude}`{what}"))
            .with_help(format!(
                "{call} reads (or consumes) the list the same way, natively too"
            )),
        );
    }
}

fn is_just_var(e: &Expr, y: &str) -> bool {
    matches!(e, Expr::App(g, a, _)
        if matches!(g.as_ref(), Expr::Con(c, _) if c == "Just")
            && matches!(a.as_ref(), Expr::Var(v, _) if v == y))
}

/// `Cons h t` as an application: (h, t).
fn cons_parts(e: &Expr) -> Option<(&Expr, &Expr)> {
    let Expr::App(g, t, _) = e else {
        return None;
    };
    let Expr::App(c, h, _) = g.as_ref() else {
        return None;
    };
    matches!(c.as_ref(), Expr::Con(n, _) if n == "Cons").then_some((h.as_ref(), t.as_ref()))
}

fn is_cons_of(e: &Expr, y: &str, is_rec: &dyn Fn(&Expr) -> bool) -> bool {
    cons_parts(e).is_some_and(|(h, t)| matches!(h, Expr::Var(v, _) if v == y) && is_rec(t))
}

/// Does `e` mention a name that performs an effect?
fn mentions_effect(e: &Expr, effects: &crate::check::Effects) -> bool {
    match e {
        Expr::Var(n, _) => effects.contains(n),
        Expr::Int(..) | Expr::Float(..) | Expr::Str(..) | Expr::Con(..) => false,
        Expr::App(a, b, _) | Expr::BinOp(_, a, b, _) => {
            mentions_effect(a, effects) || mentions_effect(b, effects)
        }
        Expr::If(a, b, c, _) => {
            mentions_effect(a, effects)
                || mentions_effect(b, effects)
                || mentions_effect(c, effects)
        }
        Expr::Let(binds, body, _) => {
            mentions_effect(body, effects)
                || binds.iter().any(|b| {
                    b.clauses.iter().any(|c| match &c.body {
                        Body::Plain(x) => mentions_effect(x, effects),
                        Body::Guarded(gs) => gs.iter().any(|(g, x)| {
                            mentions_effect(g, effects) || mentions_effect(x, effects)
                        }),
                    })
                })
        }
        Expr::Case(s, arms, _) => {
            mentions_effect(s, effects) || arms.iter().any(|(_, a)| mentions_effect(a, effects))
        }
        Expr::Tuple(es, _) => es.iter().any(|x| mentions_effect(x, effects)),
        Expr::RecordCon(_, fs, _) => fs.iter().any(|(_, x)| mentions_effect(x, effects)),
        Expr::RecordUpd(b, fs, _) => {
            mentions_effect(b, effects) || fs.iter().any(|(_, x)| mentions_effect(x, effects))
        }
        Expr::Lam(_, b, _) => mentions_effect(b, effects),
    }
}

/// Does `e` mention the variable `v`?
fn mentions(e: &Expr, v: &str) -> bool {
    match e {
        Expr::Var(n, _) => n == v,
        Expr::Int(..) | Expr::Float(..) | Expr::Str(..) | Expr::Con(..) => false,
        Expr::App(a, b, _) | Expr::BinOp(_, a, b, _) => mentions(a, v) || mentions(b, v),
        Expr::If(a, b, c, _) => mentions(a, v) || mentions(b, v) || mentions(c, v),
        Expr::Let(binds, body, _) => {
            mentions(body, v)
                || binds.iter().any(|b| {
                    b.clauses.iter().any(|c| match &c.body {
                        Body::Plain(x) => mentions(x, v),
                        Body::Guarded(gs) => {
                            gs.iter().any(|(g, x)| mentions(g, v) || mentions(x, v))
                        }
                    })
                })
        }
        Expr::Case(s, arms, _) => mentions(s, v) || arms.iter().any(|(_, a)| mentions(a, v)),
        Expr::Tuple(es, _) => es.iter().any(|x| mentions(x, v)),
        Expr::RecordCon(_, fs, _) => fs.iter().any(|(_, x)| mentions(x, v)),
        Expr::RecordUpd(b, fs, _) => mentions(b, v) || fs.iter().any(|(_, x)| mentions(x, v)),
        Expr::Lam(_, b, _) => mentions(b, v),
    }
}
