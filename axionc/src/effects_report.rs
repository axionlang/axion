//! `axionc --emit effects` and the editor's hover on a function name: which functions have
//! effects, and the chain of calls that gives each one its effect, from [`check::effect_reasons`]
//! (the same analysis behind AX0920/AX0922 and the parallel-loop checks).

use crate::ast::Module;
use crate::check::{self, is_effectful};
use std::collections::{HashMap, HashSet};

/// The effects of one analyzed module (the program with its imports and the prelude).
pub struct Effects {
    reasons: HashMap<String, (String, usize)>,
    foreign: HashSet<String>,
    funcs: HashSet<String>,
}

/// What [`Effects::describe`] says about one name.
pub enum Effect {
    Pure,
    /// The names called from the function down to the primitive (the function itself first),
    /// and the offset of the first call in the function's own body (`None` for a primitive).
    Has {
        chain: Vec<String>,
        at: Option<usize>,
    },
}

impl Effects {
    pub fn of(module: &Module) -> Self {
        Effects {
            reasons: check::effect_reasons(module),
            foreign: module
                .foreigns
                .iter()
                .filter(|f| !f.pure)
                .map(|f| f.name.clone())
                .collect(),
            funcs: module
                .funcs
                .iter()
                .map(|f| f.name.clone())
                .chain(module.foreigns.iter().map(|f| f.name.clone()))
                .collect(),
        }
    }

    /// `None` when `name` is neither a function, a `foreign` import nor an effectful built-in.
    pub fn describe(&self, name: &str) -> Option<Effect> {
        if is_effectful(name) || self.foreign.contains(name) {
            return Some(Effect::Has {
                chain: vec![name.to_string()],
                at: None,
            });
        }
        let Some((_, at)) = self.reasons.get(name) else {
            return self.funcs.contains(name).then_some(Effect::Pure);
        };
        let mut chain = vec![name.to_string()];
        let mut cur = name;
        // each reason entered the analysis a round before the function it explains: no cycle
        while let Some((next, _)) = self.reasons.get(cur) {
            chain.push(next.clone());
            cur = next;
        }
        Some(Effect::Has {
            chain,
            at: Some(*at),
        })
    }

    /// What the last name of a chain is: a C import or a built-in.
    pub fn kind(&self, primitive: &str) -> &'static str {
        if self.foreign.contains(primitive) {
            "C"
        } else {
            "built-in"
        }
    }

    /// One line for `name`: `pure`, or `effect: a -> b -> c (C)`.
    pub fn line(&self, name: &str) -> Option<String> {
        Some(match self.describe(name)? {
            Effect::Pure => "pure".to_string(),
            Effect::Has { chain, .. } => {
                let last = chain.last().map_or("", String::as_str);
                if chain.len() == 1 {
                    let what = if self.kind(last) == "C" {
                        "a C function"
                    } else {
                        "a built-in"
                    };
                    format!("effect ({what})")
                } else {
                    format!(
                        "effect: calls {} ({})",
                        chain[1..].join(" -> "),
                        self.kind(last)
                    )
                }
            }
        })
    }
}

/// The `--emit effects` report: each top-level function of the user's file, in source order,
/// `pure` or `effect` with the call that makes it effectful, its position, and the chain down
/// to the effectful built-in or C import.
pub fn report(
    user: &[(String, usize)],
    effects: &Effects,
    path: &str,
    pos: impl Fn(usize) -> (usize, usize),
) -> String {
    let width = user.iter().map(|(n, _)| n.len()).max().unwrap_or(0);
    let mut out = String::new();
    let mut n_effect = 0;
    for (name, _) in user {
        let Some(e) = effects.describe(name) else {
            continue;
        };
        match e {
            Effect::Pure => out.push_str(&format!("{name:width$}  pure\n")),
            Effect::Has { chain, at } => {
                n_effect += 1;
                let last = chain.last().map_or("", String::as_str);
                let site = at.map_or(String::new(), |o| {
                    let (l, c) = pos(o);
                    format!(" at {path}:{l}:{c}")
                });
                out.push_str(&format!(
                    "{name:width$}  effect  {} ({}){site}\n",
                    chain[1..].join(" -> "),
                    effects.kind(last)
                ));
            }
        }
    }
    out.push_str(&format!(
        "{} functions: {n_effect} with effects, {} pure\n",
        user.len(),
        user.len() - n_effect
    ));
    out
}
