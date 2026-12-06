//! `{-# PURE f g #-}` and `{-# PURE module #-}`: a function declared pure may not reach an
//! effect (AX0704), and a name in the pragma must be a top-level function of the file (AX0705).
//!
//! What "reach" means is the effect analysis of `--emit effects` (`check::reasons_with`), with
//! more primitives: besides the effects that may never be dropped or reordered
//! ([`check::is_effectful`]: output, commands, files written, exit, sockets, raw C memory, and
//! every `foreign` import not declared `foreign pure`), a pure function may not read the world
//! (environment, files, arguments, randomness), use a channel, a session or a task, or write a
//! `Buffer` in place. A class method reaches what any of its instances reaches.
//!
//! It is by name: a function a pure one is given as an argument (`map f xs`) is the caller's
//! business. A caller that passes an effectful function mentions it, so the caller has the
//! effect, and if it is declared pure it is refused there. So `PURE f` means: `f` has no effect
//! of its own, and calling it with pure functions has none.

use crate::ast::{Module, Span};
use crate::check::{is_effectful, reasons_with};
use crate::diag::{self, Diagnostic, Diagnostics};
use crate::fxhash::HashSet;
/// Built-ins that are not effects in the sense of [`is_effectful`] (dropping an unused one
/// changes nothing) but whose result depends on, or acts on, something besides the arguments.
const NOT_PURE: &[&str] = &[
    // reads of the world: the same call may give another answer
    "getEnv",
    "readFile",
    "fileExists",
    "readDir",
    "readDirTyped",
    "readDirListing",
    "randHex",
    "getArg",
    "getArgs",
    "fileErrno",
    // channels, sessions and tasks
    "spawn",
    "send",
    "recv",
    "close",
    "newChannel",
    "select",
    "offer",
    "cancel",
    "connect",
    "pipe3",
    // a `Buffer` written in place
    "pokeU8",
    "pokeU16",
    "pokeU32",
    "pokeU64",
    "pokeF64",
    "bufIota",
    "xorInPlace",
    "free",
];

/// A built-in a pure function may not use.
pub fn impure_primitive(name: &str) -> bool {
    is_effectful(name) || NOT_PURE.contains(&name)
}

/// The function names of the file being compiled (the prelude's and the imports' are in span
/// bands of their own).
fn in_this_file(sp: Span) -> bool {
    sp.0 / diag::CLONE_SPAN_STRIDE < diag::STRUCT_SPAN_BAND
}

/// Checks every function the module declares pure.
pub fn check(module: &Module, diags: &mut Diagnostics) {
    if module.pure.is_empty() {
        return;
    }
    let tops: HashSet<&str> = module
        .funcs
        .iter()
        .filter(|f| in_this_file(f.span))
        .map(|f| f.name.as_str())
        .collect();
    let mut wanted: Vec<(&str, Span)> = Vec::new();
    for (name, sp) in &module.pure {
        if name == "module" {
            let mut all: Vec<&str> = tops.iter().copied().collect();
            all.sort_unstable();
            wanted.extend(all.into_iter().map(|n| (n, *sp)));
        } else if tops.contains(name.as_str()) {
            wanted.push((name.as_str(), *sp));
        } else {
            diags.push(
                Diagnostic::error(
                    "AX0705",
                    format!("`{name}` in a PURE pragma is not a top-level function here"),
                )
                .label(sp.0, sp.1, "no such function")
                .with_help(
                    "name a function this file defines (`{-# PURE area #-}`), or write \
                     `{-# PURE module #-}` for all of them",
                ),
            );
        }
    }
    if wanted.is_empty() {
        return;
    }
    let reasons = reasons_with(module, impure_primitive);
    let foreign: HashSet<&str> = module
        .foreigns
        .iter()
        .filter(|f| !f.pure)
        .map(|f| f.name.as_str())
        .collect();
    let mut seen = HashSet::default();
    for (name, pragma) in wanted {
        if !seen.insert(name) {
            continue;
        }
        let Some((first, at)) = reasons.get(name) else {
            continue;
        };
        let mut chain = vec![first.clone()];
        while let Some((next, _)) = reasons.get(chain.last().map_or("", String::as_str)) {
            chain.push(next.clone());
        }
        let last = chain.last().map_or("", String::as_str);
        let what = if foreign.contains(last) {
            "a C function not declared `foreign pure`"
        } else if is_effectful(last) {
            "an effect"
        } else {
            "a built-in whose result is not given by its arguments alone"
        };
        let path = std::iter::once(name)
            .chain(chain.iter().map(String::as_str))
            .collect::<Vec<_>>()
            .join(" -> ");
        let call = if chain.len() == 1 {
            format!("`{first}` is {what}")
        } else {
            format!("`{first}` reaches `{last}`, {what}")
        };
        diags.push(
            Diagnostic::error(
                "AX0704",
                format!("`{name}` is declared pure but has an effect: {path}"),
            )
            .label(*at, *at + first.len(), call)
            .label(pragma.0, pragma.1, "declared pure here")
            .with_help(
                "take the effect out of the function (do it in the caller and pass the result \
                     in), or drop the name from the PURE pragma",
            ),
        );
    }
}
