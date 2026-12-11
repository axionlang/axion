//! Advisory lints (hints: `--check` and the editor show them, a run does not): patterns that
//! work but have a simpler spelling in Axion today.
//! They change nothing in what a program means or compiles to; they keep workarounds from
//! outliving the limitation that made them necessary.
//!
//! * AX0925 — `0 - 5`: a negative literal is written `-5` (or `(-5)` as an argument).
//! * AX0926 — `if x == 1 then … else if x == 2 then … else if x == 3 then …`: an `if` chain
//!   testing one variable against three or more integer literals is a `case` on it.
//! * AX0927 — a hand-written list walk that is a prelude function: `any`, `all`, `find`,
//!   `filter` or `map` (the walk only threads the list; every other argument is passed on
//!   unchanged).
//!
//! Only the program's own functions are checked (and their `where` functions). Like AX0921 it
//! reads the syntax only, so the editor engine runs it as is.

use crate::ast::{Body, Expr, Func, Module, Pat};
use crate::diag::{Diagnostic, Diagnostics};
use crate::fxhash::HashSet;

pub fn warn_simpler_forms(module: &Module, user: &HashSet<String>, diags: &mut Diagnostics) {
    for f in &module.funcs {
        if user.contains(&f.name) {
            check_func(f, diags);
        }
    }
}

fn check_func(f: &Func, diags: &mut Diagnostics) {
    for c in &f.clauses {
        let mut seen_chain: HashSet<(usize, usize)> = HashSet::default();
        match &c.body {
            Body::Plain(e) => walk(e, diags, &mut seen_chain),
            Body::Guarded(gs) => gs.iter().for_each(|(g, e)| {
                walk(g, diags, &mut seen_chain);
                walk(e, diags, &mut seen_chain);
            }),
        }
        for w in &c.wher {
            check_func(w, diags);
        }
    }
    list_walk(f, diags);
}

/// AX0925 and AX0926 over every sub-expression.
fn walk(e: &Expr, diags: &mut Diagnostics, seen: &mut HashSet<(usize, usize)>) {
    match e {
        Expr::BinOp(op, l, r, sp) => {
            if op == "-" {
                if let (Expr::Int(0, _), Expr::Int(n, _)) = (l.as_ref(), r.as_ref()) {
                    if *n > 0 {
                        diags.push(
                            Diagnostic::hint("AX0925", format!("`0 - {n}` is the literal `-{n}`"))
                                .label(
                                    sp.0,
                                    sp.1,
                                    format!("write `-{n}` (`(-{n})` as an argument)"),
                                ),
                        );
                    }
                }
            }
            walk(l, diags, seen);
            walk(r, diags, seen);
        }
        Expr::If(..) => {
            if_chain(e, diags, seen);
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
    if lits.len() >= 3 {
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
fn list_walk(f: &Func, diags: &mut Diagnostics) {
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
                if let (Pat::Var(y, _), Pat::Var(rest, _)) = (&sub[0], &sub[1]) {
                    cons = Some((y.as_str(), rest.as_str(), a));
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
    let mentions_rest = |e: &Expr| mentions(e, rest);
    let shape = match body {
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
        diags.push(
            Diagnostic::hint(
                "AX0927",
                format!("`{}` walks its list as the prelude's `{prelude}` does", f.name),
            )
            .label(sp.0, sp.1, format!("this is `{prelude}` with a function of the element"))
            .with_help(format!(
                "`{prelude} (\\{y} -> …) {xs}` reads (or consumes) the list the same way, natively too"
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
