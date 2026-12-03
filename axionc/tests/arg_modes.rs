//! Ownership IR, call-argument layer — `axionc --emit arg-modes` over the corpus.
//!
//! For every heap parameter of every lowered function, three layers state what a call does with
//! the argument: the checker (what callers were checked against), lowering (`%1` / borrowed set)
//! and the drop verifier (how it seeds the parameter). This asserts:
//! - no parameter lowering moves in is untracked by the verifier (a blind spot);
//! - the checker is stricter than lowering ONLY at higher-order clones (`f$$g`), whose callers
//!   are checked against the generic function so the editor and the batch build agree. Anywhere
//!   else a stricter checker is a false refusal of a program the compiler would compile safely.
#![allow(clippy::unwrap_used, clippy::expect_used)]

use std::process::Command;

mod common;

#[test]
fn checker_lowering_and_verifier_agree_on_parameter_modes() {
    let files = common::axi_files(&["tests/fixtures"], &[]);
    let results = common::par_map(&files, |path| {
        let out = Command::new(env!("CARGO_BIN_EXE_axionc"))
            .args(["--emit", "arg-modes"])
            .arg(path)
            .output()
            .unwrap();
        let s = String::from_utf8_lossy(&out.stdout).to_string();
        let summary = s.lines().find(|l| l.starts_with("arg-modes:"))?;
        let heap: usize = summary
            .split_whitespace()
            .nth(1)
            .and_then(|n| n.parse().ok())
            .unwrap_or(0);
        let name = path.file_name().unwrap().to_string_lossy().to_string();
        let bad: Vec<String> = s
            .lines()
            .filter(|l| {
                let mut w = l.split_whitespace();
                let kinds = w.next().unwrap_or("");
                let func = w.next().unwrap_or("");
                kinds.contains("untracked") || (kinds.contains("stricter") && !func.contains("$$"))
            })
            .map(|l| format!("{name}: {l}"))
            .collect();
        Some((heap, bad))
    });
    let checked = results.iter().flatten().count();
    let heap: usize = results.iter().flatten().map(|(h, _)| h).sum();
    let bad: Vec<String> = results.into_iter().flatten().flat_map(|(_, b)| b).collect();
    assert!(
        bad.is_empty(),
        "parameter-mode disagreements:\n{}",
        bad.join("\n")
    );
    assert!(
        checked > 300 && heap > 2000,
        "arg-modes covered too little: {checked} files, {heap} heap params"
    );
}
