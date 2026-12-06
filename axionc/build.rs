// A build script: panicking (via unwrap/expect) IS the correct failure path.
#![allow(clippy::unwrap_used, clippy::expect_used)]
//! Builds the Rust native-runtime staticlib (`axion-rt`, docs/rust-runtime-port.md) and hands its
//! path to the compiler via `AXION_RT_LIB`, so `llvm.rs` can `include_bytes!` it and link it into
//! `--release` executables. `axion-rt` IS the whole runtime now (the C is fully ported + gone), and
//! the `--dev` Cranelift JIT links the same crate as an rlib dependency — one runtime for both
//! backends. This staticlib build is heap-stats-free (zero alloc-path overhead); the `--dev` rlib
//! enables `heap-stats`. Only for native, non-wasm builds — the wasm playground has no backend.

use std::path::PathBuf;
use std::process::Command;

fn main() {
    // The wasm playground interprets programs on two stacks: the browser's own call stack (its
    // limit, about a thousand levels of recursion, is the browser's: web/index.html catches it)
    // and the module's stack in linear memory, 1 MiB by default, which ran out at about the same
    // depth. 16 MiB leaves the browser's limit the one met first; Rust lays this stack out first
    // in memory, so the interpreter can still tell how much is left (`interp::eval`) and stops
    // cleanly where a browser allows deeper calls.
    if std::env::var("CARGO_CFG_TARGET_ARCH").as_deref() == Ok("wasm32") {
        println!("cargo:rustc-link-arg=-zstack-size={}", 16 << 20);
    }
    // Only the native backends link the runtime; the wasm build has none.
    if std::env::var_os("CARGO_FEATURE_NATIVE").is_none() {
        return;
    }
    if std::env::var("CARGO_CFG_TARGET_ARCH").as_deref() == Ok("wasm32") {
        return;
    }

    let manifest = PathBuf::from(std::env::var("CARGO_MANIFEST_DIR").unwrap());
    let rt = manifest.parent().unwrap().join("axion-rt");
    let out = PathBuf::from(std::env::var("OUT_DIR").unwrap());
    let rt_target = out.join("rt-target");
    let cargo = std::env::var("CARGO").unwrap_or_else(|_| "cargo".into());

    let status = Command::new(&cargo)
        .arg("build")
        .arg("--release")
        .arg("--manifest-path")
        .arg(rt.join("Cargo.toml"))
        .arg("--target-dir")
        .arg(&rt_target)
        // The runtime is linked into programs for this machine, and is looked for under
        // `release/` below: a target set for the outer build (Nix's buildRustPackage sets one)
        // would put it under `<triple>/release/`.
        .env_remove("CARGO_BUILD_TARGET")
        .status()
        .expect("failed to invoke cargo to build axion-rt");
    assert!(status.success(), "axion-rt staticlib build failed");

    let lib = rt_target.join("release").join("libaxion_rt.a");
    assert!(
        lib.exists(),
        "axion-rt staticlib not found at {}",
        lib.display()
    );
    println!("cargo:rustc-env=AXION_RT_LIB={}", lib.display());

    println!("cargo:rerun-if-changed={}", rt.join("src/lib.rs").display());
    println!("cargo:rerun-if-changed={}", rt.join("Cargo.toml").display());
    println!(
        "cargo:rerun-if-changed={}",
        manifest.join("src/bigint.rs").display()
    );
}
