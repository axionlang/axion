//! "Compile it or explain why": every program in the corpus either compiles natively, or the
//! native build says why with an error code (a type error, AX0916 for a `main` that depends on
//! something outside the native subset, AX0918 for a construct native code does not compile yet,
//! …). A native build that fails with no code (`'main' must be a native function`) is a gap
//! this test reports, so a new way of leaving the native subset cannot appear unexplained.
//! `--check` stops before clang and never runs the program, so the sweep is cheap.
#![allow(clippy::unwrap_used, clippy::expect_used)]

use std::process::Command;

mod common;

#[test]
fn every_native_build_compiles_or_says_why() {
    let files = common::axi_files(
        &[
            "tests/fixtures",
            "../examples",
            "../examples/pass",
            "../examples/axmpv",
        ],
        &[],
    );
    assert!(files.len() > 300, "corpus not found");
    let gaps: Vec<String> = common::par_map(&files, |path| {
        let mut gaps = Vec::new();
        for backend in [vec!["--release"], vec!["--backend", "cranelift"]] {
            let out = Command::new(env!("CARGO_BIN_EXE_axionc"))
                .arg("--check")
                .args(&backend)
                .arg(path)
                .stdin(std::process::Stdio::null())
                .output()
                .unwrap();
            if out.status.success() {
                continue;
            }
            let text = format!(
                "{}{}",
                String::from_utf8_lossy(&out.stdout),
                String::from_utf8_lossy(&out.stderr)
            );
            if !text.contains("error[AX") {
                let first = text.lines().find(|l| !l.trim().is_empty()).unwrap_or("");
                gaps.push(format!(
                    "{} ({}): {first}",
                    path.display(),
                    backend.join(" ")
                ));
            }
        }
        gaps
    })
    .into_iter()
    .flatten()
    .collect();
    assert!(
        gaps.is_empty(),
        "native builds that fail without saying why (no error code):\n{}",
        gaps.join("\n")
    );
}
