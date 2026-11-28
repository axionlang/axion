//! AX0921 (warning): a function that builds a `String` one step at a time with `++`.
//!
//! A `String` is one flat block, so `a ++ b` copies both strings. Two recursive shapes grow a
//! string by copying everything built so far at every step, so their time grows with the square
//! of the result's length:
//!
//! * the result is a `++` chain around a call to the function itself (`x ++ f rest`): every
//!   level copies the text the deeper calls returned;
//! * the function calls itself with `acc ++ x` for one of its own parameters (`f (acc ++ x)`):
//!   every step copies the accumulator. (`acc ++ acc` is not flagged: doubling the string costs
//!   its final length in all.)
//!
//! The fix is to collect the pieces in a `List String` (a list `++` copies only its left list's
//! cells) and join them once with `strConcat`/`strJoin`. Only the program's own functions are
//! checked (and their `where` functions). It needs no inference, so the editor engine runs it as
//! is: the signature says which `++` is a String one (a tail `++` of a function returning
//! `String`, an argument `++` at a `String` parameter); `strAppend` always is.

use crate::ast::{Body, Expr, Func, Module, Pat, Type};
use crate::diag::{Diagnostic, Diagnostics};
use std::collections::HashSet;

pub fn warn_quadratic_appends(module: &Module, user: &HashSet<String>, diags: &mut Diagnostics) {
    for f in &module.funcs {
        if user.contains(&f.name) {
            check_func(f, diags);
        }
    }
}

fn is_string(t: &Type) -> bool {
    matches!(t, Type::Con(n) if n == "String")
}

fn check_func(f: &Func, diags: &mut Diagnostics) {
    let mut site = None;
    for c in &f.clauses {
        let ptys = f.sig.as_ref().map(|s| s.param_types()).unwrap_or_default();
        // the type after the clause's parameters (the body's type)
        let mut res = f.sig.as_ref();
        for _ in 0..c.pats.len() {
            res = match res {
                Some(Type::Arrow { to, .. }) => Some(to),
                _ => None,
            };
        }
        let cx = Cx {
            f: &f.name,
            str_result: res.is_some_and(is_string),
            // a parameter that is a `String` variable: an accumulator candidate
            params: c
                .pats
                .iter()
                .enumerate()
                .map(|(i, p)| match p {
                    Pat::Var(n, _) if ptys.get(i).is_some_and(|t| is_string(t)) => Some(n.as_str()),
                    _ => None,
                })
                .collect(),
        };
        match &c.body {
            Body::Plain(e) => tails(e, &cx, &mut site),
            Body::Guarded(gs) => gs.iter().for_each(|(_, e)| tails(e, &cx, &mut site)),
        }
        for w in &c.wher {
            check_func(w, diags);
        }
    }
    if let Some((span, accumulator)) = site {
        let (what, label) = if accumulator {
            (
                "calls itself with `acc ++ …`",
                "each step copies the whole accumulator",
            )
        } else {
            (
                "returns `++` around a call to itself",
                "each level copies everything the deeper calls built",
            )
        };
        diags.push(
            Diagnostic::warning(
                "AX0921",
                format!(
                    "`{}` builds a String one step at a time: it {what}, so its time grows with \
                     the square of the result's length",
                    f.name
                ),
            )
            .label(span.0, span.1, label)
            .with_help(
                "collect the pieces in a `List String` and join them once with `strConcat` \
                 (or `strJoin sep`): a list `++` copies only its left list's cells",
            ),
        );
    }
}

struct Cx<'a> {
    f: &'a str,
    /// the body is a `String`, so a `++` in tail position appends Strings
    str_result: bool,
    /// per position, the clause's parameter name when it is a `String` variable
    params: Vec<Option<&'a str>>,
}

/// Checks every tail position of `e` (through `if`, `case` and `let`), keeping the first site.
fn tails(e: &Expr, cx: &Cx, site: &mut Option<((usize, usize), bool)>) {
    if site.is_some() {
        return;
    }
    let f = cx.f;
    match e {
        Expr::If(_, t, el, _) => {
            tails(t, cx, site);
            tails(el, cx, site);
        }
        Expr::Case(_, arms, _) => arms.iter().for_each(|(_, a)| tails(a, cx, site)),
        Expr::Let(_, body, _) => tails(body, cx, site),
        _ => {
            if let Some(span) = append_span(e, cx.str_result) {
                let mut ops = Vec::new();
                operands(e, cx.str_result, &mut ops);
                if ops.iter().any(|o| self_call(o, f).is_some()) {
                    *site = Some((span, false));
                }
            } else if let Some(args) = self_call(e, f) {
                for (i, a) in args.iter().enumerate() {
                    let Some(Some(p)) = cx.params.get(i) else {
                        continue;
                    };
                    // the parameter is a `String`, so a `++` passed for it appends Strings
                    let Some(span) = append_span(a, true) else {
                        continue;
                    };
                    let mut ops = Vec::new();
                    operands(a, true, &mut ops);
                    let is_p = |o: &&Expr| matches!(o, Expr::Var(n, _) if n == p);
                    // `acc ++ acc` doubles the string: the copies add up to its final length
                    if ops.iter().any(is_p) && !ops.iter().all(is_p) {
                        *site = Some((span, true));
                        return;
                    }
                }
            }
        }
    }
}

/// The span of a `String` append: `strAppend a b`, or a `++` where the context says it is a
/// String one (`str`; after inference it reads `++#str`).
fn append_span(e: &Expr, str: bool) -> Option<(usize, usize)> {
    match e {
        Expr::BinOp(op, _, _, s) if op == "++#str" || str && op == "++" => Some((s.0, s.1)),
        Expr::App(g, _, s) => match g.as_ref() {
            Expr::App(h, _, _) if matches!(h.as_ref(), Expr::Var(n, _) if n == "strAppend") => {
                Some((s.0, s.1))
            }
            _ => None,
        },
        _ => None,
    }
}

/// The operands of a (nested) `String` append chain.
fn operands<'a>(e: &'a Expr, str: bool, out: &mut Vec<&'a Expr>) {
    if append_span(e, str).is_some() {
        let (a, b) = match e {
            Expr::BinOp(_, a, b, _) => (a.as_ref(), b.as_ref()),
            Expr::App(g, b, _) => match g.as_ref() {
                Expr::App(_, a, _) => (a.as_ref(), b.as_ref()),
                _ => return out.push(e),
            },
            _ => return out.push(e),
        };
        operands(a, str, out);
        operands(b, str, out);
    } else {
        out.push(e);
    }
}

/// The arguments of a call to `f` (`f a b`), or `None` when `e` is not one.
fn self_call<'a>(e: &'a Expr, f: &str) -> Option<Vec<&'a Expr>> {
    let mut args = Vec::new();
    let mut head = e;
    while let Expr::App(g, a, _) = head {
        args.push(a.as_ref());
        head = g;
    }
    match head {
        Expr::Var(n, _) if n == f && !args.is_empty() => {
            args.reverse();
            Some(args)
        }
        _ => None,
    }
}
