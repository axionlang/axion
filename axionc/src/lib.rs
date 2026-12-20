//! `axionc` — Axion's compiler (§17–18).
//!
//! Pipeline: source `.axi` → lexer (logos) → layout → parser → checking
#![allow(unreachable_pub)]
#![allow(
    clippy::cast_possible_truncation,
    clippy::cast_possible_wrap,
    clippy::cast_sign_loss,
    clippy::multiple_crate_versions,
    clippy::clone_on_ref_ptr,
    clippy::assigning_clones,
    clippy::option_if_let_else,
    let_underscore_drop,
    unused_qualifications
)]
// i64-everywhere ABI: casts are intentional
// `#[cfg(test)]` unit modules use `unwrap`/`expect` (a failing assert IS the test
// result); relax only under the test profile so production code stays strict.
#![cfg_attr(
    test,
    allow(clippy::unwrap_used, clippy::expect_used, clippy::redundant_pub_crate)
)]
// A `--no-default-features` (wasm) build compiles out the CLI + native backends, leaving
// their support code (Emit/Backend, codegen helpers, core IR) legitimately unused. Waive
// dead-code warnings there; the native/default build keeps full checking.
#![cfg_attr(not(feature = "native"), allow(dead_code))]
//! (names + linearity + Auto-Drop) → type inference (HM) → interpreter.
//! Diagnostics with stable `AXnnnn` codes (§8), as text or JSON.
//!
//! Usage:
//!   axionc <file.axi>                compile and run
//!   axionc --check <file.axi>        compile only (parse + typecheck)
//!   axionc --emit json <file>        diagnostics as JSON
//!   axionc --emit effects <file>     each function, pure or with effects (and through which calls)
//!   axionc --explain AX0001          explain an error code

// The AST model and some diagnostic utilities are deliberately ahead
// of what the walking skeleton consumes (they grow in later phases).
// Compiler internals stay private `mod`: both the `axionc` CLI (`run_cli`) and the
// `axion-lsp` server (`lsp`) live INSIDE this crate and reach them via `crate::`,
// so nothing here is published API — no pub-doc obligations.
#[allow(dead_code)]
mod ast;
mod bce;
mod bigint;
mod builtins;
mod check;
#[cfg(feature = "native")]
mod codegen;
mod codegen_tv;
mod contracts;
mod copyreuse;
mod core;
mod delta;
pub mod fxhash;
mod lint;
mod model_trace;
pub mod ownership;
mod strbuild;
mod verify;
// `Diagnostic` is re-exported (public API of the engine); its fields carry inline
// comments rather than rustdoc, and its builder methods are used fluently, so waive
// the doc / must-use requirements that only apply now that it is public.
#[allow(dead_code, missing_docs, clippy::return_self_not_must_use)]
mod diag;
mod effects_report;
mod evalorder;
#[cfg(feature = "native")]
mod ffi;
mod ffi_audit;
mod infer;
mod interp;
mod layout;
mod letlift;
mod levels;
mod lexer;
#[cfg(feature = "native")]
mod llvm;
mod par;
mod parser;
mod pmap;
mod pure;
mod refine;
mod simd;
mod total;
#[cfg(feature = "wasm")]
mod wasm;

/// The salsa incremental query engine (§8), gated behind the `salsa` feature.
#[cfg(feature = "salsa")]
pub mod db;

/// The lossless rowan CST (§8), gated behind the `cst` feature.
#[cfg(feature = "cst")]
pub mod cst;
pub mod format;

/// The Language Server (`axion-lsp`), gated behind the `lsp` cargo feature so the
/// default build stays free of the tokio/tower-lsp async dependency tree.
#[cfg(feature = "lsp")]
pub mod lsp;

#[cfg(test)]
mod props;
#[cfg(test)]
mod session;

/// Re-exported so the engine's public `Vec<Diagnostic>` returns are nameable.
pub use diag::Diagnostic;
use diag::Diagnostics;
use lexer::LineMap;
use std::process::ExitCode;

#[derive(PartialEq)]
enum Emit {
    Text,
    Json,
    Drops,
    InPlace,
    Arenas,
    Core,
    Delta,
    Ownership,
    Verify,
    ModelTrace,
    RefineCerts,
    SctCerts,
    CoverCerts,
    Contracts,
    CodegenTv,
    CodegenTvClif,
    RetAlias,
    ExtractTags,
    TagCheck,
    TagLowerCheck,
    ArgModes,
    Ffi,
    Effects,
    Clif,
    Llvm,
}

#[derive(PartialEq)]
enum Backend {
    Interp,
    Cranelift,
    Llvm,
}

/// The program's command-line arguments — everything after a `--` separator on the
/// `axionc` command line (e.g. `axionc pass.axi -- show github` → `["show","github"]`).
/// Read by the interpreter and the Cranelift JIT via `getArgs`; a standalone
/// `--release` binary instead reads its own `argv` through C `main`/`axion_set_args`.
/// Set once by `run_cli`.
pub static PROG_ARGS: std::sync::OnceLock<Vec<String>> = std::sync::OnceLock::new();

/// Entry point for the `axionc` CLI: parses arguments, then compiles/checks/runs the
/// given `.axi` file on the selected backend.
/// `axionc fmt [--check] [--stdout] <file>…` — format Axión source over the lossless CST.
/// Default: rewrite each file in place (only if it changed). `--check`: report files that would
/// change and exit non-zero (CI gate). `--stdout`: print the formatted result instead of writing.
/// A file that does not parse cleanly is SKIPPED (left untouched), not treated as a failure.
#[cfg(feature = "native")]
fn run_fmt(args: &[String]) -> ExitCode {
    let mut check = false;
    let mut to_stdout = false;
    let mut files: Vec<&str> = Vec::new();
    for a in args {
        match a.as_str() {
            "--check" => check = true,
            "--stdout" => to_stdout = true,
            f => files.push(f),
        }
    }
    if files.is_empty() {
        eprintln!("usage: axionc fmt [--check] [--stdout] <file.axi>…");
        return ExitCode::from(2);
    }
    let mut would_change = 0u32;
    let mut failed = false;
    for f in files {
        let src = match std::fs::read_to_string(f) {
            Ok(s) => s,
            Err(e) => {
                eprintln!("fmt: {f}: {e}");
                failed = true;
                continue;
            }
        };
        let Some(formatted) = format::format_src(&src) else {
            if !to_stdout {
                eprintln!("fmt: {f}: skipped (does not parse cleanly)");
            }
            continue;
        };
        if to_stdout {
            print!("{formatted}");
            continue;
        }
        if formatted != src {
            would_change += 1;
            if check {
                eprintln!("fmt: {f}: would reformat");
            } else if let Err(e) = std::fs::write(f, &formatted) {
                eprintln!("fmt: {f}: {e}");
                failed = true;
            } else {
                eprintln!("fmt: {f}: formatted");
            }
        }
    }
    if failed || (check && would_change > 0) {
        ExitCode::FAILURE
    } else {
        ExitCode::SUCCESS
    }
}

/// The `axionc` command-line entry point: parse flags, run the requested backend/emit mode (or the
/// `fmt` subcommand), and return the process exit code. It lives in the library so the `axionc`
/// and `axion-lsp` binaries share the compiler crate. Native only: it drives the Cranelift/LLVM
/// backends and the FFI runtime.
#[cfg(feature = "native")]
pub fn run_cli() -> ExitCode {
    let args: Vec<String> = std::env::args().skip(1).collect();
    if args.first().map(|s| s.as_str()) == Some("fmt") {
        return run_fmt(&args[1..]);
    }
    let mut check_only = false;
    let mut check_coherence = false;
    let mut backend = Backend::Interp;
    let mut emit = Emit::Text;
    let mut path: Option<String> = None;
    let mut fuse = false;
    let mut no_verify = false;
    let mut allow_leaks = false;
    let mut certified = false;
    let mut no_ffi = false;
    let mut out_path: Option<String> = None;

    let mut prog_args: Vec<String> = Vec::new();
    let mut i = 0;
    while i < args.len() {
        match args[i].as_str() {
            // everything after `--` is the compiled program's argv (§pass), not an
            // axionc flag. Captured for the interpreter/Cranelift; the --release
            // binary also receives it via the exec below.
            "--" => {
                prog_args = args[i + 1..].to_vec();
                break;
            }
            "--check" => check_only = true,
            "--check-coherence" => check_coherence = true,
            "--fuse" => fuse = true,
            "--no-verify" => no_verify = true,
            "--allow-leaks" => allow_leaks = true,
            "--certified" => certified = true,
            "--no-ffi" => no_ffi = true,
            "--release" => backend = Backend::Llvm,
            "-o" | "--output" => {
                i += 1;
                match args.get(i) {
                    Some(p) => {
                        out_path = Some(p.clone());
                        backend = Backend::Llvm; // only the native --release path emits a binary
                    }
                    None => {
                        eprintln!("-o expects an output path");
                        return ExitCode::FAILURE;
                    }
                }
            }
            "--backend" => {
                i += 1;
                match args.get(i).map(|s| s.as_str()) {
                    Some("cranelift") => backend = Backend::Cranelift,
                    Some("llvm") => backend = Backend::Llvm,
                    Some("interp") => backend = Backend::Interp,
                    _ => {
                        eprintln!("--backend expects 'cranelift', 'llvm' or 'interp'");
                        return ExitCode::from(2);
                    }
                }
            }
            "--emit" => {
                i += 1;
                match args.get(i).map(|s| s.as_str()) {
                    Some("json") => emit = Emit::Json,
                    Some("drops") => emit = Emit::Drops,
                    Some("inplace") => emit = Emit::InPlace,
                    Some("arenas") => emit = Emit::Arenas,
                    Some("core") => emit = Emit::Core,
                    Some("delta") => emit = Emit::Delta,
                    Some("ownership") => emit = Emit::Ownership,
                    Some("verify") => emit = Emit::Verify,
                    Some("model-trace") => emit = Emit::ModelTrace,
                    Some("refine-certs") => emit = Emit::RefineCerts,
                    Some("sct-certs") => emit = Emit::SctCerts,
                    Some("cover-certs") => emit = Emit::CoverCerts,
                    Some("contracts") => emit = Emit::Contracts,
                    Some("codegen-tv") => emit = Emit::CodegenTv,
                    Some("codegen-tv-clif") => emit = Emit::CodegenTvClif,
                    Some("ret-alias") => emit = Emit::RetAlias,
                    Some("extract-tags") => emit = Emit::ExtractTags,
                    Some("tag-check") => emit = Emit::TagCheck,
                    Some("tag-lower-check") => emit = Emit::TagLowerCheck,
                    Some("arg-modes") => emit = Emit::ArgModes,
                    Some("ffi") => emit = Emit::Ffi,
                    Some("effects") => emit = Emit::Effects,
                    Some("clif") => emit = Emit::Clif,
                    Some("llvm") => emit = Emit::Llvm,
                    _ => {
                        eprintln!(
                            "--emit expects 'json', 'drops', 'inplace', 'arenas', 'core', 'delta', 'ownership', 'verify', 'ret-alias', 'extract-tags', 'arg-modes', 'ffi', 'effects', 'clif' or 'llvm'"
                        );
                        return ExitCode::from(2);
                    }
                }
            }
            "--explain" => {
                i += 1;
                let code = args.get(i).cloned().unwrap_or_default();
                return explain(&code);
            }
            "-h" | "--help" => {
                print_usage();
                return ExitCode::SUCCESS;
            }
            other => {
                if other.starts_with('-') {
                    eprintln!("unknown option: {other}");
                    return ExitCode::from(2);
                }
                path = Some(other.to_string());
            }
        }
        i += 1;
    }

    // Publish the program's argv for the interpreter/Cranelift `getArgs`.
    let _ = PROG_ARGS.set(prog_args);

    // M5 — the `--certified` build mode. It makes the memory-safety guarantee's
    // load-bearing configuration explicit and enforced: the drop-balance verifier
    // (AX0910 corruption + AX0911 leaks, and the AX0912 native-alias floor) MUST run
    // with NO bypass. So `--certified` is incompatible with the escape hatches, and it
    // only certifies a NATIVE build (interp does no manual reclamation — there is
    // nothing to certify). On success the build is stamped (see the gate below). This
    // closes the one unconditional hole in the top-level theorem (metatheory/GUARANTEE.md
    // §5): a certified artifact provably went through the verifier.
    let native_build = emit == Emit::Clif
        || emit == Emit::Llvm
        || backend == Backend::Cranelift
        || backend == Backend::Llvm;
    if certified {
        if no_verify || allow_leaks {
            eprintln!(
                "--certified refuses verification bypass flags: remove --no-verify/--allow-leaks \
                 (a certified build must pass the full drop-balance verifier — AX0910 + AX0911)"
            );
            return ExitCode::from(2);
        }
        if check_only {
            eprintln!(
                "--certified certifies a NATIVE build's reclamation, not a --check-only run; \
                 use it with --release, -o <exe>, or --backend cranelift/llvm"
            );
            return ExitCode::from(2);
        }
        if !native_build {
            eprintln!(
                "--certified applies to native builds only (the interpreter does no manual \
                 reclamation, so there is nothing to certify); use --release, -o <exe>, or \
                 --backend cranelift/llvm"
            );
            return ExitCode::from(2);
        }
    }

    let path = match path {
        Some(p) => p,
        None => {
            print_usage();
            return ExitCode::from(2);
        }
    };

    let src = match std::fs::read_to_string(&path) {
        Ok(s) => s,
        Err(e) => {
            eprintln!("could not read {path}: {e}");
            return ExitCode::from(2);
        }
    };

    let lines = LineMap::new(&src);
    let mut diags = Diagnostics::new();
    if emit == Emit::RefineCerts {
        // every refinement proof's certificate, as Lean `example`s for `AxionRefine.check`
        // (metatheory/refine-trace.sh): the same check `prepare_for_check_with` runs
        let Some(mut module) = parse_source(&src, &mut diags) else {
            return ExitCode::FAILURE;
        };
        resolve_imports_with(&mut module, &path, &mut diags, &disk_import_resolver);
        contracts::attach(&mut module, &mut diags);
        let mut certs = refine::check_with(&module, &mut diags, true).certs;
        // and totality's own arithmetic (decreases, bounds, divisors), from the front end's run
        refine::collect_total_certs();
        let _ = compile_front(&src, &path, &mut Diagnostics::new());
        certs.extend(refine::take_total_certs());
        print!("{}", refine::certs_lean(&certs));
        return ExitCode::SUCCESS;
    }
    if emit == Emit::SctCerts {
        // every accepted recursive group's size-change certificate, as Lean `example`s for
        // `AxionSct.check` (metatheory/sct-trace.sh): the same check `prepare_for_check_with` runs
        total::collect_certs();
        let _ = compile_front(&src, &path, &mut diags);
        for c in total::take_certs() {
            println!("{c}");
        }
        return ExitCode::SUCCESS;
    }
    if emit == Emit::CoverCerts {
        // every accepted pattern match of a total function's coverage certificate, as Lean
        // `example`s for `AxionCover.check` (metatheory/cover-trace.sh)
        total::collect_cover_certs();
        let _ = compile_front(&src, &path, &mut diags);
        for c in total::take_cover_certs() {
            println!("{c}");
        }
        return ExitCode::SUCCESS;
    }
    if emit == Emit::Contracts {
        // every contract obligation: proven at compile time, or checked at run time
        let obligations = contract_obligations(&src, &path, &mut diags);
        print!("{}", contracts::report(&obligations, &lines));
        return ExitCode::SUCCESS;
    }
    let (module, analysis) = compile_front(&src, &path, &mut diags);

    // `--no-ffi` / `{-# NO_FFI #-}`: nothing outside what Axión checks, in any file of the program
    // (walked only when asked: it parses the program's files again)
    let pragma = has_no_ffi_pragma(&src);
    let unsafe_uses = if no_ffi || pragma || certified {
        program_unsafe_uses(&src, &path)
    } else {
        Vec::new()
    };
    if no_ffi || pragma {
        for (sp, what) in &unsafe_uses {
            diags.push(
                Diagnostic::error("AX0008", format!("{what} in a program built without FFI"))
                    .label(sp.0, sp.1, "outside what Axión checks")
                    .with_help(if pragma {
                        "the file says {-# NO_FFI #-}: remove this use, or the pragma \
                         (`axionc --emit ffi` lists the whole boundary)"
                    } else {
                        "--no-ffi refuses C imports and raw C memory: remove it, or build \
                         without --no-ffi (`axionc --emit ffi` lists the whole boundary)"
                    }),
            );
        }
    }

    // report diagnostics
    if emit == Emit::Json {
        println!(
            "{}",
            serde_json::to_string_pretty(&diags.items).unwrap_or_default()
        );
    } else if matches!(emit, Emit::Llvm | Emit::Clif) || (emit == Emit::Text && !check_only) {
        // the output is IR another tool reads (`--emit llvm > p.ll`), or the program runs and
        // stdout is its own output: a warning there would corrupt it, so the diagnostics go to
        // stderr; a hint (a suggestion, nothing wrong) waits for `--check` or the editor
        for d in diags
            .items
            .iter()
            .filter(|d| d.severity != diag::Severity::Hint)
        {
            eprint!("{}", d.render(&path, &src, &lines));
        }
    } else {
        for d in &diags.items {
            print!("{}", d.render(&path, &src, &lines));
        }
    }

    if diags.has_errors() {
        return ExitCode::FAILURE;
    }

    if emit == Emit::Drops {
        print_drops(&analysis.drops, &path, &lines);
        return ExitCode::SUCCESS;
    }
    if emit == Emit::InPlace {
        print_inplace(&analysis.inplace, &path, &lines);
        return ExitCode::SUCCESS;
    }
    if emit == Emit::Arenas {
        print_arenas(&analysis.arenas, &path, &lines);
        return ExitCode::SUCCESS;
    }

    let module = match module {
        Some(m) => m,
        None => return ExitCode::FAILURE,
    };

    if emit == Emit::Ffi {
        // The user's file as written (the analyzed module has the prelude merged in and
        // its bodies desugared); the imports come from the analyzed module so ones
        // declared in imported modules are included.
        let Some(user) = parse_source(&src, &mut Diagnostics::new()) else {
            return ExitCode::FAILURE;
        };
        // The prelude's own runtime imports are an implementation detail; list them only
        // when the user's code calls one directly.
        let prelude: crate::fxhash::HashSet<&str> = PRELUDE
            .lines()
            .filter_map(|l| l.strip_prefix("foreign "))
            .filter_map(|l| l.trim_start_matches("pure ").split_whitespace().next())
            .collect();
        let foreigns: Vec<ast::Foreign> = module
            .foreigns
            .iter()
            .filter(|f| !prelude.contains(f.name.as_str()) || ffi_audit::mentions(&user, &f.name))
            .cloned()
            .collect();
        print!(
            "{}",
            ffi_audit::report(&user, &foreigns, &path, |o| lines.pos(o))
        );
        return ExitCode::SUCCESS;
    }

    if emit == Emit::Effects {
        // the user's own functions, as written and in source order; the analysis reads the
        // analyzed module, so a call into an import or the prelude is followed to its primitive
        let Some(user) = parse_source(&src, &mut Diagnostics::new()) else {
            return ExitCode::FAILURE;
        };
        let funcs: Vec<(String, usize)> = user
            .funcs
            .iter()
            .map(|f| (f.name.clone(), f.span.0))
            .collect();
        let effects = effects_report::Effects::of(&module);
        print!(
            "{}",
            effects_report::report(&funcs, &effects, &path, |o| lines.pos(o))
        );
        return ExitCode::SUCCESS;
    }

    // spans of the `RecordUpd`s eligible for in-place mutation (Linear Elision, §2),
    // which the backends use to mutate the block instead of alloc+copy.
    let inplace: crate::fxhash::HashSet<(usize, usize)> =
        analysis.inplace.iter().map(|ip| ip.span).collect();
    // the program lowered to Core: lowering is deterministic, so a native build lowers once and
    // the entry checks, the verifier and the backend all read the same Core (`native_lowered`)
    let lower = || {
        core::lower_with(
            &module,
            &inplace,
            &analysis.makecon_tys,
            &analysis.array_tys,
            &analysis.integer_lits,
            &analysis.consume_native_exempt,
            &analysis.where_ret_tys,
            &analysis.where_param_tys,
            &analysis.arrows,
            fuse,
        )
    };

    // --- Axion Core IR: dump da baixada ANF (partilhada pelos backends) ---
    if check_coherence {
        // Δ-3 coherence cross-check (report-only): the emitted Core's drop
        // classification/anchors must agree with the front-end DropPoints
        // (`check.rs`) that the LSP ownership overlay surfaces. This is a
        // NON-soundness regression guard — the soundness judgment is the
        // drop-balance verifier (`--emit verify`, default-on AX0910/AX0911).
        let lowered = lower();
        let errs = delta::check_drop_coherence(
            &lowered.fns,
            &lowered.borrow_args,
            &lowered.recinfo,
            &analysis.drops,
        );
        if errs.is_empty() {
            println!("Δ ok: the Core's drops agree with the front-end DropPoints.");
            return ExitCode::SUCCESS;
        }
        for e in &errs {
            // Δ-5: span-ful diagnostics — the violation's anchor rendered
            // `path:line:col` plus the source line, like the front-end diags.
            match e.span {
                Some(sp) if sp != core::NO_SPAN => {
                    let (l, c) = lines.pos(sp.0);
                    let line = src.lines().nth(l.saturating_sub(1)).unwrap_or("");
                    eprintln!("Δ {}: {}  @ {path}:{l}:{c}: {line}", e.func, e.msg);
                }
                _ => eprintln!("Δ {}: {}", e.func, e.msg),
            }
        }
        eprintln!("Δ FAILED: {} coherence violation(s).", errs.len());
        return ExitCode::FAILURE;
    }

    if emit == Emit::Core {
        // Δ-2: the annotated dump — `core::dump` plus the live-resource env
        // (Δ) on every `let`/`ret` (report-only; same output shape as `dump`
        // for unannotated lines).
        let lowered = lower();
        print!(
            "{}",
            delta::dump_annotated(&lowered.fns, &lowered.borrow_args, &lowered.recinfo)
        );
        return ExitCode::SUCCESS;
    }

    if emit == Emit::Verify {
        // Drop-balance verifier (translation validation): re-derives the linear-resource
        // discipline over the FINAL drop-inserted Core and reports any double-free /
        // use-after-free / unbalanced / leak. A soundness net under Auto-Drop.
        let lowered = lower();
        let mut findings = verify::verify(&lowered);
        // (as the native build does: a finding in code that never runs is shown, not counted)
        let dead = never_running(&module, &lowered.fns);
        for f in findings.iter().filter(|f| dead.contains(&f.func)) {
            println!("never runs: {:?} `{}` in `{}`", f.cat, f.var, f.func);
        }
        findings.retain(|f| !dead.contains(&f.func));
        let corruption = findings.iter().filter(|f| f.cat.is_corruption()).count();
        let leaks = findings.len() - corruption;
        for f in &findings {
            println!(
                "{:?}: `{}` in `{}` @{}..{}",
                f.cat, f.var, f.func, f.span.0, f.span.1
            );
        }
        if corruption == 0 {
            println!("ok: no corruption findings ({leaks} leak note(s))");
        } else {
            println!("FAIL: {corruption} corruption finding(s)");
        }
        return if corruption == 0 {
            ExitCode::SUCCESS
        } else {
            ExitCode::FAILURE
        };
    }

    if emit == Emit::ModelTrace {
        // M2 whole-fragment bridge: translate each in-AxionMove-fragment function's final Core
        // into a Lean `AxionMove.Expr` and emit `example : AxionMove.acceptsL <T> = <verdict> :=
        // by rfl`, so the proven executable model verdict is machine-checked against the real
        // verifier across the whole fragment (metatheory/bridge.sh appends this to AxionMove.lean).
        let lowered = lower();
        let dead = never_running(&module, &lowered.fns);
        print!("{}", model_trace::emit_model_trace(&lowered, &dead));
        return ExitCode::SUCCESS;
    }

    if emit == Emit::CodegenTv {
        // M3: codegen reclamation-preservation translation validation. Independently compute the
        // reclamation the Core `Drop` sites require and the reclamation the emitted LLVM IR actually
        // performs, and check they match 1:1 (no dropped/duplicated/invented/mis-keyed frees).
        // expected and observed are derived from the same Core
        let lowered = lower();
        let ir = match llvm::emit_ir(&module, lowered.fns.clone()) {
            Ok(ir) => ir,
            Err(e) => {
                eprintln!("llvm: {e}");
                return ExitCode::FAILURE;
            }
        };
        print!("{}", codegen_tv::report(&lowered, &ir));
        return if codegen_tv::check(&lowered, &ir).is_empty() {
            ExitCode::SUCCESS
        } else {
            ExitCode::FAILURE
        };
    }

    if emit == Emit::CodegenTvClif {
        // M3 for the Cranelift `--dev` backend: the same reclamation-preservation TV, over the
        // emitted CLIF. Lower ONCE and feed the same Core to both EXPECTED and the CLIF emitter, so
        // any discrepancy is a real lowering fault (dropped/duplicated/invented/mis-keyed free).
        let lowered = lower();
        let (clif, fn_names, reclaim) =
            match codegen::emit_ir_tv(&lowered, core::RecordInfo::build(&module)) {
                Ok(t) => t,
                Err(e) => {
                    eprintln!("cranelift: {e}");
                    return ExitCode::FAILURE;
                }
            };
        print!(
            "{}",
            codegen_tv::report_clif(&lowered, &clif, &fn_names, &reclaim)
        );
        return if codegen_tv::check_clif(&lowered, &clif, &fn_names, &reclaim).is_empty() {
            ExitCode::SUCCESS
        } else {
            ExitCode::FAILURE
        };
    }

    if emit == Emit::RetAlias {
        // R-1 (docs/call-site-ownership.md): the whole-value param-return relation. Report-only
        // — a debug view of the analysis that the future call-site ownership pass (R-2) will
        // consume. One line per function that may return a parameter, with the param indices.
        let lowered = lower();
        let summary = verify::ret_alias_summary(&lowered.fns);
        let mut rows: Vec<(String, Vec<usize>)> = summary
            .into_iter()
            .map(|(f, ps)| {
                let mut v: Vec<usize> = ps.into_iter().collect();
                v.sort_unstable();
                (f, v)
            })
            .collect();
        rows.sort();
        for (f, ps) in &rows {
            let list = ps
                .iter()
                .map(usize::to_string)
                .collect::<Vec<_>>()
                .join(",");
            println!("{f}: {{{list}}}");
        }
        println!(
            "ret-alias: {} function(s) may return a parameter",
            rows.len()
        );
        return ExitCode::SUCCESS;
    }

    if emit == Emit::ExtractTags {
        // docs/safety-model-spike.md (Option B, Step 1): the explicit ExtractOp tags, chosen by the
        // intra-procedural container-liveness rule. READ-ONLY — a measurement view the future
        // tag-checker (Step 2) and the lowering (Step 3) will consume. One line per heap-field
        // `case`-extraction, plus a summary of how many sites the intra rule tags confidently vs.
        // how many hinge on a callee (the interprocedural summary).
        let lowered = lower();
        let facts = core::classify_extractions(
            &lowered.fns,
            &module,
            &lowered.recinfo,
            &lowered.borrow_args,
            &lowered.param_keys,
        );
        let (mut mv, mut br, mut cp, mut ip, mut rz) = (0usize, 0usize, 0usize, 0usize, 0usize);
        for ff in &facts {
            match ff.tag {
                core::ExtractOp::MoveOut => mv += 1,
                core::ExtractOp::BorrowRef => br += 1,
                core::ExtractOp::ExplicitCopy => cp += 1,
            }
            if ff.interproc {
                ip += 1;
                if ff.ba_resolvable {
                    rz += 1;
                }
            }
            println!(
                "{}: {} {}.{} (slot {}){}",
                ff.func,
                ff.tag.as_str(),
                ff.con,
                ff.field,
                ff.slot,
                if ff.interproc {
                    if ff.ba_resolvable {
                        "  [needs-interproc: resolvable by borrow-args]"
                    } else {
                        "  [needs-interproc: closure/builtin]"
                    }
                } else {
                    ""
                }
            );
        }
        println!(
            "extract-tags: {} extraction(s) — MoveOut {mv}, BorrowRef {br}, ExplicitCopy {cp}; \
             {ip} hinge on a callee — of those {rz} are already resolvable by the existing \
             borrow-args summary (deep lever = wiring), {} genuinely need more (closure/builtin)",
            facts.len(),
            ip - rz
        );
        return ExitCode::SUCCESS;
    }

    if emit == Emit::TagCheck {
        // docs/safety-model-spike.md (Option B, Step 2): the tag-checker as a SECOND OPINION —
        // report every site that DROPS a value the ExtractOp tags prove is a borrow. Empty on the
        // ASan-clean corpus (faithful); fires on the Integer grab-via-case reuse where AX0910 is
        // blind (strictly stronger). NON-gating; Step 3 flips it to the sole authority.
        let lowered = lower();
        let facts = core::classify_extractions(
            &lowered.fns,
            &module,
            &lowered.recinfo,
            &lowered.borrow_args,
            &lowered.param_keys,
        );
        let viol = core::tag_check(&lowered.fns, &facts);
        for v in &viol {
            println!(
                "tag-check VIOLATION: {} frees `{}`'s field (via `{}`) {} times — double-free",
                v.func, v.scrut, v.callee, v.count
            );
        }
        println!("tag-check: {} violation(s)", viol.len());
        return ExitCode::SUCCESS;
    }

    if emit == Emit::ArgModes {
        // Ownership IR, call-argument layer: does each heap parameter mean the same thing to the
        // checker (what callers were checked against), to lowering (borrowed set / `%1`), and to
        // the verifier (how it seeds the parameter)? Read-only; lists every disagreement.
        let lowered = lower();
        print!("{}", arg_modes_report(&lowered, &analysis.caller_mults));
        return ExitCode::SUCCESS;
    }

    if emit == Emit::TagLowerCheck {
        // docs/safety-model-spike.md Phase A: prove the ExtractOp tags are FAITHFUL to what the
        // `case_arms` lowering already emits, before letting the tags DRIVE lowering. Read-only.
        // First invariant: a BorrowRef field is not independently dropped (the owner frees it).
        let lowered = lower();
        let facts = core::classify_extractions(
            &lowered.fns,
            &module,
            &lowered.recinfo,
            &lowered.borrow_args,
            &lowered.param_keys,
        );
        let div = core::tag_lowering_check(&lowered.fns, &facts);
        for d in &div {
            println!(
                "tag-lower divergence: {} `{}` tagged {} but {}",
                d.func,
                d.field,
                d.tag.as_str(),
                d.reason
            );
        }
        println!("tag-lower-check: {} divergence(s)", div.len());
        return ExitCode::SUCCESS;
    }

    if emit == Emit::Ownership {
        // What the compiler decided about each heap value of the user's functions — created,
        // lent, moved, copied (and why), returned, freed — read off the FINAL Core through the
        // Δ judgment (report-only).
        let lowered = lower();
        let trace = delta::ownership_trace(&lowered.fns, &lowered.borrow_args, &lowered.recinfo);
        let spans: Vec<ast::Span> = lowered
            .fns
            .iter()
            .map(|f| delta::first_span(&f.body))
            .collect();
        let rep = ownership::report(&trace, &spans, &src);
        print!("{}", ownership::render(&rep, &lines));
        return ExitCode::SUCCESS;
    }

    if emit == Emit::Delta {
        // Δ-4: the per-function resource-life facts the annotated dump cannot
        // show (drops in the judged Core, never-used `%1` params, coherence
        // agreement). Report-only debug view; the SOUNDNESS gate is the
        // drop-balance verifier (`--emit verify`), the coherence guard is
        // `--check-coherence`.
        let lowered = lower();
        print!(
            "{}",
            delta::dump_delta(
                &lowered.fns,
                &lowered.borrow_args,
                &lowered.recinfo,
                &analysis.drops,
                &lines,
                &src,
            )
        );
        return ExitCode::SUCCESS;
    }

    // Drop-balance verifier (default-on, translation validation): before ANY native
    // backend emits code, prove the Auto-Drop output frees each heap resource exactly once
    // and never after free. A corruption finding is a soundness violation in the
    // reclamation pass — refuse to emit rather than produce a double-free / use-after-free.
    // `--no-verify` bypasses it (an escape hatch for a suspected false positive; it does
    // NOT make the program safe, it only silences the gate). Interp is not gated — it does
    // no manual reclamation. The `--emit core/drops/delta/verify` inspection modes returned
    // earlier, so they are unaffected.
    // A native build compiles from `main`: when the lowering left `main` out (it, or something
    // it calls, is outside the native subset), say why, down to the function and the reason
    // (AX0916), or that there is no `main` at all (AX0917). Not for `--emit llvm`/`clif`, which
    // print the IR of whatever is native, `main` or not.
    let mut native_lowered: Option<core::Lowered> = None;
    if native_build && !matches!(emit, Emit::Clif | Emit::Llvm) {
        let lowered = &*native_lowered.get_or_insert_with(lower);
        if let Some(d) = native_entry_problem(&module, lowered, &src) {
            eprint!("{}", d.render(&path, &src, &lines));
            return ExitCode::FAILURE;
        }
        if let Some(d) = native_unsupported(&module, lowered) {
            eprint!("{}", d.render(&path, &src, &lines));
            return ExitCode::FAILURE;
        }
    }
    if !no_verify && native_build {
        // Interim guard (pending the arrow-ownership arc): reject an element-aliasing
        // borrower (`filter`/`take`/…) instantiated at a HEAP element type — the native
        // backend would double-free the shared element. Sound-by-construction: a clean
        // rejection instead of a silent UAF. Interp is not gated (it reclaims via Rust
        // Drop, no aliasing hazard).
        let heap_alias = heap_alias_violations(&module, &analysis.makecon_tys);
        // NOTE: `uncons`-shaped PEEL deconstructors over a heap element (which MOVE their list and
        // return the head in an `(a, List a)` tuple) are NO LONGER gated — the case-lowering now
        // reclaims the moved-out tuple element soundly (a tail-ordered whole-tuple deep-drop when
        // the head is borrowed, a `axion_drop_tuple$…_skip_N` when it is moved out or a heap
        // sibling is discarded), so they compile + run leak-free on both native backends. Only the
        // element-ALIASING borrowers (`filter`/`take`/`head`/`last`, above) remain rejected.
        if !heap_alias.is_empty() {
            for (name, span) in &heap_alias {
                let d = Diagnostic::error(
                    "AX0912",
                    format!("`{name}` cannot be compiled soundly over a heap element type"),
                )
                .label(
                    span.0,
                    span.1,
                    "the native backend cannot reclaim this list function's extracted heap element \
                     soundly at this element type",
                )
                .with_help(
                    "two cases reach this gate. (1) A function that destructures a BORROWED list \
                     (param not `%1`) and returns a heap element aliases it — the caller frees the \
                     input AND the aliasing result → a double-free. Fix: mark the list parameter \
                     `%1` so it CONSUMES the list (the element becomes a genuine move, the \
                     remainder is freed), exactly how the prelude `head`/`take`/`last`/`drop` are \
                     defined; closure-taking borrowers like `filter`/`takeWhile` get this \
                     automatically via higher-order specialization. (2) The predicate is not \
                     known statically (a closure parameter, or a polymorphic lambda/predicate over \
                     a TUPLE element) — pass a named or literal predicate with a concrete type, \
                     use a `data` record element, or run on the interpreter (`axionc <file>`).",
                );
                eprint!("{}", d.render(&path, &src, &lines));
            }
            return ExitCode::FAILURE;
        }
        // A native `Array` stores each element as a raw word and owns nothing inside it:
        // `newArray` puts the same value in every slot, `getArray` hands that word out as if
        // it were a fresh value, and freeing the array frees only its block. A HEAP element
        // would therefore be leaked, or freed once per read that consumes it (a double free).
        // Interp is unaffected (Rust reclaims its values).
        if !analysis.heap_array_elems.is_empty() {
            for (span, ty) in &analysis.heap_array_elems {
                let d = Diagnostic::error(
                    "AX0914",
                    format!("an `Array` of `{ty}` cannot be compiled natively here"),
                )
                .label(
                    span.0,
                    span.1,
                    "this array operation's element type is not a concrete copyable type here \
                     (it is generic, fixed only by the function called here, or it holds a \
                     closure, an Array, a Buffer or a handle)",
                )
                .with_help(
                    "a native array owns its elements: it copies a value in when it is stored \
                     and out when it is read, and frees the ones it replaces or drops. That \
                     needs the element's concrete type at the `newArray`/`getArray`/`setArray` \
                     itself, and a type that can be copied: scalars, String, Integer, tuples and \
                     `data` types made of those. A generic function WITH a signature is cloned at \
                     each such type it is used at; give the function doing the array operation \
                     a signature, or keep closures/arrays/handles in a List. The interpreter (`axionc <file>`) runs \
                     this program as is.",
                );
                eprint!("{}", d.render(&path, &src, &lines));
            }
            return ExitCode::FAILURE;
        }
        let lowered = &*native_lowered.get_or_insert_with(lower);
        // SIMD vectors have their own representation natively (`simd.rs`): one stored where only
        // a 64-bit slot fits (a tuple/record field, a closure capture, …) cannot compile.
        if let Err((msg, span)) = simd::analyze(&lowered.fns, "main") {
            let d = Diagnostic::error("AX0915", msg)
                .label(span.0, span.1, "a vector cannot go here natively")
                .with_help(
                    "a SIMD vector (F64x4, …) is passed in vector registers, not as one 64-bit \
                     value, so natively it can be a variable, an argument or a result, but not a \
                     field of a tuple, record or constructor, a closure capture, an argument of \
                     a function value, or the result of `main`. Keep its lanes in the data \
                     structure instead (`storeF64x4` into an `Array Float`, or the `Float`s \
                     themselves). The interpreter (`axionc <file>`) runs this program as is.",
                );
            eprint!("{}", d.render(&path, &src, &lines));
            return ExitCode::FAILURE;
        }
        let mut all = verify::verify(lowered);
        // (only code that can run: a generic function whose uses were all cloned is left in the
        // program, and its lambda returning a capture it cannot copy is no bug — never called)
        let dead = never_running(&module, &lowered.fns);
        all.retain(|f| !dead.contains(&f.func));
        let corruption: Vec<_> = all.iter().filter(|f| f.cat.is_corruption()).collect();
        if !corruption.is_empty() {
            for f in &corruption {
                if f.cat == verify::Cat::Duplicated {
                    let (base, spec) = f.func.split_once('$').unwrap_or((&f.func, ""));
                    let generic = if spec.is_empty() {
                        String::new()
                    } else {
                        format!(" `{base}` is generic and is used here at `{spec}`, a heap type.")
                    };
                    let d = Diagnostic::error(
                        "AX0910",
                        format!(
                            "duplicated a linear value: `{}` in `{base}` is stored twice",
                            f.var
                        ),
                    )
                    .label(
                        f.span.0,
                        f.span.1,
                        "this hands the same heap value to two owners",
                    )
                    .with_help(format!(
                        "a heap value (String, Integer, Buffer, list, record, …) has exactly one \
                         owner, so it cannot appear twice in one structure or call.{generic} \
                         Copy it for the second use (e.g. `strAppend s \"\"` for a String), or \
                         use the function only at scalar types. The interpreter \
                         (`axionc <file>`) runs this program as is."
                    ));
                    eprint!("{}", d.render(&path, &src, &lines));
                    continue;
                }
                let what = match f.cat {
                    verify::Cat::UseAfterFree => format!(
                        "`{}` would be used after it is freed",
                        core::source_name(&f.var)
                    ),
                    verify::Cat::DoubleFree => {
                        format!("`{}` would be freed twice", core::source_name(&f.var))
                    }
                    verify::Cat::DropOfAlias => format!(
                        "`{}` points into a value that another owner frees, yet it would be freed here",
                        core::source_name(&f.var)
                    ),
                    verify::Cat::Unbalanced => {
                        "the branches that meet here disagree on what is still alive".to_string()
                    }
                    verify::Cat::WrongDropKey => {
                        format!(
                            "`{}` would be freed with the wrong destructor",
                            core::source_name(&f.var)
                        )
                    }
                    verify::Cat::TypeMismatch => format!(
                        "`{}` would be handed to code compiled for another type",
                        core::source_name(&f.var)
                    ),
                    _ => format!(
                        "the frees of `{}` do not balance here",
                        core::source_name(&f.var)
                    ),
                };
                let d = Diagnostic::error(
                    "AX0910",
                    format!(
                        "not compiled natively: {:?} of `{}` in `{}`",
                        f.cat, f.var, f.func
                    ),
                )
                .label(f.span.0, f.span.1, what)
                .with_help(
                    "the program type-checks and the interpreter (`axionc <file>`) runs it, but \
                     the drop-balance verifier found that the native code for this shape would \
                     corrupt memory, so nothing was emitted. The usual cause is a heap value \
                     (String, Integer, list, record, …) that a callee or closure frees or keeps \
                     while the caller still uses it, or a field read out of a value that is freed \
                     first. Copying the value before the second use (`strAppend s \"\"` for a \
                     String) or keeping a tuple element in a named `data` type usually avoids it. \
                     Otherwise this is a compiler limitation worth reporting with this file. \
                     `--no-verify` emits the unsafe code anyway.",
                );
                eprint!("{}", d.render(&path, &src, &lines));
            }
            return ExitCode::FAILURE;
        }
        // Tag-checker gate (docs/safety-model-spike.md, Step 3): the ExtractOp ownership tags,
        // now ENFORCED alongside AX0910. From the TYPE-based tags it catches a double-free the
        // drop_slots-gated verifier is BLIND to — the same container field extracted and freed
        // 2+ times (the Integer grab-via-case reuse). 0-false-positive over the whole ASan-clean
        // corpus (tests/tag_check.rs::tag_checker_zero_false_positives_over_corpus), so it only
        // ever rejects a genuine double-free. `--no-verify` bypasses, like the other gates.
        // A BACKSTOP today: no known program reaches it (its one trigger, the Integer grab reuse,
        // compiles since the verifier's Integer flip, tag_check.rs), and it never fired over the
        // corpus, the test suite or the fuzzer (2026-12-03). Kept because it judges from types,
        // independently of the verifier's ownership model.
        let tag_facts = core::classify_extractions(
            &lowered.fns,
            &module,
            &lowered.recinfo,
            &lowered.borrow_args,
            &lowered.param_keys,
        );
        let tag_viol = core::tag_check(&lowered.fns, &tag_facts);
        if !tag_viol.is_empty() {
            for v in &tag_viol {
                let d = Diagnostic::error(
                    "AX0913",
                    format!(
                        "unsound reclamation: `{}` frees `{}`'s field (via `{}`) {} times",
                        v.func, v.scrut, v.callee, v.count
                    ),
                )
                .label(
                    v.span.0,
                    v.span.1,
                    "the same heap field is extracted and freed more than once here",
                )
                .with_help(
                    "the ownership-tag checker proved a heap field is extracted from the same \
                     container and freed more than once — a double-free the drop-balance verifier \
                     misses over Integer fields (it classifies such a getter's result as owned). \
                     Fix: extract the field ONCE and reuse the binding (`let x = getF r in … x … x`), \
                     or copy it explicitly. Pass --no-verify to emit anyway.",
                );
                eprint!("{}", d.render(&path, &src, &lines));
            }
            return ExitCode::FAILURE;
        }
        // Leak gate (second hard guarantee): a heap resource Auto-Drop never frees. Gated
        // unless `--allow-leaks` (keeps corruption checking) or `--no-verify` (bypasses all).
        // Polymorphic-element leaks are excluded upstream (`leak_exempt`); every other leak gates,
        // in the session/parmap state machines (`*$step`) too.
        let leaks: Vec<_> = all.iter().filter(|f| verify::leak_gates(f)).collect();
        if !allow_leaks && !leaks.is_empty() {
            for f in &leaks {
                let d = Diagnostic::error(
                    "AX0911",
                    format!(
                        "memory leak: `{}` in `{}` is never freed",
                        core::source_name(&f.var),
                        f.func
                    ),
                )
                .label(
                    f.span.0,
                    f.span.1,
                    "this heap resource escapes every path without being reclaimed",
                )
                .with_help(
                    "the drop-balance verifier proved the emitted native code leaks this \
                     allocation. A common cause is a heap-producing conditional whose result is \
                     not reclaimed on every path — e.g. a nested `if`/`case` whose arms build \
                     fresh heap values but whose tail does not return a simple value (so the \
                     copy-reclaim can't place the drop). Try lifting the heap-producing \
                     `if`/`case` to a TAIL position (`let x = if … then … else … in <use x>`, \
                     or a named helper that returns it directly) so Auto-Drop can reclaim it. \
                     Otherwise pass --allow-leaks to emit anyway (still checks for corruption), \
                     or --no-verify to bypass the verifier entirely.",
                );
                eprint!("{}", d.render(&path, &src, &lines));
            }
            return ExitCode::FAILURE;
        }

        // M5 stamp: reaching here means the gate ran (native build, no bypass) and the
        // verifier found no corruption AND no leaks. Under `--certified` that is the whole
        // guarantee-bearing configuration — record it (to stderr, so a run's stdout stays
        // the program's own output).
        if certified {
            // Second, independent check: every function inside the Lean model's fragment is
            // re-checked by the model's own executable judgment (`AxionDrop.acceptsL`, proven
            // sound in Lean), not by verify.rs. A disagreement means one of the two is wrong, so
            // the build is not certified.
            let mc = model_trace::model_check(lowered, &never_running(&module, &lowered.fns));
            if !mc.disagree.is_empty() {
                eprintln!(
                    "axionc: NOT CERTIFIED {path} — the Lean-proven model checker disagrees with \
                     verify.rs on: {}. This is a compiler bug; please report it.",
                    mc.disagree.join(", ")
                );
                return ExitCode::FAILURE;
            }
            eprintln!(
                "axionc: CERTIFIED {path} — reclamation verified sound by verify.rs: no \
                 double-free/use-after-free (AX0910), no leaks (AX0911), no unsound native \
                 aliasing (AX0912); no verification bypass in effect."
            );
            if unsafe_uses.is_empty() {
                eprintln!(
                    "axionc: no FFI: no `foreign` import, raw C memory or `intToPtr` in any \
                     file of the program, so the guarantee covers all of it but the runtime."
                );
            } else {
                eprintln!(
                    "axionc: FFI: {} use(s) of C imports or raw C memory; the guarantee stops at \
                     them (`axionc --emit ffi` lists them; `--no-ffi` refuses them).",
                    unsafe_uses.len()
                );
            }
            eprintln!(
                "axionc: {} of {} functions re-checked by the Lean-proven model checker \
                 (AxionDrop.acceptsL) and accepted; the other {} are outside its fragment and \
                 rest on verify.rs alone.",
                mc.in_model,
                mc.total,
                mc.total - mc.in_model
            );
            // contracts: which are proven, and which the program checks at run time
            let mut scratch = Diagnostics::new();
            let obligations = contract_obligations(&src, &path, &mut scratch);
            if !obligations.is_empty() {
                eprint!(
                    "{}",
                    contracts::certified_summary(&obligations, &path, &lines)
                );
            }
        }
    }

    // the Core the backend compiles: the one the checks above read, or lowered now
    let mut native_fns = || native_lowered.take().map_or_else(|| lower().fns, |l| l.fns);
    // --- native --dev backend (Cranelift): IR dump or JIT+run main::Int ---
    if emit == Emit::Clif {
        match codegen::emit_ir(&module, native_fns()) {
            Ok(ir) => {
                print!("{ir}");
                return ExitCode::SUCCESS;
            }
            Err(e) => {
                eprintln!("codegen: {e}");
                return ExitCode::FAILURE;
            }
        }
    }
    // --- backend --release (LLVM): dump do IR ou compilar+correr ---
    if emit == Emit::Llvm {
        match llvm::emit_ir(&module, native_fns()) {
            Ok(ir) => {
                print!("{ir}");
                return ExitCode::SUCCESS;
            }
            Err(e) => {
                eprintln!("llvm: {e}");
                return ExitCode::FAILURE;
            }
        }
    }
    // `--check` never runs the program, whatever the backend: a native backend still
    // generates its IR (so a function outside the native subset is reported), then stops.
    if check_only && matches!(backend, Backend::Cranelift | Backend::Llvm) {
        // the same entry test the native run makes: a `main` the lowering dropped fails here too
        let fns = native_fns();
        if !fns.iter().any(|f| f.name == "main" && f.params.is_empty()) {
            eprintln!("'main' must be a native function with no parameters");
            return ExitCode::FAILURE;
        }
        let ir = if backend == Backend::Cranelift {
            codegen::emit_ir(&module, fns).map(drop)
        } else {
            llvm::emit_ir(&module, fns).map(drop)
        };
        if let Err(e) = ir {
            eprintln!("codegen: {e}");
            return ExitCode::FAILURE;
        }
        if emit == Emit::Text {
            eprintln!(
                "ok: {path} compiles (parse + typecheck + linearity + Auto-Drop + native codegen)."
            );
        }
        return ExitCode::SUCCESS;
    }
    if backend == Backend::Cranelift {
        return match codegen::run(&module, "main", native_fns()) {
            Ok(Some(n)) => {
                println!("{n}");
                ExitCode::SUCCESS
            }
            Ok(None) => ExitCode::SUCCESS, // main :: IO () — already printed
            Err(e) => {
                eprintln!("cranelift backend: {e}");
                ExitCode::FAILURE
            }
        };
    }
    if backend == Backend::Llvm {
        return match llvm::build_and_run(
            &module,
            "main",
            native_fns(),
            out_path.as_deref().map(std::path::Path::new),
        ) {
            Ok(()) => {
                if let Some(p) = &out_path {
                    eprintln!("wrote executable: {p}");
                }
                ExitCode::SUCCESS // the binary already printed the result (or was written)
            }
            Err(e) => {
                eprintln!("llvm backend (--release): {e}");
                ExitCode::FAILURE
            }
        };
    }

    if check_only {
        if emit == Emit::Text {
            eprintln!("ok: {path} compiles (parse + typecheck + linearity + Auto-Drop).");
        }
        return ExitCode::SUCCESS;
    }

    // Run the interpreter on a large-stack thread (up to its stack budget, `interp::stack_budget`)
    // so deep recursion doesn't overflow the small default stack. The whole run
    // happens inside the thread — its `Rc` values never cross the boundary.
    let result = std::thread::scope(|s| {
        std::thread::Builder::new()
            .stack_size(interp::thread_stack_size())
            .spawn_scoped(s, || {
                // running out of it ends with `axion: stack exhausted …`, as a native binary does
                #[cfg(feature = "native")]
                let _guard = axion_rt::stack_guard::enter(interp::thread_stack_size());
                interp::run(&module)
            })
            .map_err(|e| format!("spawn interp thread: {e}"))?
            .join()
            .map_err(|_| "interp thread panicked".to_string())
    });
    match result {
        Ok(Ok(())) => ExitCode::SUCCESS,
        Ok(Err(e)) => {
            // the same line the native runtime prints (`axion: division by zero`, …)
            if e.starts_with("axion: ") {
                eprintln!("{e}");
            } else {
                eprintln!("axion: {e}");
            }
            ExitCode::FAILURE
        }
        Err(_) => {
            eprintln!("interp thread panicked");
            ExitCode::FAILURE
        }
    }
}

/// Runs the front-end (lex → layout → parse → check → infer), accumulating
/// diagnostics and returning the `free`s inserted by Auto-Drop.
/// Every name in the source's `{-# TOTAL f g … #-}` pragmas (`total.rs`), each with the span of
/// the name inside the pragma. The lexer skips pragmas, so they are read off the raw source.
fn scan_total_pragmas(src: &str) -> Vec<(String, ast::Span)> {
    scan_name_pragmas(src, "TOTAL")
}

/// The names of every `{-# <keyword> f g … #-}` pragma, each with its span in the source.
fn scan_name_pragmas(src: &str, keyword: &str) -> Vec<(String, ast::Span)> {
    let mut out = Vec::new();
    for (start, end) in pragma_bodies(src) {
        let inner = src.get(start..end).unwrap_or("");
        let mut words = inner.split_whitespace();
        if words.next() == Some(keyword) {
            let mut pos = start;
            for w in words {
                let off = src
                    .get(pos..end)
                    .and_then(|r| r.find(w))
                    .map_or(pos, |o| pos + o);
                out.push((w.trim_end_matches(',').to_string(), (off, off + w.len())));
                pos = off + w.len();
            }
        }
    }
    out
}

/// The byte ranges between `{-#` and `#-}` of the source's pragmas: not one written in a `--`
/// comment (a comment about `{-# PURE f #-}` declares nothing) or inside a string or character
/// literal.
fn pragma_bodies(src: &str) -> Vec<(usize, usize)> {
    let b = src.as_bytes();
    let mut out = Vec::new();
    let mut i = 0;
    while i < b.len() {
        match b[i] {
            b'-' if b.get(i + 1) == Some(&b'-') => {
                // a comment, to the end of the line
                i = src
                    .get(i..)
                    .and_then(|r| r.find('\n'))
                    .map_or(b.len(), |n| i + n);
            }
            b'"' => {
                i += 1;
                while i < b.len() && b[i] != b'"' && b[i] != b'\n' {
                    i += if b[i] == b'\\' { 2 } else { 1 };
                }
                i += 1;
            }
            // a character literal ('c', '\n', '"'); a `'` ending a name (x') is skipped alone
            b'\'' if b.get(i + 1) == Some(&b'\\') => {
                i = src
                    .get(i + 2..)
                    .and_then(|r| r.find('\''))
                    .map_or(b.len(), |n| i + 2 + n + 1);
            }
            b'\'' if b.get(i + 2) == Some(&b'\'') => i += 3,
            b'{' if b.get(i + 1) == Some(&b'-') && b.get(i + 2) == Some(&b'#') => {
                let start = i + 3;
                let Some(end) = src
                    .get(start..)
                    .and_then(|r| r.find("#-}"))
                    .map(|e| start + e)
                else {
                    break;
                };
                out.push((start, end));
                i = end + 3;
            }
            _ => i += 1,
        }
    }
    out
}

/// Scan the raw source for a `{-# LEVEL Ln #-}` pragma (§8) and return the ceiling
/// `n`. A malformed `{-# LEVEL … #-}` yields a warning and is ignored (no ceiling).
/// Done here (not in the grammar) because the lexer skips `{-# … #-}` entirely.
fn scan_level_pragma(src: &str, diags: &mut Diagnostics) -> Option<u8> {
    let start = src.find("{-#")?;
    let rest = src.get(start + 3..)?; // `.get` (not `[..]`) keeps clippy `string_slice` happy
    let end_rel = rest.find("#-}")?;
    let inner = rest.get(..end_rel)?.trim();
    let mut words = inner.split_whitespace();
    if words.next() != Some("LEVEL") {
        return None; // some other pragma — not ours
    }
    let end = start + 3 + end_rel + 3;
    let bad = |diags: &mut Diagnostics| {
        diags.push(
            Diagnostic::warning("AX0500", "malformed `{-# LEVEL … #-}` pragma — ignored").label(
                start,
                end,
                "expected `{-# LEVEL L0 #-}` … `{-# LEVEL L3 #-}`",
            ),
        );
    };
    let Some(tok) = words.next() else {
        bad(diags);
        return None;
    };
    if words.next().is_some() {
        bad(diags);
        return None;
    }
    let digits = tok.strip_prefix('L').unwrap_or(tok);
    match digits.parse::<u8>() {
        Ok(n @ 0..=3) => Some(n),
        _ => {
            bad(diags);
            None
        }
    }
}

/// `AXION_TIMINGS=1`: prints, on stderr, the time each front-end phase took (the time since the
/// previous mark on this thread). A profile without a profiler; off, it costs one cached check.
pub fn phase_mark(label: &str) {
    use std::cell::Cell;
    use std::time::Instant;
    static ON: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    thread_local! {
        static LAST: Cell<Option<Instant>> = const { Cell::new(None) };
    }
    if !*ON.get_or_init(|| std::env::var_os("AXION_TIMINGS").is_some()) {
        return;
    }
    let now = Instant::now();
    LAST.with(|last| {
        if let Some(prev) = last.get() {
            eprintln!(
                "[timing] {:>8.1} ms  {label}",
                (now - prev).as_secs_f64() * 1000.0
            );
        }
        last.set(Some(now));
    });
}

/// All whole-module front-end diagnostics for a source. The reference the salsa
/// engine's incremental decomposition (`crate::db`) is differential-tested against.
pub fn compile_diagnostics(src: &str, path: &str) -> Vec<Diagnostic> {
    let mut diags = Diagnostics::new();
    let _ = compile_front(src, path, &mut diags);
    diags.items
}

/// `--emit arg-modes`: each heap parameter of each lowered function as three layers see it.
/// checker: `own` (`%1`, callers give it up) / `lend` (callers keep it) / `-` (not checked: the
/// function was generated after the check). lowering: `own` (`%1`), `lend` (borrowed set), `move`
/// (neither: the callee takes it). verifier: `own` / `moved` / `none` (see `verify::param_modes`).
/// Disagreements: `stricter` (checker owns what lowering lends: a possible false refusal),
/// `transfer` (checker lends what lowering moves: callers reuse a value the call takes),
/// `untracked` (lowering moves what the verifier does not track: a blind spot).
#[cfg(feature = "native")]
fn arg_modes_report(
    lowered: &core::Lowered,
    caller_mults: &crate::fxhash::HashMap<String, Vec<ast::Mult>>,
) -> String {
    use std::fmt::Write as _;
    let vmodes = verify::param_modes(
        &lowered.fns,
        &lowered.borrow_args,
        &lowered.recinfo,
        &lowered.param_keys,
        &lowered.param_leaf,
    );
    let mut out = String::new();
    let (mut heap, mut unchecked) = (0usize, 0usize);
    let mut counts: std::collections::BTreeMap<&str, usize> = std::collections::BTreeMap::new();
    let mut fns: Vec<&core::CoreFn> = lowered.fns.iter().collect();
    fns.sort_by(|a, b| a.name.cmp(&b.name));
    for f in fns {
        let borrowed = lowered.borrow_args.get(&f.name);
        let keys = lowered.param_keys.get(&f.name);
        let leaves = lowered.param_leaf.get(&f.name);
        for (i, p) in f.params.iter().enumerate() {
            let at = |m: Option<&Vec<Option<String>>>| m.and_then(|v| v.get(i)).cloned().flatten();
            let ty = at(keys).or_else(|| at(leaves));
            let low = if f.owned_params.contains(p) {
                "own"
            } else if borrowed.is_some_and(|s| s.contains(&i)) {
                "lend"
            } else {
                "move"
            };
            let ver = vmodes
                .get(&f.name)
                .and_then(|v| v.get(i))
                .copied()
                .unwrap_or("none");
            if ty.is_none() && low != "own" && ver == "none" {
                continue; // a scalar (or a type the lowering keeps no key for)
            }
            heap += 1;
            let chk = match caller_mults.get(&f.name).and_then(|v| v.get(i)) {
                Some(ast::Mult::One) => "own",
                Some(_) => "lend",
                None => {
                    unchecked += 1;
                    "-"
                }
            };
            let mut kinds = Vec::new();
            if chk == "own" && low == "lend" {
                kinds.push("stricter");
            }
            if chk == "lend" && low != "lend" {
                kinds.push("transfer");
            }
            if low != "lend" && ver == "none" {
                kinds.push("untracked");
            }
            for k in &kinds {
                *counts.entry(k).or_default() += 1;
            }
            if !kinds.is_empty() {
                let _ = writeln!(
                    out,
                    "{} {}#{i} `{p}` : {}  checker={chk} lowering={low} verifier={ver}",
                    kinds.join(","),
                    f.name,
                    ty.as_deref().unwrap_or("?"),
                );
            }
        }
    }
    let _ = write!(
        out,
        "arg-modes: {heap} heap param(s), {unchecked} unchecked;"
    );
    for k in ["stricter", "transfer", "untracked"] {
        let _ = write!(out, " {k} {}", counts.get(k).copied().unwrap_or(0));
    }
    out.push('\n');
    out
}

/// The front end: source → lexer → layout → parser → prelude/imports → class
/// lowering → linearity/Auto-Drop checking → HM inference. Diagnostics are pushed
/// into `diags`; the returned `Module`/`Analysis` are `Some` when the front end got
/// far enough for a backend to consume them. Shared by the CLI and `axion-lsp`.
pub fn compile_front(
    src: &str,
    path: &str,
    diags: &mut Diagnostics,
) -> (Option<ast::Module>, check::Analysis) {
    // Two stages, split so the salsa engine can memoize them independently
    // (`crate::db`): `parse_source` depends only on THIS file's text; the
    // downstream `analyze_module` also depends on the prelude and imports.
    phase_mark("start");
    let parsed = parse_source(src, diags);
    phase_mark("parse");
    match parsed {
        Some(module) => {
            let (module, analysis) = analyze_module(module, path, diags);
            (Some(module), analysis)
        }
        None => (None, check::Analysis::default()),
    }
}

/// The editor's hover line for a function name: `pure`, or `effect: a -> b (C)` (see
/// `--emit effects`). `None` when `name` is not a function, a `foreign` import or an effectful
/// built-in, or the file does not parse.
pub fn effect_hover(src: &str, path: &str, name: &str) -> Option<String> {
    let mut diags = Diagnostics::default();
    let (module, _) = compile_front(src, path, &mut diags);
    effects_report::Effects::of(&module?).line(name)
}

/// The ownership report of `src` (`--emit ownership`; the editor's copy hints and variable
/// hovers): `None` when the program does not compile.
pub fn ownership_report(src: &str, path: &str) -> Option<ownership::Report> {
    let mut diags = Diagnostics::default();
    let (module, analysis) = compile_front(src, path, &mut diags);
    if diags.has_errors() {
        return None;
    }
    let module = module?;
    let inplace: crate::fxhash::HashSet<(usize, usize)> =
        analysis.inplace.iter().map(|ip| ip.span).collect();
    let lowered = core::lower_with(
        &module,
        &inplace,
        &analysis.makecon_tys,
        &analysis.array_tys,
        &analysis.integer_lits,
        &analysis.consume_native_exempt,
        &analysis.where_ret_tys,
        &analysis.where_param_tys,
        &analysis.arrows,
        false,
    );
    let trace = delta::ownership_trace(&lowered.fns, &lowered.borrow_args, &lowered.recinfo);
    let spans: Vec<ast::Span> = lowered
        .fns
        .iter()
        .map(|f| delta::first_span(&f.body))
        .collect();
    Some(ownership::report(&trace, &spans, src))
}

/// Stage 1 — the pure, single-file front: lex → layout → parse → `{-# LEVEL #-}`
/// scan + ceiling check. Depends only on `src`, so the salsa `parse` query can
/// memoize it per file text. Returns `None` (with a diagnostic) on lex/parse error.
pub fn parse_source(src: &str, diags: &mut Diagnostics) -> Option<ast::Module> {
    // THE FLIP (§8): the token-driven rowan CST parser is the primary front-end. It is
    // proven BYTE-EXACT with the recursive-descent parser over every fixture — spans
    // included (spans are semantic keys downstream: `array_tys`/`makecon_tys` mono maps,
    // diagnostic rendering), which is what previously blocked the flip. A fully clean
    // parse routes through it; a malformed file (or a build without the `cst` feature)
    // falls through to the recursive-descent parser for declaration-level recovery and
    // parse-error diagnostics.
    #[cfg(feature = "cst")]
    if let Some(mut module) = cst::parse_module_full(src) {
        module.level_ceiling = scan_level_pragma(src, diags);
        module.total = scan_total_pragmas(src);
        module.pure = scan_name_pragmas(src, "PURE");
        module.contracts = contracts::scan(src, diags);
        levels::check_levels(&module, diags);
        return Some(module);
    }
    let tokens = match lexer::lex(src) {
        Ok(t) => t,
        Err(e) => {
            diags.push(Diagnostic::error("AX0100", "unexpected character").label(
                e.start,
                e.end,
                "not part of any token",
            ));
            return None;
        }
    };
    let lines = LineMap::new(src);
    let ltokens = layout::layout(&tokens, &lines);
    // Declaration-level error recovery (§8): a malformed declaration is reported but
    // the rest of the file still parses. `None` only when nothing at all parsed.
    //
    // NOTE: the token-driven rowan CST parser (`cst::parse_module_full`) is proven
    // structurally equivalent to this parser over every fixture, but the pipeline is
    // NOT yet flipped onto it — spans are SEMANTIC keys here (the `array_tys`/
    // `makecon_tys` mono maps are keyed by span, and diagnostics render spans), so the
    // flip additionally needs the CST lowering to reproduce this parser's span
    // conventions byte-for-byte. That is the remaining work.
    let (mut module, parse_errors) = parser::parse_module_resilient(&ltokens);
    let recovered = !parse_errors.is_empty();
    for d in parse_errors {
        diags.push(d);
    }
    if recovered && module.funcs.is_empty() && module.datas.is_empty() && module.classes.is_empty()
    {
        return None;
    }
    // §8 progressive-disclosure ceiling: scan the raw source for `{-# LEVEL Ln #-}`
    // (the lexer skips the pragma, so the grammar never sees it) and enforce it over
    // the user's *own* declarations — this depends only on this file, so it stays in
    // the memoizable parse stage.
    module.level_ceiling = scan_level_pragma(src, diags);
    module.total = scan_total_pragmas(src);
    module.pure = scan_name_pragmas(src, "PURE");
    module.contracts = contracts::scan(src, diags);
    levels::check_levels(&module, diags);
    Some(module)
}

/// Does the file say `{-# NO_FFI #-}` (on a line of its own)? Then the whole program is built as
/// with `--no-ffi`.
fn has_no_ffi_pragma(src: &str) -> bool {
    src.lines().any(|l| {
        l.trim()
            .strip_prefix("{-#")
            .and_then(|r| r.strip_suffix("#-}"))
            .is_some_and(|r| r.trim() == "NO_FFI")
    })
}

/// The program's own files (the one at `path` and every module it imports, not the prelude) parsed
/// and merged, and each FFI or raw-memory use in them (`ffi_audit::unsafe_uses`).
fn program_unsafe_uses(src: &str, path: &str) -> Vec<(ast::Span, String)> {
    let mut scratch = Diagnostics::new();
    let Some(mut module) = parse_source(src, &mut scratch) else {
        return Vec::new();
    };
    resolve_imports_with(&mut module, path, &mut scratch, &disk_import_resolver);
    ffi_audit::unsafe_uses(&module)
}

/// Every contract obligation of the program at `path` and whether it is proven
/// (`--emit contracts`, `--certified`): the same check `prepare_for_check_with` runs.
fn contract_obligations(
    src: &str,
    path: &str,
    diags: &mut Diagnostics,
) -> Vec<contracts::Obligation> {
    let Some(mut module) = parse_source(src, diags) else {
        return Vec::new();
    };
    resolve_imports_with(&mut module, path, diags, &disk_import_resolver);
    contracts::attach(&mut module, diags);
    refine_with_contracts(&module, diags).obligations
}

/// The refinement check, with contracts: a first pass finds the contract `ensures` that are not
/// proven; those are checked at run time after calls from outside their function only, so a
/// second pass re-checks without assuming them after the function's calls to itself.
fn refine_with_contracts(module: &ast::Module, diags: &mut Diagnostics) -> refine::Outcome {
    let none = crate::fxhash::HashSet::default();
    let mut first = Diagnostics::new();
    let out = refine::check_full(module, &mut first, false, &none);
    if out.dynamic.ensures.is_empty() {
        for d in first.items {
            diags.push(d);
        }
        return out;
    }
    let no_self = out.dynamic.ensures;
    let mut again = refine::check_full(module, diags, false, &no_self);
    again.dynamic.ensures.extend(no_self);
    again
}

/// Stage 2 — the cross-file downstream: imports + prelude + class lowering +
/// linearity/Auto-Drop checking + HM inference. Takes an already-parsed module.
pub fn analyze_module(
    module: ast::Module,
    path: &str,
    diags: &mut Diagnostics,
) -> (ast::Module, check::Analysis) {
    // the user's own top-level functions — the DCE roots. Captured BEFORE the
    // prelude is injected, so everything the prelude/deriving/specialization adds is
    // kept only if reachable from user code.
    let mut user_fns: crate::fxhash::HashSet<String> =
        module.funcs.iter().map(|f| f.name.clone()).collect();
    let own_fns = user_fns.clone();
    let (mut module, consume_exempt, caller_view) = prepare_for_check(module, path, diags);
    phase_mark("prepare (end)");
    // A user higher-order function that specialization cloned (`keepWith` → `keepWith$$gt2`) is
    // no longer a root by itself: its clones replace it at every call site whose closure was
    // known. It stays only if something still references it (a call with an unknown closure,
    // or a use as a value). Otherwise its generic body, which calls `filter p` on an unknown
    // `p`, would be compiled for nothing and trip AX0912.
    let specialized: Vec<String> = module
        .funcs
        .iter()
        .filter_map(|f| f.name.split_once("$$").map(|(h, _)| h.to_string()))
        .collect();
    for h in specialized {
        user_fns.remove(&h);
    }
    // Likewise a user function that TAKES a closure is not a root by itself: every live use of it
    // is a call from reachable code (specialized or not), which keeps it. An unused one would only
    // be compiled generically, over an unknown closure, and trip AX0912 for nothing.
    for f in &module.funcs {
        if f.sig.as_ref().is_some_and(|s| {
            s.param_types()
                .iter()
                .any(|t| matches!(t, ast::Type::Arrow { .. }))
        }) {
            user_fns.remove(&f.name);
        }
    }
    sign_unsigned_user_fns(&mut module, &own_fns);
    phase_mark("sign unsigned functions");
    specialize_array_elems(&mut module, &user_fns);
    phase_mark("array-element specialization");
    let mut analysis = check::check_with(&module, diags, &caller_view);
    phase_mark("linearity check");
    analysis.consume_native_exempt = consume_exempt;
    // Inference returns the monomorphic method resolutions (use span →
    // concrete instance implementation). We rewrite them as direct
    // calls (`eq 3 3` → `eq$Int 3 3`): monomorphization — the use
    // stops being a method (dynamic dispatch) and now compiles natively.
    let mono = infer::infer(&module, diags);
    phase_mark("type inference");
    resolve_methods(&mut module, &mono.resolutions);
    strbuild::warn_quadratic_appends(&module, &own_fns, diags);
    lint::warn_simpler_forms(&module, &own_fns, diags);
    rewrite_int_lits(&mut module, &mono.integer_lits, &mono.user_lits);
    let mut mono = mono;
    materialize_specs(
        &mut module,
        &mono.specs,
        &mut mono.makecon_tys,
        &mut mono.arrows.spans,
    );
    phase_mark("method resolution + specs");
    // Monomorphic `show`/`showArg` synthesized for tuples and multi-param derived
    // data (no usable nominal instance to specialize). Injected after
    // inference/specialization; `insert_drops` (core lowering) reclaims the cell +
    // heap fields.
    module.funcs.extend(mono.synth_shows);
    analysis.makecon_tys = mono.makecon_tys;
    analysis.array_tys = mono.array_tys;
    analysis.heap_array_elems = mono.heap_array_elems;
    analysis.integer_lits = mono.integer_lits;
    analysis.where_ret_tys = mono.where_ret_tys;
    analysis.where_param_tys = mono.where_param_tys;
    analysis.arrows = mono.arrows;
    // Dead-code elimination: drop prelude / generated functions the program never
    // reaches. Runs LAST, so the graph is final (methods resolved, specs + synth
    // materialized, `deriving` lowered). Keeps the emitted Core — and the oracle /
    // Δ-view — to what a program actually uses, so adding an unused prelude function
    // no longer perturbs every fixture.
    dce_functions(&mut module, &user_fns);
    prune_unused_prelude_datas(&mut module);
    phase_mark(&format!("dce ({} functions left)", module.funcs.len()));
    (module, analysis)
}

/// Give each of the user's top-level functions written without a signature the signature
/// inference found for it, when that type is fully concrete. Native lowering only compiles
/// signed functions, so an unsigned helper (`dup x = Cons x (Cons x Nil)`) used to drop every
/// function that calls it, `main` included, from the native build. A top-level function without
/// a signature is not generalized, so its inferred type is the single type the program uses it
/// at, and the signature restricts nothing. Every arrow is unrestricted, which is how the checker
/// already treats an unsigned function's parameters. One whose type still has a variable (never
/// used, or used only where nothing fixes it) stays unsigned and interpreted, as before.
fn sign_unsigned_user_fns(module: &mut ast::Module, own: &crate::fxhash::HashSet<String>) {
    if !module
        .funcs
        .iter()
        .any(|f| f.sig.is_none() && own.contains(&f.name))
    {
        return;
    }
    let inferred = infer::infer_unsigned_sigs(module);
    for f in &mut module.funcs {
        if f.sig.is_none() && own.contains(&f.name) {
            if let Some(ty) = inferred.get(&f.name) {
                f.sig = Some(ty.clone());
            }
        }
    }
}

/// Array-element specialization. A native array copies an element in and out at the element's
/// concrete type, so a generic function doing array operations on `Array a` cannot be compiled
/// once for every `a`: at a heap element type it is AX0914. Where such a function is used at a
/// concrete, copyable element type (`sortArray` on `Array String`), it is cloned at that type
/// instead (`sortArray$arr$String`, a concrete signature, its own span band) and the use calls
/// the clone. Inference is re-run until no such use is left, so the generic helpers a clone
/// calls (`sortArrSwap`) are cloned in the next round. Only runs when a function reachable from
/// the program has an `Array` of a type variable in its signature; its inference diagnostics
/// are discarded (the main inference reports on the final module).
fn specialize_array_elems(module: &mut ast::Module, roots: &crate::fxhash::HashSet<String>) {
    use crate::fxhash::{HashMap, HashSet};
    if std::env::var_os("AXION_NO_SPECIALIZE").is_some() || !reaches_generic_array(module, roots) {
        return;
    }
    let mut band = module
        .funcs
        .iter()
        .map(|f| f.span.0 / diag::CLONE_SPAN_STRIDE)
        .filter(|b| *b < diag::STRUCT_SPAN_BAND)
        .max()
        .unwrap_or(0);
    let mut made: HashSet<String> = HashSet::default();
    for _ in 0..16 {
        let mut scratch = Diagnostics::new();
        let reach = reachable_funcs(module, roots);
        let mono = infer::infer_reachable(module, &reach, &mut scratch);
        let mut renames: HashMap<ast::Span, (String, String)> = HashMap::default();
        let mut new_funcs = Vec::new();
        for (sp, name, ty) in mono.array_spec_sites {
            let Some(src) = module.funcs.iter().find(|f| f.name == name) else {
                continue;
            };
            let Some(sig) = &src.sig else {
                continue;
            };
            let mut subs: HashMap<String, ast::Type> = HashMap::default();
            if !match_type(sig, &ty, &mut subs) || subs.is_empty() {
                continue;
            }
            let mut vars: Vec<&String> = subs.keys().collect();
            vars.sort();
            let key: Vec<String> = vars.iter().map(|v| infer::ty_mangle(&subs[*v])).collect();
            let clone_name = format!("{name}$arr${}", key.join("$"));
            if made.insert(clone_name.clone()) {
                band += 1;
                let mut c = src.clone();
                c.name = clone_name.clone();
                c.sig = Some(subst_type(sig, &subs));
                c.constraints.retain(|(_, v)| !subs.contains_key(v));
                offset_func_spans(&mut c, band * diag::CLONE_SPAN_STRIDE);
                new_funcs.push(c);
            }
            renames.insert(sp, (name, clone_name));
        }
        if renames.is_empty() {
            return;
        }
        module.funcs.extend(new_funcs);
        for f in &mut module.funcs {
            rename_uses_in_func(f, &renames, &HashSet::default());
        }
    }
}

/// Whether a function reachable from `roots` has an `Array` of a type variable in its signature.
fn reaches_generic_array(module: &ast::Module, roots: &crate::fxhash::HashSet<String>) -> bool {
    fn generic_array(t: &ast::Type) -> bool {
        match t {
            ast::Type::App(f, a) => {
                (matches!(f.as_ref(), ast::Type::Con(n) if n == "Array")
                    && matches!(a.as_ref(), ast::Type::Var(_)))
                    || generic_array(f)
                    || generic_array(a)
            }
            ast::Type::Arrow { from, to, .. } => generic_array(from) || generic_array(to),
            ast::Type::Tuple(ts) => ts.iter().any(generic_array),
            _ => false,
        }
    }
    let reach = reachable_funcs(module, roots);
    module
        .funcs
        .iter()
        .any(|f| reach.contains(&f.name) && f.sig.as_ref().is_some_and(generic_array))
}

/// [`dead_fns`], or none under `AXION_VERIFY_UNREACHABLE` (every function verified, as before).
fn never_running(module: &ast::Module, fns: &[core::CoreFn]) -> crate::fxhash::HashSet<String> {
    if std::env::var_os("AXION_VERIFY_UNREACHABLE").is_some() {
        return crate::fxhash::HashSet::default();
    }
    dead_fns(module, fns)
}

/// The lowered functions that never run: a function of the program that neither the lowered code
/// (from `main` and the generated helpers) nor the program's own references from `main` reach —
/// the generic original of a function whose every use was cloned — and a lambda made only inside
/// such functions. Conservative: the session code generator builds workers outside the lowered
/// code, so the program's references (which name every worker from `main`) count too, and a
/// lambda no lowered function makes is kept.
fn dead_fns(module: &ast::Module, fns: &[core::CoreFn]) -> crate::fxhash::HashSet<String> {
    let runnable = core::runnable_fns(fns);
    let roots = crate::fxhash::HashSet::from_iter(["main".to_string()]);
    let named = reachable_funcs(module, &roots);
    let program: crate::fxhash::HashSet<&str> =
        module.funcs.iter().map(|f| f.name.as_str()).collect();
    let mut dead: crate::fxhash::HashSet<String> = fns
        .iter()
        .map(|f| &f.name)
        .filter(|n| !runnable.contains(*n) && program.contains(n.as_str()) && !named.contains(*n))
        .cloned()
        .collect();
    // the lambdas made only by dead functions (each referenced at least once)
    let refs = core::fn_refs(fns);
    loop {
        let more: Vec<String> = fns
            .iter()
            .map(|f| &f.name)
            .filter(|n| !runnable.contains(*n) && !dead.contains(*n))
            .filter(|n| {
                let mut by = refs
                    .iter()
                    .filter(|(_, rs)| rs.contains(n.as_str()))
                    .peekable();
                by.peek().is_some() && by.all(|(g, _)| dead.contains(g))
            })
            .cloned()
            .collect();
        if more.is_empty() {
            return dead;
        }
        dead.extend(more);
    }
}

/// The functions reachable from `roots` (by name, through every body's references).
fn reachable_funcs(
    module: &ast::Module,
    roots: &crate::fxhash::HashSet<String>,
) -> crate::fxhash::HashSet<String> {
    let by_name: crate::fxhash::HashMap<&str, &ast::Func> =
        module.funcs.iter().map(|f| (f.name.as_str(), f)).collect();
    let mut seen: crate::fxhash::HashSet<String> = crate::fxhash::HashSet::default();
    let mut queue: Vec<String> = roots.iter().cloned().collect();
    while let Some(n) = queue.pop() {
        let Some(f) = by_name.get(n.as_str()) else {
            continue;
        };
        if !seen.insert(n) {
            continue;
        }
        let mut refs = crate::fxhash::HashSet::default();
        collect_func_refs(f, &mut refs);
        queue.extend(refs);
    }
    seen
}

/// Renames the uses at the given spans (`span → (name, new name)`) that still refer to the
/// top-level function `name` (not to a local of that name).
fn rename_uses_in_func(
    f: &mut ast::Func,
    renames: &crate::fxhash::HashMap<ast::Span, (String, String)>,
    bound: &crate::fxhash::HashSet<String>,
) {
    fn go(
        e: &mut ast::Expr,
        renames: &crate::fxhash::HashMap<ast::Span, (String, String)>,
        bound: &mut crate::fxhash::HashSet<String>,
    ) {
        if let ast::Expr::Var(n, sp) = e {
            if let Some((old, new)) = renames.get(sp) {
                if n == old && !bound.contains(n) {
                    *n = new.clone();
                }
            }
        }
        for_each_subexpr_scoped_mut(e, bound, &mut |sub, b| go(sub, renames, b));
    }
    for c in &mut f.clauses {
        let mut b = bound.clone();
        c.pats.iter().for_each(|p| pat_bound(p, &mut b));
        b.extend(c.wher.iter().map(|w| w.name.clone()));
        match &mut c.body {
            ast::Body::Plain(e) => go(e, renames, &mut b),
            ast::Body::Guarded(gs) => {
                for (g, r) in gs {
                    go(g, renames, &mut b);
                    go(r, renames, &mut b);
                }
            }
        }
        for w in &mut c.wher {
            rename_uses_in_func(w, renames, &b);
        }
    }
}

/// Removes functions unreachable from the user's own top-level functions
/// (`roots`). References are the `Var`s and infix operators in every kept
/// function's body (`++` → `append`; a backtick-infix's operator IS the callee).
/// If `range` survives, the always-on stream-fusion pass may introduce
/// `rangeFused`/`rangeFusedSum` at lowering time, so those are kept too.
/// A kept function that still uses a class method by name (`show x` in a function that was not
/// specialized) dispatches at run time to the instance of the argument's type, so every instance
/// implementation of that method (`show$Int`, `show$List`, …) is kept as well: removing them made
/// the interpreter fail with "no instance of method 'show' for type Int".
fn dce_functions(module: &mut ast::Module, roots: &crate::fxhash::HashSet<String>) {
    use crate::fxhash::HashSet;
    let present: HashSet<&str> = module.funcs.iter().map(|f| f.name.as_str()).collect();
    let methods: HashSet<&str> = module
        .classes
        .iter()
        .flat_map(|c| c.methods.iter().map(|(m, _)| m.as_str()))
        .collect();
    // method → its instance implementations (`m$Head`, one `$`)
    let mut impls: crate::fxhash::HashMap<&str, Vec<String>> = crate::fxhash::HashMap::default();
    for f in &module.funcs {
        if let Some((m, head)) = f.name.split_once('$') {
            if methods.contains(m) && !head.is_empty() && !head.contains('$') {
                impls.entry(m).or_default().push(f.name.clone());
            }
        }
    }
    let refs_of: crate::fxhash::HashMap<String, HashSet<String>> = module
        .funcs
        .iter()
        .map(|f| {
            let mut s = HashSet::default();
            collect_func_refs(f, &mut s);
            (f.name.clone(), s)
        })
        .collect();
    // fixpoint reachability from the roots.
    let mut reachable: HashSet<String> = roots
        .iter()
        .filter(|r| present.contains(r.as_str()))
        .cloned()
        .collect();
    let mut queue: Vec<String> = reachable.iter().cloned().collect();
    // fusion targets become reachable the moment `range` is (see doc comment).
    let mut fusion_added = false;
    // the functions that can run: the roots without constraints, and whatever a function that
    // can run calls or uses. A method use inside one of these dispatches at run time, unlike one
    // inside a constrained root that only exists because the user wrote it (every call to it went
    // to a specialized copy, and its calls to itself do not make it run)
    let constrained: HashSet<&str> = module
        .funcs
        .iter()
        .filter(|f| !f.constraints.is_empty())
        .map(|f| f.name.as_str())
        .collect();
    let mut called: HashSet<String> = reachable
        .iter()
        .filter(|r| !constrained.contains(r.as_str()))
        .cloned()
        .collect();
    while let Some(n) = queue.pop() {
        let n_called = called.contains(&n);
        if let Some(rs) = refs_of.get(&n) {
            for r in rs {
                let newly_called = n_called && called.insert(r.clone());
                // a function reached before it was known to run is scanned again once it is
                if reachable.insert(r.clone()) || (newly_called && refs_of.contains_key(r)) {
                    queue.push(r.clone());
                }
                if n_called {
                    for i in impls.get(r.as_str()).into_iter().flatten() {
                        if reachable.insert(i.clone()) {
                            called.insert(i.clone());
                            queue.push(i.clone());
                        }
                    }
                }
            }
        }
        if !fusion_added && reachable.contains("range") {
            fusion_added = true;
            for t in ["rangeFused", "rangeFusedSum"] {
                if present.contains(t) && reachable.insert(t.into()) {
                    queue.push(t.into());
                }
            }
        }
    }
    module.funcs.retain(|f| reachable.contains(&f.name));
}

/// Prelude `data` types that no built-in produces: a value of one exists only if a constructor of
/// it is written in the program, so when DCE left none (and no signature names it), the type and
/// its generated destructor are dropped (every program used to carry `axion_drop_Map`).
const PRUNABLE_PRELUDE_DATAS: [&str; 2] = ["Map", "Set"];

fn prune_unused_prelude_datas(module: &mut ast::Module) {
    use crate::fxhash::HashSet;
    fn type_names(t: &ast::Type, out: &mut HashSet<String>) {
        match t {
            ast::Type::Con(n) => {
                out.insert(n.clone());
            }
            ast::Type::App(f, a) => {
                type_names(f, out);
                type_names(a, out);
            }
            ast::Type::Arrow { from, to, .. } => {
                type_names(from, out);
                type_names(to, out);
            }
            ast::Type::Tuple(ts) => ts.iter().for_each(|x| type_names(x, out)),
            _ => {}
        }
    }
    fn con_names(e: &ast::Expr, out: &mut HashSet<String>) {
        match e {
            ast::Expr::Con(n, _) | ast::Expr::RecordCon(n, _, _) => {
                out.insert(n.clone());
            }
            _ => {}
        }
        for_each_subexpr(e, &mut |x| con_names(x, out));
    }
    fn func_names(f: &ast::Func, out: &mut HashSet<String>) {
        if let Some(sig) = &f.sig {
            type_names(sig, out);
        }
        for c in &f.clauses {
            match &c.body {
                ast::Body::Plain(e) => con_names(e, out),
                ast::Body::Guarded(arms) => {
                    for (g, r) in arms {
                        con_names(g, out);
                        con_names(r, out);
                    }
                }
            }
            c.wher.iter().for_each(|w| func_names(w, out));
        }
    }
    let mut used = HashSet::default();
    module.funcs.iter().for_each(|f| func_names(f, &mut used));
    // a constructor in the code keeps its type; a kept type keeps the types of its fields
    let mut keep: HashSet<String> = module
        .datas
        .iter()
        .filter(|d| {
            !PRUNABLE_PRELUDE_DATAS.contains(&d.name.as_str())
                || used.contains(&d.name)
                || d.cons.iter().any(|c| used.contains(&c.name))
        })
        .map(|d| d.name.clone())
        .collect();
    loop {
        let mut more = HashSet::default();
        for d in module.datas.iter().filter(|d| keep.contains(&d.name)) {
            for c in &d.cons {
                for fl in &c.fields {
                    type_names(&fl.ty, &mut more);
                }
            }
        }
        let before = keep.len();
        keep.extend(
            more.into_iter()
                .filter(|n| module.datas.iter().any(|d| &d.name == n)),
        );
        if keep.len() == before {
            break;
        }
    }
    module.datas.retain(|d| keep.contains(&d.name));
}

/// Collects the top-level function names a function's body references — walking
/// its clauses, guards, `where`/`let` bindings, lambdas and `case` arms. `Var`s
/// and the callee of an infix application (`++` lowers to `append`).
fn collect_func_refs(f: &ast::Func, out: &mut crate::fxhash::HashSet<String>) {
    for c in &f.clauses {
        match &c.body {
            ast::Body::Plain(e) => collect_expr_refs(e, out),
            ast::Body::Guarded(arms) => {
                for (g, r) in arms {
                    collect_expr_refs(g, out);
                    collect_expr_refs(r, out);
                }
            }
        }
        for w in &c.wher {
            collect_func_refs(w, out);
        }
    }
}

fn collect_expr_refs(e: &ast::Expr, out: &mut crate::fxhash::HashSet<String>) {
    use ast::Expr::{
        App, BinOp, Case, Con, Float, If, Int, Lam, Let, RecordCon, RecordUpd, Str, Tuple, Var,
    };
    match e {
        Var(n, _) => {
            out.insert(n.clone());
        }
        BinOp(op, l, r, _) => {
            // a backtick-infix's operator is its callee; `++` lowers to `append`.
            // builtin operators (`+`, `==`, …) simply match no function name.
            out.insert(if op == "++" || op == "++#poly" {
                "append".into()
            } else {
                op.clone()
            });
            collect_expr_refs(l, out);
            collect_expr_refs(r, out);
        }
        App(a, b, _) => {
            collect_expr_refs(a, out);
            collect_expr_refs(b, out);
        }
        If(c, t, e2, _) => {
            collect_expr_refs(c, out);
            collect_expr_refs(t, out);
            collect_expr_refs(e2, out);
        }
        Let(fns, body, _) => {
            for f in fns {
                collect_func_refs(f, out);
            }
            collect_expr_refs(body, out);
        }
        Case(scrut, arms, _) => {
            collect_expr_refs(scrut, out);
            for (_, arm) in arms {
                collect_expr_refs(arm, out);
            }
        }
        Tuple(es, _) => es.iter().for_each(|x| collect_expr_refs(x, out)),
        RecordCon(_, fields, _) => fields.iter().for_each(|(_, x)| collect_expr_refs(x, out)),
        RecordUpd(base, fields, _) => {
            collect_expr_refs(base, out);
            fields.iter().for_each(|(_, x)| collect_expr_refs(x, out));
        }
        Lam(_, body, _) => collect_expr_refs(body, out),
        Int(..) | Float(..) | Str(..) | Con(..) => {}
    }
}

/// [`prepare_for_check`]'s result: the module, the consume-native-exempt names, and, for each
/// higher-order clone, the parameter multiplicities its CALLERS are checked against (the
/// generic HOF's, so the linearity verdict matches the engine's; see `make_hof_spec`).
pub type PreparedModule = (
    ast::Module,
    crate::fxhash::HashSet<String>,
    crate::fxhash::HashMap<String, Vec<ast::Mult>>,
);

/// The stages that turn a freshly-parsed module into the one the checker sees:
/// imports + prelude + `deriving` + class lowering + consumed-ownership inference.
/// Diagnostics (import/derive) are pushed into `diags`; also returns the consume-native-exempt
/// names and the clones' caller views ([`PreparedModule`]). Shared by [`analyze_module`] and the salsa engine
/// (`crate::db`), which memoizes the derived signature environment on top of it.
pub fn prepare_for_check(
    module: ast::Module,
    path: &str,
    diags: &mut Diagnostics,
) -> PreparedModule {
    // The batch (codegen) path SPECIALIZES higher-order functions (`foldr addI` → `foldr$$addI`,
    // `filter gt2` → `filter$$gt2`), turning `callclo` into a direct call so the existing
    // per-callee ownership analysis computes per-closure reclamation. DEFAULT-ON: the guards
    // admit only closures/HOFs whose specialization is sound (fresh-producing OR `%1`-consuming
    // closures; full or spine-consuming HOFs), and everything else falls back to the generic
    // `callclo` + AX0912 — validated corruption- and leak-free over the corpus + ~9000 fuzzed
    // programs. `AXION_NO_SPECIALIZE=1` disables it (debugging / the pre-flip generic path).
    let specialize = std::env::var_os("AXION_NO_SPECIALIZE").is_none();
    prepare_for_check_with(module, path, diags, &disk_import_resolver, specialize)
}

/// [`prepare_for_check`] with a custom import resolver (the salsa engine passes one
/// backed by tracked inputs, so a dependent is invalidated when an import changes).
///
/// `specialize`: run higher-order specialization (a whole-module codegen transform that ADDS
/// clone declarations). The batch path passes `true`; the salsa/LSP path passes `false` — it
/// only needs diagnostics/inference over the GENERIC module, and adding clones would defeat the
/// per-declaration incremental caching (a body edit would re-infer every declaration).
pub fn prepare_for_check_with(
    mut module: ast::Module,
    path: &str,
    diags: &mut Diagnostics,
    resolve: &ImportResolver,
    specialize: bool,
) -> PreparedModule {
    resolve_imports_with(&mut module, path, diags, resolve);
    phase_mark("imports");
    // integer refinements (`refine.rs`): every refined call proven, over the program and its
    // imports (a call to an imported refined function too), before the prelude is added. The
    // editor engine (`db::processed_module`) reports them through this same path.
    // Contracts (`contracts.rs`) are refinements that fall back to run-time checks: what refine
    // cannot prove is checked where it is needed.
    contracts::attach(&mut module, diags);
    let refined = refine_with_contracts(&module, diags);
    contracts::instrument(&mut module, &refined.dynamic);
    let mut proven: Vec<ast::Span> = refined.proven.into_iter().collect();
    proven.sort_unstable();
    module.bounds_proven = proven;
    let mut nowrap: Vec<(ast::Span, String)> = refined.nowrap.into_iter().collect();
    nowrap.sort_unstable();
    module.nowrap_ops = nowrap;
    phase_mark("refinements + contracts");
    inject_prelude(&mut module);
    phase_mark(&format!(
        "inject prelude ({} functions)",
        module.funcs.len()
    ));
    // `foreign struct` → generated constructor + selector functions, and `S { f = e }` record
    // construction → a positional call. Runs after the prelude (so `newBuffer`/`peek`/`poke` are
    // present) and before everything that walks bodies.
    expand_foreign_structs(&mut module, diags);
    expand_foreign_enums(&mut module);
    derive_instances(&mut module, diags);
    lower_classes(&mut module);
    phase_mark("foreign structs, deriving, classes");
    // Rewrite infix uses of USER-DEFINED operators (`a <= b`, `x <+> y`, backtick calls)
    // into ordinary application, so a polymorphic operator's body is instantiated and
    // monomorphized exactly like a normal call. Runs after the prelude/classes are merged
    // (all function names known) and before consume-inference/specialization/HM inference.
    desugar_user_operators(&mut module);
    // Desugar `case s of "a" -> …; _ -> …` (string-literal patterns) into an `if`-chain
    // over String `==`, so no downstream stage (check/infer/core/interp/backends) needs a
    // string-pattern kind — they run on the desugared form.
    desugar_string_patterns(&mut module, diags);
    // `fst x` / `snd x` on a variable → an inline `case`, which only reads the tuple: the
    // prelude functions take theirs (they are generic, so their result could not be copied
    // where it is stored), and `x` could not be used again.
    inline_tuple_accessors(&mut module);
    phase_mark("operator/string/tuple desugaring");
    // Evaluation order (`docs/spec.md` §8, `evalorder`): a `where` value is evaluated once, at
    // its first use, and a partial application evaluates its arguments when it is made. Before
    // copyreuse, so a shared value a prelude call takes is copied like any variable used again.
    // A local function used as a value becomes a lambda calling it, and a `where` nested in a
    // local function's `where` that binds only functions becomes a `let` there, which `let`
    // lifting (below) compiles natively (see `letlift`).
    letlift::eta_expand_local_fns(&mut module);
    letlift::nested_wheres_to_lets(&mut module);
    evalorder::rewrite(&mut module, diags);
    // A reused argument of a prelude function that takes ownership (`reverse xs`, then `xs`
    // again) is given a copy (`copyreuse`): before consume inference, so the enclosing function
    // only reads that variable.
    let param_copies = copyreuse::copy_reused_prelude_args(&mut module, prelude_consumed_params());
    // A binder shadowing a parameter that a `where`-local captures gets a fresh name (the
    // lowering passes captures by name). Before `let` lifting: the functions it lifts take
    // their captures as parameters of the same name, which hold the captured value.
    letlift::rename_capture_shadows(&mut module);
    // A local named like a top-level function the same function calls gets a fresh name (the
    // lowering resolves names per function, not per scope).
    letlift::rename_global_shadows(&mut module);
    // Local functions in `let` → `where`-locals taking their captured variables, so the native
    // backends compile them (see `letlift`).
    letlift::lift_let_functions(&mut module);
    phase_mark("copyreuse + let lifting");
    // Totality (`{-# TOTAL f #-}`, `total.rs`): here, where the batch and the editor pipelines
    // share the module (before higher-order specialization, which only the batch one does).
    total::check(&module, diags);
    // Purity (`{-# PURE f #-}`, `pure.rs`): no effect reachable by name.
    pure::check(&module, diags);
    // Parallel loops (`parFor`, `par.rs`): a kernel must have no effects.
    par::check(&module, diags);
    phase_mark("totality + parFor checks");
    // Infer `%1` (consumed) ownership for a signature param whose extracted heap
    // element escapes via the result (`head`/`append`/`reverse`) or whose whole heap value
    // is embedded into the result (`pairUp`, Rule A′). Runs BEFORE the linear checker and
    // inference so the whole pipeline (owned_meta / Phase-B specialization / borrow analysis /
    // drop insertion / Δ-coherence) treats it as a hand-written `%1` — otherwise the caller
    // deep-drops a list whose elements the callee reused/returned → double-free (heap only).
    // the multiplicities the user WROTE, before inference adds `%1`s: a HOF clone starts from
    // these (see `make_hof_spec`), not from the generic HOF's inferred ones.
    let written_mults: crate::fxhash::HashMap<String, Vec<ast::Mult>> = module
        .funcs
        .iter()
        .filter_map(|f| Some((f.name.clone(), f.sig.as_ref()?.param_mults())))
        .collect();
    let mut consume_exempt = infer_consumed_ownership(&mut module);
    // a parameter owned anyway keeps no copy of its last use (`copyreuse`)
    copyreuse::unwrap_owned_param_copies(&mut module, &param_copies);
    phase_mark("consume inference");
    // Higher-order specialization: clone each HOF per its statically-known top-level-function
    // closure argument (`foldr addI` → `foldr$$addI`), so the dynamic `callclo` becomes a
    // direct call and the existing per-callee ownership analysis computes the correct
    // per-closure reclamation. Runs AFTER the first consume pass so the closure guard can read
    // the closures' `%1` marks (a `%1`-consuming closure's direct call MOVES its arg, matching
    // the generic `callclo`'s Route-C move — sound to specialize). A SECOND consume pass then
    // marks the freshly-generated CLONES (ordinary direct-call functions).
    let mut caller_view = crate::fxhash::HashMap::default();
    if specialize {
        wrap_builtin_closure_args(&mut module);
        caller_view = specialize_hofs(&mut module, &written_mults);
        phase_mark("higher-order specialization");
        consume_exempt.extend(infer_consumed_ownership(&mut module));
        phase_mark("consume inference (clones)");
        // A caller of a clone counts a `%1` wherever the generic HOF had one OR the clone's own
        // re-inference added one: never laxer than the engine's view of the generic call.
        for f in &module.funcs {
            if let (Some(v), Some(sig)) = (caller_view.get_mut(&f.name), &f.sig) {
                for (slot, m) in v.iter_mut().zip(sig.param_mults()) {
                    if m == ast::Mult::One {
                        *slot = ast::Mult::One;
                    }
                }
            }
        }
    }
    (module, consume_exempt, caller_view)
}

/// Materializes the specialized constrained functions: clones each
/// `src` (already rewritten by the direct resolutions), specializes the signature
/// (constraint var → concrete type), rewrites the internal uses (methods→`m$T`,
/// self-recursion→`f$T`), and appends to the module. So constrained polymorphism
/// compiles natively (Rust-style monomorphization).
fn materialize_specs(
    module: &mut ast::Module,
    specs: &[infer::SpecPlan],
    makecon_tys: &mut crate::fxhash::HashMap<ast::Span, ast::Type>,
    arrows: &mut crate::fxhash::HashMap<ast::Span, usize>,
) {
    if specs.is_empty() {
        return;
    }
    // the span band the next clone's lambda parameters move to: counting down from below the
    // generated bands, far from the specialization clones counting up from 1
    let mut lam_band = diag::STRUCT_SPAN_BAND - 1;
    let by_name: crate::fxhash::HashMap<&str, ast::Func> = module
        .funcs
        .iter()
        .map(|f| (f.name.as_str(), f.clone()))
        .collect();
    // every top-level function, the clones included (their calls are renamed to them)
    let named: crate::fxhash::HashSet<&str> = by_name
        .keys()
        .copied()
        .chain(specs.iter().map(|p| p.name.as_str()))
        .collect();
    let mut new_funcs = Vec::new();
    for plan in specs {
        let Some(src) = by_name.get(plan.src.as_str()) else {
            continue;
        };
        let mut clone = src.clone();
        clone.name = plan.name.clone();
        clone.constraints = Vec::new();
        // specialized signature: each type var → concrete type, in order
        if let Some(sig) = &clone.sig {
            let mut sig = sig.clone();
            for (var, repl) in &plan.subs {
                let templ = subst_head(&sig, var);
                sig = specialize_with(&templ, repl);
            }
            clone.sig = Some(sig);
        }
        // rewrites the internal uses (span → direct name) in the clone's body
        let mut res: Resolutions = crate::fxhash::HashMap::default();
        for (span, name) in &plan.rewrites {
            res.insert((plan.name.clone(), *span), name.clone());
        }
        rewrite_func(&mut clone, &plan.name.clone(), &res);
        // its closures take the arrows of its types where they differ from the source's: each
        // such lambda or application moves to a span of its own holding them (a constructor's
        // application keeps its type there too)
        if !plan.arrows.is_empty() {
            let d = lam_band * diag::CLONE_SPAN_STRIDE;
            lam_band -= 1;
            let ks: crate::fxhash::HashMap<ast::Span, usize> =
                plan.arrows.iter().copied().collect();
            let cons: crate::fxhash::HashMap<ast::Span, &ast::Type> =
                plan.con_tys.iter().map(|(sp, t)| (*sp, t)).collect();
            fn walk_arrows(
                e: &mut ast::Expr,
                d: usize,
                ks: &crate::fxhash::HashMap<ast::Span, usize>,
                cons: &crate::fxhash::HashMap<ast::Span, &ast::Type>,
                arrows: &mut crate::fxhash::HashMap<ast::Span, usize>,
                tys: &mut crate::fxhash::HashMap<ast::Span, ast::Type>,
            ) {
                if let ast::Expr::Lam(_, _, sp) | ast::Expr::App(_, _, sp) = e {
                    if let Some(&k) = ks.get(sp) {
                        let old = *sp;
                        offset_span(sp, d);
                        arrows.insert(*sp, k);
                        if let Some(t) = cons.get(&old) {
                            tys.insert(*sp, (*t).clone());
                        }
                    }
                }
                for_each_subexpr_mut(e, &mut |x| walk_arrows(x, d, ks, cons, arrows, tys));
            }
            for_each_func_expr_mut(&mut clone, &mut |e| {
                walk_arrows(e, d, &ks, &cons, arrows, makecon_tys);
            });
        }
        // its lambdas take the clone's types: each parameter moves to a span of its own, which
        // holds its type here (the source's span holds the generic one), so the lifted lambda
        // owns and frees a `List String`, not a `List a` it has no destructor for
        // …and the values it builds take the clone's types too: each constructor, tuple or
        // record node whose type the clone changes moves to a span of its own (in the same band)
        if !plan.lam_tys.is_empty() || !plan.con_tys.is_empty() {
            let d = lam_band * diag::CLONE_SPAN_STRIDE;
            lam_band -= 1;
            let cons: crate::fxhash::HashMap<ast::Span, &ast::Type> =
                plan.con_tys.iter().map(|(sp, t)| (*sp, t)).collect();
            // (a call to a named function is keyed from its callee's signature, and the
            // heap-alias guard reads those spans: only a constructor's or a local function's
            // application moves)
            fn walk_cons(
                e: &mut ast::Expr,
                d: usize,
                tys: &crate::fxhash::HashMap<ast::Span, &ast::Type>,
                named: &crate::fxhash::HashSet<&str>,
                out: &mut crate::fxhash::HashMap<ast::Span, ast::Type>,
            ) {
                let named_call = matches!(e, ast::Expr::App(..))
                    && matches!(core::spine(e).0, ast::Expr::Var(g, _) if named.contains(g.as_str()));
                if let ast::Expr::Con(_, sp)
                | ast::Expr::App(_, _, sp)
                | ast::Expr::Tuple(_, sp)
                | ast::Expr::RecordCon(_, _, sp) = e
                {
                    if let Some(t) = tys.get(sp).filter(|_| !named_call) {
                        offset_span(sp, d);
                        out.insert(*sp, (*t).clone());
                    }
                }
                for_each_subexpr_mut(e, &mut |x| walk_cons(x, d, tys, named, out));
            }
            if !cons.is_empty() {
                for_each_func_expr_mut(&mut clone, &mut |e| {
                    walk_cons(e, d, &cons, &named, makecon_tys);
                });
            }
            let tys: crate::fxhash::HashMap<ast::Span, &ast::Type> =
                plan.lam_tys.iter().map(|(sp, t)| (*sp, t)).collect();
            fn walk(
                e: &mut ast::Expr,
                d: usize,
                tys: &crate::fxhash::HashMap<ast::Span, &ast::Type>,
                out: &mut crate::fxhash::HashMap<ast::Span, ast::Type>,
            ) {
                if let ast::Expr::Lam(pats, _, _) = e {
                    for p in pats.iter_mut() {
                        if let ast::Pat::Var(_, sp) = p {
                            if let Some(t) = tys.get(sp) {
                                offset_span(sp, d);
                                out.insert(*sp, (*t).clone());
                            }
                        }
                    }
                }
                for_each_subexpr_mut(e, &mut |x| walk(x, d, tys, out));
            }
            for_each_func_expr_mut(&mut clone, &mut |e| walk(e, d, &tys, makecon_tys));
        }
        new_funcs.push(clone);
    }
    module.funcs.extend(new_funcs);
}

/// A built-in passed by name (or partially applied: `twice (strAppend "x") s`) as the function
/// argument of a user higher-order function (`app1 strLen s`, `foldr strAppend "" xs`) becomes a call to a synthesized top-level wrapper
/// `strLen$fn x = strLen x` with the built-in's signature, so `specialize_hofs` clones the HOF
/// for it like for any named function (`app1$$strLen$fn`): ownership is then exact. Left as a
/// bare built-in it would only be eta-expanded into a generic closure, whose String/Buffer
/// arguments leak (the closure cannot know whether the caller still owns them). The wrapper's
/// spans are the built-in's occurrence span (a bare name, never an application span).
fn wrap_builtin_closure_args(module: &mut ast::Module) {
    use crate::fxhash::{HashMap, HashSet};
    let fn_names: HashSet<String> = module.funcs.iter().map(|f| f.name.clone()).collect();
    let arrows: HashMap<String, Vec<usize>> = module
        .funcs
        .iter()
        .filter_map(|f| Some((f.name.clone(), arrow_params(f)?)))
        .collect();
    if arrows.is_empty() {
        return;
    }
    let sigs: HashMap<String, ast::Type> = infer::builtin_sigs()
        .into_iter()
        .filter(|(n, t)| {
            !fn_names.contains(n)
                && matches!(t, ast::Type::Arrow { .. })
                && n.chars().next().is_some_and(|c| c.is_alphabetic())
                && !core::NOT_ETA.contains(&n.as_str())
        })
        // a `foreign` import passed as a value (`apply cabs x`) is wrapped the same way: natively
        // it has no closure of its own (it was "variable not bound")
        .chain(
            module
                .foreigns
                .iter()
                .filter(|f| matches!(f.sig, ast::Type::Arrow { .. }) && !fn_names.contains(&f.name))
                .map(|f| (f.name.clone(), f.sig.clone())),
        )
        .collect();
    // the argument at spine position `i` (of `n`) of an application, mutably
    fn arg_mut(e: &mut ast::Expr, n: usize, i: usize) -> Option<&mut ast::Expr> {
        let mut cur = e;
        for _ in 0..(n - 1 - i) {
            match cur {
                ast::Expr::App(f, _, _) => cur = f,
                _ => return None,
            }
        }
        match cur {
            ast::Expr::App(_, a, _) => Some(a),
            _ => None,
        }
    }
    fn visit(
        e: &mut ast::Expr,
        bound: &mut HashSet<String>,
        arrows: &HashMap<String, Vec<usize>>,
        sigs: &HashMap<String, ast::Type>,
        wanted: &mut HashMap<String, ast::Span>,
    ) {
        if let ast::Expr::App(..) = e {
            let (head, n) = {
                let (h, args) = core::spine(e);
                (
                    match h {
                        ast::Expr::Var(name, _) if !bound.contains(name) => Some(name.clone()),
                        _ => None,
                    },
                    args.len(),
                )
            };
            if let Some(idxs) = head.and_then(|h| arrows.get(&h)) {
                for &i in idxs {
                    if i >= n {
                        continue;
                    }
                    // the built-in itself (`app1 strLen`) or partially applied (`twice
                    // (strAppend "x")`): the head of the argument's application spine
                    let mut head = arg_mut(e, n, i);
                    while let Some(ast::Expr::App(f, _, _)) = head {
                        head = Some(f.as_mut());
                    }
                    if let Some(ast::Expr::Var(b, sp)) = head {
                        if sigs.contains_key(b.as_str()) && !bound.contains(b.as_str()) {
                            wanted.entry(b.clone()).or_insert(*sp);
                            *b = format!("{b}$fn");
                        }
                    }
                }
            }
        }
        for_each_subexpr_scoped_mut(e, bound, &mut |sub, bd| {
            visit(sub, bd, arrows, sigs, wanted);
        });
    }
    let mut wanted: HashMap<String, ast::Span> = HashMap::default();
    for f in &mut module.funcs {
        for c in &mut f.clauses {
            let mut bound = HashSet::default();
            c.pats.iter().for_each(|p| pat_bound(p, &mut bound));
            for w in &c.wher {
                bound.insert(w.name.clone());
            }
            match &mut c.body {
                ast::Body::Plain(e) => visit(e, &mut bound, &arrows, &sigs, &mut wanted),
                ast::Body::Guarded(arms) => {
                    for (g, r) in arms {
                        visit(g, &mut bound, &arrows, &sigs, &mut wanted);
                        visit(r, &mut bound, &arrows, &sigs, &mut wanted);
                    }
                }
            }
        }
    }
    let mut names: Vec<_> = wanted.into_iter().collect();
    names.sort();
    for (b, sp) in names {
        let sig = sigs[&b].clone();
        let mut arity = 0;
        let mut t = &sig;
        while let ast::Type::Arrow { to, .. } = t {
            arity += 1;
            t = to;
        }
        let params: Vec<String> = (0..arity).map(|i| format!("x{i}")).collect();
        let body = params.iter().fold(ast::Expr::Var(b.clone(), sp), |acc, p| {
            ast::Expr::App(Box::new(acc), Box::new(ast::Expr::Var(p.clone(), sp)), sp)
        });
        module.funcs.push(ast::Func {
            name: format!("{b}$fn"),
            sig: Some(sig),
            clauses: vec![ast::Clause {
                pats: params
                    .iter()
                    .map(|p| ast::Pat::Var(p.clone(), sp))
                    .collect(),
                body: ast::Body::Plain(body),
                wher: Vec::new(),
                span: sp,
            }],
            span: sp,
            constraints: Vec::new(),
        });
    }
}

/// How deep a higher-order clone may be cloned again (`f$$a$$b…`, see `specialize_hofs`).
const MAX_HOF_CLONE_DEPTH: usize = 6;

/// Higher-order specialization (defunctionalization). Clones a HOF per statically-known
/// top-level-function closure argument — `foldr addI` → `foldr$$addI` — turning the dynamic
/// `callclo` into a direct call. Everything downstream (consume-inference, borrow analysis,
/// concrete-type Auto-Drop, the drop-balance verifier) then computes the correct per-closure
/// ownership with NO new machinery, because the specialized body is ordinary direct-call code.
///
/// MVP scope (additive + conservative — the generic HOF is kept, so unresolved call sites and
/// non-matching shapes fall back to Route C + AX0912): a HOF with EXACTLY ONE arrow-typed
/// parameter, a single clause, and `Pat::Var` parameters; specialized only at call sites whose
/// arrow argument is a bare TOP-LEVEL function name. A fixpoint handles recursion (a clone's
/// self-call redirects to the clone) and nested HOFs (a clone that calls another HOF with a
/// known closure spawns its demand).
fn specialize_hofs(
    module: &mut ast::Module,
    written_mults: &crate::fxhash::HashMap<String, Vec<ast::Mult>>,
) -> crate::fxhash::HashMap<String, Vec<ast::Mult>> {
    use crate::fxhash::{HashMap, HashSet};
    // clone → the multiplicities its CALLERS see (see `make_hof_spec`)
    let mut caller_view: HashMap<String, Vec<ast::Mult>> = HashMap::default();
    let fn_names: HashSet<String> = module.funcs.iter().map(|f| f.name.clone()).collect();
    // HOF → the single arrow-param index (MVP: exactly one). ANY single-arrow HOF is admitted:
    // monomorphizing it (`filter$$p`, `takeWhile$$p`) makes the drop-insertion reclaim precisely
    // — including a SPINE-DISCARDING partial-consumer (`takeWhile`: the `else Nil` becomes a
    // `drop ys; drop y` of the discarded tail+head), which soundly compiles the take/takeWhile
    // class over a heap element type that the generic (poly) form could not. The earlier
    // structural filter (spine-consuming only) was overly conservative — the specialized code is
    // both corruption-free (two nets: the drop-verifier runs on it, AX0912 guards any residual
    // that still fails to specialize) AND gate-clean, validated over the corpus + the differential
    // fuzzer (scripts/fuzz.py, ~850 programs, 0 corruption/divergence). An unsafe CLOSURE argument
    // is still rejected downstream (`closure_unsafe_to_specialize` → generic HOF → AX0912).
    // A HOF with several closure parameters (`keepBoth p q xs`) is specialized one closure at a
    // time, first slot first: `keepBoth$$p` still takes `q`, so it is itself a HOF the fixpoint
    // below specializes next (`keepBoth$$p$$q`). The lambda lifts see every slot (`all_arrows`).
    let all_arrows: HashMap<String, Vec<usize>> = module
        .funcs
        .iter()
        .filter_map(|f| Some((f.name.clone(), arrow_params(f)?)))
        .collect();
    let mut hof_arrow: HashMap<String, usize> = all_arrows
        .iter()
        .map(|(n, ks)| (n.clone(), ks[0]))
        .collect();
    if hof_arrow.is_empty() {
        return caller_view;
    }
    // A CONSTRAINED function whose closure arguments use one of its class methods (`delBy eq`,
    // `\p q -> p == q` under `Eq a`) is left to the class specialization (infer): its clones
    // (`delE$P`) are made per type, after this pass, with every method resolved. Lifting the
    // closure here would make ONE shared top-level function whose `==`/`eq` is never resolved
    // per type — a pointer compare at a user type (a wrong answer), or an unresolved method
    // that keeps the whole chain non-native.
    let mut fn_names = fn_names;
    // First, every lambda at a HOF slot of a constrained function whose types are built from the
    // constraint variables is lifted to a CONSTRAINED top-level function, captures first
    // (`hoflamc<N> :: Eq a => a -> a -> Bool`): the class specialization clones it per type like
    // any other, and the HOF clone over it inherits the constraint (`make_hof_spec`). Only the
    // closures that remain are skipped.
    let constrained: HashSet<String> = module
        .funcs
        .iter()
        .filter(|f| !f.constraints.is_empty())
        .map(|f| f.name.clone())
        .collect();
    if !constrained.is_empty() {
        let csigs = infer::constrained_lambda_sigs(module);
        fn_names.extend(lift_constrained_lambdas(
            module,
            &all_arrows,
            &constrained,
            &csigs,
        ));
    }
    let skip = constrained_method_closures(module);
    // `useBoth (getF m)`: a COMPLETE call in a closure slot (it supplies all of `getF`'s clause
    // parameters and returns a closure) is not a partial application — specializing it as one
    // would re-run `getF m` at each use of the closure, consuming `m` again each time (a false
    // AX0001 on the compiler's own `_cap0`). Bind it once, outside the call.
    hoist_saturated_closure_args(module, &all_arrows);
    // `let p = \s -> … in keepWith p xs`: the lambda reaches the closure slot through a name.
    // Put it in the slot, so the lifts below see a literal lambda there.
    for f in &mut module.funcs {
        for_each_func_expr_mut(f, &mut |e| inline_let_lambdas(e, &all_arrows));
    }
    // A CAPTURING lambda at a HOF's arrow slot (`filter (\x -> x > n) xs`, `n` an enclosing
    // local) is rewritten UP FRONT to a partial application of a fresh top-level function whose
    // LEADING params are the captures (`hoflamcap<N> n x = x > n`, call `filter (hoflamcap<N> n)
    // xs`) — the already-handled partial-application shape. So a capturing closure over a heap
    // element type no longer falls to the generic HOF (Route C + AX0912); it specializes like
    // any partial application. Runs before `build_lambda_candidates` so only NON-capturing
    // lambdas remain at arrow slots for the isolated-inference path below.
    // A preliminary inference of the ORIGINAL module recovers each lambda's full type in context;
    // `lift_capturing_lambdas` uses it (with enclosing declared-signature capture types) to sign a
    // lifted capturing lambda up front. Concrete only when the enclosing scope pins the captures.
    let (lam_tys, var_tys) = infer::infer_lambda_site_types(module);
    let cap_committed = lift_capturing_lambdas(module, &all_arrows, &lam_tys, &var_tys, &skip);
    // lifted lambdas that lend (`ast::Lends::lambdas`), by their new name: a lift keeps the
    // lambda's span
    let mut lending_lifts: Vec<String> = module
        .funcs
        .iter()
        .filter(|f| {
            cap_committed.contains(&f.name) && module.lends.lambdas.binary_search(&f.span).is_ok()
        })
        .map(|f| f.name.clone())
        .collect();
    fn_names.extend(cap_committed);
    // A NON-CAPTURING lambda literal at a HOF's arrow slot (`filter (\x -> x > fromInt 2) xs`)
    // is a candidate to lift to a fresh top-level function so the closure becomes a NAME the
    // rest of specialization resolves. Add the candidate `hoflam<N>` bodies as UNREFERENCED
    // functions (the call sites keep the lambda for now) so inference types each one in
    // ISOLATION — a MONOMORPHIC lambda (`\x -> x > fromInt 2 : Integer -> Bool`) gets a
    // concrete type and is committed; a POLYMORPHIC one (`\x -> x` in `fromMaybe`) would, if
    // lifted to an unsigned fn, become a single monomorphic shared placeholder and
    // over-constrain its callers — so it is dropped and stays inline (the generic HOF).
    let candidates = build_lambda_candidates(module, &all_arrows, &skip);
    // Recover a CONCRETE signature for every UNSIGNED closure passed to a HOF (a lambda
    // candidate, or an unsigned named fn): `closure_unsafe_to_specialize` and the clone's
    // element-type concretization both need the closure's type. Without it an unsigned/lambda
    // closure is conservatively rejected (no sig → unsafe) → the generic HOF → AX0912 over a
    // heap element type. Only fns whose principal type is fully CONCRETE are signed.
    let mut demand_pairs: HashSet<(String, String)> = HashSet::default();
    for f in module.funcs.iter().filter(|f| !skip.contains(&f.name)) {
        collect_func_demands(
            f,
            &hof_arrow,
            &fn_names,
            &CapArity::default(),
            &HashSet::default(),
            &mut demand_pairs,
        );
    }
    let unsigned: HashSet<String> = module
        .funcs
        .iter()
        .filter(|f| f.sig.is_none())
        .map(|f| f.name.clone())
        .collect();
    let unsigned_closures: HashSet<String> = demand_pairs
        .iter()
        .map(|(_, clos)| clos.clone())
        .filter(|c| unsigned.contains(c))
        .collect();
    if !unsigned_closures.is_empty() || !candidates.is_empty() {
        let inferred = infer::infer_unsigned_sigs(module);
        // sign the unsigned NAMED closures that inference resolved to a concrete type.
        for f in &mut module.funcs {
            if unsigned_closures.contains(&f.name) && f.sig.is_none() {
                if let Some(ty) = inferred.get(&f.name) {
                    f.sig = Some(ty.clone());
                }
            }
        }
        // commit the lambda lifts whose candidate got a CONCRETE signature: sign the hoflam
        // and rewrite its call site (lambda → the hoflam name). Drop the rest (poly lambdas).
        // A lambda typed polymorphic in isolation (`\t -> case t of (a, b) -> b > 1` leaves `a`
        // free) still has exactly one use, so the concrete type at that call site is a sound
        // signature for it: fall back to it, as the capturing lift above does.
        let mut inferred = inferred;
        for (name, span) in &candidates {
            if !inferred.contains_key(name) {
                if let Some(ty) = lam_tys.get(span) {
                    inferred.insert(name.clone(), ty.clone());
                }
            }
        }
        let committed = commit_lambda_lifts(module, &candidates, &inferred);
        lending_lifts.extend(
            candidates
                .iter()
                .filter(|(n, span)| {
                    committed.contains(n) && module.lends.lambdas.binary_search(span).is_ok()
                })
                .map(|(n, _)| n.clone()),
        );
        fn_names.extend(committed);
    }
    let by_name: HashMap<String, ast::Func> = module
        .funcs
        .iter()
        .map(|f| (f.name.clone(), f.clone()))
        .collect();
    // The HOF bodies clones are built from; a clone that still takes a closure joins them.
    let mut clone_src: HashMap<String, ast::Func> = by_name
        .iter()
        .filter(|(n, _)| hof_arrow.contains_key(*n))
        .map(|(n, f)| (n.clone(), f.clone()))
        .collect();
    // Closures UNSAFE to specialize: one that EMBEDS a parameter into a returned container
    // (`pairUp n = (n, …)`, `single n = Cons n Nil`). The generic `callclo` is sound because
    // Route C assumes the closure MOVES its arg; a direct call uses the closure's real
    // convention (it borrows the embedded param) — so the HOF would borrow its list while the
    // result aliases the elements → dangling once the caller frees the list. These fall back
    // to the generic HOF (Route C + AX0912), which stays sound. (A later consume-inference
    // extension — a whole heap param embedded into the result is `%1` — would lift this guard.)
    let unsafe_clos: HashSet<String> = by_name
        .values()
        .filter(|f| {
            std::env::var_os("AXION_SPECIALIZE_EMBEDDING_CLOSURES").is_none()
                && closure_unsafe_to_specialize(f)
        })
        .map(|f| f.name.clone())
        .collect();

    // Fixpoint: collect demands from every body (incl. clones already added), generate the
    // missing clones, then rewrite every call site; repeat until no new clone is generated.
    let mut generated: HashSet<(String, String)> = HashSet::default();
    // DETERMINISTIC per-call span-offset counter: a global one would give a clone different
    // spans on each run of `specialize_hofs`, so the salsa `processed_module` output would
    // differ across edits and invalidate every declaration (not just the edited one).
    let mut span_base: usize = 0;
    // a lending lambda, lifted, lends as a function (when it specializes, like any closure)
    let mut lends = module.lends.clone();
    lends.fns.extend(lending_lifts.into_iter().filter(|n| {
        by_name
            .get(n)
            .is_some_and(|f| !closure_unsafe_to_specialize(f))
    }));
    lends.fns.sort();
    loop {
        let ar = CapArity::of(module, &hof_arrow);
        let mut demands: HashSet<(String, String)> = HashSet::default();
        for f in module.funcs.iter().filter(|f| !skip.contains(&f.name)) {
            collect_func_demands(
                f,
                &hof_arrow,
                &fn_names,
                &ar,
                &HashSet::default(),
                &mut demands,
            );
        }
        demands.retain(|(_, clos)| !unsafe_clos.contains(CapArity::base(clos)));
        // A clone of a clone of … is made when a recursion wraps a closure it got in a lambda that
        // also captures another closure parameter (`go k0 (n - 1) (\r -> k (k0 r))`): replacing
        // `k0` changes the lambda's body, which is then lifted under a new name, and asks for a
        // further clone, without end (the compiler hung). Past a few levels the call keeps its
        // closure parameter and calls it, as an unspecialized higher-order function does.
        demands.retain(|(hof, _)| hof.matches("$$").count() < MAX_HOF_CLONE_DEPTH);
        // sorted: the clones are appended in this order, and later passes number fresh names
        // (`eta$N`) in function order — a hash order made the output differ from run to run
        let mut fresh: Vec<(String, String)> = demands.difference(&generated).cloned().collect();
        fresh.sort();
        if fresh.is_empty() {
            break;
        }
        for (hof, clos) in &fresh {
            generated.insert((hof.clone(), clos.clone()));
            // (`clos` is the clone's key: the closure's name, with how many arguments the calls
            // apply to it first when that is not what the arities imply — `CapArity`)
            let key = clos;
            let (clos, pre) = CapArity::split(key);
            if let Some(src) = clone_src.get(hof) {
                let clos_sig = by_name.get(clos).and_then(|f| f.sig.as_ref());
                let clos_cs = by_name
                    .get(clos)
                    .map_or(&[][..], |f| f.constraints.as_slice());
                span_base += 1;
                let delta = span_base * diag::CLONE_SPAN_STRIDE;
                if let Some((clone, view)) = make_hof_spec(
                    src,
                    hof_arrow[hof],
                    (key, clos, pre),
                    clos_sig,
                    clos_cs,
                    delta,
                    written_mults.get(hof).map(Vec::as_slice),
                    caller_view.get(hof).map(Vec::as_slice),
                    // the params the call only lends with this closure (`ast::Lends`)
                    match lends.closure_owned(hof) {
                        // a wrapped built-in (`strLen$fn`) lends as the built-in does
                        Some((ps, k))
                            if k == hof_arrow[hof]
                                && (lends.lends(clos)
                                    || clos
                                        .strip_suffix("$fn")
                                        .is_some_and(|b| lends.lends(b))) =>
                        {
                            ps
                        }
                        _ => &[],
                    },
                ) {
                    if let Some(v) = view {
                        // a clone of a user's HOF never owns what its callers lend: the linear
                        // checker accepted the program on that view (the generic `keep p xs`
                        // borrows `xs`, so a caller uses its list again), so `keep$$big` borrows
                        // it too and copies the elements it keeps (`infer_consumed_ownership`).
                        // A prelude HOF's clone keeps moving them: a reused argument of a prelude
                        // call is copied at the call instead (`copyreuse`), so a list used once
                        // costs no copy.
                        let root = clone.name.split("$$").next().unwrap_or(&clone.name);
                        let users = module
                            .funcs
                            .iter()
                            .find(|f| f.name == root)
                            .is_some_and(|f| !copyreuse::in_prelude(f));
                        for (i, m) in v.iter().enumerate() {
                            if users && *m == ast::Mult::Many {
                                module.lends.kept_borrowed.push((clone.name.clone(), i));
                            }
                        }
                        caller_view.insert(clone.name.clone(), v);
                    }
                    // a clone that still takes a closure is a HOF in its own right
                    if let Some(ks) = arrow_params(&clone) {
                        hof_arrow.insert(clone.name.clone(), ks[0]);
                        clone_src.insert(clone.name.clone(), clone.clone());
                    }
                    module.funcs.push(clone);
                }
            }
        }
        // rewrite ALL call sites (generic bodies + clones) to the specialized names.
        for f in module.funcs.iter_mut().filter(|f| !skip.contains(&f.name)) {
            rewrite_func_calls(
                f,
                &generated,
                &hof_arrow,
                &fn_names,
                &ar,
                &HashSet::default(),
            );
        }
    }
    caller_view
}

/// Constrained functions (`Eq a => …`) that hand a closure using one of their class methods to
/// another function: a lambda whose body uses a method of a constraint class (or, for the built-in
/// `Eq`/`Ord`/`Num` classes, one of their operators), or a method passed by name (`delBy eq`).
fn constrained_method_closures(module: &ast::Module) -> crate::fxhash::HashSet<String> {
    use crate::fxhash::HashSet;
    fn mentions(e: &ast::Expr, ms: &HashSet<String>) -> bool {
        let hit = match e {
            ast::Expr::Var(n, _) => ms.contains(n),
            ast::Expr::BinOp(op, ..) => ms.contains(op),
            _ => false,
        };
        let mut found = hit;
        for_each_subexpr(e, &mut |sub| found = found || mentions(sub, ms));
        found
    }
    // a closure position: a lambda that uses a method, or a method name as an argument
    fn closure_uses(e: &ast::Expr, ms: &HashSet<String>) -> bool {
        let here = match e {
            ast::Expr::Lam(_, body, _) => mentions(body, ms),
            ast::Expr::App(_, a, _) => matches!(a.as_ref(), ast::Expr::Var(n, _) if ms.contains(n)),
            _ => false,
        };
        let mut found = here;
        for_each_subexpr(e, &mut |sub| found = found || closure_uses(sub, ms));
        found
    }
    let mut out = HashSet::default();
    for f in &module.funcs {
        if f.constraints.is_empty() {
            continue;
        }
        let mut ms: HashSet<String> = HashSet::default();
        for (cls, _) in &f.constraints {
            if let Some(c) = module.classes.iter().find(|c| &c.name == cls) {
                ms.extend(c.methods.iter().map(|(m, _)| m.clone()));
            }
            let ops: &[&str] = match cls.as_str() {
                "Eq" => &["==", "/="],
                "Ord" => &["==", "/=", "<", ">", "<=", ">="],
                "Num" => &["+", "-", "*"],
                _ => &[],
            };
            ms.extend(ops.iter().map(|o| o.to_string()));
        }
        let uses = f.clauses.iter().any(|c| match &c.body {
            ast::Body::Plain(e) => closure_uses(e, &ms),
            ast::Body::Guarded(arms) => arms
                .iter()
                .any(|(g, r)| closure_uses(g, &ms) || closure_uses(r, &ms)),
        });
        if uses {
            out.insert(f.name.clone());
        }
    }
    out
}

/// Rewrites `h … (g a₁ … aₖ) …`, where the closure slot of HOF `h` holds a call that supplies at
/// least all of `g`'s clause parameters, into `let satcloN = g a₁ … aₖ in h … satcloN …`: the
/// closure is computed once and passed as a value (see `specialize_hofs`).
fn hoist_saturated_closure_args(
    module: &mut ast::Module,
    all_arrows: &crate::fxhash::HashMap<String, Vec<usize>>,
) {
    use crate::fxhash::HashMap;
    let arity: HashMap<String, usize> = module
        .funcs
        .iter()
        .filter_map(|f| Some((f.name.clone(), f.clauses.first()?.pats.len())))
        .collect();
    let mut ctr = 0usize;
    // the `i`-th argument (of `n`) of an application spine, mutably
    fn arg_mut(e: &mut ast::Expr, n: usize, i: usize) -> Option<&mut ast::Expr> {
        let mut cur = e;
        for _ in 0..(n - 1 - i) {
            match cur {
                ast::Expr::App(f, _, _) => cur = f,
                _ => return None,
            }
        }
        match cur {
            ast::Expr::App(_, a, _) => Some(a),
            _ => None,
        }
    }
    fn go(
        e: &mut ast::Expr,
        arity: &HashMap<String, usize>,
        all_arrows: &HashMap<String, Vec<usize>>,
        ctr: &mut usize,
    ) {
        // an application spine is ONE unit: recurse into its arguments and head, never into its
        // partial prefixes (hoisting there would wrap `pick True satclo0` in a `let` and split the
        // spine of `pick True a b 1`)
        if let ast::Expr::App(..) = e {
            let mut cur: &mut ast::Expr = e;
            loop {
                match cur {
                    ast::Expr::App(f, a, _) => {
                        go(a, arity, all_arrows, ctr);
                        cur = f;
                    }
                    other => {
                        go(other, arity, all_arrows, ctr);
                        break;
                    }
                }
            }
        } else {
            for_each_subexpr_mut(e, &mut |c| go(c, arity, all_arrows, ctr));
        }
        let ast::Expr::App(..) = e else { return };
        let (slots, n) = {
            let (head, args) = app_spine(e);
            let ast::Expr::Var(h, _) = head else { return };
            let Some(ks) = all_arrows.get(h) else { return };
            let sat: Vec<usize> = ks
                .iter()
                .copied()
                .filter(|&k| {
                    args.get(k).is_some_and(|a| {
                        let (ch, caps) = app_spine(a);
                        matches!(ch, ast::Expr::Var(g, _)
                            if !caps.is_empty()
                                && arity.get(g).is_some_and(|&ar| caps.len() >= ar))
                    })
                })
                .collect();
            (sat, args.len())
        };
        if slots.is_empty() {
            return;
        }
        let span = e.span();
        let mut binds = Vec::new();
        for k in slots {
            let Some(arg) = arg_mut(e, n, k) else {
                continue;
            };
            let name = format!("satclo{ctr}");
            *ctr += 1;
            let asp = arg.span();
            let call = std::mem::replace(arg, ast::Expr::Var(name.clone(), asp));
            binds.push(ast::Func {
                name,
                sig: None,
                clauses: vec![ast::Clause {
                    pats: Vec::new(),
                    body: ast::Body::Plain(call),
                    wher: Vec::new(),
                    span: asp,
                }],
                span: asp,
                constraints: Vec::new(),
            });
        }
        let inner = std::mem::replace(e, ast::Expr::Int(0, span));
        *e = ast::Expr::Let(binds, Box::new(inner), span);
    }
    for f in &mut module.funcs {
        for_each_func_expr_mut(f, &mut |e| go(e, &arity, all_arrows, &mut ctr));
    }
}

/// Substitutes a `let`-bound lambda (`let p = \s -> strLen s > n`) into the closure slots of
/// HOF calls in the `let` body that pass it by name (`keepWith p xs` → `keepWith (\s -> …) xs`),
/// so specialization sees a literal lambda there. A use is replaced only when neither `p` nor
/// any name the lambda refers to has been re-bound between the `let` and the use; a binding
/// left without uses is removed. Bottom-up, so nested `let`s are handled first.
fn inline_let_lambdas(e: &mut ast::Expr, all_arrows: &crate::fxhash::HashMap<String, Vec<usize>>) {
    use crate::fxhash::HashSet;
    for_each_subexpr_mut(e, &mut |c| inline_let_lambdas(c, all_arrows));
    let ast::Expr::Let(binds, body, _) = e else {
        return;
    };
    // a lambda in the closure slot `k` of a call: replace `Var(name)` there.
    fn subst(
        e: &mut ast::Expr,
        name: &str,
        lam: &ast::Expr,
        lam_refs: &HashSet<String>,
        bound: &mut HashSet<String>,
        all_arrows: &crate::fxhash::HashMap<String, Vec<usize>>,
    ) {
        if bound.contains(name) || lam_refs.iter().any(|r| bound.contains(r)) {
            return; // `name`, or something the lambda refers to, means something else here
        }
        if let ast::Expr::App(..) = e {
            let slots: Vec<usize> = match app_spine(e).0 {
                ast::Expr::Var(h, _) if !bound.contains(h) => {
                    all_arrows.get(h).cloned().unwrap_or_default()
                }
                _ => Vec::new(),
            };
            let n = app_spine(e).1.len();
            for k in slots {
                if k >= n {
                    continue;
                }
                // the `k`-th argument of the spine: descend `n - 1 - k` callees, take the arg
                let mut cur: &mut ast::Expr = e;
                for _ in 0..(n - 1 - k) {
                    let ast::Expr::App(f, _, _) = cur else { break };
                    cur = f;
                }
                if let ast::Expr::App(_, a, _) = cur {
                    if matches!(&**a, ast::Expr::Var(v, _) if v == name) {
                        **a = lam.clone();
                    }
                }
            }
        }
        for_each_subexpr_scoped_mut(e, bound, &mut |c, b| {
            subst(c, name, lam, lam_refs, b, all_arrows);
        });
    }
    let lets: Vec<(String, ast::Expr)> = binds
        .iter()
        .filter_map(|b| {
            let [c] = b.clauses.as_slice() else {
                return None;
            };
            let ast::Body::Plain(lam @ ast::Expr::Lam(..)) = &c.body else {
                return None;
            };
            (c.pats.is_empty() && c.wher.is_empty()).then(|| (b.name.clone(), lam.clone()))
        })
        .collect();
    // no lambda bound here: nothing to inline or drop (and collecting the body's references
    // below walked the whole rest of a `do` block at each of its `let`s)
    if lets.is_empty() && !binds.is_empty() {
        return;
    }
    for (name, lam) in &lets {
        let mut lam_refs = HashSet::default();
        collect_expr_refs(lam, &mut lam_refs);
        if lam_refs.contains(name) {
            continue; // refers to itself
        }
        // a sibling binding of the same `let` is in scope in the body, but not a re-binding
        subst(
            body,
            name,
            lam,
            &lam_refs,
            &mut HashSet::default(),
            all_arrows,
        );
    }
    // drop the lambda bindings nothing refers to any more
    let mut used = HashSet::default();
    collect_expr_refs(body, &mut used);
    for b in binds.iter() {
        for c in &b.clauses {
            for x in clause_exprs_of(c) {
                collect_expr_refs(x, &mut used);
            }
        }
    }
    binds.retain(|b| !lets.iter().any(|(n, _)| n == &b.name) || used.contains(&b.name));
    if binds.is_empty() {
        let inner = std::mem::replace(&mut **body, ast::Expr::Int(0, (0, 0)));
        *e = inner;
    }
}

/// The expressions of a clause (body and guards).
fn clause_exprs_of(c: &ast::Clause) -> Vec<&ast::Expr> {
    match &c.body {
        ast::Body::Plain(x) => vec![x],
        ast::Body::Guarded(arms) => arms.iter().flat_map(|(g, r)| [g, r]).collect(),
    }
}

/// Pre-pass to lambda lifting. A CAPTURING lambda at a HOF's arrow slot (`filter (\x -> x > n)
/// xs`, where `n` is an enclosing local) is rewritten to a PARTIAL APPLICATION of a fresh
/// CONCRETELY-SIGNED top-level function whose LEADING params are the captures (`hoflamcap<N> :: I
/// -> I -> Bool; hoflamcap<N> n x = x > n`, call `filter (hoflamcap<N> n) xs`). This turns the
/// capturing closure into the already-handled partial-application shape: demand collection sees
/// the partial app and the fixpoint clones `filter$$hoflamcap<N>` threading `n` as a leading
/// capture — so the element-aliasing double-free (AX0912) no longer arises over a heap element
/// type.
///
/// The lift fires ONLY when a fully-CONCRETE signature can be assembled up front: the lambda's own
/// type from `lam_tys` (a preliminary inference of the ORIGINAL module — concrete exactly when the
/// enclosing scope pins the captures) prefixed by each capture's type read from the enclosing
/// DECLARED signature (`sig_binders`). If the lambda types polymorphically, or a capture is not a
/// concretely-typed enclosing binder (an unsigned enclosing fn, a `where`/`let`/outer-lambda
/// local), the lift is SKIPPED and the lambda stays inline — the conservative floor (interp runs
/// it; native falls to the generic HOF + AX0912). Signing at lift time means no unsigned poly
/// `hoflamcap` ever reaches the AX0405 check. Bottom-up + scope-aware, so a lambda nested inside
/// another lifts first.
fn lift_capturing_lambdas(
    module: &mut ast::Module,
    hof_arrow: &crate::fxhash::HashMap<String, Vec<usize>>,
    lam_tys: &crate::fxhash::HashMap<ast::Span, ast::Type>,
    var_tys: &crate::fxhash::HashMap<ast::Span, ast::Type>,
    skip: &crate::fxhash::HashSet<String>,
) -> crate::fxhash::HashSet<String> {
    use crate::fxhash::{HashMap, HashSet};
    // The concrete type of capture `c` read from its occurrences in the lambda body: every
    // occurrence must have been inferred, to one and the same concrete type (an inner binder
    // shadowing `c` with another type makes them disagree, and the lift is skipped).
    fn capture_ty(
        body: &ast::Expr,
        c: &str,
        var_tys: &HashMap<ast::Span, ast::Type>,
    ) -> Option<ast::Type> {
        fn spans(e: &ast::Expr, c: &str, out: &mut Vec<ast::Span>) {
            if let ast::Expr::Var(n, sp) = e {
                if n == c {
                    out.push(*sp);
                }
            }
            for_each_subexpr(e, &mut |sub| spans(sub, c, out));
        }
        let mut sps = Vec::new();
        spans(body, c, &mut sps);
        let mut found: Option<&ast::Type> = None;
        for sp in &sps {
            let t = var_tys.get(sp)?;
            if found.is_some_and(|f| f != t) {
                return None;
            }
            found = Some(t);
        }
        found.cloned()
    }
    // The `from_end`-th argument (0 = the last/outermost) of a left-nested `App` spine: descend
    // into the callee `.0` that many times, then take the argument `.1`.
    fn arg_mut(e: &mut ast::Expr, from_end: usize) -> Option<&mut ast::Expr> {
        let mut cur = e;
        for _ in 0..from_end {
            let ast::Expr::App(f, _, _) = cur else {
                return None;
            };
            cur = f;
        }
        let ast::Expr::App(_, a, _) = cur else {
            return None;
        };
        Some(a)
    }
    // Shared state, bundled so the recursive walkers take few arguments. The two maps are the
    // read-only inputs; `new_funcs`/`committed`/`counter` accumulate the lifted functions.
    struct Ctx<'a> {
        hof_arrow: &'a crate::fxhash::HashMap<String, Vec<usize>>,
        lam_tys: &'a crate::fxhash::HashMap<ast::Span, ast::Type>,
        var_tys: &'a crate::fxhash::HashMap<ast::Span, ast::Type>,
        new_funcs: Vec<ast::Func>,
        committed: HashSet<String>,
        counter: usize,
        /// the `where` functions in scope: a lambda calling one is left to the closure
        /// conversion in Core, which passes it what the local captures
        local_fns: HashSet<String>,
        /// (lifted lambda, capture position) for each capture it only builds into values
        lent_caps: Vec<(String, usize)>,
    }
    fn walk(
        e: &mut ast::Expr,
        bound: &mut HashSet<String>,
        sig_binders: &HashMap<String, ast::Type>,
        ctx: &mut Ctx,
    ) {
        // rewrite children first (bottom-up) so a nested arrow-slot lambda resolves before its
        // enclosing one clones the body.
        for_each_subexpr_scoped_mut(e, bound, &mut |c, b| walk(c, b, sig_binders, ctx));
        if !matches!(e, ast::Expr::App(..)) {
            return;
        }
        // every closure slot of the HOF applied here (`keepBoth p q xs` has two)
        let slots: Vec<usize> = {
            let (head, _) = app_spine(e);
            match head {
                ast::Expr::Var(h, _) if !bound.contains(h) => {
                    ctx.hof_arrow.get(h).cloned().unwrap_or_default()
                }
                _ => Vec::new(), // a shadowed HOF name is a local, not our top-level HOF.
            }
        };
        for k in slots {
            lift_slot(e, k, bound, sig_binders, ctx);
        }
    }
    fn lift_slot(
        e: &mut ast::Expr,
        k: usize,
        bound: &HashSet<String>,
        sig_binders: &HashMap<String, ast::Type>,
        ctx: &mut Ctx,
    ) {
        // Gather what we need under an immutable borrow, then release it before mutating `e`.
        let (k, n, caps, cap_tys, lam_pats, lam_body, lam_ty, lspan) = {
            let (_, args) = app_spine(e);
            let n = args.len();
            if k >= n {
                return;
            }
            let ast::Expr::Lam(pats, body, lspan) = args[k] else {
                return;
            };
            // the lambda must type concretely in context (captures pinned by the enclosing scope).
            let Some(lam_ty) = ctx.lam_tys.get(lspan) else {
                return;
            };
            let mut lam_bound = HashSet::default();
            pats.iter().for_each(|p| pat_bound(p, &mut lam_bound));
            let mut refs = HashSet::default();
            collect_expr_refs(body, &mut refs);
            let mut caps: Vec<String> = refs
                .into_iter()
                .filter(|r| bound.contains(r) && !lam_bound.contains(r))
                .collect();
            if caps.is_empty() {
                return; // non-capturing → left for `build_lambda_candidates`.
            }
            if caps.iter().any(|c| ctx.local_fns.contains(c)) {
                return;
            }
            caps.sort();
            caps.dedup();
            // every capture must be a concretely-typed enclosing binder, else we cannot build a
            // concrete signature → skip (leave inline; native falls to the generic HOF).
            let mut cap_tys = Vec::with_capacity(caps.len());
            for c in &caps {
                let Some(t) = sig_binders
                    .get(c)
                    .cloned()
                    .or_else(|| capture_ty(body, c, ctx.var_tys))
                else {
                    return;
                };
                cap_tys.push(t);
            }
            (
                k,
                n,
                caps,
                cap_tys,
                pats.clone(),
                (**body).clone(),
                lam_ty.clone(),
                *lspan,
            )
        };
        let name = format!("hoflamcap{}", ctx.counter);
        ctx.counter += 1;
        // hoflamcap<N> signature: capture types (leading) ++ the lambda's own type. All concrete,
        // so the function types without AX0405 and specializes.
        let mut sig = lam_ty;
        for t in cap_tys.into_iter().rev() {
            sig = ast::Type::Arrow {
                mult: ast::Mult::Many,
                from: Box::new(t),
                to: Box::new(sig),
            };
        }
        // hoflamcap<N>: captures (leading, same names) ++ the lambda's own params, body verbatim.
        let mut hpats: Vec<ast::Pat> = caps
            .iter()
            .map(|c| ast::Pat::Var(c.clone(), lspan))
            .collect();
        hpats.extend(lam_pats);
        for (i, c) in caps.iter().enumerate() {
            if embedded_in_ctor(c, &lam_body) && !gives_away_outside_values(c, &lam_body) {
                ctx.lent_caps.push((name.clone(), i));
            }
        }
        ctx.new_funcs.push(ast::Func {
            name: name.clone(),
            sig: Some(sig),
            clauses: vec![ast::Clause {
                pats: hpats,
                body: ast::Body::Plain(lam_body),
                wher: Vec::new(),
                span: lspan,
            }],
            span: lspan,
            constraints: Vec::new(),
        });
        ctx.committed.insert(name.clone());
        // Replace the lambda arg with the partial application `hoflamcap<N> cap0 cap1 …`.
        let mut app = ast::Expr::Var(name, lspan);
        for c in &caps {
            app = ast::Expr::App(
                Box::new(app),
                Box::new(ast::Expr::Var(c.clone(), lspan)),
                lspan,
            );
        }
        if let Some(slot) = arg_mut(e, n - 1 - k) {
            *slot = app;
        }
    }
    // The concretely-typed binders visible in `f`'s clauses: its declared-signature params (a
    // capture whose type we can read). Where-locals/lambda params are absent → their captures skip.
    fn sig_param_binders(f: &ast::Func) -> HashMap<String, ast::Type> {
        let mut m = HashMap::default();
        let Some(sig) = &f.sig else { return m };
        let ptys = sig.param_types();
        if let Some(c) = f.clauses.first() {
            for (p, t) in c.pats.iter().zip(ptys) {
                if let ast::Pat::Var(nm, _) = p {
                    m.insert(nm.clone(), t.clone());
                }
            }
        }
        m
    }
    fn walk_func(
        f: &mut ast::Func,
        outer_bound: &HashSet<String>,
        outer_binders: &HashMap<String, ast::Type>,
        ctx: &mut Ctx,
    ) {
        let mut binders = outer_binders.clone();
        binders.extend(sig_param_binders(f));
        for c in &mut f.clauses {
            let mut b = outer_bound.clone();
            c.pats.iter().for_each(|p| pat_bound(p, &mut b));
            // a lambda naming a `where` binding captures it, like a parameter
            b.extend(c.wher.iter().map(|w| w.name.clone()));
            let saved = ctx.local_fns.clone();
            ctx.local_fns.extend(
                c.wher
                    .iter()
                    .filter(|w| w.clauses.iter().any(|wc| !wc.pats.is_empty()))
                    .map(|w| w.name.clone()),
            );
            match &mut c.body {
                ast::Body::Plain(e) => walk(e, &mut b, &binders, ctx),
                ast::Body::Guarded(arms) => arms.iter_mut().for_each(|(g, r)| {
                    walk(g, &mut b, &binders, ctx);
                    walk(r, &mut b, &binders, ctx);
                }),
            }
            for w in &mut c.wher {
                walk_func(w, &b, &binders, ctx);
            }
            ctx.local_fns = saved;
        }
    }
    let mut ctx = Ctx {
        hof_arrow,
        lam_tys,
        var_tys,
        new_funcs: Vec::new(),
        committed: HashSet::default(),
        counter: 0,
        local_fns: HashSet::default(),
        lent_caps: Vec::new(),
    };
    for f in module.funcs.iter_mut().filter(|f| !skip.contains(&f.name)) {
        walk_func(f, &HashSet::default(), &HashMap::default(), &mut ctx);
    }
    module.funcs.extend(ctx.new_funcs);
    // a capture the lambda only builds into the values it makes stays borrowed (spec R15: each
    // run builds in a copy), so the consume inference of the clones does not make it owned
    module.lends.kept_borrowed.extend(ctx.lent_caps);
    ctx.committed
}

/// Pass 1 of lambda lifting: for every NON-CAPTURING lambda literal at a HOF's arrow slot,
/// add an UNREFERENCED top-level function `hoflam<N>` holding its body (the call sites keep
/// the lambda). Returns `(hoflam name, lambda span)` per candidate — the span identifies the
/// exact lambda to rewrite in pass 2 (`commit_lambda_lifts`) if inference gives the hoflam a
/// concrete type. Adding them unreferenced lets inference type each in ISOLATION, so a
/// polymorphic lambda (`\x -> x`) is detectable (non-concrete) and left inline. A CAPTURING
/// lambda is skipped entirely — it needs its captures threaded as params (not done); it
/// falls back to the generic HOF (Route C + AX0912), the correct conservative floor.
fn build_lambda_candidates(
    module: &mut ast::Module,
    hof_arrow: &crate::fxhash::HashMap<String, Vec<usize>>,
    skip: &crate::fxhash::HashSet<String>,
) -> Vec<(String, ast::Span)> {
    let mut candidates: Vec<(String, ast::Span)> = Vec::new();
    let mut new_funcs: Vec<ast::Func> = Vec::new();
    let mut counter: usize = 0;
    fn walk_func(
        f: &ast::Func,
        outer_bound: &crate::fxhash::HashSet<String>,
        hof_arrow: &crate::fxhash::HashMap<String, Vec<usize>>,
        candidates: &mut Vec<(String, ast::Span)>,
        new_funcs: &mut Vec<ast::Func>,
        counter: &mut usize,
    ) {
        for c in &f.clauses {
            let mut b = outer_bound.clone();
            c.pats.iter().for_each(|p| pat_bound(p, &mut b));
            // a lambda naming a `where` binding captures it, like a parameter
            b.extend(c.wher.iter().map(|w| w.name.clone()));
            match &c.body {
                ast::Body::Plain(e) => {
                    walk_expr(e, &mut b, hof_arrow, candidates, new_funcs, counter);
                }
                ast::Body::Guarded(arms) => arms.iter().for_each(|(g, r)| {
                    walk_expr(g, &mut b, hof_arrow, candidates, new_funcs, counter);
                    walk_expr(r, &mut b, hof_arrow, candidates, new_funcs, counter);
                }),
            }
            for w in &c.wher {
                walk_func(w, &b, hof_arrow, candidates, new_funcs, counter);
            }
        }
    }
    fn walk_expr(
        e: &ast::Expr,
        bound: &mut crate::fxhash::HashSet<String>,
        hof_arrow: &crate::fxhash::HashMap<String, Vec<usize>>,
        candidates: &mut Vec<(String, ast::Span)>,
        new_funcs: &mut Vec<ast::Func>,
        counter: &mut usize,
    ) {
        if let ast::Expr::App(..) = e {
            let (head, args) = app_spine(e);
            if let ast::Expr::Var(h, _) = head {
                if !bound.contains(h) {
                    for &k in hof_arrow.get(h).map_or(&[][..], Vec::as_slice) {
                        if let Some(ast::Expr::Lam(pats, body, lspan)) = args.get(k) {
                            if !lambda_captures_local(pats, body, bound) {
                                let name = format!("hoflam{}", *counter);
                                *counter += 1;
                                new_funcs.push(ast::Func {
                                    name: name.clone(),
                                    sig: None,
                                    clauses: vec![ast::Clause {
                                        pats: pats.clone(),
                                        body: ast::Body::Plain((**body).clone()),
                                        wher: Vec::new(),
                                        span: *lspan,
                                    }],
                                    span: *lspan,
                                    constraints: Vec::new(),
                                });
                                candidates.push((name, *lspan));
                            }
                        }
                    }
                }
            }
        }
        for_each_subexpr_scoped(e, bound, &mut |c, b| {
            walk_expr(c, b, hof_arrow, candidates, new_funcs, counter);
        });
    }
    for f in module.funcs.iter().filter(|f| !skip.contains(&f.name)) {
        walk_func(
            f,
            &crate::fxhash::HashSet::default(),
            hof_arrow,
            &mut candidates,
            &mut new_funcs,
            &mut counter,
        );
    }
    module.funcs.extend(new_funcs);
    candidates
}

/// Lifts each lambda at a HOF arrow slot inside the constrained functions `funcs` to a
/// top-level function signed with its type in the constraint variables (see
/// [`infer::constrained_lambda_sigs`]), its captures becoming LEADING parameters
/// (`countBy (\y -> y == x) xs` → `countBy (hoflamc<N> x) xs`, `hoflamc<N> :: Eq a => a -> a ->
/// Bool`). Left inline, a lambda is lowered once from its generic types inside every class clone:
/// its `==` never dispatches per type, and a heap argument the closure call moves into it is
/// never freed (its parameter type is a variable). A lambda with a capture whose type is not
/// known is left alone. Returns the new names.
fn lift_constrained_lambdas(
    module: &mut ast::Module,
    hof_arrow: &crate::fxhash::HashMap<String, Vec<usize>>,
    funcs: &crate::fxhash::HashSet<String>,
    csigs: &crate::fxhash::HashMap<ast::Span, infer::ConstrainedLambda>,
) -> crate::fxhash::HashSet<String> {
    use crate::fxhash::{HashMap, HashSet};
    type Sigs = HashMap<ast::Span, infer::ConstrainedLambda>;
    struct Lift {
        new_funcs: Vec<ast::Func>,
        // lambda span → (lifted name, captures in order)
        commit: HashMap<ast::Span, (String, Vec<String>)>,
    }
    fn lift_one(
        pats: &[ast::Pat],
        body: &ast::Expr,
        lspan: ast::Span,
        bound: &HashSet<String>,
        cl: &infer::ConstrainedLambda,
        out: &mut Lift,
    ) {
        let mut refs = HashSet::default();
        collect_expr_refs(body, &mut refs);
        let mut own = HashSet::default();
        pats.iter().for_each(|p| pat_bound(p, &mut own));
        let mut caps: Vec<String> = refs
            .into_iter()
            .filter(|r| bound.contains(r) && !own.contains(r))
            .collect();
        caps.sort();
        let Some(cap_tys) = caps
            .iter()
            .map(|c| cl.var_tys.get(c).cloned())
            .collect::<Option<Vec<_>>>()
        else {
            return;
        };
        let sig = prepend_arrows(&cap_tys, cl.sig.clone());
        let mut vars = HashSet::default();
        infer::type_vars(&sig, &mut vars);
        let constraints: Vec<(String, String)> = cl
            .constraints
            .iter()
            .filter(|(_, v)| vars.contains(v))
            .cloned()
            .collect();
        let name = format!("hoflamc{}", out.new_funcs.len());
        let mut all_pats: Vec<ast::Pat> = caps
            .iter()
            .map(|c| ast::Pat::Var(c.clone(), lspan))
            .collect();
        all_pats.extend(pats.iter().cloned());
        out.new_funcs.push(ast::Func {
            name: name.clone(),
            sig: Some(sig),
            clauses: vec![ast::Clause {
                pats: all_pats,
                body: ast::Body::Plain(body.clone()),
                wher: Vec::new(),
                span: lspan,
            }],
            span: lspan,
            constraints,
        });
        out.commit.insert(lspan, (name, caps));
    }
    fn walk_expr(
        e: &ast::Expr,
        bound: &mut HashSet<String>,
        hof_arrow: &HashMap<String, Vec<usize>>,
        csigs: &Sigs,
        out: &mut Lift,
    ) {
        if let ast::Expr::App(..) = e {
            let (head, args) = app_spine(e);
            if let ast::Expr::Var(h, _) = head {
                if !bound.contains(h) {
                    for &k in hof_arrow.get(h).map_or(&[][..], Vec::as_slice) {
                        if let Some(ast::Expr::Lam(pats, body, lspan)) = args.get(k) {
                            if let Some(cl) = csigs.get(lspan) {
                                if !out.commit.contains_key(lspan) {
                                    lift_one(pats, body, *lspan, bound, cl, out);
                                }
                            }
                        }
                    }
                }
            }
        }
        for_each_subexpr_scoped(e, bound, &mut |c, b| {
            walk_expr(c, b, hof_arrow, csigs, out);
        });
    }
    fn rewrite(e: &mut ast::Expr, commit: &HashMap<ast::Span, (String, Vec<String>)>) {
        if let ast::Expr::Lam(_, _, lspan) = e {
            if let Some((name, caps)) = commit.get(lspan) {
                let mut call = ast::Expr::Var(name.clone(), *lspan);
                for c in caps {
                    call = ast::Expr::App(
                        Box::new(call),
                        Box::new(ast::Expr::Var(c.clone(), *lspan)),
                        *lspan,
                    );
                }
                *e = call;
                return;
            }
        }
        for_each_subexpr_mut(e, &mut |c| rewrite(c, commit));
    }
    let mut out = Lift {
        new_funcs: Vec::new(),
        commit: HashMap::default(),
    };
    for f in module.funcs.iter().filter(|f| funcs.contains(&f.name)) {
        // `where`-locals are left alone: their lambdas may use the local's own bindings.
        for c in &f.clauses {
            let mut b = HashSet::default();
            c.pats.iter().for_each(|p| pat_bound(p, &mut b));
            match &c.body {
                ast::Body::Plain(e) => walk_expr(e, &mut b, hof_arrow, csigs, &mut out),
                ast::Body::Guarded(arms) => arms.iter().for_each(|(g, r)| {
                    walk_expr(g, &mut b, hof_arrow, csigs, &mut out);
                    walk_expr(r, &mut b, hof_arrow, csigs, &mut out);
                }),
            }
        }
    }
    if out.commit.is_empty() {
        return HashSet::default();
    }
    for f in module.funcs.iter_mut().filter(|f| funcs.contains(&f.name)) {
        for c in &mut f.clauses {
            match &mut c.body {
                ast::Body::Plain(e) => rewrite(e, &out.commit),
                ast::Body::Guarded(arms) => arms.iter_mut().for_each(|(g, r)| {
                    rewrite(g, &out.commit);
                    rewrite(r, &out.commit);
                }),
            }
        }
    }
    module.funcs.extend(out.new_funcs);
    out.commit.into_values().map(|(n, _)| n).collect()
}

/// Pass 2 of lambda lifting. For each candidate whose `hoflam` inference resolved to a
/// CONCRETE type (`inferred`), sign it and rewrite its call site — replace the lambda at the
/// matching span (a HOF arrow slot) with the `hoflam` name. Candidates without a concrete
/// type (a polymorphic lambda) are DROPPED: their unreferenced `hoflam` func is removed and
/// the lambda stays inline. Returns the committed `hoflam` names.
fn commit_lambda_lifts(
    module: &mut ast::Module,
    candidates: &[(String, ast::Span)],
    inferred: &crate::fxhash::HashMap<String, ast::Type>,
) -> crate::fxhash::HashSet<String> {
    use crate::fxhash::{HashMap, HashSet};
    // span → hoflam name, for the concrete-typed candidates only.
    let commit: HashMap<ast::Span, String> = candidates
        .iter()
        .filter(|(name, _)| inferred.contains_key(name))
        .map(|(name, span)| (*span, name.clone()))
        .collect();
    let committed: HashSet<String> = commit.values().cloned().collect();
    let keep: HashSet<String> = committed.clone();
    // remove the dropped candidates' unreferenced hoflam funcs; sign the committed ones.
    let cand_names: HashSet<String> = candidates.iter().map(|(n, _)| n.clone()).collect();
    module
        .funcs
        .retain(|f| !cand_names.contains(&f.name) || keep.contains(&f.name));
    for f in &mut module.funcs {
        if let Some(ty) = keep
            .contains(&f.name)
            .then(|| inferred.get(&f.name))
            .flatten()
        {
            f.sig = Some(ty.clone());
        }
    }
    if !commit.is_empty() {
        for f in &mut module.funcs {
            rewrite_lambda_site(f, &commit);
        }
    }
    committed
}

/// Replaces a lambda literal at the recorded span with `Var(hoflam)` throughout a function
/// (the lambda occupies a HOF arrow slot; `specialize_hofs` then resolves the name normally).
fn rewrite_lambda_site(f: &mut ast::Func, commit: &crate::fxhash::HashMap<ast::Span, String>) {
    fn go(e: &mut ast::Expr, commit: &crate::fxhash::HashMap<ast::Span, String>) {
        if let ast::Expr::Lam(_, _, lspan) = e {
            if let Some(name) = commit.get(lspan) {
                *e = ast::Expr::Var(name.clone(), *lspan);
                return;
            }
        }
        for_each_subexpr_mut(e, &mut |c| go(c, commit));
    }
    for c in &mut f.clauses {
        match &mut c.body {
            ast::Body::Plain(e) => go(e, commit),
            ast::Body::Guarded(arms) => arms.iter_mut().for_each(|(g, r)| {
                go(g, commit);
                go(r, commit);
            }),
        }
        for w in &mut c.wher {
            rewrite_lambda_site(w, commit);
        }
    }
}

/// `true` if the lambda `\pats -> body` references an ENCLOSING local (a name in `bound` that
/// is not one of its own parameters) — i.e. it CAPTURES. Conservative: `collect_expr_refs`
/// does not subtract the body's inner binders, so a shadowed local only makes MORE lambdas
/// look capturing (fewer lifts) — never an unsound lift.
fn lambda_captures_local(
    pats: &[ast::Pat],
    body: &ast::Expr,
    bound: &crate::fxhash::HashSet<String>,
) -> bool {
    let mut refs = crate::fxhash::HashSet::default();
    collect_expr_refs(body, &mut refs);
    let mut lam_bound = crate::fxhash::HashSet::default();
    pats.iter().for_each(|p| pat_bound(p, &mut lam_bound));
    refs.iter()
        .any(|r| bound.contains(r) && !lam_bound.contains(r))
}

/// Scope-aware demand collection over a whole function: seeds the `bound` set with the clause
/// parameters (and recurses into `where`-locals, which also see the enclosing params).
fn collect_func_demands(
    f: &ast::Func,
    hof_arrow: &crate::fxhash::HashMap<String, usize>,
    fn_names: &crate::fxhash::HashSet<String>,
    ar: &CapArity,
    outer_bound: &crate::fxhash::HashSet<String>,
    out: &mut crate::fxhash::HashSet<(String, String)>,
) {
    for c in &f.clauses {
        let mut b = outer_bound.clone();
        c.pats.iter().for_each(|p| pat_bound(p, &mut b));
        match &c.body {
            ast::Body::Plain(e) => collect_hof_demands(e, hof_arrow, fn_names, ar, &mut b, out),
            ast::Body::Guarded(arms) => arms.iter().for_each(|(g, r)| {
                collect_hof_demands(g, hof_arrow, fn_names, ar, &mut b, out);
                collect_hof_demands(r, hof_arrow, fn_names, ar, &mut b, out);
            }),
        }
        for w in &c.wher {
            collect_func_demands(w, hof_arrow, fn_names, ar, &b, out);
        }
    }
}

/// Scope-aware call rewriting over a whole function (mirrors `collect_func_demands`).
fn rewrite_func_calls(
    f: &mut ast::Func,
    generated: &crate::fxhash::HashSet<(String, String)>,
    hof_arrow: &crate::fxhash::HashMap<String, usize>,
    fn_names: &crate::fxhash::HashSet<String>,
    ar: &CapArity,
    outer_bound: &crate::fxhash::HashSet<String>,
) {
    for c in &mut f.clauses {
        let mut b = outer_bound.clone();
        c.pats.iter().for_each(|p| pat_bound(p, &mut b));
        match &mut c.body {
            ast::Body::Plain(e) => rewrite_hof_calls(e, generated, hof_arrow, fn_names, ar, &mut b),
            ast::Body::Guarded(arms) => arms.iter_mut().for_each(|(g, r)| {
                rewrite_hof_calls(g, generated, hof_arrow, fn_names, ar, &mut b);
                rewrite_hof_calls(r, generated, hof_arrow, fn_names, ar, &mut b);
            }),
        }
        for w in &mut c.wher {
            rewrite_func_calls(w, generated, hof_arrow, fn_names, ar, &b);
        }
    }
}

/// The arrow-typed (closure) parameter indices of a specializable HOF: a signature with at
/// least one arrow-typed parameter, a single clause, and all-`Pat::Var` parameters.
fn arrow_params(f: &ast::Func) -> Option<Vec<usize>> {
    let sig = f.sig.as_ref()?;
    let arrows: Vec<usize> = sig
        .param_types()
        .iter()
        .enumerate()
        .filter(|(_, t)| matches!(t, ast::Type::Arrow { .. }))
        .map(|(i, _)| i)
        .collect();
    // every clause takes every parameter, and names (or ignores) each function parameter: the
    // clone drops it and puts the closure in its place, clause by clause (`sumWith f Nil = 0;
    // sumWith f (Cons x xs) = …`); the other parameters may be any pattern
    let n = sig.param_types().len();
    let ok = !f.clauses.is_empty()
        && f.clauses.iter().all(|c| {
            c.pats.len() == n
                && arrows
                    .iter()
                    .all(|&k| matches!(c.pats.get(k), Some(ast::Pat::Var(..) | ast::Pat::Wild(_))))
        });
    (ok && !arrows.is_empty()).then_some(arrows)
}

/// `true` if `f` is UNSAFE to specialize — the complement of a PROVABLY-fresh producer.
///
/// A specialized direct call uses the closure's real convention (it may BORROW its arg), unlike
/// the generic `callclo` which is sound because Route C assumes a MOVE. So specialization is
/// sound only for a closure whose result CANNOT alias its argument. Detecting that in general
/// needs the post-lowering alias/consume analysis (a `case`-extracted element, a param embedded
/// in a container, a call to a consuming/aliasing function — `pairUp`, `fstT`, `reverse`,
/// `sumL` — all alias or consume in ways a syntactic scan can't safely clear).
///
/// The MVP allows only a provably-fresh SCALAR producer: the body is built solely from
/// arithmetic/comparison `BinOp`s over parameters and literals (`If` branches allowed), and its
/// tail is such a `BinOp` — a FRESH `Int`/`Integer`/`Bool`/`Float`, never the argument itself.
/// `sq x = x*x`, `addI a b = a+b`, `dbl x = x+x`, `gt2i n = n>2` qualify; anything with a call,
/// constructor, tuple, record, `case`, lambda, `let`, or a bare-variable tail does not — those
/// fall back to the sound generic HOF (Route C + AX0912). Widening this is the closure-argument
/// linearity arc (consume-inference `%1` for aliasing closures, or closing the verifier's
/// borrow-alias false-negative so unsound specializations are caught).
fn closure_unsafe_to_specialize(f: &ast::Func) -> bool {
    // A specialized direct call uses the closure's REAL convention, unlike the generic
    // `callclo`'s Route-C move. It is sound iff, for EVERY parameter, the direct call agrees:
    //   · a bare SCALAR (`is_bare_scalar`) is COPIED → always fine;
    //   · a heap param that does NOT ESCAPE via the result (a pure predicate `gt2 n = n > k`,
    //     an ignored arg) is a borrow the HOF reclaims as borrowed-then-dead → fine;
    //   · a heap param that ESCAPES (returned/embedded/case-extracted-and-returned) must be
    //     `%1` (concrete) — then the direct call MOVES it, matching Route C (`pairUp`, `fstT`);
    //   · otherwise (a param that escapes but is NOT `%1` — a bare-type-variable embed like
    //     `single :: a -> List a`, or an interior-alias return `grab w = inner w`) it is a
    //     BORROW-and-alias → UNSAFE, left to the generic HOF (Route C + AX0912).
    let Some(sig) = f.sig.as_ref() else {
        return true;
    };
    // A tuple pattern of plain binders (`big (a, b) = b > 1`, `\(a, b) -> …`) is judged
    // like a variable: safe iff none of its binders escapes.
    let plain_tuple = |p: &ast::Pat| {
        matches!(p, ast::Pat::Tuple(subs, _)
            if subs.iter().all(|s| matches!(s, ast::Pat::Var(..) | ast::Pat::Wild(_))))
    };
    if f.clauses.len() != 1
        || !f.clauses[0]
            .pats
            .iter()
            .all(|p| matches!(p, ast::Pat::Var(..) | ast::Pat::Wild(_)) || plain_tuple(p))
    {
        return true;
    }
    let clause = &f.clauses[0];
    let bodies: Vec<&ast::Expr> = match &clause.body {
        ast::Body::Plain(e) => vec![e],
        ast::Body::Guarded(arms) => arms.iter().map(|(_, r)| r).collect(),
    };
    let mults = sig.param_mults();
    let ptypes = sig.param_types();
    let all_safe = clause.pats.iter().enumerate().all(|(i, p)| {
        let Some(t) = ptypes.get(i) else { return false };
        if let ast::Pat::Tuple(subs, _) = p {
            // the tuple is borrowed unless a binder escapes (then it must be a concrete `%1`)
            let escapes = subs.iter().any(|s| {
                matches!(s, ast::Pat::Var(b, _) if bodies.iter().any(|body| escapes_via_result(b, body)))
            });
            return !escapes
                || (!core::ty_has_var(t) && mults.get(i) == Some(&ast::Mult::One));
        }
        // an ignored parameter never escapes: borrowed, then dead (an owned one is left to
        // the generic call, which reclaims it)
        if let ast::Pat::Wild(_) = p {
            return mults.get(i) != Some(&ast::Mult::One);
        }
        let ast::Pat::Var(n, _) = p else { return false };
        if !core::is_heap_shaped(t) || is_bare_scalar(t) {
            return true; // scalar (copied)
        }
        let escapes = bodies.iter().any(|b| escapes_via_result(n, b));
        if !escapes {
            return true; // pure borrow → HOF reclaims borrowed-then-dead
        }
        // escapes: must be a CONCRETE `%1` consume (direct call moves it, matching Route C).
        !core::ty_has_var(t) && mults.get(i) == Some(&ast::Mult::One)
    });
    !all_safe
}

fn for_each_func_expr_mut(f: &mut ast::Func, g: &mut dyn FnMut(&mut ast::Expr)) {
    for c in &mut f.clauses {
        match &mut c.body {
            ast::Body::Plain(e) => g(e),
            ast::Body::Guarded(arms) => arms.iter_mut().for_each(|(gd, r)| {
                g(gd);
                g(r);
            }),
        }
        for w in &mut c.wher {
            for_each_func_expr_mut(w, g);
        }
    }
}

/// Renames, throughout `m`, the `data` types in `types` (declarations, signatures, field types,
/// instance heads, `foreign` signatures) and the constructors in `cons` (declarations, uses,
/// patterns, record construction). Types and constructors are global, so no scope is tracked.
fn rename_types_and_cons(
    m: &mut ast::Module,
    types: &crate::fxhash::HashMap<String, String>,
    cons: &crate::fxhash::HashMap<String, String>,
) {
    fn ty(t: &mut ast::Type, types: &crate::fxhash::HashMap<String, String>) {
        match t {
            ast::Type::Con(n) => {
                if let Some(to) = types.get(n) {
                    *n = to.clone();
                }
            }
            ast::Type::App(a, b) => {
                ty(a, types);
                ty(b, types);
            }
            ast::Type::Arrow { from, to, .. } => {
                ty(from, types);
                ty(to, types);
            }
            ast::Type::Tuple(ts) => ts.iter_mut().for_each(|t| ty(t, types)),
            ast::Type::Var(_) | ast::Type::Unit => {}
        }
    }
    fn pat(p: &mut ast::Pat, cons: &crate::fxhash::HashMap<String, String>) {
        match p {
            ast::Pat::Con(n, ps, _) => {
                if let Some(to) = cons.get(n) {
                    *n = to.clone();
                }
                ps.iter_mut().for_each(|p| pat(p, cons));
            }
            ast::Pat::Tuple(ps, _) => ps.iter_mut().for_each(|p| pat(p, cons)),
            ast::Pat::Wild(_) | ast::Pat::Var(..) | ast::Pat::Int(..) | ast::Pat::Str(..) => {}
        }
    }
    fn expr(
        e: &mut ast::Expr,
        types: &crate::fxhash::HashMap<String, String>,
        cons: &crate::fxhash::HashMap<String, String>,
    ) {
        match e {
            ast::Expr::Con(n, _) | ast::Expr::RecordCon(n, _, _) => {
                if let Some(to) = cons.get(n) {
                    *n = to.clone();
                }
            }
            ast::Expr::Case(_, arms, _) => arms.iter_mut().for_each(|(p, _)| pat(p, cons)),
            ast::Expr::Lam(ps, _, _) => ps.iter_mut().for_each(|p| pat(p, cons)),
            ast::Expr::Let(binds, _, _) => binds.iter_mut().for_each(|f| func(f, types, cons)),
            _ => {}
        }
        // (a `let`'s functions were renamed whole above; the walk below renames their bodies'
        // expressions again, which finds nothing left to rename)
        for_each_subexpr_mut(e, &mut |x| expr(x, types, cons));
    }
    fn func(
        f: &mut ast::Func,
        types: &crate::fxhash::HashMap<String, String>,
        cons: &crate::fxhash::HashMap<String, String>,
    ) {
        if let Some(t) = &mut f.sig {
            ty(t, types);
        }
        for c in &mut f.clauses {
            c.pats.iter_mut().for_each(|p| pat(p, cons));
            match &mut c.body {
                ast::Body::Plain(e) => expr(e, types, cons),
                ast::Body::Guarded(arms) => arms.iter_mut().for_each(|(g, r)| {
                    expr(g, types, cons);
                    expr(r, types, cons);
                }),
            }
            c.wher.iter_mut().for_each(|w| func(w, types, cons));
        }
    }
    for d in &mut m.datas {
        if let Some(to) = types.get(&d.name) {
            d.name = to.clone();
        }
        for c in &mut d.cons {
            if let Some(to) = cons.get(&c.name) {
                c.name = to.clone();
            }
            c.fields.iter_mut().for_each(|f| ty(&mut f.ty, types));
        }
    }
    m.funcs.iter_mut().for_each(|f| func(f, types, cons));
    for i in &mut m.instances {
        if let Some(to) = types.get(&i.ty_head) {
            i.ty_head = to.clone();
        }
        ty(&mut i.head_ty, types);
        i.methods.iter_mut().for_each(|f| func(f, types, cons));
    }
    for c in &mut m.classes {
        c.methods.iter_mut().for_each(|(_, t)| ty(t, types));
    }
    m.foreigns.iter_mut().for_each(|f| ty(&mut f.sig, types));
}

/// Mutable analogue of `for_each_subexpr`: applies `g` to each DIRECT child expression.
fn for_each_subexpr_mut(e: &mut ast::Expr, g: &mut dyn FnMut(&mut ast::Expr)) {
    match e {
        ast::Expr::App(a, b, _) | ast::Expr::BinOp(_, a, b, _) => {
            g(a);
            g(b);
        }
        ast::Expr::If(c, t, el, _) => {
            g(c);
            g(t);
            g(el);
        }
        ast::Expr::Case(s, arms, _) => {
            g(s);
            arms.iter_mut().for_each(|(_, b)| g(b));
        }
        ast::Expr::Let(binds, body, _) => {
            for f in binds {
                for_each_func_expr_mut(f, g);
            }
            g(body);
        }
        ast::Expr::Tuple(es, _) => es.iter_mut().for_each(g),
        ast::Expr::RecordCon(_, fs, _) => fs.iter_mut().for_each(|(_, x)| g(x)),
        ast::Expr::RecordUpd(b, fs, _) => {
            g(b);
            fs.iter_mut().for_each(|(_, x)| g(x));
        }
        ast::Expr::Lam(_, body, _) => g(body),
        _ => {}
    }
}

/// Peels a curried application `((f a0) a1) …` into its head expr and left→right args.
fn app_spine(e: &ast::Expr) -> (&ast::Expr, Vec<&ast::Expr>) {
    let mut args = Vec::new();
    let mut cur = e;
    while let ast::Expr::App(f, a, _) = cur {
        args.push(a.as_ref());
        cur = f;
    }
    args.reverse();
    (cur, args)
}

/// Records a `(hof, closure)` demand for each application of an MVP HOF whose arrow argument
/// is a bare top-level function name. Recurses into every sub-expression.
/// The variables a pattern binds (recursively through `Con`/`Tuple`).
fn pat_bound(pat: &ast::Pat, out: &mut crate::fxhash::HashSet<String>) {
    match pat {
        ast::Pat::Var(n, _) => {
            out.insert(n.clone());
        }
        ast::Pat::Con(_, subs, _) | ast::Pat::Tuple(subs, _) => {
            subs.iter().for_each(|p| pat_bound(p, out));
        }
        _ => {}
    }
}

/// SCOPE-AWARE demand collection: records `(hof, closure)` for an application of an MVP HOF
/// whose arrow argument is a bare TOP-LEVEL function name that is NOT locally shadowed. Without
/// the `bound` set a local predicate parameter named `p` (the prelude's `any p …`, `filter p …`)
/// would be mis-resolved to a same-named top-level CAF (`rsa_modexp`'s prime `p`) → a nonsense
/// `any$$p` clone that binds an `Integer` where a function is expected.
/// How many arguments a higher-order call applies to its closure first (`filter (gt n)`: one,
/// `n`) is what the clone takes as leading parameters. It was worked out from the arities alone —
/// the closure's minus its slot's (`gt :: Int -> Int -> Bool` in `a -> Bool`: one) — which is
/// wrong when the slot's result is itself a function: `map max3 xs` applies `max3` to nothing,
/// its `b` being `Int -> Int`, and the clone made for one capture was called with none (a type
/// error on a correct program). A clone is keyed by the closure's name, with the count of
/// arguments applied first when that is not what the arities imply (`map$$max3$a0`), so the
/// names of every other clone stay as they were.
#[derive(Default)]
struct CapArity {
    /// a closure function → the arrows of its signature
    clos: crate::fxhash::HashMap<String, usize>,
    /// a higher-order function → the arrows of its closure slot's type
    slot: crate::fxhash::HashMap<String, usize>,
}

impl CapArity {
    fn of(module: &ast::Module, hof_arrow: &crate::fxhash::HashMap<String, usize>) -> Self {
        if std::env::var_os("AXION_NO_HOF_PREAPPLIED").is_some() {
            return Self::default();
        }
        let mut ar = Self::default();
        for f in &module.funcs {
            let Some(sig) = &f.sig else { continue };
            ar.clos.insert(f.name.clone(), sig.param_types().len());
            if let Some(&k) = hof_arrow.get(&f.name) {
                if let Some(t) = sig.param_types().get(k) {
                    ar.slot.insert(f.name.clone(), t.param_types().len());
                }
            }
        }
        ar
    }

    fn key(&self, hof: &str, clos: &str, applied: usize) -> String {
        match (self.clos.get(clos), self.slot.get(hof)) {
            (Some(&g), Some(&s)) if g.saturating_sub(s) != applied => format!("{clos}$a{applied}"),
            _ => clos.to_string(),
        }
    }

    /// a key → the closure's name, and the count of arguments applied first if it says one
    fn split(key: &str) -> (&str, Option<usize>) {
        if let Some((c, n)) = key.rsplit_once("$a") {
            if let Ok(n) = n.parse() {
                return (c, Some(n));
            }
        }
        (key, None)
    }

    fn base(key: &str) -> &str {
        Self::split(key).0
    }
}

fn collect_hof_demands(
    e: &ast::Expr,
    hof_arrow: &crate::fxhash::HashMap<String, usize>,
    fn_names: &crate::fxhash::HashSet<String>,
    ar: &CapArity,
    bound: &mut crate::fxhash::HashSet<String>,
    out: &mut crate::fxhash::HashSet<(String, String)>,
) {
    if let ast::Expr::App(..) = e {
        let (head, args) = app_spine(e);
        if let ast::Expr::Var(h, _) = head {
            if !bound.contains(h) {
                if let Some(&k) = hof_arrow.get(h) {
                    // the closure arg is a bare name (`filter gt2`) OR a PARTIAL APPLICATION
                    // (`filter (gt n)`) — spine its head to the concrete function; the
                    // captures are the pre-applied args, threaded at the clone's leading params.
                    if let Some(arg_k) = args.get(k) {
                        let (chead, caps) = app_spine(arg_k);
                        if let ast::Expr::Var(g, _) = chead {
                            if fn_names.contains(g) && !bound.contains(g) {
                                out.insert((h.clone(), ar.key(h, g, caps.len())));
                            }
                        }
                    }
                }
            }
        }
    }
    for_each_subexpr_scoped(e, bound, &mut |c, b| {
        collect_hof_demands(c, hof_arrow, fn_names, ar, b, out);
    });
}

/// Applies `g` to each DIRECT child expression together with the variables in scope THERE
/// (`bound` extended by any binders the enclosing form introduces — `case` pattern vars,
/// `let`-bound names + their clause params, lambda params). The mutable twin is
/// `for_each_subexpr_scoped_mut`.
fn for_each_subexpr_scoped(
    e: &ast::Expr,
    bound: &mut crate::fxhash::HashSet<String>,
    g: &mut dyn FnMut(&ast::Expr, &mut crate::fxhash::HashSet<String>),
) {
    match e {
        ast::Expr::App(a, b, _) | ast::Expr::BinOp(_, a, b, _) => {
            g(a, bound);
            g(b, bound);
        }
        ast::Expr::If(c, t, el, _) => {
            g(c, bound);
            g(t, bound);
            g(el, bound);
        }
        ast::Expr::Case(s, arms, _) => {
            g(s, bound);
            for (pat, body) in arms {
                let added = scope_pats(bound, std::slice::from_ref(pat));
                g(body, bound);
                unscope(bound, added);
            }
        }
        ast::Expr::Let(binds, body, _) => {
            let added = scope_names(bound, binds.iter().map(|f| &f.name));
            for f in binds {
                for c in &f.clauses {
                    let inner = scope_pats(bound, &c.pats);
                    match &c.body {
                        ast::Body::Plain(be) => g(be, bound),
                        ast::Body::Guarded(arms) => arms.iter().for_each(|(gg, r)| {
                            g(gg, bound);
                            g(r, bound);
                        }),
                    }
                    unscope(bound, inner);
                }
            }
            g(body, bound);
            unscope(bound, added);
        }
        ast::Expr::Tuple(es, _) => es.iter().for_each(|x| g(x, bound)),
        ast::Expr::RecordCon(_, fs, _) => fs.iter().for_each(|(_, x)| g(x, bound)),
        ast::Expr::RecordUpd(b, fs, _) => {
            g(b, bound);
            fs.iter().for_each(|(_, x)| g(x, bound));
        }
        ast::Expr::Lam(pats, body, _) => {
            let added = scope_pats(bound, pats);
            g(body, bound);
            unscope(bound, added);
        }
        _ => {}
    }
}

/// Adds `names` to the scope `bound`, returning the ones it did not hold (for [`unscope`]).
/// A scope grows and shrinks in place: copying it at every `let`, `case` arm and lambda made a
/// long `do` block quadratic.
fn scope_names<'a>(
    bound: &mut crate::fxhash::HashSet<String>,
    names: impl Iterator<Item = &'a String>,
) -> Vec<String> {
    names
        .filter(|n| bound.insert((*n).clone()))
        .cloned()
        .collect()
}

/// [`scope_names`] for the variables `pats` bind.
fn scope_pats(bound: &mut crate::fxhash::HashSet<String>, pats: &[ast::Pat]) -> Vec<String> {
    let mut names = crate::fxhash::HashSet::default();
    pats.iter().for_each(|p| pat_bound(p, &mut names));
    names
        .into_iter()
        .filter(|n| bound.insert(n.clone()))
        .collect()
}

/// Undoes a [`scope_names`]/[`scope_pats`].
fn unscope(bound: &mut crate::fxhash::HashSet<String>, added: Vec<String>) {
    for n in added {
        bound.remove(&n);
    }
}

fn for_each_subexpr_scoped_mut(
    e: &mut ast::Expr,
    bound: &mut crate::fxhash::HashSet<String>,
    g: &mut dyn FnMut(&mut ast::Expr, &mut crate::fxhash::HashSet<String>),
) {
    match e {
        ast::Expr::App(a, b, _) | ast::Expr::BinOp(_, a, b, _) => {
            g(a, bound);
            g(b, bound);
        }
        ast::Expr::If(c, t, el, _) => {
            g(c, bound);
            g(t, bound);
            g(el, bound);
        }
        ast::Expr::Case(s, arms, _) => {
            g(s, bound);
            for (pat, body) in arms {
                let added = scope_pats(bound, std::slice::from_ref(pat));
                g(body, bound);
                unscope(bound, added);
            }
        }
        ast::Expr::Let(binds, body, _) => {
            let added = scope_names(bound, binds.iter().map(|f| &f.name));
            for f in binds.iter_mut() {
                for c in &mut f.clauses {
                    let inner = scope_pats(bound, &c.pats);
                    match &mut c.body {
                        ast::Body::Plain(be) => g(be, bound),
                        ast::Body::Guarded(arms) => arms.iter_mut().for_each(|(gg, r)| {
                            g(gg, bound);
                            g(r, bound);
                        }),
                    }
                    unscope(bound, inner);
                }
            }
            g(body, bound);
            unscope(bound, added);
        }
        ast::Expr::Tuple(es, _) => es.iter_mut().for_each(|x| g(x, bound)),
        ast::Expr::RecordCon(_, fs, _) => fs.iter_mut().for_each(|(_, x)| g(x, bound)),
        ast::Expr::RecordUpd(b, fs, _) => {
            g(b, bound);
            fs.iter_mut().for_each(|(_, x)| g(x, bound));
        }
        ast::Expr::Lam(pats, body, _) => {
            let added = scope_pats(bound, pats);
            g(body, bound);
            unscope(bound, added);
        }
        _ => {}
    }
}

/// Rewrites `hof … g …` (g the resolved closure at the arrow slot) to `hof$$g …` (arrow arg
/// dropped) wherever `(hof, g)` was generated. Bottom-up so nested/curried spines resolve.
/// SCOPE-AWARE (`bound`): a locally-shadowed `hof`/`g` is left alone (a local `filter p` where
/// `p` is a bound predicate must NOT be rewritten to a top-level `filter$$p`).
fn rewrite_hof_calls(
    e: &mut ast::Expr,
    generated: &crate::fxhash::HashSet<(String, String)>,
    hof_arrow: &crate::fxhash::HashMap<String, usize>,
    fn_names: &crate::fxhash::HashSet<String>,
    ar: &CapArity,
    bound: &mut crate::fxhash::HashSet<String>,
) {
    for_each_subexpr_scoped_mut(e, bound, &mut |c, b| {
        rewrite_hof_calls(c, generated, hof_arrow, fn_names, ar, b);
    });
    if !matches!(e, ast::Expr::App(..)) {
        return;
    }
    let (head, args) = app_spine(e);
    let ast::Expr::Var(h, hspan) = head else {
        return;
    };
    let (h, hspan) = (h.clone(), *hspan);
    if bound.contains(&h) {
        return;
    }
    let Some(&k) = hof_arrow.get(&h) else {
        return;
    };
    // the closure arg is a bare name or a partial application — spine to (g, captures).
    let Some(arg_k) = args.get(k) else {
        return;
    };
    let (chead, caps) = app_spine(arg_k);
    let ast::Expr::Var(g, _) = chead else {
        return;
    };
    let key = ar.key(&h, g, caps.len());
    if !fn_names.contains(g) || bound.contains(g) || !generated.contains(&(h.clone(), key.clone()))
    {
        return;
    }
    let mangled = format!("{h}$${key}");
    let span = e.span();
    // clone the pre-applied captures (leading), then the HOF args other than the arrow slot.
    let mut new_args: Vec<ast::Expr> = caps.iter().map(|c| (*c).clone()).collect();
    new_args.extend(
        args.iter()
            .enumerate()
            .filter(|(i, _)| *i != k)
            .map(|(_, a)| (*a).clone()),
    );
    let mut out = ast::Expr::Var(mangled, hspan);
    for a in new_args {
        out = ast::Expr::App(Box::new(out), Box::new(a), span);
    }
    *e = out;
}

/// Splits a signature's leading `n` arrows: returns the first `n` parameter types and the
/// RESIDUAL type after applying `n` arguments (`Integer -> Integer -> Bool`, n=1 → `([Integer],
/// Integer -> Bool)`). Used to type a PARTIAL-APPLICATION closure (`gt n` — `gt`'s residual
/// after the captured `n`) and to recover the captured params' types for the clone's leading
/// parameters.
fn split_arrows(sig: &ast::Type, n: usize) -> (Vec<ast::Type>, ast::Type) {
    let mut caps = Vec::new();
    let mut cur = sig;
    for _ in 0..n {
        if let ast::Type::Arrow { from, to, .. } = cur {
            caps.push((**from).clone());
            cur = to;
        } else {
            break;
        }
    }
    (caps, cur.clone())
}

/// Prepends borrowed (`Many`) parameter arrows to a type: `[A, B]`, `R` → `A -> B -> R`. The
/// captured args of a partial-application closure are threaded as LEADING params of the clone;
/// they are borrowed (used across the whole traversal, e.g. a predicate's `> n` each element),
/// and consume-inference re-derives `%1` from the clone body where a capture is actually moved.
fn prepend_arrows(caps: &[ast::Type], body: ast::Type) -> ast::Type {
    let mut t = body;
    for c in caps.iter().rev() {
        t = ast::Type::Arrow {
            mult: ast::Mult::Many,
            from: Box::new(c.clone()),
            to: Box::new(t),
        };
    }
    t
}

/// Replaces every free `Var(from)` with a (cloned) expression `repl`, non-scope-aware like
/// `rename_var` — used to rewrite the closure parameter `p` to the concrete closure applied to
/// its captured params (`p x` → `gt cap0 x`) inside a specialized clone.
fn replace_var_with_expr(e: &mut ast::Expr, from: &str, repl: &ast::Expr) {
    if let ast::Expr::Var(n, _) = e {
        if n == from {
            *e = repl.clone();
            return;
        }
    }
    for_each_subexpr_mut(e, &mut |c| replace_var_with_expr(c, from, repl));
}

/// Builds the specialized clone `hof$$clos`: drops the arrow parameter (signature + pattern),
/// and rewrites the closure parameter to the concrete closure throughout the body. For a bare
/// closure (`filter gt2`) that is `f x…` → `gt2 x…`. For a PARTIAL-APPLICATION closure (`filter
/// (gt n)` — `gt`'s arity exceeds the arrow-param's by the number of captures) the captured
/// args are threaded as LEADING parameters `cap0…` of the clone and `f x…` becomes `gt cap0…
/// x…`; the call site supplies the captures (`filter$$gt n xs`). Recursive self-calls and
/// nested HOF calls are redirected by the driver's global `rewrite_hof_calls` pass afterward.
#[allow(clippy::too_many_arguments)]
fn make_hof_spec(
    src: &ast::Func,
    k: usize,
    (key, clos, pre): (&str, &str, Option<usize>),
    clos_sig: Option<&ast::Type>,
    clos_constraints: &[(String, String)],
    delta: usize,
    written: Option<&[ast::Mult]>,
    src_caller_view: Option<&[ast::Mult]>,
    lent_params: &[usize],
) -> Option<(ast::Func, Option<Vec<ast::Mult>>)> {
    let mut clone = src.clone();
    let mut inherited = None;
    clone.name = format!("{}$${key}", src.name);
    // shift the clone's spans into a unique (deterministic) range so its inference keys don't
    // collide with the source's or another clone's (see `span_base` in `specialize_hofs`).
    offset_func_spans(&mut clone, delta);
    // each clause's name for the closure parameter (`None`: it ignores it) and that pattern's
    // span (`arrow_params` guarantees a name or `_` in every clause)
    let params: Vec<(Option<String>, ast::Span)> = clone
        .clauses
        .iter()
        .map(|c| match c.pats.get(k) {
            Some(ast::Pat::Var(n, sp)) => Some((Some(n.clone()), *sp)),
            Some(ast::Pat::Wild(sp)) => Some((None, *sp)),
            _ => None,
        })
        .collect::<Option<_>>()?;
    // capture count = the closure's arity beyond the arrow parameter's arity (the number of
    // args a partial application pre-applies). `filter (gt n)`: `gt` is arity 2, filter's
    // arrow `a -> Bool` is arity 1 → 1 capture. A bare closure is 0 captures (the prior path).
    let arrow_arity = clone
        .sig
        .as_ref()
        .and_then(|s| s.param_types().get(k).map(|t| t.param_types().len()))
        .unwrap_or(1);
    let g_arity = clos_sig
        .map(|s| s.param_types().len())
        .unwrap_or(arrow_arity);
    // (unless the calls say otherwise: `map max3 xs` applies `max3` to nothing first, its result
    // `b` being a function — `CapArity`)
    let captures = pre.unwrap_or(g_arity.saturating_sub(arrow_arity));
    // the closure's RESIDUAL type after its captured args (for the type-var match below), and
    // the captured params' types (for the clone's leading params).
    let (cap_tys, residual_clos_sig) = match clos_sig {
        Some(s) if captures > 0 => {
            let (c, r) = split_arrows(s, captures);
            (c, Some(r))
        }
        _ => (Vec::new(), clos_sig.cloned()),
    };
    // drop the arrow parameter from the signature, then SPECIALIZE the remaining type
    // variables to the concrete types bound by the closure. Matching the HOF's arrow-param
    // type (`a -> b`) against the closure's (residual) signature (`Integer -> Bool`) binds
    // `a`/`b`, so the clone's `List a -> List b` becomes concrete — WITHOUT this the call-site
    // result carries an unresolved generic mono key and the concrete-element reclamation reads
    // a garbage size → heap corruption (`map pairUp`/`map fstT`). Captured param types are
    // then prepended so the clone is `cap0_ty -> … -> <dropped hof sig>`.
    if let Some(sig) = &clone.sig {
        let mut dropped = drop_arrow_param(sig, k);
        let mut subst = crate::fxhash::HashMap::default();
        if let (Some(arrow_ty), Some(cs)) = (
            sig.param_types().get(k).copied(),
            residual_clos_sig.as_ref(),
        ) {
            if match_type(arrow_ty, cs, &mut subst) {
                dropped = subst_type(&dropped, &subst);
            } else {
                subst.clear();
            }
        }
        // A CONSTRAINED closure (`myEq :: Eq a => …`) makes the clone constrained too: its body
        // calls the closure at the clone's own types, so the class specialization must clone it
        // per type (`delBy$$myEq$P` calling `myEq$P`). The closure's variables reach the clone's
        // signature through `subst`; a HOF variable the closure does not bind keeps its name, so
        // one that clashes with a closure variable would conflate the two — give up then (the
        // generic HOF is used). The source's own constraints follow its variables through `subst`.
        if !clos_constraints.is_empty() {
            let mut hof_vars = crate::fxhash::HashSet::default();
            infer::type_vars(sig, &mut hof_vars);
            let mut clos_vars = crate::fxhash::HashSet::default();
            if let Some(cs) = residual_clos_sig.as_ref() {
                infer::type_vars(cs, &mut clos_vars);
            }
            if hof_vars
                .iter()
                .any(|v| !subst.contains_key(v) && clos_vars.contains(v))
            {
                return None;
            }
            let mut cs: Vec<(String, String)> = Vec::new();
            for (cls, v) in &clone.constraints {
                match subst.get(v) {
                    Some(ast::Type::Var(w)) => cs.push((cls.clone(), w.clone())),
                    Some(_) => {} // now a concrete type: resolved directly in the body
                    None => cs.push((cls.clone(), v.clone())),
                }
            }
            cs.extend(clos_constraints.iter().cloned());
            let mut seen = crate::fxhash::HashSet::default();
            cs.retain(|c| seen.insert(c.clone()));
            // each constraint must dispatch on a variable the clone's parameters still carry
            let mut left = crate::fxhash::HashSet::default();
            infer::type_vars(&dropped, &mut left);
            if cs.iter().any(|(_, v)| !left.contains(v)) {
                return None;
            }
            clone.constraints = cs;
        }
        let mut new_sig = prepend_arrows(&cap_tys, dropped);
        // What a CALLER of the clone sees is what it would see calling the generic HOF (the
        // inferred `%1`s included), so the linearity check gives the same verdict as the
        // engine, which never specializes (`db::processed_module`). A clone of a clone chains
        // through its source's caller view.
        let mut view = new_sig.param_mults();
        if let Some(b) = src_caller_view {
            for (j, m) in b.iter().enumerate() {
                if j != k {
                    if let Some(slot) = view.get_mut(captures + if j < k { j } else { j - 1 }) {
                        *slot = *m;
                    }
                }
            }
        }
        // …except where the generic HOF owns a param only through its closure and this closure
        // lends: the editor's checker lends it too (`check::call_mults`), so callers agree
        for &j in lent_params {
            if j != k {
                if let Some(slot) = view.get_mut(captures + if j < k { j } else { j - 1 }) {
                    *slot = ast::Mult::Many;
                }
            }
        }
        inherited = Some(view);
        // Ownership is re-inferred from the SPECIALIZED body (the second consume pass), so a
        // param starts from what the user wrote, not from the generic HOF's inferred `%1`. The
        // generic `sumWith f xs` must own `xs` (an unknown `f` may keep each element), but
        // `sumWith$$strLen` only reads it; inheriting the `%1` made it consume the list, so a
        // caller reusing the list afterwards was refused (AX0910). A source that is itself a
        // clone has no written entry: its multiplicities were already reset this way. Only the
        // clone's OWN body and its lowering use these; callers use `inherited` above.
        if let Some(w) = written {
            for (j, m) in w.iter().enumerate() {
                if j == k {
                    continue;
                }
                let at = captures + if j < k { j } else { j - 1 };
                set_param_mult(&mut new_sig, at, *m);
            }
        }
        clone.sig = Some(new_sig);
    }
    // fresh leading capture parameters, and the closure-param replacement `gt cap0 cap1 …`.
    let cap_names: Vec<String> = (0..captures).map(|i| format!("_cap{i}")).collect();
    // A clone of a clone already has capture parameters of its own (`sumK$$hoflamcap0` has
    // `_cap0 _cap1`, the captures of the lambda it was made for): give those other names first, or
    // the new ones would shadow them and the lambda would read the wrong value (a continuation
    // `\r -> k (r + n)` passed down a recursion added the inner `n` twice).
    let depth = clone.name.matches("$$").count();
    for cl in &mut clone.clauses {
        // (the parameter being replaced may be one of them, a captured closure: it keeps its name)
        let mut taken = Vec::new();
        for (i, p) in cl.pats.iter_mut().enumerate() {
            if let ast::Pat::Var(n, _) = p {
                if i != k && cap_names.contains(n) {
                    let new = format!("{n}_{depth}");
                    taken.push((std::mem::replace(n, new.clone()), new));
                }
            }
        }
        for (old, new) in taken {
            match &mut cl.body {
                ast::Body::Plain(e) => rename_var(e, &old, &new),
                ast::Body::Guarded(arms) => arms.iter_mut().for_each(|(g, r)| {
                    rename_var(g, &old, &new);
                    rename_var(r, &old, &new);
                }),
            }
            for w in &mut cl.wher {
                for_each_func_expr_mut(w, &mut |e| rename_var(e, &old, &new));
            }
        }
    }
    for (cl, (param, pspan)) in clone.clauses.iter_mut().zip(params) {
        cl.pats.remove(k);
        // Each capture gets its OWN (zero-width) span: rewrites are keyed by span, and the class
        // specialization renames the closure (`hoflamc7` → `hoflamc7$P`) at `pspan` — a capture
        // sharing that span would be renamed with it.
        let repl = {
            let mut e = ast::Expr::Var(clos.to_string(), pspan);
            for (i, c) in cap_names.iter().enumerate() {
                let csp = (pspan.0 + i, pspan.0 + i);
                e = ast::Expr::App(Box::new(e), Box::new(ast::Expr::Var(c.clone(), csp)), pspan);
            }
            e
        };
        for name in cap_names.iter().rev() {
            cl.pats.insert(0, ast::Pat::Var(name.clone(), pspan));
        }
        // rewrite the closure param → the concrete closure (applied to its captures)
        let Some(param) = param else { continue };
        let rw = |e: &mut ast::Expr| {
            if captures == 0 {
                rename_var(e, &param, clos);
            } else {
                replace_var_with_expr(e, &param, &repl);
            }
        };
        match &mut cl.body {
            ast::Body::Plain(e) => rw(e),
            ast::Body::Guarded(arms) => arms.iter_mut().for_each(|(g, r)| {
                rw(g);
                rw(r);
            }),
        }
        for w in &mut cl.wher {
            for_each_func_expr_mut(w, &mut |e| rw(e));
        }
    }
    Some((clone, inherited))
}

/// Removes the `k`-th top-level arrow (parameter) from a function signature.
fn drop_arrow_param(sig: &ast::Type, k: usize) -> ast::Type {
    match sig {
        ast::Type::Arrow { mult, from, to } => {
            if k == 0 {
                (**to).clone()
            } else {
                ast::Type::Arrow {
                    mult: *mult,
                    from: from.clone(),
                    to: Box::new(drop_arrow_param(to, k - 1)),
                }
            }
        }
        _ => sig.clone(),
    }
}

/// Per-clone span offset: a generated HOF clone is a copy of its source and thus shares its
/// byte SPANS. Inference keys `makecon_tys`/`con_ret_tys`/`call_ret_tys` globally by span, so
/// two clones of the same HOF (`map$$pairUp`, `map$$getFst`) would COLLIDE — the last inferred
/// overwrites the others' result types → wrong mono keys → heap corruption. Shift every span in
/// a clone into a unique high range so its nodes key distinctly. The offset comes from a
/// DETERMINISTIC per-`specialize_hofs`-call counter (not a global) so the same module always
/// produces the same clone spans — otherwise the salsa `processed_module` output would vary
/// across edits and invalidate every declaration. Spans then no longer point at real source,
/// but a synthesized clone never surfaces a diagnostic (its bodies are correct by construction).
/// Moves a span into clone band `d`, REPLACING any band it already has: a clone of a clone
/// (`keepBoth$$a$$b`, copied from `keepBoth$$a`) must land in its own band, not in the sum of
/// both offsets. That sum is another clone's band, so the two would share span-keyed inference
/// facts (a call's result type) and lower each other's expressions at the wrong type.
fn offset_span(s: &mut ast::Span, d: usize) {
    s.0 = s.0 % diag::CLONE_SPAN_STRIDE + d;
    s.1 = s.1 % diag::CLONE_SPAN_STRIDE + d;
}

fn offset_pat(p: &mut ast::Pat, d: usize) {
    match p {
        ast::Pat::Wild(s) | ast::Pat::Var(_, s) | ast::Pat::Int(_, s) | ast::Pat::Str(_, s) => {
            offset_span(s, d);
        }
        ast::Pat::Con(_, ps, s) | ast::Pat::Tuple(ps, s) => {
            offset_span(s, d);
            ps.iter_mut().for_each(|p| offset_pat(p, d));
        }
    }
}

fn offset_expr(e: &mut ast::Expr, d: usize) {
    use ast::Expr::{
        App, BinOp, Case, Con, Float, If, Int, Lam, Let, RecordCon, RecordUpd, Str, Tuple, Var,
    };
    match e {
        Int(_, s) | Float(_, s) | Str(_, s) | Var(_, s) | Con(_, s) => offset_span(s, d),
        App(a, b, s) | BinOp(_, a, b, s) => {
            offset_span(s, d);
            offset_expr(a, d);
            offset_expr(b, d);
        }
        If(c, t, el, s) => {
            offset_span(s, d);
            offset_expr(c, d);
            offset_expr(t, d);
            offset_expr(el, d);
        }
        Let(binds, body, s) => {
            offset_span(s, d);
            binds.iter_mut().for_each(|f| offset_func_spans(f, d));
            offset_expr(body, d);
        }
        Case(scrut, arms, s) => {
            offset_span(s, d);
            offset_expr(scrut, d);
            for (p, b) in arms {
                offset_pat(p, d);
                offset_expr(b, d);
            }
        }
        Tuple(es, s) => {
            offset_span(s, d);
            es.iter_mut().for_each(|x| offset_expr(x, d));
        }
        RecordCon(_, fs, s) => {
            offset_span(s, d);
            fs.iter_mut().for_each(|(_, x)| offset_expr(x, d));
        }
        RecordUpd(b, fs, s) => {
            offset_span(s, d);
            offset_expr(b, d);
            fs.iter_mut().for_each(|(_, x)| offset_expr(x, d));
        }
        Lam(ps, body, s) => {
            offset_span(s, d);
            ps.iter_mut().for_each(|p| offset_pat(p, d));
            offset_expr(body, d);
        }
    }
}

/// Moves every expression span of a parsed module (functions, `where`-locals, instance methods)
/// into its own band `band * CLONE_SPAN_STRIDE` (see [`diag::PRELUDE_SPAN_BAND`]).
fn band_module_spans(m: &mut ast::Module, band: usize) {
    let d = band * diag::CLONE_SPAN_STRIDE;
    m.funcs.iter_mut().for_each(|f| offset_func_spans(f, d));
    for i in &mut m.instances {
        i.methods.iter_mut().for_each(|f| offset_func_spans(f, d));
        offset_span(&mut i.span, d);
    }
    m.classes
        .iter_mut()
        .for_each(|c| offset_span(&mut c.span, d));
    // (and its `foreign` declarations, so a diagnostic on one names the module's file and line)
    m.foreigns
        .iter_mut()
        .for_each(|f| offset_span(&mut f.span, d));
    m.foreign_structs
        .iter_mut()
        .for_each(|f| offset_span(&mut f.span, d));
}

fn offset_func_spans(f: &mut ast::Func, d: usize) {
    // a clone (moved into a band below the generated ones): diagnostics inside it are shown
    // against the file its source came from (the prelude's, an import's)
    let to = d / diag::CLONE_SPAN_STRIDE;
    if to < diag::STRUCT_SPAN_BAND && f.span != (0, 0) {
        diag::register_clone_band(to, f.span.0 / diag::CLONE_SPAN_STRIDE);
    }
    offset_span(&mut f.span, d);
    for c in &mut f.clauses {
        offset_span(&mut c.span, d);
        c.pats.iter_mut().for_each(|p| offset_pat(p, d));
        match &mut c.body {
            ast::Body::Plain(e) => offset_expr(e, d),
            ast::Body::Guarded(arms) => arms.iter_mut().for_each(|(g, r)| {
                offset_expr(g, d);
                offset_expr(r, d);
            }),
        }
        c.wher.iter_mut().for_each(|w| offset_func_spans(w, d));
    }
}

/// One-directional structural match: binds each type VARIABLE in `pat` (the HOF's arrow-param
/// type) to the corresponding concrete sub-type of `concrete` (the closure's signature).
/// Returns `false` on a structural mismatch or an inconsistent binding (caller falls back to
/// the generic — un-substituted — signature).
fn match_type(
    pat: &ast::Type,
    concrete: &ast::Type,
    subst: &mut crate::fxhash::HashMap<String, ast::Type>,
) -> bool {
    use ast::Type::{App, Arrow, Con, Tuple, Unit, Var};
    match (pat, concrete) {
        (Var(v), _) => match subst.get(v) {
            Some(prev) => types_equal(prev, concrete),
            None => {
                subst.insert(v.clone(), concrete.clone());
                true
            }
        },
        (Con(a), Con(b)) => a == b,
        (App(f1, a1), App(f2, a2)) => match_type(f1, f2, subst) && match_type(a1, a2, subst),
        (
            Arrow {
                from: f1, to: t1, ..
            },
            Arrow {
                from: f2, to: t2, ..
            },
        ) => match_type(f1, f2, subst) && match_type(t1, t2, subst),
        (Tuple(xs), Tuple(ys)) if xs.len() == ys.len() => {
            xs.iter().zip(ys).all(|(x, y)| match_type(x, y, subst))
        }
        (Unit, Unit) => true,
        _ => false,
    }
}

/// Structural type equality (used for the `match_type` consistency check; avoids depending on
/// a `PartialEq` derive that is gated behind optional features).
fn types_equal(a: &ast::Type, b: &ast::Type) -> bool {
    use ast::Type::{App, Arrow, Con, Tuple, Unit, Var};
    match (a, b) {
        (Var(x), Var(y)) | (Con(x), Con(y)) => x == y,
        (App(f1, a1), App(f2, a2)) => types_equal(f1, f2) && types_equal(a1, a2),
        (
            Arrow {
                from: f1, to: t1, ..
            },
            Arrow {
                from: f2, to: t2, ..
            },
        ) => types_equal(f1, f2) && types_equal(t1, t2),
        (Tuple(xs), Tuple(ys)) if xs.len() == ys.len() => {
            xs.iter().zip(ys).all(|(x, y)| types_equal(x, y))
        }
        (Unit, Unit) => true,
        _ => false,
    }
}

/// Applies a type-variable substitution to a type.
fn subst_type(t: &ast::Type, subst: &crate::fxhash::HashMap<String, ast::Type>) -> ast::Type {
    use ast::Type::{App, Arrow, Con, Tuple, Unit, Var};
    match t {
        Var(v) => subst.get(v).cloned().unwrap_or_else(|| t.clone()),
        Con(_) | Unit => t.clone(),
        App(f, a) => App(
            Box::new(subst_type(f, subst)),
            Box::new(subst_type(a, subst)),
        ),
        Arrow { mult, from, to } => Arrow {
            mult: *mult,
            from: Box::new(subst_type(from, subst)),
            to: Box::new(subst_type(to, subst)),
        },
        Tuple(xs) => Tuple(xs.iter().map(|x| subst_type(x, subst)).collect()),
    }
}

/// Renames every free `Var(from)` to `Var(to)` in an expression tree (MVP: ignores rebinding
/// shadows — a parameter name reused by an inner binder is vanishingly rare and caught by the net).
fn rename_var(e: &mut ast::Expr, from: &str, to: &str) {
    if let ast::Expr::Var(n, _) = e {
        if n == from {
            *n = to.to_string();
        }
        return;
    }
    for_each_subexpr_mut(e, &mut |c| rename_var(c, from, to));
}

/// Rewrites the monomorphic method uses to direct calls to the instance
/// impl, per inference's `span → impl-name` map. Walks all
/// bodies (top-level functions, `where`, lambdas, `case` arms, `let`).
type Resolutions = crate::fxhash::HashMap<(String, ast::Span), String>;

/// Consume-inference: synthesize `%1` on a signature parameter whose extracted
/// heap element escapes via the function's result (returned directly, or embedded
/// in a returned constructor/tuple/record — but NOT merely passed to a call, which
/// transforms it). Such a function CONSUMES the list (its result aliases the
/// elements), so it must own+reclaim it rather than borrow it (else the caller
/// double-frees the shared elements). See docs — this fixes the `head`/`append`/
/// `reverse` element-aliasing double-free on native.
fn infer_consumed_ownership(module: &mut ast::Module) -> crate::fxhash::HashSet<String> {
    use crate::fxhash::{HashMap, HashSet};
    let con_field_heap = con_field_heap_of(module);
    // data types that CARRY a heap payload: some constructor has a heap field. Distinguishes
    // `List` / a record with heap fields (a real reclamation need) from `Box Int` (a heap shell
    // wrapping only scalars — a scalar accessor's arg is a borrow, never consumed).
    let heap_payload_data: HashSet<String> = module
        .datas
        .iter()
        .filter(|d| {
            d.cons.iter().any(|c| {
                con_field_heap
                    .get(&c.name)
                    .is_some_and(|fs| fs.iter().any(|&h| h))
            })
        })
        .map(|d| d.name.clone())
        .collect();
    // `consuming[fn]` = parameter indices that are (or become) `%1`. Seeded from the
    // hand-written `%1`, then grown by Rule A (concrete consumers) and Rule B (generic
    // pure-escape). It is the authority the pure-escape fixpoint consults to decide
    // whether a field "moved into a call" is moved into a CONSUMING position.
    let mut consuming = Consuming {
        // monomorphic top-level functions: one passed as a higher-order function's closure
        // argument has its own ownership already settled here (see `Consuming::consumes_at`).
        // Each clause takes every parameter its signature lists: `mk n = big n` (`Int -> String
        // -> Int`) returns a closure, so `mk 1` is a complete call, not a partial application.
        mono_fns: std::rc::Rc::new(
            module
                .funcs
                .iter()
                .filter(|f| {
                    f.constraints.is_empty()
                        && f.sig.as_ref().is_some_and(|s| {
                            !core::ty_has_var(s)
                                && f.clauses
                                    .iter()
                                    .all(|c| c.pats.len() == s.param_types().len())
                        })
                        && !closure_unsafe_to_specialize(f)
                })
                .map(|f| f.name.clone())
                .collect(),
        ),
        arity: std::rc::Rc::new(
            module
                .funcs
                .iter()
                .filter_map(|f| Some((f.name.clone(), f.sig.as_ref()?.param_types().len())))
                .chain(
                    infer::builtin_sigs()
                        .into_iter()
                        .map(|(n, t)| (n, t.param_types().len())),
                )
                .collect(),
        ),
        lending_builtins: lending_builtins(module).into(),
        ..Consuming::default()
    };
    for f in &module.funcs {
        if let Some(sig) = &f.sig {
            let owned: HashSet<usize> = sig
                .param_mults()
                .iter()
                .enumerate()
                .filter(|(_, m)| **m == ast::Mult::One)
                .map(|(i, _)| i)
                .collect();
            if !owned.is_empty() {
                consuming.insert(f.name.clone(), owned);
            }
        }
    }
    // The second pass (over the higher-order clones) reads the generic HOFs' `%1`s from their
    // signatures, written by the first: which of them are owned only through the closure is what
    // the first pass published (`module.lends`), as the checker reads it. Without it a call the
    // specializer leaves alone (`map (\\zs -> length zs) ys` inside a `where`-local) looked
    // consuming: the enclosing function then owned its argument (a false AX0004 at a caller
    // using it again), though the checker's own rule lends through that lambda.
    for (g, ps, k) in &module.lends.closure_owned {
        consuming
            .via_closure
            .insert(g.clone(), ps.iter().copied().collect());
        consuming.closure_params.insert(g.clone(), *k);
    }
    // The built-ins that write an array in place consume it (their first argument): a function
    // handing its `Array` parameter to one owns that parameter (`bump a i = setArray a 0 i`), as
    // native code already treats it — so `bump cap 1` then `bump cap 2` is AX0001 here, not a
    // verifier failure later.
    for w in check::ARRAY_WRITERS {
        consuming.entry((*w).to_string()).or_default().insert(0);
    }
    for n in simd::names().filter(|n| matches!(simd::builtin(n), Some(simd::Builtin::Store(_)))) {
        consuming.entry(n.to_string()).or_default().insert(0);
    }
    // (func idx, param idx) pairs to force `%1`.
    let mut apply: Vec<(usize, usize)> = Vec::new();
    // a higher-order clone's parameters its callers only lend (`ast::Lends::kept_borrowed`): the
    // clone borrows them as the generic function does, whatever its concrete body would suggest
    let kept: HashSet<(String, usize)> = module.lends.kept_borrowed.iter().cloned().collect();
    let pinned = |f: &str, i: usize| kept.contains(&(f.to_string(), i));
    // Rule A — CONCRETE consumers: SOME extracted heap field is EMBEDDED in the result
    // (`Cons y (keep ys)`), so moving the elements beats copying each one. A field only
    // RETURNED (`firstBox xs = case xs of Cons b _ -> b; …`) does not make the param `%1`:
    // the param stays borrowed, and Auto-Drop hands the field back as a borrow (a pure
    // accessor) or copies it on the paths that mix it with a fresh value — so a caller may
    // keep using its list after the call.
    // Concrete because a var-carrying `%1` becomes an owning-generic (handled by B);
    // a concrete `%1` deep-drops the non-escaping fields via its resolved key.
    for (idx, f) in module.funcs.iter().enumerate() {
        let Some(sig) = &f.sig else { continue };
        if !f.constraints.is_empty() {
            continue;
        }
        let ptypes = sig.param_types();
        for i in consumed_params(f, &con_field_heap, true) {
            if ptypes
                .get(i)
                .is_some_and(|t| core::is_heap_shaped(t) && !core::ty_has_var(t))
                && !pinned(&f.name, i)
            {
                consuming.entry(f.name.clone()).or_default().insert(i);
                apply.push((idx, i));
            }
        }
        // Rule A′ — WHOLE-PARAM EMBED: a `Pat::Var` heap param placed DIRECTLY into a returned
        // container (`pairUp n = (n, 0)`, `single n = Cons n Nil`, `wrap x = Just x`) aliases
        // into the fresh result, so the fn must OWN it (`%1`) — a borrowed embed shares the
        // element with the caller and a deep-drop of both double-frees it. CONCRETE + genuinely
        // heap only (`is_heap_shaped && !ty_has_var && !is_bare_scalar` — a bare `Int` is COPIED,
        // a var-typed embed like `single :: a -> List a` is the generic case, left to Route C).
        // Kept SEPARATE from `consumed_params` (which feeds `alias_borrowers`/AX0912) so a fn
        // that embeds a FRESH value copying a scalar arg (`build … Cons (P{a=n}) …`) is not
        // mis-flagged as an element-aliasing borrower.
        for (i, (p, t)) in f
            .clauses
            .first()
            .map_or(&[][..], |c| &c.pats[..])
            .iter()
            .zip(&ptypes)
            .enumerate()
        {
            if let ast::Pat::Var(n, _) = p {
                let embeds = f.clauses.iter().any(|c| match &c.body {
                    ast::Body::Plain(e) => embedded_in_ctor(n, e),
                    ast::Body::Guarded(arms) => arms.iter().any(|(_, r)| embedded_in_ctor(n, r)),
                });
                if embeds
                    && core::is_heap_shaped(t)
                    && !core::ty_has_var(t)
                    && !is_bare_scalar(t)
                    && !consuming.get(&f.name).is_some_and(|s| s.contains(&i))
                    && !pinned(&f.name, i)
                {
                    consuming.entry(f.name.clone()).or_default().insert(i);
                    apply.push((idx, i));
                }
            }
        }
    }
    // Rule V — VIEWS CONSUME: a GENERIC param whose RECURSIVE (spine) field escapes via the
    // result (`tail`'s `Cons y ys -> Just ys`, `dropWhile`'s `… else Cons y ys`) hands its spine
    // to the caller. The caller must therefore MOVE the argument (core's view auto-move does), and
    // the cells and elements the function skips have no other owner — so the function owns the
    // param (`%1`) and reclaims them. Without it a view leaked its dropped prefix by design.
    // Concrete views are already `%1` by Rule A; this is the generic counterpart. Not exempt:
    // a view deep-drops the elements it skips, so it compiles natively only monomorphized.
    let con_spine: HashMap<String, Vec<bool>> = module
        .datas
        .iter()
        .flat_map(|d| {
            d.cons.iter().map(|c| {
                let flags = c
                    .fields
                    .iter()
                    .map(|f| f.ty.head_con() == Some(d.name.as_str()))
                    .collect();
                (c.name.clone(), flags)
            })
        })
        .collect();
    for (idx, f) in module.funcs.iter().enumerate() {
        let Some(sig) = &f.sig else { continue };
        if !f.constraints.is_empty() {
            continue;
        }
        let ptypes = sig.param_types();
        for i in consumed_params(f, &con_spine, false) {
            if consuming.get(&f.name).is_some_and(|s| s.contains(&i)) {
                continue;
            }
            if ptypes
                .get(i)
                .is_some_and(|t| core::is_heap_shaped(t) && core::ty_has_var(t))
                && !pinned(&f.name, i)
            {
                consuming.entry(f.name.clone()).or_default().insert(i);
                apply.push((idx, i));
            }
        }
    }
    // Rule C — WHOLE-PARAM HAND-OFF: a concrete heap param passed WHOLE to a consuming position
    // of another function (`keepW xs = length (filter$$big xs)`) is moved there, so this function
    // must own it too. Otherwise its caller keeps treating the argument as borrowed and may hand
    // the same value over twice (`keepW xs + keepW xs`, a double free) without AX0001. A least
    // fixpoint, since the hand-off chains (`twiceW` → `keepW` → `filter$$big`).
    loop {
        let mut changed = false;
        for (idx, f) in module.funcs.iter().enumerate() {
            let Some(sig) = &f.sig else { continue };
            if !f.constraints.is_empty() || f.clauses.len() != 1 {
                continue;
            }
            let ptypes = sig.param_types();
            for (i, (p, t)) in f.clauses[0].pats.iter().zip(&ptypes).enumerate() {
                let ast::Pat::Var(n, _) = p else { continue };
                if consuming.get(&f.name).is_some_and(|s| s.contains(&i))
                    || !core::is_heap_shaped(t)
                    || core::ty_has_var(t)
                    || is_bare_scalar(t)
                {
                    continue;
                }
                // what this function's `where`-locals consume (`rev xs = go Nil xs`, `go` rebuilding
                // from its list): the batch lowering keeps such a parameter, so the parent owns it
                let seen = with_where_consumers(f, &consuming, &con_field_heap);
                let handed_off = f.clauses.iter().any(|c| {
                    let off = |e: &ast::Expr| {
                        hands_off_whole(n, e, &f.name, &seen, &mut HashSet::default())
                            || field_handed_off(n, e, &f.name, &seen, &con_field_heap)
                    };
                    match &c.body {
                        ast::Body::Plain(e) => off(e),
                        ast::Body::Guarded(arms) => arms.iter().any(|(g, r)| off(g) || off(r)),
                    }
                });
                if handed_off && !pinned(&f.name, i) {
                    consuming.entry(f.name.clone()).or_default().insert(i);
                    apply.push((idx, i));
                    changed = true;
                }
            }
        }
        if !changed {
            break;
        }
    }
    // Rule B — GENERIC pure-escape: a var-carrying param where EVERY extracted heap
    // field escapes (returned/embedded OR moved into a consuming call) and NONE is
    // deep-dropped. Such a function only SHELL-FREES its spine natively (no element
    // key needed), so it can compile as a generic (exempted from the owning-generic
    // native exclusion). Least fixpoint with optimistic self-assumption: append's
    // recursion and concat→append converge across iterations.
    let mut exempt: HashSet<String> = HashSet::default();
    loop {
        let mut changed = false;
        for (idx, f) in module.funcs.iter().enumerate() {
            let Some(sig) = &f.sig else { continue };
            if !f.constraints.is_empty() {
                continue;
            }
            let ptypes = sig.param_types();
            for (i, ty) in ptypes.iter().enumerate() {
                if consuming.get(&f.name).is_some_and(|s| s.contains(&i)) {
                    continue;
                }
                let ty = *ty;
                // A pure-escape candidate: a GENERIC heap param (`List a` — element may be heap)
                // OR a CONCRETE param that CARRIES a heap payload (`List Integer`, `List Box`).
                // The concrete case covers a monomorphic HOF fed element-by-element into a
                // closure: it must shell-free the spine and move each element into the consuming
                // closure — if it stayed borrowed, the lifted lambda's drop of the element would
                // double-free against the caller's drop of the list. A concrete heap param with
                // NO heap payload (`Box Int` — a scalar accessor's arg) must NOT qualify: it is a
                // borrow, and consuming it would double-free a value its owner still frees.
                if !(core::is_heap_shaped(ty)
                    && (core::ty_has_var(ty) || carries_heap_payload(ty, &heap_payload_data)))
                {
                    continue;
                }
                if pinned(&f.name, i) {
                    continue;
                }
                // Optimistically assume this param is consuming, verify, and undo on
                // failure — insert-in-place instead of cloning the whole map per
                // candidate. (`newly` is false if hand-written `%1` already had it.)
                let newly = consuming.entry(f.name.clone()).or_default().insert(i);
                if param_is_pure_escape(f, i, &con_field_heap, &consuming) {
                    // owned only because its elements are handed to the closure parameters
                    // (`map f xs`: `f y`): a call passing closures that consume nothing
                    // borrows the argument instead (`Consuming::consumes_at`)
                    // (one closure parameter: the shape the batch build specializes in one step)
                    let closure_idx = arrow_param_indices(f);
                    if let (&[k], false) = (
                        &closure_idx[..],
                        param_is_pure_escape_in(
                            f,
                            i,
                            &con_field_heap,
                            &consuming,
                            &HashSet::default(),
                        ),
                    ) {
                        consuming
                            .via_closure
                            .entry(f.name.clone())
                            .or_default()
                            .insert(i);
                        consuming.closure_params.insert(f.name.clone(), k);
                    }
                    exempt.insert(f.name.clone());
                    apply.push((idx, i));
                    changed = true;
                } else if newly {
                    if let Some(s) = consuming.get_mut(&f.name) {
                        s.remove(&i);
                    }
                }
            }
        }
        // A "owned only through its closures" flag was decided when its param was marked; a
        // later round may have made another escape of it real (a callee became consuming). Such
        // a flag is dropped, and the rounds re-run: a caller that borrowed on its account may
        // own after all. Flags only drop and marks only grow, so this ends.
        let stale: Vec<(String, usize)> = consuming
            .via_closure
            .iter()
            .flat_map(|(g, is)| is.iter().map(move |&i| (g.clone(), i)))
            .filter(|(g, i)| {
                module.funcs.iter().find(|f| &f.name == g).is_some_and(|f| {
                    param_is_pure_escape_in(f, *i, &con_field_heap, &consuming, &HashSet::default())
                })
            })
            .collect();
        for (g, i) in &stale {
            if let Some(s) = consuming.via_closure.get_mut(g) {
                s.remove(i);
            }
        }
        if !changed && stale.is_empty() {
            break;
        }
    }
    for (fidx, i) in apply {
        if let Some(sig) = &mut module.funcs[fidx].sig {
            set_param_mult_one(sig, i);
        }
    }
    // The first pass publishes what lends for the checker (`ast::Lends`); the pass over the
    // higher-order clones would not see it again (the generic HOFs' `%1`s are then written).
    if module.lends.fns.is_empty() {
        let mut closure_owned: Vec<(String, Vec<usize>, usize)> = consuming
            .via_closure
            .iter()
            .filter(|(_, ps)| !ps.is_empty())
            .filter_map(|(g, ps)| {
                let mut ps: Vec<usize> = ps.iter().copied().collect();
                ps.sort_unstable();
                Some((g.clone(), ps, *consuming.closure_params.get(g)?))
            })
            .collect();
        closure_owned.sort();
        let mut fns: Vec<String> = module
            .funcs
            .iter()
            .filter(|f| {
                consuming.mono_fns.contains(&f.name)
                    && f.sig
                        .as_ref()
                        .is_some_and(|s| !s.param_mults().contains(&ast::Mult::One))
            })
            .map(|f| f.name.clone())
            .collect();
        fns.extend(consuming.lending_builtins.iter().cloned());
        fns.sort();
        let mut lambdas = Vec::new();
        for f in &module.funcs {
            for_each_func_expr(f, &mut |e| {
                collect_lending_lambdas(e, &consuming, &mut lambdas);
            });
        }
        lambdas.sort();
        lambdas.dedup();
        module.lends = ast::Lends {
            closure_owned,
            fns,
            lambdas,
            kept_borrowed: std::mem::take(&mut module.lends.kept_borrowed),
        };
    }
    exempt
}

/// Built-ins that lend when passed by name (or partially applied) as a higher-order function's
/// closure: `sumWith strLen ss` only reads `ss`, like `sumWith myLen ss`. They are the ones the
/// batch build wraps as a monomorphic function (`strLen$fn`, [`wrap_builtin_closure_args`])
/// whose clone it specializes: no type variable, no function parameter, and no argument taken
/// (`check::builtin_consumes`). A user function or `foreign` import of that name shadows it.
/// Sorted.
pub(crate) fn lending_builtins(module: &ast::Module) -> Vec<String> {
    let shadowed: crate::fxhash::HashSet<&str> = module
        .funcs
        .iter()
        .map(|f| f.name.as_str())
        .chain(module.foreigns.iter().map(|f| f.name.as_str()))
        .collect();
    let mut out: Vec<String> = infer::builtin_sigs()
        .into_iter()
        .filter(|(n, t)| {
            let ps = t.param_types();
            matches!(t, ast::Type::Arrow { .. })
                && n.chars().next().is_some_and(|c| c.is_alphabetic())
                && !core::NOT_ETA.contains(&n.as_str())
                && !shadowed.contains(n.as_str())
                && !core::ty_has_var(t)
                && ps.iter().all(|p| !matches!(p, ast::Type::Arrow { .. }))
                && (0..ps.len()).all(|i| !check::builtin_consumes(n, i))
        })
        .map(|(n, _)| n)
        .collect();
    out.sort();
    out
}

/// Consume-inference state: which parameters each function owns (`%1`), plus what a call
/// site needs to tell that a higher-order function's `%1` does not apply to it. Derefs to the
/// `fn → owned param indices` map.
#[derive(Clone, Default)]
struct Consuming {
    owned: crate::fxhash::HashMap<String, crate::fxhash::HashSet<usize>>,
    /// higher-order fn → the params it owns ONLY because their elements are handed to its
    /// closure parameters (`map f xs` gives each `y` to `f y`)
    via_closure: crate::fxhash::HashMap<String, crate::fxhash::HashSet<usize>>,
    /// higher-order fn → the position of its (single) function-typed param
    closure_params: crate::fxhash::HashMap<String, usize>,
    /// top-level functions without type variables, accepted for specialization: their own
    /// `%1`s are final, and a call passing one compiles to a clone (shared: the state is cloned
    /// per escape check, see `without`)
    mono_fns: std::rc::Rc<crate::fxhash::HashSet<String>>,
    /// arity of every top-level function with a signature and every built-in: the names a
    /// lending lambda may call (anything else is a capture)
    arity: std::rc::Rc<crate::fxhash::HashMap<String, usize>>,
    /// [`lending_builtins`]: built-ins that lend when passed as a closure
    lending_builtins: std::rc::Rc<[String]>,
}

impl std::ops::Deref for Consuming {
    type Target = crate::fxhash::HashMap<String, crate::fxhash::HashSet<usize>>;
    fn deref(&self) -> &Self::Target {
        &self.owned
    }
}

impl std::ops::DerefMut for Consuming {
    fn deref_mut(&mut self) -> &mut Self::Target {
        &mut self.owned
    }
}

impl Consuming {
    /// `true` if the call `g args…` takes ownership of its argument at position `j`. A
    /// higher-order function's param owned only through its closures (`map`'s list) is
    /// borrowed when its closure argument is a monomorphic top-level function that
    /// consumes nothing (the same rule as [`ast::Lends`], which the checker reads): `map member ms` only lends `ms` (each element is lent to `member`),
    /// exactly as the specialized clone `map$$member` compiles. So a function mapping over a
    /// field of its argument does not own that argument (it used to: false AX0001 at a
    /// caller using the value twice).
    fn consumes_at(&self, g: &str, args: &[&ast::Expr], j: usize) -> bool {
        if !self.owned.get(g).is_some_and(|s| s.contains(&j)) {
            return false;
        }
        if !self.via_closure.get(g).is_some_and(|s| s.contains(&j)) {
            return true;
        }
        let Some(&k) = self.closure_params.get(g) else {
            return true;
        };
        !match args.get(k) {
            Some(ast::Expr::Var(h, _)) => self.fn_lends(h),
            Some(lam @ ast::Expr::Lam(..)) => self.lambda_only_reads(lam),
            // a partial application `g a…` of such a function (fewer arguments than its arity):
            // the clone takes `a…` as leading parameters and calls `g` directly
            Some(app @ ast::Expr::App(..)) => {
                let (head, cargs) = core::spine(app);
                matches!(head, ast::Expr::Var(h, _)
                    if self.fn_lends(h) && self.arity.get(h).is_some_and(|&n| cargs.len() < n))
            }
            _ => false,
        }
    }

    /// `h` is a monomorphic, specializable top-level function that consumes none of its params,
    /// or such a built-in ([`lending_builtins`])
    fn fn_lends(&self, h: &str) -> bool {
        (self.mono_fns.contains(h) && self.owned.get(h).is_none_or(|s| s.is_empty()))
            || self
                .lending_builtins
                .binary_search_by(|n| n.as_str().cmp(h))
                .is_ok()
    }

    /// [`lambda_only_reads`] against this state
    fn lambda_only_reads(&self, lam: &ast::Expr) -> bool {
        lambda_only_reads(lam, &|g| self.arity.get(g).copied(), &|g, args, i| {
            self.consumes_at(g, args, i) || check::builtin_consumes(g, i)
        })
    }

    /// this state with `name`'s own `%1`s withdrawn (a move into `name` is then no escape)
    fn without(&self, name: &str) -> Consuming {
        let mut c = self.clone();
        c.owned.remove(name);
        c
    }
}

/// `true` if `lam` only READS its parameters: each occurrence is an operand of an operator or an
/// argument of a saturated call to a top-level function or built-in that does not take it. What
/// it captures does not matter here: a capture is the lambda's own use, checked where it is
/// written, and the lifted lambda takes it as a leading parameter (`hoflamcap<N> k x`). Returning, storing, binding, scrutinizing or capturing a
/// parameter fails (conservative), as does any rebinding of its name inside.
pub(crate) fn lambda_only_reads(
    lam: &ast::Expr,
    arity: &dyn Fn(&str) -> Option<usize>,
    consumes: &dyn Fn(&str, &[&ast::Expr], usize) -> bool,
) -> bool {
    let ast::Expr::Lam(pats, body, _) = lam else {
        return false;
    };
    let mut params = crate::fxhash::HashSet::default();
    for p in pats {
        match p {
            ast::Pat::Var(n, _) => {
                params.insert(n.clone());
            }
            ast::Pat::Wild(_) => {}
            _ => return false,
        }
    }
    params.iter().all(|p| only_reads(p, body, arity, consumes))
}

fn only_reads(
    p: &str,
    e: &ast::Expr,
    arity: &dyn Fn(&str) -> Option<usize>,
    consumes: &dyn Fn(&str, &[&ast::Expr], usize) -> bool,
) -> bool {
    let rd = |x: &ast::Expr| only_reads(p, x, arity, consumes);
    use ast::Expr as E;
    let is_p = |x: &E| matches!(x, E::Var(n, _) if n == p);
    let binds_p = |pat: &ast::Pat| {
        let mut vs = Vec::new();
        core::pat_vars(pat, &mut vs);
        vs.iter().any(|v| v == p)
    };
    match e {
        E::Var(n, _) => n != p,
        E::Int(..) | E::Float(..) | E::Str(..) | E::Con(..) => true,
        E::BinOp(_, l, r, _) => (is_p(l) || rd(l)) && (is_p(r) || rd(r)),
        E::App(..) => {
            let (head, args) = core::spine(e);
            match head {
                E::Var(g, _) if g != p && arity(g).is_some() => {
                    args.iter().enumerate().all(|(i, a)| {
                        if is_p(a) {
                            arity(g).is_some_and(|n| args.len() >= n) && !consumes(g, &args, i)
                        } else {
                            rd(a)
                        }
                    })
                }
                _ => rd(head) && args.iter().all(|a| rd(a)),
            }
        }
        E::If(c, t, el, _) => rd(c) && rd(t) && rd(el),
        E::Case(scrut, arms, _) => rd(scrut) && arms.iter().all(|(pat, b)| !binds_p(pat) && rd(b)),
        E::Let(binds, body, _) => {
            binds.iter().all(|b| {
                b.name != p
                    && b.clauses.iter().all(|c| {
                        !c.pats.iter().any(binds_p)
                            && c.wher.is_empty()
                            && match &c.body {
                                ast::Body::Plain(x) => rd(x),
                                ast::Body::Guarded(arms) => {
                                    arms.iter().all(|(g, r)| rd(g) && rd(r))
                                }
                            }
                    })
            }) && rd(body)
        }
        // a nested lambda capturing `p` may outlive this call
        E::Lam(..) => {
            let mut free = crate::fxhash::HashSet::default();
            core::free_vars(e, &crate::fxhash::HashSet::default(), &mut free);
            !free.contains(p)
        }
        E::Tuple(es, _) => es.iter().all(&rd),
        E::RecordCon(_, fs, _) => fs.iter().all(|(_, x)| rd(x)),
        E::RecordUpd(b, fs, _) => rd(b) && fs.iter().all(|(_, x)| rd(x)),
    }
}

/// the spans of the lambdas in `e` at a closure slot of a call that they make lend (see
/// [`Consuming::lambda_only_reads`])
fn collect_lending_lambdas(e: &ast::Expr, consuming: &Consuming, out: &mut Vec<ast::Span>) {
    if let ast::Expr::App(..) = e {
        let (head, args) = core::spine(e);
        if let ast::Expr::Var(g, _) = head {
            if let Some(&k) = consuming.closure_params.get(g) {
                if let Some(lam @ ast::Expr::Lam(_, _, span)) = args.get(k) {
                    if consuming.lambda_only_reads(lam) {
                        out.push(*span);
                    }
                }
            }
        }
    }
    for_each_subexpr(e, &mut |c| collect_lending_lambdas(c, consuming, out));
}

/// Applies `g` to each top-level expression of `f` (clause bodies, guards, `where`-locals).
fn for_each_func_expr(f: &ast::Func, g: &mut dyn FnMut(&ast::Expr)) {
    for c in &f.clauses {
        match &c.body {
            ast::Body::Plain(e) => g(e),
            ast::Body::Guarded(arms) => arms.iter().for_each(|(gd, r)| {
                g(gd);
                g(r);
            }),
        }
        for w in &c.wher {
            for_each_func_expr(w, g);
        }
    }
}

/// positions of `f`'s function-typed parameters
fn arrow_param_indices(f: &ast::Func) -> Vec<usize> {
    f.sig.as_ref().map_or_else(Vec::new, |sig| {
        sig.param_types()
            .iter()
            .enumerate()
            .filter(|(_, t)| matches!(t, ast::Type::Arrow { .. }))
            .map(|(i, _)| i)
            .collect()
    })
}

/// `true` if a heap field extracted from `v` by a `case v of C .. b ..` arm is passed whole to
/// a consuming position of another function (`Cons s rest -> consRight s (…)`, where
/// `consRight` stores `s`): the callee keeps the element, so the list `v` must be owned
/// here and its spine shell-freed, or the caller frees the element a second time.
fn field_handed_off(
    v: &str,
    e: &ast::Expr,
    me: &str,
    consuming: &Consuming,
    con_field_heap: &crate::fxhash::HashMap<String, Vec<bool>>,
) -> bool {
    if let ast::Expr::Case(scrut, arms, _) = e {
        if matches!(scrut.as_ref(), ast::Expr::Var(x, _) if x == v) {
            for (pat, body) in arms {
                let ast::Pat::Con(con, subs, _) = pat else {
                    continue;
                };
                let Some(heaps) = con_field_heap.get(con) else {
                    continue;
                };
                let hit = subs.iter().enumerate().any(|(fi, sp)| {
                    matches!(sp, ast::Pat::Var(b, _) if heaps.get(fi).copied().unwrap_or(false)
                        && hands_off_whole(b, body, me, consuming, &mut crate::fxhash::HashSet::default()))
                });
                if hit {
                    return true;
                }
            }
        }
    }
    let mut found = false;
    for_each_subexpr(e, &mut |c| {
        found = found || field_handed_off(v, c, me, consuming, con_field_heap);
    });
    found
}

/// `true` if the variable `v` (not shadowed: absent from `shadow`) is passed WHOLE as an
/// argument at a consuming position (`consuming`) of a function other than `me`, anywhere in `e`.
/// `consuming` as seen inside `f`: each of its `where`-locals consumes the parameters it rebuilds
/// a structure from (Rules A and A′, [`rebuilding_params`], the test the lowering keeps a local's
/// parameter by) and the ones it hands whole to a consuming call. A local shadows a top-level function of
/// its name. Unchanged (no copy) when `f` has no locals.
fn with_where_consumers<'a>(
    f: &ast::Func,
    consuming: &'a Consuming,
    con_field_heap: &crate::fxhash::HashMap<String, Vec<bool>>,
) -> std::borrow::Cow<'a, Consuming> {
    if f.clauses.iter().all(|c| c.wher.is_empty()) {
        return std::borrow::Cow::Borrowed(consuming);
    }
    let mut local = consuming.clone();
    for w in f.clauses.iter().flat_map(|c| &c.wher) {
        let mut owned = rebuilding_params_with(w, con_field_heap);
        for c in &w.clauses {
            for (i, p) in c.pats.iter().enumerate() {
                let ast::Pat::Var(n, _) = p else { continue };
                let off = |e: &ast::Expr| {
                    hands_off_whole(
                        n,
                        e,
                        &w.name,
                        consuming,
                        &mut crate::fxhash::HashSet::default(),
                    )
                };
                let hands = match &c.body {
                    ast::Body::Plain(e) => off(e),
                    ast::Body::Guarded(arms) => arms.iter().any(|(g, r)| off(g) || off(r)),
                };
                if hands {
                    owned.insert(i);
                }
            }
        }
        if owned.is_empty() {
            local.owned.remove(&w.name);
        } else {
            local.owned.insert(w.name.clone(), owned);
        }
    }
    std::borrow::Cow::Owned(local)
}

fn hands_off_whole(
    v: &str,
    e: &ast::Expr,
    me: &str,
    consuming: &Consuming,
    shadow: &mut crate::fxhash::HashSet<String>,
) -> bool {
    if shadow.contains(v) {
        return false;
    }
    if let ast::Expr::App(..) = e {
        let (head, args) = app_spine(e);
        if let ast::Expr::Var(g, _) = head {
            if g != me && !shadow.contains(g) {
                let hit = args.iter().enumerate().any(|(j, a)| {
                    matches!(a, ast::Expr::Var(x, _) if x == v)
                        && consuming.consumes_at(g, &args, j)
                });
                if hit {
                    return true;
                }
            }
        }
    }
    // `let c = v in … c …`: `c` is `v` under another name, so handing `c` off hands off `v`
    if let ast::Expr::Let(binds, body, _) = e {
        for b in binds {
            if let [c] = b.clauses.as_slice() {
                if let (true, ast::Body::Plain(ast::Expr::Var(x, _))) = (c.pats.is_empty(), &c.body)
                {
                    let others_bind_v = binds.iter().any(|o| o.name == v);
                    if x == v
                        && b.name != v
                        && !others_bind_v
                        && hands_off_whole(&b.name, body, me, consuming, shadow)
                    {
                        return true;
                    }
                }
            }
        }
    }
    let mut found = false;
    for_each_subexpr_scoped(e, shadow, &mut |c, b| {
        found = found || hands_off_whole(v, c, me, consuming, b);
    });
    found
}

/// `true` if `ty` transitively carries a reclaimable heap payload: a tuple with a heap/var
/// element, or a `data` type one of whose constructors has a heap field (`heap_payload_data`).
/// A heap SHELL wrapping only scalars (`Box Int`) does NOT carry a payload — reading it is a
/// borrow, so its owning param must not be consumed.
fn carries_heap_payload(
    ty: &ast::Type,
    heap_payload_data: &crate::fxhash::HashSet<String>,
) -> bool {
    match ty {
        ast::Type::Tuple(ts) => ts
            .iter()
            .any(|t| core::is_heap_shaped(t) || core::ty_has_var(t)),
        _ => ty.head_con().is_some_and(|h| heap_payload_data.contains(h)),
    }
}

/// Interim soundness guard (until the arrow-ownership arc lands). An "element-aliasing
/// borrower" is a list function that EMBEDS a case-extracted input element into its
/// returned list (the result shares elements with the input) yet does NOT own (`%1`) that
/// input — `filter`, `take`, `takeWhile`, `span`, `splitAt`, `drop`, `dropWhile`, and any
/// user function of that shape. Over a SCALAR element type this is harmless; over a HEAP
/// element type the shared element is freed by BOTH the input's and the output's deep-drop
/// → a native double-free (a pre-existing UAF the corpus never exercised). `map` is immune
/// (it stores a FRESH `f y`, never the element itself); genuine consumers (`reverse`,
/// `append`) are `%1` and reclaim soundly. Until arrow-ownership makes these consume their
/// input, `heap_alias_violations` REJECTS such a call at a heap element type (native only).
#[allow(clippy::type_complexity)]
fn alias_borrowers(module: &ast::Module) -> crate::fxhash::HashSet<String> {
    use crate::fxhash::{HashMap, HashSet};
    let data_names: HashSet<String> = module.datas.iter().map(|d| d.name.clone()).collect();
    // Only NON-RECURSIVE heap fields (the ELEMENT, `a` in `Cons a (List a)`) count — a
    // recursive/spine field (`List a`) returned directly is a VIEW (`tail`/`drop`'s tail),
    // reclaimed by leaking the dropped prefix, NOT a double-free. The hazard is embedding
    // the borrowed ELEMENT into a freshly-built output list (`filter`/`take`: `Cons y …`).
    let mut con_field_elem_heap: HashMap<String, Vec<bool>> = HashMap::default();
    for d in &module.datas {
        for c in &d.cons {
            let flags = c
                .fields
                .iter()
                .map(|f| {
                    is_heap_field_ty(&f.ty, &data_names) && f.ty.head_con() != Some(d.name.as_str())
                })
                .collect();
            con_field_elem_heap.insert(c.name.clone(), flags);
        }
    }
    let mut borrowers = HashSet::default();
    for f in &module.funcs {
        let Some(sig) = &f.sig else { continue };
        let mults = sig.param_mults();
        // a NON-`%1` param whose extracted ELEMENT escapes via the RESULT: the input is borrowed and
        // its elements are aliased into the output (the `filter`-shape double-free). The former
        // `escaping` set (every element-EXTRACTING consumer, gating the `uncons`-peel-over-tuple
        // shape) is RETIRED — the drop-balance verifier now catches consuming a borrowed interior
        // tuple field directly (AX0910, `bind_pattern`'s `CPat::Tuple` arm), which subsumes the peel
        // residual; a `%1` extracting consumer over a tuple element lowers soundly and is no longer
        // pre-rejected (the guard used to OVER-reject safe `uncons`-of-tuple reads).
        // a field of a CONCRETE-typed borrowed param is no aliasing hazard: returned, the getter
        // borrows its argument and the native copy pass (core.rs `copy_mixed_returns`) copies the
        // field where the result must be owned; embedded in a new value (`Cons y (myTake k ys)`
        // in `myTake$String`, `keep$$big`), the element is copied in (`$borrowcopy`). Only a
        // GENERIC param's element has no type to copy it with.
        let ptys = sig.param_types();
        for i in consumed_params(f, &con_field_elem_heap, false) {
            if ptys.get(i).is_some_and(|t| !core::ty_has_var(t)) {
                continue;
            }
            if mults.get(i) != Some(&ast::Mult::One) {
                borrowers.insert(f.name.clone());
            }
        }
    }
    borrowers
}

/// `true` if `ty` is a container (`List a`, …) whose ELEMENT type is heap — Integer /
/// String / a tuple / a nested container / a user `data` — as opposed to a scalar
/// primitive (`Int`/`Float`/`Bool`/`Char`) or an unresolved type variable.
fn container_elem_is_heap(ty: &ast::Type) -> bool {
    let ast::Type::App(_, elem) = ty else {
        return false;
    };
    match elem.as_ref() {
        ast::Type::Tuple(_) | ast::Type::App(_, _) => true,
        ast::Type::Con(h) => !matches!(h.as_str(), "Int" | "Float" | "Bool" | "Char"),
        _ => false,
    }
}

/// Every call the native backend cannot compile soundly over its instantiated heap element type:
///   · an element-ALIASING borrower (`filter`/… over a BORROWED list) at ANY heap element —
///     the shared element would be double-freed (`borrowers`);
///   · any element-EXTRACTING list consumer (`head`/`last`/`take`/`drop`/`uncons`, and user
///     functions of the same shape — `escaping`) at a TUPLE element — the nested-tuple
///     poly-payload residual the monomorphizer cannot lower (it silently drops the caller).
/// Returns `(function, call span)` for each. Empty ⇒ nothing to reject.
///
/// BOUNDARY (validated 2026-10-10, --no-verify + ASan over a function×shape matrix): the `escaping`
/// arm OVER-rejects — full-consume rebuilders (`reverse`/`map`/`length` over a tuple element) lower
/// CORRECTLY and are ASan-clean, yet are caught because `consumed_params` flags any fn whose element
/// escapes via the result. They are rejected only conservatively; the sound workaround is a named
/// `data` record element (e.g. `data Member = Member K V`) instead of a bare `(K, V)` tuple. The
/// guard is NOT merely stale, though: `take`/`drop` genuinely hit the monomorphizer hole (drop the
/// caller) and `filter` genuinely DOUBLE-FREES (ASan-confirmed) over a tuple element — so a naive
/// relaxation would ship a miscompile. A safe narrowing needs a view-vs-rebuild predicate that also
/// holds for USER functions (the risky part); the real fix is to close the monomorphizer residual.
/// Kept intact deliberately. See docs/backend.md + the flagship finding in examples/json.axi.
/// Why a native build has no native `main` to start from, or `None` when it has one. `main`
/// missing from the program is AX0917. `main` left out by the lowering is AX0916: the chain of
/// calls from `main` down to the function that is not native (`Lowered::not_native`) and its
/// reason, labelled in the user's file at the last function of the chain the user wrote, at its
/// call to the next one.
fn native_entry_problem(
    module: &ast::Module,
    lowered: &core::Lowered,
    src: &str,
) -> Option<Diagnostic> {
    use core::NotNative;
    if lowered
        .fns
        .iter()
        .any(|f| f.name == "main" && f.params.is_empty())
    {
        return None;
    }
    let interp_note = "The interpreter (`axionc <file>`) runs this program as is.";
    let Some(main) = module.funcs.iter().find(|f| f.name == "main") else {
        return Some(
            Diagnostic::error("AX0917", "there is no `main` to compile").with_help(
                "a native build starts at `main :: IO ()` (or `main :: Int`), which this file \
                 does not define: it is a library (import it from a program), or `main` is \
                 missing.",
            ),
        );
    };
    // follow `main`'s calls down to the function that is not native for its own reason
    let mut chain = vec!["main".to_string()];
    let mut why = None;
    loop {
        let cur = chain.last().map_or("main", String::as_str);
        match lowered.not_native.get(cur) {
            Some(NotNative::Calls(g)) if !chain.contains(g) => chain.push(g.clone()),
            Some(r) => {
                why = Some(r.clone());
                break;
            }
            None => break,
        }
    }
    // a function's name as the user wrote it (a clone `f$$p` / `f$arr$T` / `f$T` is `f`)
    let base = |n: &str| n.split('$').next().unwrap_or(n).to_string();
    let last = chain.last().map_or("main", String::as_str);
    let reason = match &why {
        None if main.clauses.first().is_some_and(|c| !c.pats.is_empty()) => {
            "`main` takes parameters; a native `main` takes none".to_string()
        }
        None => format!("`{}` is not in the native subset", base(last)),
        Some(NotNative::NoSignature) => format!(
            "`{}` has no signature, and its type is not one concrete type (it is used at several \
             types, or at none that fixes it); give it a signature",
            base(last)
        ),
        Some(NotNative::ParamType(t)) => format!(
            "`{}` takes a `{}`, which native code does not represent",
            base(last),
            ffi_audit::fmt_type(t)
        ),
        Some(NotNative::ResultType(t)) => format!(
            "`{}` returns a `{}`, which native code does not represent",
            base(last),
            ffi_audit::fmt_type(t)
        ),
        Some(NotNative::CallsMethod(m)) => format!(
            "`{}` uses the class method `{m}` at a type it was not specialized for, so no \
             implementation of `{m}` can be chosen for it",
            base(last)
        ),
        Some(NotNative::OwningGeneric(v)) => format!(
            "`{}` is generic in `{v}` and owns (`%1`) a value holding `{v}`s, and nothing here \
             fixes `{v}` to one type",
            base(last)
        ),
        Some(NotNative::Calls(g)) => format!("`{}` calls itself through `{}`", base(last), base(g)),
        Some(NotNative::GenericLambdaParam(t)) => format!(
            "`{}` holds a lambda taking a `{}`: a closure owns what it is given, and at a generic \
             type it has no way to free it",
            base(last),
            ffi_audit::fmt_type(t)
        ),
        Some(NotNative::FunctionAtGeneric(g, t)) => format!(
            "`{}` hands `{}` a function of type `{t}` where `{}` sees only a type variable as \
             what a function returns: `{}` calls it with fewer arguments than native code built it \
             to take. Pass a top-level function by name or a lambda (`{} (\\x -> …)`), which \
             native code specializes, rather than a function kept in a variable",
            base(last),
            base(g),
            base(g),
            base(g),
            base(g)
        ),
        Some(NotNative::NestedWhere) => format!(
            "`{}` has a `where` inside a local function's `where` that binds a value (or follows \
             guards); native code compiles one such level for values — bind it with `let` in the \
             local's body, or move it to the outer `where`",
            base(last)
        ),
    };
    let path_text = chain
        .iter()
        .map(|n| format!("`{}`", base(n)))
        .collect::<Vec<_>>()
        .join(" → ");
    // the deepest function of the chain written in the user's file, and the span to label in it
    let in_user_file = |sp: ast::Span| sp.0 / diag::CLONE_SPAN_STRIDE < diag::STRUCT_SPAN_BAND;
    let (at, next) = chain
        .iter()
        .enumerate()
        .rev()
        .find_map(|(i, n)| {
            let f = module.funcs.iter().find(|f| &f.name == n)?;
            in_user_file(f.span).then(|| (f, chain.get(i + 1)))
        })
        .unwrap_or((main, chain.get(1)));
    let (start, end) = (
        at.span.0 % diag::CLONE_SPAN_STRIDE,
        at.span.1 % diag::CLONE_SPAN_STRIDE,
    );
    let label = next.and_then(|callee| {
        let word = base(callee);
        let text = src.get(start..end.min(src.len()))?;
        let is_ident = |c: char| c.is_alphanumeric() || c == '_' || c == '\'';
        text.match_indices(word.as_str()).find_map(|(i, _)| {
            let before = text.get(..i).and_then(|t| t.chars().next_back());
            let after = text.get(i + word.len()..).and_then(|t| t.chars().next());
            (!before.is_some_and(is_ident) && !after.is_some_and(is_ident))
                .then(|| (at.span.0 + i, at.span.0 + i + word.len()))
        })
    });
    let (l0, l1) = label.unwrap_or((at.span.0, at.span.0 + base(&at.name).len()));
    let label_text = match next {
        Some(callee) if label.is_some() => {
            format!("`{}` is not compiled natively", base(callee))
        }
        _ => format!("`{}` is not compiled natively", base(&at.name)),
    };
    Some(
        Diagnostic::error("AX0916", "`main` cannot be compiled natively")
            .label(l0, l1, label_text)
            .with_help(format!(
                "a native build compiles `main` and everything it calls: {path_text}. {reason}.{}",
                // the interpreter dispatches a method at run time, but with no instance of the
                // type it has no implementation either
                if matches!(why, Some(NotNative::CallsMethod(_))) {
                    " The interpreter (`axionc <file>`) runs it only if every type the method \
                     meets at run time has an instance."
                        .to_string()
                } else {
                    format!(" {interp_note}")
                }
            )),
    )
}

/// AX0918: a construct the native backends do not compile yet (a session value outside the
/// native subset, fractional ownership), labelled where it is used when that is in the user's
/// file, else at the function that uses it. `None` when the native build can compile everything.
fn native_unsupported(module: &ast::Module, lowered: &core::Lowered) -> Option<Diagnostic> {
    let in_user_file = |sp: ast::Span| {
        sp != core::NO_SPAN && sp.0 / diag::CLONE_SPAN_STRIDE < diag::STRUCT_SPAN_BAND
    };
    let (f, (what, sp)) = lowered
        .fns
        .iter()
        .find_map(|f| Some((f, core::first_unsupported(&f.body)?)))?;
    // a lifted local (`f$w`) or lambda belongs to the top-level function it came from
    let base = f.name.split('$').next().unwrap_or(&f.name);
    let span = if in_user_file(sp) {
        Some(sp)
    } else {
        module
            .funcs
            .iter()
            .find(|g| g.name == base)
            .map(|g| (g.span.0, g.span.0 + base.len()))
            .filter(|s| in_user_file(*s))
    };
    let d = Diagnostic::error("AX0918", format!("{what} is not compiled natively yet")).with_help(
        format!(
            "`{base}` uses {what}, which the native backends do not compile yet. The interpreter \
         (`axionc <file>`) runs this program as is."
        ),
    );
    Some(match span {
        Some((a, b)) => d.label(a, b, "used here"),
        None => d,
    })
}

fn heap_alias_violations(
    module: &ast::Module,
    makecon_tys: &crate::fxhash::HashMap<ast::Span, ast::Type>,
) -> Vec<(String, ast::Span)> {
    let borrowers = alias_borrowers(module);
    let mut out = Vec::new();
    if borrowers.is_empty() {
        return out;
    }
    fn visit(
        e: &ast::Expr,
        borrowers: &crate::fxhash::HashSet<String>,
        mk: &crate::fxhash::HashMap<ast::Span, ast::Type>,
        out: &mut Vec<(String, ast::Span)>,
    ) {
        if let ast::Expr::App(_, _, span) = e {
            if let ast::Expr::Var(g, _) = core::spine(e).0 {
                if let Some(ty) = mk.get(span) {
                    // an element-ALIASING borrower (`filter`/… — a non-`%1` param whose borrowed
                    // element is embedded in the output) over any heap element → a native double-free
                    // (the drop-verifier's AX0910 independently catches it too). The former
                    // `uncons`-peel-over-tuple arm is RETIRED: the drop-verifier now catches consuming
                    // a borrowed interior tuple field directly (`bind_pattern`'s `CPat::Tuple` arm),
                    // which subsumes that residual, while the guard used to OVER-reject safe
                    // `uncons`-of-tuple reads.
                    if borrowers.contains(g) && container_elem_is_heap(ty) {
                        out.push((g.clone(), *span));
                    }
                }
            }
        }
        for_each_subexpr(e, &mut |sub| visit(sub, borrowers, mk, out));
    }
    for f in &module.funcs {
        for c in &f.clauses {
            match &c.body {
                ast::Body::Plain(e) => visit(e, &borrowers, makecon_tys, &mut out),
                ast::Body::Guarded(arms) => {
                    for (g, r) in arms {
                        visit(g, &borrowers, makecon_tys, &mut out);
                        visit(r, &borrowers, makecon_tys, &mut out);
                    }
                }
            }
        }
    }
    out
}

/// `true` if `ty` is a bare SCALAR primitive (`Int`/`Float`/`Bool`/`Char`) — an unboxed
/// immediate that is COPYABLE and needs no reclamation, so it is never `%1`. Distinct from a
/// container over it (`List Int` is an `App`, not a `Con`) and from a boxed scalar (`Integer`).
/// Excludes such a param from the embed-consume rule: `dup n = (n, n)` over `Int` copies `n`,
/// it does not alias it.
fn is_bare_scalar(ty: &ast::Type) -> bool {
    matches!(ty, ast::Type::Con(h) if matches!(h.as_str(), "Int" | "Float" | "Bool" | "Char"))
}

/// Constructor → per-field "carries a heap payload" (a `data`/tuple field, or a bare type
/// variable that may be heap once instantiated).
fn con_field_heap_of(module: &ast::Module) -> crate::fxhash::HashMap<String, Vec<bool>> {
    let data_names: crate::fxhash::HashSet<String> =
        module.datas.iter().map(|d| d.name.clone()).collect();
    module
        .datas
        .iter()
        .flat_map(|d| &d.cons)
        .map(|c| {
            let flags = c
                .fields
                .iter()
                .map(|f| is_heap_field_ty(&f.ty, &data_names))
                .collect();
            (c.name.clone(), flags)
        })
        .collect()
}

/// The parameters of `f` (any function, a `where`-local included) a part of which goes into a
/// structure it REBUILDS (`Cons y ys`, `Cons y (keep ys)`, `Cons t acc`): Rule A's test, which
/// makes a top-level function own such a parameter. A part only wrapped (`Just y`) is not one: it
/// is copied out of a borrowed parameter instead. A parameter put WHOLE into a new value (the
/// accumulator of `go acc (Cons y ys) = go (Cons y acc) ys`) is one too (Rule A′).
pub(crate) fn rebuilding_params(
    module: &ast::Module,
    f: &ast::Func,
) -> crate::fxhash::HashSet<usize> {
    rebuilding_params_with(f, &con_field_heap_of(module))
}

/// [`rebuilding_params`] given the constructors' heap fields
fn rebuilding_params_with(
    f: &ast::Func,
    con_field_heap: &crate::fxhash::HashMap<String, Vec<bool>>,
) -> crate::fxhash::HashSet<usize> {
    let mut out = consumed_params(f, con_field_heap, true);
    for c in &f.clauses {
        for (i, p) in c.pats.iter().enumerate() {
            let ast::Pat::Var(n, _) = p else { continue };
            let embeds = match &c.body {
                ast::Body::Plain(e) => embedded_in_ctor(n, e),
                ast::Body::Guarded(arms) => arms.iter().any(|(_, r)| embedded_in_ctor(n, r)),
            };
            if embeds {
                out.insert(i);
            }
        }
    }
    out
}

/// A constructor field that carries a separately-allocated heap payload once
/// instantiated: a `data`/tuple field, or a bare type variable (poly-heap).
fn is_heap_field_ty(ty: &ast::Type, data_names: &crate::fxhash::HashSet<String>) -> bool {
    match ty {
        ast::Type::Var(_) | ast::Type::Tuple(_) => true,
        _ => ty.head_con().is_some_and(|h| data_names.contains(h)),
    }
}

/// Parameter indices of `f` that are CONSUMED — an extracted heap field of the
/// param escapes via the result. Covers `case <param> of Cons b .. -> <b escapes>`
/// and direct clause destructuring `f (Cons b ..) = <b escapes>`.
fn consumed_params(
    f: &ast::Func,
    con_field_heap: &crate::fxhash::HashMap<String, Vec<bool>>,
    embed_only: bool,
) -> crate::fxhash::HashSet<usize> {
    use crate::fxhash::HashSet;
    let mut out = HashSet::default();
    for clause in &f.clauses {
        let bodies: Vec<&ast::Expr> = match &clause.body {
            ast::Body::Plain(e) => vec![e],
            ast::Body::Guarded(arms) => arms.iter().map(|(_, r)| r).collect(),
        };
        // scrutinee variable names consumed by a `case <var> of` inside the bodies
        let mut binders: HashSet<String> = HashSet::default();
        for p in &clause.pats {
            if !matches!(p, ast::Pat::Var(..)) {
                destructured_vars(p, &mut binders);
            }
        }
        for body in &bodies {
            collect_field_binders(body, &mut binders);
        }
        let mut names: HashSet<String> = HashSet::default();
        for body in &bodies {
            collect_consuming_cases(body, con_field_heap, embed_only, &binders, &mut names);
        }
        for (i, p) in clause.pats.iter().enumerate() {
            match p {
                ast::Pat::Var(n, _) if names.contains(n) => {
                    out.insert(i);
                }
                // direct destructuring in the clause head: `f (Cons b ..) = <b>`
                ast::Pat::Con(con, subs, _)
                    if arm_field_escapes(
                        con,
                        subs,
                        &bodies,
                        con_field_heap,
                        embed_only,
                        &binders,
                    ) =>
                {
                    out.insert(i);
                }
                _ => {}
            }
        }
    }
    out
}

/// Records scrutinee var names of a `case <var> of` whose arm extracts a heap
/// field that escapes via that arm's result. Recurses into all subexpressions.
fn collect_consuming_cases(
    e: &ast::Expr,
    con_field_heap: &crate::fxhash::HashMap<String, Vec<bool>>,
    embed_only: bool,
    binders: &crate::fxhash::HashSet<String>,
    names: &mut crate::fxhash::HashSet<String>,
) {
    if let ast::Expr::Case(scrut, arms, _) = e {
        if let ast::Expr::Var(s, _) = scrut.as_ref() {
            for (pat, body) in arms {
                if let ast::Pat::Con(con, subs, _) = pat {
                    if arm_field_escapes(con, subs, &[body], con_field_heap, embed_only, binders) {
                        names.insert(s.clone());
                    }
                }
            }
        }
    }
    for_each_subexpr(e, &mut |sub| {
        collect_consuming_cases(sub, con_field_heap, embed_only, binders, names);
    });
}

/// The variables a pattern binds by destructuring (a bare variable pattern binds none).
fn destructured_vars(p: &ast::Pat, out: &mut crate::fxhash::HashSet<String>) {
    let mut vs = std::collections::BTreeSet::new();
    ast::pat_vars(p, &mut vs);
    out.extend(vs);
}

/// Every variable bound by a `case` arm's destructuring pattern inside `e`.
fn collect_field_binders(e: &ast::Expr, out: &mut crate::fxhash::HashSet<String>) {
    if let ast::Expr::Case(_, arms, _) = e {
        for (pat, _) in arms {
            if !matches!(pat, ast::Pat::Var(..)) {
                destructured_vars(pat, out);
            }
        }
    }
    for_each_subexpr(e, &mut |sub| collect_field_binders(sub, out));
}

/// `true` if some heap field binder of pattern `Con subs` escapes via any of the
/// arm result expressions.
fn arm_field_escapes(
    con: &str,
    subs: &[ast::Pat],
    bodies: &[&ast::Expr],
    con_field_heap: &crate::fxhash::HashMap<String, Vec<bool>>,
    embed_only: bool,
    binders: &crate::fxhash::HashSet<String>,
) -> bool {
    let Some(heaps) = con_field_heap.get(con) else {
        return false;
    };
    // the other binders of this pattern (`ys` of `Cons y ys`): the rest of the same input
    let mut siblings = crate::fxhash::HashSet::default();
    for sp in subs {
        destructured_vars(sp, &mut siblings);
    }
    let elsewhere: crate::fxhash::HashSet<String> =
        binders.difference(&siblings).cloned().collect();
    let escapes = |b: &str, body: &ast::Expr| {
        if embed_only {
            embedded_rebuilding(b, &elsewhere, body)
        } else {
            escapes_via_result(b, body)
        }
    };
    subs.iter().enumerate().any(|(fi, sp)| {
        matches!(sp, ast::Pat::Var(b, _) if heaps.get(fi).copied().unwrap_or(false)
            && bodies.iter().any(|body| escapes(b, body)))
    })
}

/// `true` if variable `name` reaches the function's RESULT: returned directly, or
/// embedded (directly or nested) in a returned constructor/tuple/record. A value
/// passed to a call is NOT counted — the call transforms/consumes it, its result
/// does not alias the argument (keeps `map`/`filter` as pure borrows).
fn escapes_via_result(name: &str, e: &ast::Expr) -> bool {
    returned_directly(name, e) || embedded_in_ctor(name, e)
}

fn returned_directly(name: &str, e: &ast::Expr) -> bool {
    match e {
        ast::Expr::Var(n, _) => n == name,
        ast::Expr::If(_, t, el, _) => returned_directly(name, t) || returned_directly(name, el),
        ast::Expr::Case(_, arms, _) => arms.iter().any(|(_, b)| returned_directly(name, b)),
        ast::Expr::Let(_, body, _) => returned_directly(name, body),
        _ => false,
    }
}

/// `true` if `e` may give `name` away other than as a field of a constructor, tuple or record it
/// builds: returned bare or passed whole to any call (a callee may take it), the base of a record
/// update. Syntactic and conservative (no callee is assumed to only read).
fn gives_away_outside_values(name: &str, e: &ast::Expr) -> bool {
    use ast::Expr as E;
    let is_n = |x: &E| matches!(x, E::Var(n, _) if n == name);
    let g = |x: &E| gives_away_outside_values(name, x);
    // `x` in a position whose value is kept: a bare occurrence there gives it away
    let kept = |x: &E| is_n(x) || g(x);
    match e {
        E::Var(n, _) => n == name,
        E::Int(..) | E::Float(..) | E::Str(..) | E::Con(..) => false,
        // an operator's operands are read (`++` copies both)
        E::BinOp(_, l, r, _) => (!is_n(l) && g(l)) || (!is_n(r) && g(r)),
        E::App(..) => {
            let (head, args) = core::spine(e);
            if matches!(head, E::Con(..)) {
                args.iter().any(|a| !is_n(a) && g(a))
            } else {
                kept(head) || args.iter().any(|a| kept(a))
            }
        }
        E::If(c, t, el, _) => (!is_n(c) && g(c)) || g(t) || g(el),
        E::Case(sc, arms, _) => (!is_n(sc) && g(sc)) || arms.iter().any(|(_, b)| g(b)),
        E::Let(binds, body, _) => {
            binds
                .iter()
                .flat_map(|b| &b.clauses)
                .any(|c| match &c.body {
                    ast::Body::Plain(x) => kept(x),
                    ast::Body::Guarded(arms) => arms.iter().any(|(gg, r)| g(gg) || kept(r)),
                })
                || g(body)
        }
        E::Tuple(es, _) => es.iter().any(|a| !is_n(a) && g(a)),
        E::RecordCon(_, fs, _) => fs.iter().any(|(_, a)| !is_n(a) && g(a)),
        E::RecordUpd(b, fs, _) => kept(b) || fs.iter().any(|(_, a)| !is_n(a) && g(a)),
        // a nested lambda capturing it may keep it
        E::Lam(..) => {
            let mut free = crate::fxhash::HashSet::default();
            core::free_vars(e, &crate::fxhash::HashSet::default(), &mut free);
            free.contains(name)
        }
    }
}

fn embedded_in_ctor(name: &str, e: &ast::Expr) -> bool {
    let is_var = |x: &ast::Expr| matches!(x, ast::Expr::Var(n, _) if n == name);
    match e {
        ast::Expr::App(_, _, _) => {
            let (head, args) = core::spine(e);
            let here = matches!(head, ast::Expr::Con(_, _)) && args.iter().any(|a| is_var(a));
            here || args.iter().any(|a| embedded_in_ctor(name, a))
        }
        ast::Expr::Tuple(es, _) => es.iter().any(|x| is_var(x) || embedded_in_ctor(name, x)),
        ast::Expr::RecordCon(_, fs, _) => fs
            .iter()
            .any(|(_, x)| is_var(x) || embedded_in_ctor(name, x)),
        ast::Expr::If(_, t, el, _) => embedded_in_ctor(name, t) || embedded_in_ctor(name, el),
        ast::Expr::Case(_, arms, _) => arms.iter().any(|(_, b)| embedded_in_ctor(name, b)),
        ast::Expr::Let(_, body, _) => embedded_in_ctor(name, body),
        _ => false,
    }
}

/// `true` if `name` is embedded in a constructor/tuple/record that REBUILDS a structure: one
/// whose other components are anything but literals: a call (`Cons y (keep ys)`), the rest of
/// the input (`dropWhile`'s `Cons y ys`) or an accumulator (`Cons t acc`). That is the `filter`/
/// view shape, where moving every element beats copying it, so Rule A makes the param `%1`. A
/// WRAP of the field alone (`Just v`, `Cons v Nil`) is not: it takes one element out, like
/// returning it, so the param stays borrowed and Auto-Drop copies the element (`lookup` over a
/// map keeps the map usable). Nor is a group of elements taken out of DIFFERENT patterns
/// (`elsewhere`: binders of other `case` arms or clause patterns, not this pattern's own rest),
/// as in `Just (x, y)` with `x` from one list and `y` from another: each is copied out.
fn embedded_rebuilding(
    name: &str,
    elsewhere: &crate::fxhash::HashSet<String>,
    e: &ast::Expr,
) -> bool {
    let is_var = |x: &ast::Expr| matches!(x, ast::Expr::Var(n, _) if n == name);
    let simple = |x: &ast::Expr| {
        is_var(x)
            || matches!(x, ast::Expr::Var(n, _) if elsewhere.contains(n))
            || matches!(
                x,
                ast::Expr::Con(..) | ast::Expr::Int(..) | ast::Expr::Float(..) | ast::Expr::Str(..)
            )
    };
    match e {
        ast::Expr::App(_, _, _) => {
            let (head, args) = core::spine(e);
            let here = matches!(head, ast::Expr::Con(_, _))
                && args.iter().any(|a| is_var(a))
                && !args.iter().all(|a| simple(a));
            here || args.iter().any(|a| embedded_rebuilding(name, elsewhere, a))
        }
        ast::Expr::Tuple(es, _) => {
            (es.iter().any(&is_var) && !es.iter().all(&simple))
                || es.iter().any(|x| embedded_rebuilding(name, elsewhere, x))
        }
        ast::Expr::RecordCon(_, fs, _) => {
            (fs.iter().any(|(_, x)| is_var(x)) && !fs.iter().all(|(_, x)| simple(x)))
                || fs
                    .iter()
                    .any(|(_, x)| embedded_rebuilding(name, elsewhere, x))
        }
        ast::Expr::If(_, t, el, _) => {
            embedded_rebuilding(name, elsewhere, t) || embedded_rebuilding(name, elsewhere, el)
        }
        ast::Expr::Case(_, arms, _) => arms
            .iter()
            .any(|(_, b)| embedded_rebuilding(name, elsewhere, b)),
        ast::Expr::Let(_, body, _) => embedded_rebuilding(name, elsewhere, body),
        _ => false,
    }
}

/// Applies `g` to each immediate sub-expression of `e` (one level).
pub(crate) fn for_each_subexpr(e: &ast::Expr, g: &mut dyn FnMut(&ast::Expr)) {
    match e {
        ast::Expr::App(a, b, _) | ast::Expr::BinOp(_, a, b, _) => {
            g(a);
            g(b);
        }
        ast::Expr::If(c, t, el, _) => {
            g(c);
            g(t);
            g(el);
        }
        ast::Expr::Case(s, arms, _) => {
            g(s);
            arms.iter().for_each(|(_, b)| g(b));
        }
        ast::Expr::Let(binds, body, _) => {
            for f in binds {
                for c in &f.clauses {
                    if let ast::Body::Plain(be) = &c.body {
                        g(be);
                    }
                    if let ast::Body::Guarded(arms) = &c.body {
                        arms.iter().for_each(|(gg, r)| {
                            g(gg);
                            g(r);
                        });
                    }
                }
            }
            g(body);
        }
        ast::Expr::Tuple(es, _) => es.iter().for_each(g),
        ast::Expr::RecordCon(_, fs, _) => fs.iter().for_each(|(_, x)| g(x)),
        ast::Expr::RecordUpd(b, fs, _) => {
            g(b);
            fs.iter().for_each(|(_, x)| g(x));
        }
        ast::Expr::Lam(_, body, _) => g(body),
        _ => {}
    }
}

/// Sets the multiplicity of the `idx`-th parameter arrow in a signature to `One`
/// (`%1`), when the param is heap-shaped (a `data`/tuple — a bare var is an i64 with
/// no owned payload). Eligibility (concrete Rule A vs generic pure-escape Rule B) is
/// decided by the caller; this only writes the annotation.
/// Sets the multiplicity of the `idx`-th parameter of `sig`.
fn set_param_mult(sig: &mut ast::Type, idx: usize, m: ast::Mult) {
    let mut cur = sig;
    let mut i = 0;
    while let ast::Type::Arrow { mult, to, .. } = cur {
        if i == idx {
            *mult = m;
            return;
        }
        i += 1;
        cur = to;
    }
}

fn set_param_mult_one(sig: &mut ast::Type, idx: usize) {
    let mut cur = sig;
    let mut i = 0;
    while let ast::Type::Arrow { mult, from, to } = cur {
        if i == idx {
            if core::is_heap_shaped(from) {
                *mult = ast::Mult::One;
            }
            return;
        }
        i += 1;
        cur = to;
    }
}

fn is_var_named(e: &ast::Expr, name: &str) -> bool {
    matches!(e, ast::Expr::Var(n, _) if n == name)
}

/// `true` if `name` is moved into a CONSUMING (`%1`) parameter position of some call
/// in `e` (per `consuming`, `fn → owned param indices`). This is the transitive
/// escape clause: `zs` in `append zs ys` escapes because `append`'s arg0 is `%1`.
fn moved_into_consuming(name: &str, e: &ast::Expr, consuming: &Consuming) -> bool {
    if let ast::Expr::App(_, _, _) = e {
        let (head, args) = core::spine(e);
        let here = if let ast::Expr::Var(g, _) = head {
            args.iter()
                .enumerate()
                .any(|(i, a)| is_var_named(a, name) && consuming.consumes_at(g, &args, i))
        } else {
            false
        };
        if here {
            return true;
        }
    }
    // Recurse into EVERY sub-expression — covers `App` args, `BinOp` operands
    // (`sum a + sum b` hides each `sum a`), `if`/`case` arms, `let` bindings AND body,
    // tuples, records, and lambda bodies. A consuming move nested under any of these is a
    // genuine escape; missing one would leave a field consumed but its owner unfreed (leak).
    let mut found = false;
    for_each_subexpr(e, &mut |sub| {
        found = found || moved_into_consuming(name, sub, consuming);
    });
    found
}

/// `true` if `name` is moved as an argument into a CLOSURE application — a spine whose
/// head is a function-typed local (`closures`), i.e. a higher-order parameter like
/// foldr's combiner `f` in `f y acc`. Under the closure consume-ABI the closure OWNS
/// (and reclaims — the lifted lambda's Auto-Drop) the arg, so the field escapes the
/// enclosing function exactly as a return would. Sound because linearity forbids a
/// second use of a consumed value, so the list this element came from is never read
/// again after the consuming HOF.
fn moved_into_closure(
    name: &str,
    e: &ast::Expr,
    closures: &crate::fxhash::HashSet<String>,
) -> bool {
    if let ast::Expr::App(_, _, _) = e {
        let (head, args) = core::spine(e);
        if matches!(head, ast::Expr::Var(g, _) if closures.contains(g))
            && args.iter().any(|a| is_var_named(a, name))
        {
            return true;
        }
    }
    // Recurse into every sub-expression, same completeness rationale as
    // `moved_into_consuming` (a closure move may hide under a `BinOp`, `let`, etc.).
    let mut found = false;
    for_each_subexpr(e, &mut |sub| {
        found = found || moved_into_closure(name, sub, closures);
    });
    found
}

/// `true` if `name` escapes on EVERY control-flow path of `e` — returned/embedded or
/// moved into a consuming call at every `if`/`case` leaf. Distinct from
/// `escapes_via_result`'s "escapes on SOME branch": a PARTIAL consumer (`filter`'s
/// `else` drops the element, `take`'s `n==0` drops the list) fails here, so it is
/// correctly NOT pure-escape (it deep-drops on the discarding path).
fn escapes_every_path(
    name: &str,
    e: &ast::Expr,
    consuming: &Consuming,
    closures: &crate::fxhash::HashSet<String>,
) -> bool {
    match e {
        ast::Expr::If(_, t, el, _) => {
            escapes_every_path(name, t, consuming, closures)
                && escapes_every_path(name, el, consuming, closures)
        }
        // A `case` whose scrutinee moves `name` into a CONSUMING call (`case filter p ms of …`)
        // gives it away on every path. Only consuming calls: a closure call in a scrutinee or an
        // `if` condition is a predicate test (`dropWhile`'s `p y`), not an escape.
        ast::Expr::Case(scrut, arms, _) => {
            moved_into_consuming(name, scrut, consuming)
                || (!arms.is_empty()
                    && arms
                        .iter()
                        .all(|(_, b)| escapes_every_path(name, b, consuming, closures)))
        }
        ast::Expr::Let(_, body, _) => escapes_every_path(name, body, consuming, closures),
        _ => {
            escapes_via_result(name, e)
                || moved_into_consuming(name, e, consuming)
                || moved_into_closure(name, e, closures)
        }
    }
}

/// `true` if parameter `idx` of `f` is PURE-ESCAPE: on EVERY path it is destructured
/// by `case`, EVERY extracted heap field escapes on every path, and the param is
/// never deep-dropped (unused/discarded). Such a param is only SHELL-FREED natively
/// (no element key needed), so the function can compile as a generic shell-freer.
fn param_is_pure_escape(
    f: &ast::Func,
    idx: usize,
    con_field_heap: &crate::fxhash::HashMap<String, Vec<bool>>,
    consuming: &Consuming,
) -> bool {
    // function-typed params of `f` are the closures its elements may be consumed by
    // (foldr's combiner `f`): an element moved into `f y` escapes into that closure.
    param_is_pure_escape_in(f, idx, con_field_heap, consuming, &arrow_typed_params(f))
}

/// [`param_is_pure_escape`] with the closure parameters given: an element moved into one of
/// `closures` escapes. With none, it tells whether the param escapes without its closures.
fn param_is_pure_escape_in(
    f: &ast::Func,
    idx: usize,
    con_field_heap: &crate::fxhash::HashMap<String, Vec<bool>>,
    consuming: &Consuming,
    closures: &crate::fxhash::HashSet<String>,
) -> bool {
    // ANCHOR GATE. A param may be marked consuming by the pure-escape fixpoint only if it
    // has a GENUINE escape — one that does not lean on `f`'s OWN optimistic consuming
    // mark. Otherwise a self-recursive deep-copier justifies itself circularly: the
    // fixpoint tentatively marks `f`'s param `%1`, then `moved_into_consuming` reads a
    // field handed to a self-recursive call (`copyExpr a`) as "escaping into a consuming
    // callee" — but that callee IS `f`, whose consuming-ness is the very thing under test.
    // A deep-copier (`copyExpr e = Add (copyExpr a) (copyExpr b)`) moves no field into an
    // owned position EXCEPT through itself; that is a BORROW (read, rebuild fresh), so it
    // must stay `Many` — only then may a borrowed interior be copied without a double-free.
    // `append` is unaffected: its element `z` is embedded DIRECTLY in `Cons z …` (a genuine
    // escape), anchoring it even though its spine `zs` escapes only via the self-call.
    if !param_has_genuine_escape(f, idx, con_field_heap, consuming, closures) {
        return false;
    }
    let mut saw = false;
    for clause in &f.clauses {
        let bodies: Vec<&ast::Expr> = match &clause.body {
            ast::Body::Plain(e) => vec![e],
            ast::Body::Guarded(arms) => arms.iter().map(|(_, r)| r).collect(),
        };
        match clause.pats.get(idx) {
            Some(ast::Pat::Var(p, _)) => {
                for body in &bodies {
                    if !p_path_ok(
                        p,
                        body,
                        false,
                        con_field_heap,
                        consuming,
                        closures,
                        &mut saw,
                    ) {
                        return false;
                    }
                }
            }
            // clause-head destructuring: `f (Cons b ..) = <b escapes>`
            Some(ast::Pat::Con(con, subs, _)) => {
                for body in &bodies {
                    if !arm_heap_escape_every_path(
                        con,
                        subs,
                        body,
                        con_field_heap,
                        consuming,
                        closures,
                    ) {
                        return false;
                    }
                }
                saw = true;
            }
            _ => return false,
        }
    }
    saw
}

/// `true` if SOME heap field of param `idx` escapes GENUINELY — i.e. with `f`'s own
/// optimistic consuming-mark withdrawn, so a self-recursive call does NOT count as an
/// escape. A genuine escape is: embedded in a fresh constructor / returned directly
/// (`escapes_via_result`), moved into a higher-order closure (`moved_into_closure`), or
/// moved into a CONSUMING position of a callee OTHER than `f`. This ANCHORS a param as a
/// real consumer; a pure deep-copier has none (its fields only flow into `f` itself).
///
/// Completeness (soundness): every function that MUST consume (a borrowed field would be
/// double-freed) moves some field into an owned position not counting self-recursion, so
/// it has a genuine escape here. A function with NO genuine escape can always borrow
/// safely — its self-recursion borrows, and any base-case view-return is itself a genuine
/// `escapes_via_result`. The scan mirrors `p_path_ok`'s traversal (head-`Con` params and
/// `case param of`, following the recursive spine) so it does not miss a real anchor.
fn param_has_genuine_escape(
    f: &ast::Func,
    idx: usize,
    cfh: &crate::fxhash::HashMap<String, Vec<bool>>,
    consuming: &Consuming,
    closures: &crate::fxhash::HashSet<String>,
) -> bool {
    // `consuming` with `f` removed: a move into `f` itself is then NOT an escape.
    let wo_self = consuming.without(&f.name);
    let genuine = |b: &str, body: &ast::Expr| {
        escapes_via_result(b, body)
            || moved_into_closure(b, body, closures)
            || moved_into_consuming(b, body, &wo_self)
    };
    // `genuine` short of being returned: a tuple component only returned is handed back as a
    // borrow or copied (see `tuple_binder_genuine`)
    let stored = |b: &str, body: &ast::Expr| {
        embedded_in_ctor(b, body)
            || moved_into_closure(b, body, closures)
            || moved_into_consuming(b, body, &wo_self)
    };
    // Which components of a CONCRETE tuple-typed param hold heap memory. `None` when the param
    // is not a tuple, or its type has a variable: a polymorphic tuple reader keeps the old
    // owning treatment, since nothing can prove its result does not point into the tuple.
    let tuple_heap: Option<Vec<bool>> = match f
        .sig
        .as_ref()
        .and_then(|s| s.param_types().get(idx).copied())
    {
        Some(t @ ast::Type::Tuple(ts)) if !core::ty_has_var(t) => Some(
            ts.iter()
                .map(|t| core::is_heap_shaped(t) && !is_bare_scalar(t))
                .collect(),
        ),
        _ => None,
    };
    // The same for a CONCRETE `data` param (`boxOf :: Holder -> Box`): a heap field only
    // RETURNED is handed back as a borrow (a getter) or copied where it meets a fresh value
    // (`copy_mixed_returns`), as Rule A already treats it — so only a STORED field anchors the
    // param as consumed, and a caller may call a getter twice. A polymorphic param keeps the
    // owning treatment.
    let concrete_data = tuple_heap.is_none()
        && f.sig
            .as_ref()
            .and_then(|s| s.param_types().get(idx).copied())
            .is_some_and(|t| !core::ty_has_var(t));
    let field_escape: &dyn Fn(&str, &ast::Expr) -> bool =
        if concrete_data { &stored } else { &genuine };
    for clause in &f.clauses {
        let bodies: Vec<&ast::Expr> = match &clause.body {
            ast::Body::Plain(e) => vec![e],
            ast::Body::Guarded(arms) => arms.iter().map(|(_, r)| r).collect(),
        };
        match clause.pats.get(idx) {
            // A TUPLE-destructured param is anchored (owned) exactly like a `data` one: only
            // when one of its heap components escapes genuinely. One that only READS its
            // components (`big t = case t of (a, b) -> b > 1`) borrows, so a caller can keep
            // the tuple — `filter big` over a tuple list no longer frees the kept element.
            Some(ast::Pat::Tuple(subs, _))
                if tuple_binder_genuine(subs, tuple_heap.as_deref(), &bodies, &stored) =>
            {
                return true
            }
            // head-destructured data param: `f (Cons z zs) = <z embedded>`
            Some(ast::Pat::Con(con, subs, _))
                if arm_field_genuine(con, subs, &bodies, cfh, field_escape) =>
            {
                return true
            }
            // `case param of …` (possibly nested down the recursive spine)
            Some(ast::Pat::Var(p, _)) => {
                for body in &bodies {
                    // the whole param handed to another function's consuming parameter
                    // (`reverse xs = reverseOnto xs Nil`): borrowing it would free it twice
                    if moved_into_consuming(p, body, &wo_self) {
                        return true;
                    }
                    // `case param of (a, b) -> …`: owned iff a heap component escapes (as for
                    // `data`), or the whole tuple does.
                    // (A tuple-typed param has no constructor arms, so `case_field_genuine`,
                    // which anchors on any tuple arm, only applies to other types.)
                    if tuple_case_genuine(p, body, tuple_heap.as_deref(), &genuine, &stored)
                        || (tuple_heap.is_none() && case_field_genuine(p, body, cfh, field_escape))
                    {
                        return true;
                    }
                }
            }
            _ => {}
        }
    }
    false
}

/// `true` if some HEAP field of `Con subs` (per `cfh`) escapes genuinely in any `body`.
fn arm_field_genuine(
    con: &str,
    subs: &[ast::Pat],
    bodies: &[&ast::Expr],
    cfh: &crate::fxhash::HashMap<String, Vec<bool>>,
    genuine: &dyn Fn(&str, &ast::Expr) -> bool,
) -> bool {
    let Some(heaps) = cfh.get(con) else {
        return false;
    };
    subs.iter().enumerate().any(|(fi, sp)| {
        matches!(sp, ast::Pat::Var(b, _) if heaps.get(fi).copied().unwrap_or(false)
            && bodies.iter().any(|body| genuine(b, body)))
    })
}

/// `true` if a TUPLE destructure `subs` must own its tuple: some heap component (per
/// `heap`) is stored, moved on or taken apart in one of `bodies` (for a nested pattern over a
/// heap component: some variable it binds is). Unknown component types (`heap` is `None`) are treated as
/// escaping — owning is the conservative choice, the treatment every tuple had before.
fn tuple_binder_genuine(
    subs: &[ast::Pat],
    heap: Option<&[bool]>,
    bodies: &[&ast::Expr],
    stored: &dyn Fn(&str, &ast::Expr) -> bool,
) -> bool {
    let Some(heap) = heap else { return true };
    if heap.len() != subs.len() {
        return true;
    }
    // A HEAP component stored in a new value or moved into a consuming call keeps the owning
    // treatment, as does one taken apart (`case a of (x, y) -> x`, which may pass an interior
    // out). One only RETURNED does not: Auto-Drop hands it back as a borrow, or copies it on
    // the paths that mix it with a fresh value. A SCALAR component is a copy anyway.
    let escapes = |b: &str| {
        bodies
            .iter()
            .any(|body| stored(b, body) || is_rebound(b, body) || is_case_scrutinee(b, body))
    };
    subs.iter().zip(heap).any(|(sp, &h)| match sp {
        ast::Pat::Var(b, _) => h && escapes(b),
        ast::Pat::Wild(_) => false,
        // a nested pattern over a heap component (`(Just s, 0)`) owns the tuple only when a
        // variable it binds, at any depth, escapes like that; one that only tests the shape or
        // reads what it binds borrows (Auto-Drop copies an interior it moves, and the
        // verifier checks the rest)
        _ => {
            h && {
                let mut vs = std::collections::BTreeSet::new();
                ast::pat_vars(sp, &mut vs);
                vs.iter().any(|b| escapes(b))
            }
        }
    })
}

/// `true` if `name` is the scrutinee of some `case` in `e`.
fn is_case_scrutinee(name: &str, e: &ast::Expr) -> bool {
    if let ast::Expr::Case(scrut, _, _) = e {
        if is_var_named(scrut, name) {
            return true;
        }
    }
    let mut found = false;
    for_each_subexpr(e, &mut |sub| {
        found = found || is_case_scrutinee(name, sub);
    });
    found
}

/// `true` if `e` destructures `p` with a TUPLE pattern (`case p of (a, b) -> …`) that must own
/// it (see [`tuple_binder_genuine`]), or if `p` itself escapes genuinely anywhere in `e`.
fn tuple_case_genuine(
    p: &str,
    e: &ast::Expr,
    heap: Option<&[bool]>,
    genuine: &dyn Fn(&str, &ast::Expr) -> bool,
    stored: &dyn Fn(&str, &ast::Expr) -> bool,
) -> bool {
    if heap.is_some() && genuine(p, e) {
        return true;
    }
    tuple_case_genuine_rec(p, e, heap, stored)
}

fn tuple_case_genuine_rec(
    p: &str,
    e: &ast::Expr,
    heap: Option<&[bool]>,
    stored: &dyn Fn(&str, &ast::Expr) -> bool,
) -> bool {
    if let ast::Expr::Case(scrut, arms, _) = e {
        if is_var_named(scrut, p) {
            for (pat, body) in arms {
                if let ast::Pat::Tuple(subs, _) = pat {
                    if tuple_binder_genuine(subs, heap, &[body], stored) {
                        return true;
                    }
                }
            }
        }
    }
    let mut found = false;
    for_each_subexpr(e, &mut |sub| {
        found = found || tuple_case_genuine_rec(p, sub, heap, stored);
    });
    found
}

/// Walks `e` for a `case <p> of Con subs -> arm` and reports whether any heap field of
/// that destructure escapes genuinely. Follows the recursive spine (a spine binder is the
/// "rest of `p`", so a deeper `case` on it is still a destructure of `p`). A TUPLE arm on a
/// spine binder is treated as an anchor (optimistic consuming, like a tuple param).
fn case_field_genuine(
    p: &str,
    e: &ast::Expr,
    cfh: &crate::fxhash::HashMap<String, Vec<bool>>,
    genuine: &dyn Fn(&str, &ast::Expr) -> bool,
) -> bool {
    if let ast::Expr::Case(scrut, arms, _) = e {
        if is_var_named(scrut, p) {
            for (pat, body) in arms {
                let subs = match pat {
                    ast::Pat::Con(con, subs, _) => {
                        if arm_field_genuine(con, subs, &[body], cfh, genuine) {
                            return true;
                        }
                        subs
                    }
                    // a tuple field of the spine → optimistic anchor (tuples are never the
                    // self-recursive-copier false positive).
                    ast::Pat::Tuple(..) => return true,
                    _ => continue,
                };
                // follow the spine: recurse on each binder as a fresh "rest of p"
                for sp in subs {
                    if let ast::Pat::Var(b, _) = sp {
                        if case_field_genuine(b, body, cfh, genuine) {
                            return true;
                        }
                    }
                }
            }
        }
    }
    let mut found = false;
    for_each_subexpr(e, &mut |sub| {
        found = found || case_field_genuine(p, sub, cfh, genuine);
    });
    found
}

/// The parameter names of `f` whose signature type is a function (arrow) — the
/// higher-order params. Aggregated across clauses (a clause may bind a different name
/// at the same position). Empty when `f` has no signature.
fn arrow_typed_params(f: &ast::Func) -> crate::fxhash::HashSet<String> {
    let mut out = crate::fxhash::HashSet::default();
    let Some(sig) = &f.sig else { return out };
    let ptypes = sig.param_types();
    for clause in &f.clauses {
        for (i, p) in clause.pats.iter().enumerate() {
            if let ast::Pat::Var(n, _) = p {
                if ptypes
                    .get(i)
                    .is_some_and(|t| matches!(t, ast::Type::Arrow { .. }))
                {
                    out.insert(n.clone());
                }
            }
        }
    }
    out
}

/// Flow check for the owned param `p` along one body: on EVERY path, `p` must be
/// consumed EXACTLY once — by a `case p of` whose arms fully escape (then `consumed`
/// holds downstream), or by escaping whole (returned / moved into a consuming call).
/// A path where `p` is neither consumed nor escaped (e.g. `take`'s `n==0 -> Nil`)
/// means `p` is deep-dropped there → NOT pure-escape.
fn p_path_ok(
    p: &str,
    e: &ast::Expr,
    consumed: bool,
    cfh: &crate::fxhash::HashMap<String, Vec<bool>>,
    consuming: &Consuming,
    closures: &crate::fxhash::HashSet<String>,
    saw: &mut bool,
) -> bool {
    match e {
        // `p` consumed here by destructuring — arms fully escape; downstream `consumed`.
        ast::Expr::Case(scrut, arms, _) if is_var_named(scrut, p) && !consumed => {
            *saw = true;
            !arms.is_empty()
                && arms.iter().all(|(pat, body)| match pat {
                    ast::Pat::Con(con, subs, _) => {
                        arm_heap_escape_every_path(con, subs, body, cfh, consuming, closures)
                            && p_path_ok(p, body, true, cfh, consuming, closures, saw)
                    }
                    _ => p_path_ok(p, body, true, cfh, consuming, closures, saw),
                })
        }
        ast::Expr::If(_, t, el, _) => {
            p_path_ok(p, t, consumed, cfh, consuming, closures, saw)
                && p_path_ok(p, el, consumed, cfh, consuming, closures, saw)
        }
        // a `case` on something OTHER than `p`: `p` must be handled in every arm.
        ast::Expr::Case(_, arms, _) => {
            !arms.is_empty()
                && arms
                    .iter()
                    .all(|(_, body)| p_path_ok(p, body, consumed, cfh, consuming, closures, saw))
        }
        ast::Expr::Let(_, body, _) => p_path_ok(p, body, consumed, cfh, consuming, closures, saw),
        // a tail: OK iff `p` was already consumed upstream, or escapes whole here.
        _ => {
            if consumed || escapes_via_result(p, e) || moved_into_closure(p, e, closures) {
                return true;
            }
            // handed whole to a consuming parameter (`reverse xs = reverseOnto xs Nil`): the
            // callee owns it, so this function must too
            let moved = moved_into_consuming(p, e, consuming);
            *saw |= moved;
            moved
        }
    }
}

/// `true` if EVERY heap field of `Con subs` (per `cfh`) has a binder that escapes on
/// EVERY path of `body`. A discarded/nested-pattern heap field fails (deep-dropped).
fn arm_heap_escape_every_path(
    con: &str,
    subs: &[ast::Pat],
    body: &ast::Expr,
    cfh: &crate::fxhash::HashMap<String, Vec<bool>>,
    consuming: &Consuming,
    closures: &crate::fxhash::HashSet<String>,
) -> bool {
    let Some(heaps) = cfh.get(con) else {
        return false;
    };
    subs.iter().enumerate().all(|(fi, sp)| {
        if heaps.get(fi).copied().unwrap_or(false) {
            // A heap field must escape on every path — AND its binder must not be
            // shadowed inside the arm (the escape analysis is name-based; a nested
            // binder reusing the name would make a DROPPED field look escaped).
            matches!(sp, ast::Pat::Var(b, _) if escapes_every_path(b, body, consuming, closures)
                && !is_rebound(b, body))
        } else {
            true
        }
    })
}

/// `true` if `name` is re-bound (shadowed) by any pattern — a `case` arm, lambda,
/// or `let` — anywhere in `e`. Used to bail out of the name-based escape analysis.
fn is_rebound(name: &str, e: &ast::Expr) -> bool {
    let binds_here = match e {
        ast::Expr::Case(_, arms, _) => arms.iter().any(|(pat, _)| pat_binds(pat, name)),
        ast::Expr::Lam(pats, _, _) => pats.iter().any(|p| pat_binds(p, name)),
        ast::Expr::Let(binds, _, _) => binds.iter().any(|f| {
            f.clauses
                .iter()
                .any(|c| c.pats.iter().any(|p| pat_binds(p, name)))
        }),
        _ => false,
    };
    if binds_here {
        return true;
    }
    let mut found = false;
    for_each_subexpr(e, &mut |sub| {
        if is_rebound(name, sub) {
            found = true;
        }
    });
    found
}

fn pat_binds(p: &ast::Pat, name: &str) -> bool {
    match p {
        ast::Pat::Var(n, _) => n == name,
        ast::Pat::Con(_, subs, _) | ast::Pat::Tuple(subs, _) => {
            subs.iter().any(|s| pat_binds(s, name))
        }
        _ => false,
    }
}

/// Phase 1b: wrap each integer literal that inference resolved to `Integer`
/// (`fromInt n`), so the executor builds an arbitrary-precision value. Runs after
/// type inference; only `Integer` literals are touched, so `Int` programs are inert.
fn rewrite_int_lits(
    module: &mut ast::Module,
    lits: &crate::fxhash::HashSet<(usize, usize)>,
    user_lits: &crate::fxhash::HashMap<(usize, usize), String>,
) {
    if lits.is_empty() && user_lits.is_empty() {
        return;
    }
    for f in &mut module.funcs {
        rw_int_lits_func(f, lits, user_lits);
    }
}

fn rw_int_lits_func(
    f: &mut ast::Func,
    lits: &crate::fxhash::HashSet<(usize, usize)>,
    user_lits: &crate::fxhash::HashMap<(usize, usize), String>,
) {
    for c in &mut f.clauses {
        match &mut c.body {
            ast::Body::Plain(e) => rw_int_lits_expr(e, lits, user_lits),
            ast::Body::Guarded(arms) => {
                for (g, r) in arms {
                    rw_int_lits_expr(g, lits, user_lits);
                    rw_int_lits_expr(r, lits, user_lits);
                }
            }
        }
        for w in &mut c.wher {
            rw_int_lits_func(w, lits, user_lits);
        }
    }
}

fn rw_int_lits_expr(
    e: &mut ast::Expr,
    lits: &crate::fxhash::HashSet<(usize, usize)>,
    user_lits: &crate::fxhash::HashMap<(usize, usize), String>,
) {
    use ast::Expr::{App, BinOp, Case, If, Int, Lam, Let, RecordCon, RecordUpd, Tuple, Var};
    // an Integer literal → `fromInt n`, or a user-numeric literal → `fromInteger$<T> n`; return so
    // the wrapped inner `Int` (same span) is not re-visited.
    if let Int(n, span) = e {
        if lits.contains(span) {
            let (sp, val) = (*span, *n);
            *e = App(
                Box::new(Var("fromInt".into(), sp)),
                Box::new(Int(val, sp)),
                sp,
            );
            return;
        }
        if user_lits.get(span).is_some_and(|t| t == "Float") {
            // the zero of a prefix negation at a `Float` (`infer`): `-x` = `-0.0 - x`
            *e = ast::Expr::Float(-0.0, *span);
            return;
        }
        if let Some(ty) = user_lits.get(span) {
            let (sp, val) = (*span, *n);
            *e = App(
                Box::new(Var(ast::method_impl_name("fromInteger", ty), sp)),
                Box::new(Int(val, sp)),
                sp,
            );
            return;
        }
    }
    match e {
        App(a, b, _) | BinOp(_, a, b, _) => {
            rw_int_lits_expr(a, lits, user_lits);
            rw_int_lits_expr(b, lits, user_lits);
        }
        If(c, t, el, _) => {
            rw_int_lits_expr(c, lits, user_lits);
            rw_int_lits_expr(t, lits, user_lits);
            rw_int_lits_expr(el, lits, user_lits);
        }
        Let(binds, body, _) => {
            for b in binds {
                rw_int_lits_func(b, lits, user_lits);
            }
            rw_int_lits_expr(body, lits, user_lits);
        }
        Case(scrut, arms, _) => {
            rw_int_lits_expr(scrut, lits, user_lits);
            for (_, body) in arms {
                rw_int_lits_expr(body, lits, user_lits);
            }
        }
        Tuple(es, _) => es
            .iter_mut()
            .for_each(|x| rw_int_lits_expr(x, lits, user_lits)),
        RecordCon(_, fs, _) => {
            for (_, x) in fs {
                rw_int_lits_expr(x, lits, user_lits);
            }
        }
        RecordUpd(base, fs, _) => {
            rw_int_lits_expr(base, lits, user_lits);
            for (_, x) in fs {
                rw_int_lits_expr(x, lits, user_lits);
            }
        }
        Lam(_, body, _) => rw_int_lits_expr(body, lits, user_lits),
        _ => {}
    }
}

/// Rewrite infix uses of USER-DEFINED operators into ordinary application: `a <= b`,
/// `x <+> y`, and any backtick call `x `f` y` become `(op) a b`. A polymorphic operator
/// (e.g. `(<=) :: Ord a => a -> a -> Bool`) then flows through the same instantiation +
/// monomorphization path as a normal call — its class-method body is resolved per use
/// type. Built-in operators (`+ - * div mod == < >`, their float/Integer variants, `++`,
/// `:`) are primitives, never functions, so the `funcs`-membership guard leaves them as
/// `BinOp` for their dedicated lowering.
/// Desugar every `case` with string-literal patterns into an `if`-chain over String
/// `==`. A well-formed one is zero-or-more `"lit" -> e` arms followed by a single
/// catch-all (`_` or a variable — string patterns are never exhaustive on their own):
///
/// ```text
///   case S of "a" -> e1 ; "b" -> e2 ; x -> ed
///     ⇒  case S of m -> if m == "a" then e1 else if m == "b" then e2 else ed[x:=m]
/// ```
///
/// The scrutinee is bound once (the single-var `case` arm is a strict `let`), and the
/// catch-all's variable becomes that binder so its body needs no rewrite. A malformed
/// case (a string pattern mixed with constructors, or no catch-all) reports AX0204.
/// Rewrites each saturated `fst x` / `snd x` whose argument is a variable into
/// `case x of (v, _) -> v` (`(_, v) -> v`). The prelude `fst`/`snd` own their argument (they
/// hand a part of it back, and being generic they cannot copy it), so `x` could not be used
/// afterwards (AX0001); the inline `case` only reads it, like a hand-written one. A temporary
/// argument (`fst (mk n)`) still goes to the prelude function, which frees it. Functions that
/// bind a name `fst` or `snd` themselves, and a program that defines its own, are left alone.
fn inline_tuple_accessors(module: &mut ast::Module) {
    let prelude_only = ["fst", "snd"].iter().all(|n| {
        module
            .funcs
            .iter()
            .filter(|f| f.name == *n)
            .all(|f| f.span.0 / diag::CLONE_SPAN_STRIDE == diag::PRELUDE_SPAN_BAND)
    });
    if !prelude_only {
        return;
    }
    fn binds_accessor(f: &ast::Func) -> bool {
        fn pats(ps: &[ast::Pat]) -> bool {
            let mut vs = std::collections::BTreeSet::new();
            ps.iter().for_each(|p| ast::pat_vars(p, &mut vs));
            vs.contains("fst") || vs.contains("snd")
        }
        fn expr(e: &ast::Expr) -> bool {
            use ast::Expr::{
                App, BinOp, Case, Con, Float, If, Int, Lam, Let, RecordCon, RecordUpd, Str, Tuple,
                Var,
            };
            match e {
                Int(..) | Float(..) | Str(..) | Var(..) | Con(..) => false,
                App(a, b, _) | BinOp(_, a, b, _) => expr(a) || expr(b),
                If(c, t, el, _) => expr(c) || expr(t) || expr(el),
                Tuple(es, _) => es.iter().any(expr),
                RecordCon(_, fs, _) => fs.iter().any(|(_, x)| expr(x)),
                RecordUpd(b, fs, _) => expr(b) || fs.iter().any(|(_, x)| expr(x)),
                Lam(ps, b, _) => pats(ps) || expr(b),
                Case(sc, arms, _) => {
                    expr(sc)
                        || arms
                            .iter()
                            .any(|(p, b)| pats(std::slice::from_ref(p)) || expr(b))
                }
                Let(fs, b, _) => fs.iter().any(func) || expr(b),
            }
        }
        fn func(f: &ast::Func) -> bool {
            f.name == "fst"
                || f.name == "snd"
                || f.clauses.iter().any(|c| {
                    pats(&c.pats)
                        || c.wher.iter().any(func)
                        || match &c.body {
                            ast::Body::Plain(e) => expr(e),
                            ast::Body::Guarded(arms) => {
                                arms.iter().any(|(g, r)| expr(g) || expr(r))
                            }
                        }
                })
        }
        func(f)
    }
    fn rewrite(e: &mut ast::Expr, ctr: &mut usize) {
        use ast::Expr::{
            App, BinOp, Case, Con, Float, If, Int, Lam, Let, RecordCon, RecordUpd, Str, Tuple, Var,
        };
        match e {
            Int(..) | Float(..) | Str(..) | Var(..) | Con(..) => {}
            App(a, b, sp) => {
                let hit = match (&**a, &**b) {
                    (Var(n, vs), Var(..)) if n == "fst" || n == "snd" => Some((n == "fst", *vs)),
                    _ => None,
                };
                if let Some((first, vs)) = hit {
                    let v = format!("$tup{ctr}");
                    *ctr += 1;
                    let slots = if first {
                        vec![ast::Pat::Var(v.clone(), vs), ast::Pat::Wild(vs)]
                    } else {
                        vec![ast::Pat::Wild(vs), ast::Pat::Var(v.clone(), vs)]
                    };
                    let arg = std::mem::replace(&mut **b, Int(0, *sp));
                    *e = Case(
                        Box::new(arg),
                        vec![(ast::Pat::Tuple(slots, vs), Var(v, vs))],
                        *sp,
                    );
                } else {
                    rewrite(a, ctr);
                    rewrite(b, ctr);
                }
            }
            BinOp(_, a, b, _) => {
                rewrite(a, ctr);
                rewrite(b, ctr);
            }
            If(c, t, el, _) => {
                rewrite(c, ctr);
                rewrite(t, ctr);
                rewrite(el, ctr);
            }
            Tuple(es, _) => es.iter_mut().for_each(|x| rewrite(x, ctr)),
            RecordCon(_, fs, _) => fs.iter_mut().for_each(|(_, x)| rewrite(x, ctr)),
            RecordUpd(b, fs, _) => {
                rewrite(b, ctr);
                fs.iter_mut().for_each(|(_, x)| rewrite(x, ctr));
            }
            Lam(_, b, _) => rewrite(b, ctr),
            Case(sc, arms, _) => {
                rewrite(sc, ctr);
                arms.iter_mut().for_each(|(_, b)| rewrite(b, ctr));
            }
            Let(fs, b, _) => {
                fs.iter_mut().for_each(|f| rewrite_func(f, ctr));
                rewrite(b, ctr);
            }
        }
    }
    fn rewrite_func(f: &mut ast::Func, ctr: &mut usize) {
        for c in &mut f.clauses {
            match &mut c.body {
                ast::Body::Plain(e) => rewrite(e, ctr),
                ast::Body::Guarded(arms) => arms.iter_mut().for_each(|(g, r)| {
                    rewrite(g, ctr);
                    rewrite(r, ctr);
                }),
            }
            c.wher.iter_mut().for_each(|w| rewrite_func(w, ctr));
        }
    }
    let mut ctr = 0usize;
    for f in &mut module.funcs {
        let in_prelude = f.span.0 / diag::CLONE_SPAN_STRIDE == diag::PRELUDE_SPAN_BAND;
        if !in_prelude && !binds_accessor(f) {
            rewrite_func(f, &mut ctr);
        }
    }
    for i in &mut module.instances {
        for f in &mut i.methods {
            if !binds_accessor(f) {
                rewrite_func(f, &mut ctr);
            }
        }
    }
}

fn desugar_string_patterns(module: &mut ast::Module, diags: &mut Diagnostics) {
    for f in &mut module.funcs {
        desugar_strpat_in_func(f, diags);
    }
}

fn desugar_strpat_in_func(f: &mut ast::Func, diags: &mut Diagnostics) {
    for c in &mut f.clauses {
        match &mut c.body {
            ast::Body::Plain(e) => desugar_strpat_in_expr(e, diags),
            ast::Body::Guarded(arms) => {
                for (g, r) in arms {
                    desugar_strpat_in_expr(g, diags);
                    desugar_strpat_in_expr(r, diags);
                }
            }
        }
        for w in &mut c.wher {
            desugar_strpat_in_func(w, diags);
        }
    }
}

fn desugar_strpat_in_expr(e: &mut ast::Expr, diags: &mut Diagnostics) {
    use ast::Expr::{
        App, BinOp, Case, Con, Float, If, Int, Lam, Let, RecordCon, RecordUpd, Str, Tuple, Var,
    };
    match e {
        Int(..) | Float(..) | Str(..) | Var(..) | Con(..) => {}
        App(a, b, _) | BinOp(_, a, b, _) => {
            desugar_strpat_in_expr(a, diags);
            desugar_strpat_in_expr(b, diags);
        }
        If(c, t, el, _) => {
            desugar_strpat_in_expr(c, diags);
            desugar_strpat_in_expr(t, diags);
            desugar_strpat_in_expr(el, diags);
        }
        Let(binds, body, _) => {
            for b in binds {
                desugar_strpat_in_func(b, diags);
            }
            desugar_strpat_in_expr(body, diags);
        }
        Case(scrut, arms, _) => {
            desugar_strpat_in_expr(scrut, diags);
            for (p, body) in arms.iter_mut() {
                nested_strpat_error(p, true, diags);
                desugar_strpat_in_expr(body, diags);
            }
        }
        Tuple(es, _) => es.iter_mut().for_each(|x| desugar_strpat_in_expr(x, diags)),
        RecordCon(_, fs, _) => fs
            .iter_mut()
            .for_each(|(_, x)| desugar_strpat_in_expr(x, diags)),
        RecordUpd(base, fs, _) => {
            desugar_strpat_in_expr(base, diags);
            fs.iter_mut()
                .for_each(|(_, x)| desugar_strpat_in_expr(x, diags));
        }
        Lam(_, body, _) => desugar_strpat_in_expr(body, diags),
    }
    // After children, rebuild a string-pattern `case` as an `if`-chain.
    if let Case(_, arms, sp) = e {
        if !arms.iter().any(|(p, _)| matches!(p, ast::Pat::Str(..))) {
            return;
        }
        let sp = *sp;
        // Split into leading string arms and the trailing catch-all.
        let mut lits: Vec<(String, ast::Expr)> = Vec::new();
        let mut catch: Option<(String, ast::Expr)> = None;
        let mut malformed = false;
        let taken = std::mem::take(arms);
        for (p, body) in taken {
            if catch.is_some() {
                malformed = true; // an arm after the catch-all is unreachable
                break;
            }
            match p {
                ast::Pat::Str(s, _) => lits.push((s, body)),
                ast::Pat::Var(n, _) => catch = Some((n, body)),
                ast::Pat::Wild(_) => catch = Some(("_".to_string(), body)),
                _ => {
                    malformed = true;
                    break;
                }
            }
        }
        let Some((binder, default)) = catch else {
            malformed = true;
            // Fall back so no `Pat::Str` survives: use the last literal arm's body.
            let default = lits.pop().map(|(_, b)| b).unwrap_or(ast::Expr::Int(0, sp));
            report_strpat_error(diags, sp, malformed);
            rebuild_str_case(e, "_".to_string(), lits, default, sp);
            return;
        };
        if malformed {
            report_strpat_error(diags, sp, true);
        }
        rebuild_str_case(e, binder, lits, default, sp);
    }
}

/// A string-literal pattern INSIDE another pattern (`Just ("a" | "b")`): only a whole arm's
/// pattern is desugared to a comparison, so report it (it reached the native lowering as an
/// internal error) and leave a `_` in its place.
fn nested_strpat_error(p: &mut ast::Pat, top: bool, diags: &mut Diagnostics) {
    match p {
        ast::Pat::Str(_, sp) if !top => {
            diags.push(
                Diagnostic::error(
                    "AX0204",
                    "a string-literal pattern must be a whole `case` arm's pattern",
                )
                .label(sp.0, sp.1, "inside another pattern here")
                .with_help(
                    "bind the field to a variable and compare it in a nested `case` \
                     (`Just s -> case s of \"a\" -> …`)",
                ),
            );
            *p = ast::Pat::Wild(*sp);
        }
        ast::Pat::Con(_, ps, _) | ast::Pat::Tuple(ps, _) => {
            for q in ps {
                nested_strpat_error(q, false, diags);
            }
        }
        _ => {}
    }
}

fn report_strpat_error(diags: &mut Diagnostics, sp: ast::Span, _malformed: bool) {
    diags.push(
        Diagnostic::error(
            "AX0204",
            "a `case` with string-literal patterns must be `\"lit\" -> …` arms \
             followed by exactly one catch-all (`_` or a variable)",
        )
        .label(
            sp.0,
            sp.1,
            "string patterns are never exhaustive on their own",
        ),
    );
}

/// Replace `*e` (a `case`) with `case scrut of binder -> if binder == "l0" then e0 …
/// else default`. `binder` is the catch-all variable, so `default` needs no rewrite.
fn rebuild_str_case(
    e: &mut ast::Expr,
    binder: String,
    lits: Vec<(String, ast::Expr)>,
    default: ast::Expr,
    sp: ast::Span,
) {
    use ast::Expr::{App, BinOp, If, Int, Str, Var};
    let mut chain = default;
    for (lit, body) in lits.into_iter().rev() {
        // `strCmp binder lit == 0`: the direct String-compare primitive (Int result),
        // then builtin Int `==` — avoiding the span-keyed `==#str` method resolution
        // (all these synthetic comparisons would otherwise share the `case`'s span).
        let cmp = App(
            Box::new(App(
                Box::new(Var("strCmp".to_string(), sp)),
                Box::new(Var(binder.clone(), sp)),
                sp,
            )),
            Box::new(Str(lit, sp)),
            sp,
        );
        let cond = BinOp("==".to_string(), Box::new(cmp), Box::new(Int(0, sp)), sp);
        chain = If(Box::new(cond), Box::new(body), Box::new(chain), sp);
    }
    // Extract the original scrutinee and re-wrap as a single-var `case` (strict let).
    if let ast::Expr::Case(scrut, _, _) = e {
        let scrut = std::mem::replace(scrut.as_mut(), ast::Expr::Int(0, sp));
        *e = ast::Expr::Case(
            Box::new(scrut),
            vec![(ast::Pat::Var(binder, sp), chain)],
            sp,
        );
    }
}

fn desugar_user_operators(module: &mut ast::Module) {
    let funcs: crate::fxhash::HashSet<String> =
        module.funcs.iter().map(|f| f.name.clone()).collect();
    // inside the prelude, the built-in operators and Integral names keep their built-in meaning:
    // a program's own `xor` or `.&.` must not reach into `popCount` (the prelude is type-checked
    // even where it is unused, so that would break every program defining one)
    let prelude_funcs: crate::fxhash::HashSet<String> = funcs
        .iter()
        .filter(|n| {
            !core::is_bitwise_op(n)
                && !matches!(n.as_str(), "div" | "mod" | "xor" | "shiftL" | "shiftR")
        })
        .cloned()
        .collect();
    for f in &mut module.funcs {
        let in_prelude = f.span.0 / diag::CLONE_SPAN_STRIDE == diag::PRELUDE_SPAN_BAND;
        desugar_ops_in_func(f, if in_prelude { &prelude_funcs } else { &funcs });
    }
}

fn desugar_ops_in_func(f: &mut ast::Func, funcs: &crate::fxhash::HashSet<String>) {
    for c in &mut f.clauses {
        match &mut c.body {
            ast::Body::Plain(e) => desugar_ops_in_expr(e, funcs),
            ast::Body::Guarded(arms) => {
                for (g, r) in arms {
                    desugar_ops_in_expr(g, funcs);
                    desugar_ops_in_expr(r, funcs);
                }
            }
        }
        for w in &mut c.wher {
            desugar_ops_in_func(w, funcs);
        }
    }
}

fn desugar_ops_in_expr(e: &mut ast::Expr, funcs: &crate::fxhash::HashSet<String>) {
    use ast::Expr::{
        App, BinOp, Case, Con, Float, If, Int, Lam, Let, RecordCon, RecordUpd, Str, Tuple, Var,
    };
    match e {
        Int(..) | Float(..) | Str(..) | Var(..) | Con(..) => {}
        App(a, b, _) | BinOp(_, a, b, _) => {
            desugar_ops_in_expr(a, funcs);
            desugar_ops_in_expr(b, funcs);
        }
        If(c, t, el, _) => {
            desugar_ops_in_expr(c, funcs);
            desugar_ops_in_expr(t, funcs);
            desugar_ops_in_expr(el, funcs);
        }
        Let(binds, body, _) => {
            for b in binds {
                desugar_ops_in_func(b, funcs);
            }
            desugar_ops_in_expr(body, funcs);
        }
        Case(s, arms, _) => {
            desugar_ops_in_expr(s, funcs);
            for (_, body) in arms {
                desugar_ops_in_expr(body, funcs);
            }
        }
        Tuple(es, _) => es.iter_mut().for_each(|x| desugar_ops_in_expr(x, funcs)),
        RecordCon(_, fs, _) => {
            for (_, x) in fs {
                desugar_ops_in_expr(x, funcs);
            }
        }
        RecordUpd(base, fs, _) => {
            desugar_ops_in_expr(base, funcs);
            for (_, x) in fs {
                desugar_ops_in_expr(x, funcs);
            }
        }
        Lam(_, body, _) => desugar_ops_in_expr(body, funcs),
    }
    // …and the reverse for the built-in Integral methods: `div a b` / `mod a b` called as ordinary
    // functions are the infix `a `div` b` — the only form the backends know (as a function they
    // type-checked, then failed: "no instance of method 'mod'" in the interpreter, and natively
    // the caller dropped out of the native set). Not when the program defines its own `div`/`mod`.
    if let App(f, _, _) = e {
        if let App(g, _, _) = f.as_ref() {
            if let Var(name, _) = g.as_ref() {
                if matches!(name.as_str(), "div" | "mod" | "xor" | "shiftL" | "shiftR")
                    && !funcs.contains(name)
                {
                    if let App(f, r, sp) = std::mem::replace(e, Int(0, (0, 0))) {
                        if let App(g, l, _) = *f {
                            if let Var(name, _) = *g {
                                *e = BinOp(name, l, r, sp);
                            }
                        }
                    }
                }
            }
        }
    }
    // With children handled, turn a user-operator `BinOp` into `(op) l r`.
    if let BinOp(op, _, _, _) = e {
        // (the program's own `xor`/`shiftL`/… wins over the built-in bitwise one)
        if funcs.contains(op)
            && (!core::is_builtin_op(op) || core::is_bitwise_op(op))
            && !core::is_float_op(op)
        {
            if let BinOp(op, l, r, sp) = std::mem::replace(e, Int(0, (0, 0))) {
                *e = App(Box::new(App(Box::new(Var(op, sp)), l, sp)), r, sp);
            }
        }
    }
}

fn resolve_methods(module: &mut ast::Module, res: &Resolutions) {
    if res.is_empty() {
        return;
    }
    for f in &mut module.funcs {
        let fname = f.name.clone();
        rewrite_func(f, &fname, res);
    }
}

fn rewrite_func(f: &mut ast::Func, fname: &str, res: &Resolutions) {
    for c in &mut f.clauses {
        match &mut c.body {
            ast::Body::Plain(e) => rewrite_expr(e, fname, res),
            ast::Body::Guarded(arms) => {
                for (g, r) in arms {
                    rewrite_expr(g, fname, res);
                    rewrite_expr(r, fname, res);
                }
            }
        }
        // `where` functions are inferred with the PARENT's name as `cur_fn`
        // (they are part of its body), so they are rewritten with `fname`.
        for w in &mut c.wher {
            rewrite_func_body(w, fname, res);
        }
    }
}

/// Like `rewrite_func`, but keeps the key name (`fname`) — for `where`, whose
/// `cur_fn` in inference is the parent function's.
fn rewrite_func_body(f: &mut ast::Func, fname: &str, res: &Resolutions) {
    for c in &mut f.clauses {
        match &mut c.body {
            ast::Body::Plain(e) => rewrite_expr(e, fname, res),
            ast::Body::Guarded(arms) => {
                for (g, r) in arms {
                    rewrite_expr(g, fname, res);
                    rewrite_expr(r, fname, res);
                }
            }
        }
        for w in &mut c.wher {
            rewrite_func_body(w, fname, res);
        }
    }
}

fn rewrite_expr(e: &mut ast::Expr, fname: &str, res: &Resolutions) {
    use ast::Expr::{
        App, BinOp, Case, Con, Float, If, Int, Lam, Let, RecordCon, RecordUpd, Str, Tuple, Var,
    };
    if let Var(name, span) = e {
        if let Some(impl_name) = res.get(&(fname.to_string(), *span)) {
            *name = impl_name.clone();
        }
        return;
    }
    // built-in `Num` operator resolved to `Float` → rewrite `+` to `+.` (etc.),
    // which the backends already lower. Int uses have no resolution (stay `+`).
    if let BinOp(op, _, _, span) = e {
        if let Some(name) = res.get(&(fname.to_string(), *span)) {
            *op = name.clone();
        }
    }
    match e {
        Int(_, _) | Float(_, _) | Str(_, _) | Con(_, _) => {}
        App(a, b, _) | BinOp(_, a, b, _) => {
            rewrite_expr(a, fname, res);
            rewrite_expr(b, fname, res);
        }
        If(c, t, el, _) => {
            rewrite_expr(c, fname, res);
            rewrite_expr(t, fname, res);
            rewrite_expr(el, fname, res);
        }
        Let(binds, body, _) => {
            for b in binds {
                rewrite_func_body(b, fname, res);
            }
            rewrite_expr(body, fname, res);
        }
        Case(scrut, arms, _) => {
            rewrite_expr(scrut, fname, res);
            for (_, body) in arms {
                rewrite_expr(body, fname, res);
            }
        }
        Tuple(es, _) => es.iter_mut().for_each(|x| rewrite_expr(x, fname, res)),
        RecordCon(_, fs, _) => {
            for (_, x) in fs {
                rewrite_expr(x, fname, res);
            }
        }
        RecordUpd(base, fs, _) => {
            rewrite_expr(base, fname, res);
            for (_, x) in fs {
                rewrite_expr(x, fname, res);
            }
        }
        Lam(_, body, _) => rewrite_expr(body, fname, res),
        Var(_, _) => unreachable!(),
    }
}

/// Built-in L0 prelude: the `List` type and the basic list functions. It is
/// prepended to every module (only the names the user doesn't redefine), so that
/// `[1..100]`/`:`/`.` (which desugar to `range`/`Cons`/`compose`) and `map`
/// they work without import. `mapM_` is a prelude function too.
const PRELUDE: &str = "\
data List a = Nil | Cons a (List a) deriving (Eq, Ord)

-- networking FFI: TCP socket operations (axion_rt.c)
foreign ax_net_connect :: String -> Int -> Int
foreign ax_net_listen :: Int -> Int
foreign ax_net_accept :: Int -> Int
foreign ax_net_send :: Int -> String -> Int
foreign ax_net_recv :: Int -> String
foreign ax_net_close :: Int -> Int

-- dense Buffer FFI: List ↔ Buffer conversion (Buffer ops via imperative blocks)
foreign pure axion_list_to_buf :: List Int -> Int
foreign pure axion_buf_to_list :: Int -> List Int

compose :: (b -> c) -> (a -> b) -> a -> c
compose f g x = f (g x)
-- Data.Bits. Only operators a program cannot redefine (`-` `.&.`): a program's own `xor`
-- replaces the built-in one, and the prelude is type-checked even where it is unused.
complement :: Int -> Int
complement x = (-1) - x
popCount :: Int -> Int
popCount x = if x == 0 then 0 else 1 + popCount (x .&. (x - 1))
range :: Int -> Int -> List Int
range lo hi = if lo > hi then Nil else Cons lo (range (lo + 1) hi)
-- every cell gets its own copy of a heap element (`replicateElemCopy` hands back a copy of
-- what it borrows): sharing one would free it once per cell
replicate :: Int -> a -> List a
replicate n x = if n < 1 then Nil else Cons (replicateElemCopy x) (replicate (n - 1) x)
replicateElemCopy :: a -> a
replicateElemCopy x = x
map :: (a -> b) -> List a -> List b
map f xs = case xs of
  Nil -> Nil
  Cons y ys -> Cons (f y) (map f ys)
length :: List a -> Int
length xs = case xs of
  Nil -> 0
  Cons y ys -> 1 + length ys
append :: List a -> List a -> List a
append xs ys = case xs of
  Nil -> ys
  Cons z zs -> Cons z (append zs ys)
-- onto an accumulator: linear (appending each element to the reversed tail copied the tail
-- at every step)
reverse :: List a -> List a
reverse xs = reverseOnto xs Nil
reverseOnto :: List a -> List a -> List a
reverseOnto xs acc = case xs of
  Nil -> acc
  Cons y ys -> reverseOnto ys (Cons y acc)
filter :: (a -> Bool) -> List a -> List a
filter p xs = case xs of
  Nil -> Nil
  Cons y ys -> if p y then Cons y (filter p ys) else filter p ys
foldr :: (a -> b -> b) -> b -> List a -> b
foldr f z xs = case xs of
  Nil -> z
  Cons y ys -> f y (foldr f z ys)
foldl :: (b -> a -> b) -> b -> List a -> b
foldl f z xs = case xs of
  Nil -> z
  Cons y ys -> foldl f (f z y) ys
take :: Int -> List a %1 -> List a
take n xs = case xs of
  Nil -> Nil
  Cons y ys -> if n < 1 then Nil else Cons y (take (n - 1) ys)
drop :: Int -> List a %1 -> List a
drop n xs = case xs of
  Nil -> Nil
  Cons y ys -> if n < 1 then Cons y ys else drop (n - 1) ys
null :: List a -> Bool
null xs = case xs of
  Nil -> True
  Cons y ys -> False
-- Safe list deconstruction. The linear way to peel a list: `uncons` yields the
-- head AND the rest, so nothing is aliased or double-freed; `head`/`tail`/`last`
-- drop the part they don't return. The list arg is consumed (inferred `%1`).
-- (Scalar element types across all backends; a heap element type — a list OF
-- lists/strings — hits the poly-payload native limitation, like other generic
-- element-returning functions. The dropped remainder leaks conservatively, like
-- `drop`.)
uncons :: List a -> Maybe (a, List a)
uncons xs = case xs of
  Nil -> Nothing
  Cons y ys -> Just (y, ys)
head :: List a %1 -> Maybe a
head xs = case xs of
  Nil -> Nothing
  Cons y ys -> Just y
tail :: List a -> Maybe (List a)
tail xs = case xs of
  Nil -> Nothing
  Cons y ys -> Just ys
last :: List a %1 -> Maybe a
last xs = case xs of
  Nil -> Nothing
  Cons y ys -> case ys of
    Nil -> Just y
    Cons z zs -> last (Cons z zs)
sum :: List Int -> Int
sum xs = case xs of
  Nil -> 0
  Cons y ys -> y + sum ys
elem :: Int -> List Int -> Bool
elem x xs = case xs of
  Nil -> False
  Cons y ys -> if x == y then True else elem x ys
concat :: List (List a) -> List a
concat xs = case xs of
  Nil -> Nil
  Cons y ys -> append y (concat ys)
zipWith :: (a -> b -> c) -> List a -> List b -> List c
zipWith f xs ys = case xs of
  Nil -> Nil
  Cons a as_ -> case ys of
    Nil -> Nil
    Cons b bs -> Cons (f a b) (zipWith f as_ bs)
zip :: List a -> List b -> List (a, b)
zip xs ys = zipWith (\\a b -> (a, b)) xs ys
-- joining strings: `strJoin sep xs` (built in) copies each piece once, so these are linear in the
-- result; a chain of `++` copies the growing result at every step (quadratic).
strConcat :: List String -> String
strConcat xs = strJoin \"\" xs
unlines :: List String -> String
unlines xs = if null xs then \"\" else strJoin \"\\n\" xs ++ \"\\n\"
unwords :: List String -> String
unwords xs = strJoin \" \" xs
-- char-level string processing (§text), on the byte primitives strLen/charAt/
-- substr. `isSpace`/char codes are bytes (ASCII): 32 space, 9 tab, 10 \\n, 13 \\r.
isSpace :: Int -> Bool
isSpace c = if c == 32 then True else if c == 9 then True else if c == 10 then True else c == 13
-- index of the first `c` at/after `i` (or `n` if none).
findChar :: Int -> String -> Int -> Int -> Int
findChar c s i n = if i < n then (if charAt i s == c then i else findChar c s (i + 1) n) else n
-- splitOn: break on every occurrence of char `c` (empty fields kept), the
-- inverse of `intercalate`. `splitOn 44 \"a,,b\"` = [\"a\", \"\", \"b\"].
splitOn :: Int -> String -> List String
splitOn c s = splitFrom c s 0 (strLen s)
splitFrom :: Int -> String -> Int -> Int -> List String
splitFrom c s i n = consSplit c s i n (findChar c s i n)
consSplit :: Int -> String -> Int -> Int -> Int -> List String
consSplit c s i n j = Cons (substr i (j - i) s) (if j < n then splitFrom c s (j + 1) n else Nil)
-- lines: split on \\n; a trailing newline does NOT yield a trailing empty
-- (`lines \"a\\nb\\n\"` = [\"a\", \"b\"]), and `lines \"\"` = [].
lines :: String -> List String
lines s = linesFrom s 0 (strLen s)
linesFrom :: String -> Int -> Int -> List String
linesFrom s i n = if i < n then consLine s i n (findChar 10 s i n) else Nil
consLine :: String -> Int -> Int -> Int -> List String
consLine s i n j = Cons (substr i (j - i) s) (linesFrom s (j + 1) n)
-- words: split on runs of whitespace, dropping empty fields
-- (`words \"  a  b \"` = [\"a\", \"b\"], `words \"\"` = []).
words :: String -> List String
words s = wordsFrom s 0 (strLen s)
wordsFrom :: String -> Int -> Int -> List String
wordsFrom s i n = if i < n then wordsStep s i n else Nil
wordsStep :: String -> Int -> Int -> List String
wordsStep s i n = if isSpace (charAt i s) then wordsFrom s (i + 1) n else consWord s i n (wordEnd s i n)
consWord :: String -> Int -> Int -> Int -> List String
consWord s i n j = Cons (substr i (j - i) s) (wordsFrom s j n)
wordEnd :: String -> Int -> Int -> Int
wordEnd s i n = if i < n then (if isSpace (charAt i s) then i else wordEnd s (i + 1) n) else i
-- Boolean operators. Axion is strict, so unlike Haskell these evaluate BOTH operands
-- (no short-circuit); use nested `if` when the right side must not run.
(&&) :: Bool -> Bool -> Bool
(&&) x y = if x then y else False
(||) :: Bool -> Bool -> Bool
(||) x y = if x then True else y
-- `isDigit` on a byte code (ASCII '0'..'9' = 48..57).
isDigit :: Int -> Bool
isDigit c = c >= 48 && c <= 57
-- Str helpers (§text) on the byte primitives. `chomp` drops one trailing '\\n' (10);
-- `trim` strips leading/trailing whitespace; prefix/suffix tests; path dir/base split
-- on '/' (47). All total (empty and no-separator cases handled).
chomp :: String -> String
chomp s = if strLen s == 0 then s else (if charAt (strLen s - 1) s == 10 then substr 0 (strLen s - 1) s else s)
trimStart :: String -> Int -> Int
trimStart s i = if i < strLen s then (if isSpace (charAt i s) then trimStart s (i + 1) else i) else i
trimEnd :: String -> Int -> Int
trimEnd s j = if j > 0 then (if isSpace (charAt (j - 1) s) then trimEnd s (j - 1) else j) else j
trim :: String -> String
trim s = substr (trimStart s 0) (trimEnd s (strLen s) - trimStart s 0) s
hasPrefix :: String -> String -> Bool
hasPrefix p s = if strLen p > strLen s then False else substr 0 (strLen p) s == p
hasSuffix :: String -> String -> Bool
hasSuffix q s = if strLen q > strLen s then False else substr (strLen s - strLen q) (strLen q) s == q
-- `strIndex c s`: the first index of the character `c` in `s`, or -1; `strFind n s`: the first
-- index of the substring `n` in `s` (0 for an empty one), or -1
strIndex :: Int -> String -> Int
strIndex c s = strIndexFrom c s 0
strIndexFrom :: Int -> String -> Int -> Int
strIndexFrom c s i = if i >= strLen s then -1 else (if charAt i s == c then i else strIndexFrom c s (i + 1))
strFind :: String -> String -> Int
strFind n s = strFindFrom n s 0
strFindFrom :: String -> String -> Int -> Int
strFindFrom n s i = if i + strLen n > strLen s then -1 else (if substr i (strLen n) s == n then i else strFindFrom n s (i + 1))
lastIndex :: Int -> String -> Int -> Int -> Int
lastIndex c s i best = if i >= strLen s then best else (if charAt i s == c then lastIndex c s (i + 1) i else lastIndex c s (i + 1) best)
-- ASCII case folding (byte-oriented, like `chr`/`charAt`): toLower/toUpper map A-Z <-> a-z.
lowerChar :: Int -> Int
lowerChar c = if c >= 'A' then (if c <= 'Z' then c + 32 else c) else c
upperChar :: Int -> Int
upperChar c = if c >= 'a' then (if c <= 'z' then c - 32 else c) else c
-- (one piece per byte, joined once: appending each byte to the rest copied it every time)
toLower :: String -> String
toLower s = strConcat (toLowerGo s 0 (strLen s))
toLowerGo :: String -> Int -> Int -> List String
toLowerGo s i n = if i >= n then Nil else Cons (chr (lowerChar (charAt i s))) (toLowerGo s (i + 1) n)
toUpper :: String -> String
toUpper s = strConcat (toUpperGo s 0 (strLen s))
toUpperGo :: String -> Int -> Int -> List String
toUpperGo s i n = if i >= n then Nil else Cons (chr (upperChar (charAt i s))) (toUpperGo s (i + 1) n)
dirName :: String -> String
dirName s = dirBefore s (lastIndex 47 s 0 (0 - 1))
dirBefore :: String -> Int -> String
dirBefore s k = if k < 0 then \".\" else substr 0 k s
baseName :: String -> String
baseName s = baseAfter s (lastIndex 47 s 0 (0 - 1))
baseAfter :: String -> Int -> String
-- no `/`: the basename IS the whole string — return a FRESH COPY (not the borrowed `s` itself),
-- so `baseName` always yields an OWNED String. Returning `s` bare aliased a borrowed arg, and a
-- caller that drops the result while the arg's owner frees it double-freed (the `bnGo`/`editTmp`
-- class the drop-verifier now catches via `ret_alias` on a borrowed interior).
baseAfter s k = if k < 0 then strAppend s \"\" else substr (k + 1) (strLen s - k - 1) s
-- Print an error to stderr and exit non-zero (§CLI). Polymorphic result (it never
-- returns) so it fits any position, e.g. an error arm of an `IO ()` command.
die :: String -> a
die msg = do
  ePutStrLn msg
  exitWith 1
-- Parse a non-empty run of ASCII digits; `Nothing` on empty, a non-digit byte, or a number past
-- the largest `Int` (it would wrap).
readInt :: String -> Maybe Int
readInt s = if strLen s == 0 then Nothing else readIntGo s 0 0
readIntGo :: String -> Int -> Int -> Maybe Int
readIntGo s i acc = if i >= strLen s then Just acc else (if isDigit (charAt i s) then (if acc > div (9223372036854775807 - (charAt i s - 48)) 10 then Nothing else readIntGo s (i + 1) (acc * 10 + (charAt i s - 48))) else Nothing)
class Eq a where
  eq :: a -> a -> Bool
class Ord a where
  le :: a -> a -> Bool
-- Arithmetic as ordinary classes. The primitive instances (Int/Float/Integer) are NOT
-- declared here: a primitive operand is resolved to the backend op directly (`+`/`+.`/`+#I`,
-- `div`/`/.`/`div#I`) by the fast rewrite in infer.rs — no dict, no overhead — exactly as
-- String's Ord comparisons are built in. A USER type dispatches through the instance it
-- declares (`instance Num Complex where …` → `+$Complex`). No literal overloading (no
-- `fromInteger`): user numeric values are built with their constructors.
class Num a where
  (+) :: a -> a -> a
  (-) :: a -> a -> a
  (*) :: a -> a -> a
  fromInteger :: Int -> a
class Division a where
  (/) :: a -> a -> a
class Integral a where
  div :: a -> a -> a
  mod :: a -> a -> a
class Show a where
  show :: a -> String
  showArg :: a -> String
instance Show Int where
  show x = showInt x
  showArg x = showInt x
instance Show Float where
  show x = showFloat x
  showArg x = showFloat x
instance Show Integer where
  show x = showInteger x
  showArg x = showInteger x
instance Show Bool where
  show x = if x then \"true\" else \"false\"
  showArg x = if x then \"true\" else \"false\"
-- Show for String: wrap in double quotes (so `show [\"a\", \"b\"]` = `[\"a\", \"b\"]`).
-- No escaping of inner quotes/newlines (ASCII, best-effort — matches the rest of §text).
instance Show String where
  show s = strAppend \"\\\"\" (strAppend s \"\\\"\")
  showArg s = strAppend \"\\\"\" (strAppend s \"\\\"\")
instance Eq Int where
  eq x y = x == y
instance Ord Int where
  le x y = if x < y then True else x == y
instance Eq Float where
  eq x y = x == y
instance Ord Float where
  le x y = if x < y then True else x == y
instance Eq Bool where
  eq x y = if x then y else if y then False else True
instance Ord Bool where
  le x y = if x then y else True
-- String Eq/Ord: `==`/`<` are wired over String (byte-lexicographic, via the
-- native `axion_str_cmp`), so these mirror the Int/Float instances exactly and
-- lookup/elem/sortBy/nub/find all work over String (§text).
instance Eq String where
  eq x y = x == y
instance Ord String where
  le x y = if x < y then True else x == y
-- Integer Eq/Ord: `==`/`<` are wired over Integer (the arbitrary-precision runtime), so
-- elemBy/nub/sort/maxOr/lookup work over Integer like over Int.
instance Eq Integer where
  eq x y = x == y
instance Ord Integer where
  le x y = if x < y then True else x == y
-- `copy x`: a value equal to `x` that shares nothing with it, `x` only read (a record
-- picked out of a list it stays in: `findMon`). `deriving (Copy)` writes the instance of a data
-- type, field by field; a type with a field that cannot be copied (a function) has none.
class Copy a where
  copy :: a -> a
instance Copy Int where
  copy x = x
instance Copy Float where
  copy x = x
instance Copy Bool where
  copy x = x
instance Copy String where
  copy s = strAppend s \"\"
instance Copy a => Copy (List a) where
  copy xs = copyList xs
copyList :: Copy a => List a -> List a
copyList xs = case xs of
  Nil -> Nil
  Cons y ys -> Cons (copy y) (copyList ys)
instance Copy a => Copy (Maybe a) where
  copy m = case m of
    Nothing -> Nothing
    Just v -> Just (copy v)
-- `<=` and `>=` (precedence 4, like `<`/`>`) in terms of the `Ord` method `le` (≤),
-- so they are polymorphic over every `Ord` instance and any `deriving Ord` type.
(<=) :: Ord a => a -> a -> Bool
(<=) x y = le x y
(>=) :: Ord a => a -> a -> Bool
(>=) x y = le y x
-- `/=` (not equal, precedence 4) in terms of the `Eq` method, for every `Eq` instance.
(/=) :: Eq a => a -> a -> Bool
(/=) x y = if eq x y then False else True
-- Show for lists: `[1, 2, 3]` (bracketed, comma-separated). Elements use
-- `show` (not showArg) so nested constructors aren't parenthesised inside the
-- brackets, matching Haskell's `show [Just 1, Nothing]` = `[Just 1, Nothing]`.
-- showArg is the same as show — brackets are self-delimiting, no outer parens.
-- The elements are shown into a list and joined once (appending each to the rest copied it).
instance Show a => Show (List a) where
  show xs = strAppend \"[\" (strAppend (strJoin \", \" (showListItems xs)) \"]\")
  showArg xs = strAppend \"[\" (strAppend (strJoin \", \" (showListItems xs)) \"]\")
showListItems :: Show a => List a -> List String
showListItems xs = case xs of
  Nil -> Nil
  Cons y ys -> Cons (show y) (showListItems ys)
maxOr :: Ord a => a -> List a -> a
maxOr d xs = case xs of
  Nil -> d
  Cons y ys -> if le d y then maxOr y ys else maxOr d ys
minOr :: Ord a => a -> List a -> a
minOr d xs = case xs of
  Nil -> d
  Cons y ys -> if le y d then minOr y ys else minOr d ys
-- `nub`: keep the first of each value. `nubDrop y xs` removes every copy of `y` from `xs`
-- (freeing each one) and hands `y` back, so it is moved, never shared: native over heap
-- elements too (the old `filter` over a lambda capturing `y` was refused there, AX0912).
nub :: Eq a => List a %1 -> List a
nub xs = case xs of
  Nil -> Nil
  Cons y ys -> case nubDrop y ys of
    (y2, rest) -> Cons y2 (nub rest)
nubDrop :: Eq a => a -> List a %1 -> (a, List a)
nubDrop y xs = case xs of
  Nil -> (y, Nil)
  Cons z zs -> if eq y z then nubDrop y zs else case nubDrop y zs of
    (y2, r) -> (y2, Cons z r)
mapM_ :: (a -> IO ()) -> List a -> IO ()
mapM_ f xs = case xs of
  Nil -> putStr \"\"
  Cons y ys -> case f y of
    _ -> mapM_ f ys
-- stream-fusion variant (§0): `rangeFused` takes the consumer's
-- step-function `c` (:: Int -> b -> b) and nil `n` (:: b) and applies
-- them directly — no intermediate Cons cells.  The --fuse pass rewrites
-- `consume (range lo hi)` → `rangeFused lo hi step base`.
rangeFused :: Int -> Int -> (Int -> b -> b) -> b -> b
rangeFused lo hi c n = if lo > hi then n else rangeFused (lo + 1) hi c (c lo n)
-- specialized variant for `sum` (foldr (+) 0): no closure, direct arithmetic.
-- Eliminates the indirect-call overhead from the generic rangeFused.
-- `sum (range lo hi)` → `rangeFusedSum lo hi 0`.
rangeFusedSum :: Int -> Int -> Int -> Int
rangeFusedSum lo hi acc = if lo > hi then acc
    else rangeFusedSum (lo + 1) hi (acc + lo)

-- standard library v1 -----------------------------------------------------

data Maybe a = Nothing | Just a deriving (Show, Eq, Ord)

data Either a b = Left a | Right b deriving (Show)

data Ordering = LT | EQ | GT deriving (Show, Eq, Ord)

-- Trit: the balanced-ternary three-state enum (spec §10.A). An ordinary N=3
-- sum type (the ternary analogue of `Ordering`): TMinus = -1, TZero = 0,
-- TPlus = +1.  A value-selecting `case` over it lowers branchless like any
-- small enum; `observe` (§9) returns it (Closed/Pending/Live → TMinus/TZero/TPlus).
data Trit = TMinus | TZero | TPlus deriving (Show)

not :: Bool -> Bool
not b = if b then False else True

-- Maybe --------------------------------------------------------------------

maybe :: b -> (a -> b) -> Maybe a -> b
maybe d f m = case m of
  Nothing -> d
  Just x -> f x

fromMaybe :: a -> Maybe a -> a
fromMaybe d m = maybe d (\\x -> x) m

isJust :: Maybe a -> Bool
isJust m = case m of
  Nothing -> False
  Just _ -> True

isNothing :: Maybe a -> Bool
isNothing m = case m of
  Nothing -> True
  Just _ -> False

catMaybes :: List (Maybe a) -> List a
catMaybes xs = case xs of
  Nil -> Nil
  Cons y ys -> case y of
      Nothing -> catMaybes ys
      Just z -> Cons z (catMaybes ys)

-- Either -------------------------------------------------------------------

either :: (a -> c) -> (b -> c) -> Either a b -> c
either f g e = case e of
  Left x -> f x
  Right y -> g y

isLeft :: Either a b -> Bool
isLeft e = case e of
  Left _ -> True
  Right _ -> False

isRight :: Either a b -> Bool
isRight e = case e of
  Left _ -> False
  Right _ -> True

-- The payload path returns a field of the borrowed Either while the other returns the owned
-- default, so the compiler copies the field there (every path returns an owned value), and a
-- heap default is freed on the payload path. No lambda in the body, so a heap instantiation is
-- specialized (`fromLeft$String`).
fromLeft :: a -> Either a b -> a
fromLeft d e = case e of
  Left x -> x
  Right _ -> d

fromRight :: b -> Either a b -> b
fromRight d e = case e of
  Left _ -> d
  Right y -> y

lefts :: List (Either a b) -> List a
lefts xs = case xs of
  Nil -> Nil
  Cons e es -> case e of
      Left x -> Cons x (lefts es)
      Right _ -> lefts es

rights :: List (Either a b) -> List b
rights xs = case xs of
  Nil -> Nil
  Cons e es -> case e of
      Left _ -> rights es
      Right y -> Cons y (rights es)

consEither :: Either a b -> (List a, List b) -> (List a, List b)
consEither e p = case p of
  (ls, rs) -> case e of
      Left x -> (Cons x ls, rs)
      Right y -> (ls, Cons y rs)

partitionEithers :: List (Either a b) -> (List a, List b)
partitionEithers xs = case xs of
  Nil -> (Nil, Nil)
  Cons e es -> consEither e (partitionEithers es)

mapLeft :: (a -> c) -> Either a b -> Either c b
mapLeft f e = case e of
  Left x -> Left (f x)
  Right y -> Right y

mapRight :: (b -> c) -> Either a b -> Either a c
mapRight f e = case e of
  Left x -> Left x
  Right y -> Right (f y)

-- Ordering + tuple ---------------------------------------------------------

compare :: Ord a => a -> a -> Ordering
compare x y = if le x y then (if le y x then EQ else LT) else GT
-- the larger / smaller of two values (the second one when they are equal / the first one)
max :: Ord a => a -> a -> a
max x y = if le x y then y else x
min :: Ord a => a -> a -> a
min x y = if le x y then x else y

swap :: (a, b) -> (b, a)
swap p = case p of
  (a, b) -> (b, a)

-- List extensions ----------------------------------------------------------

elemBy :: Eq a => a -> List a -> Bool
elemBy x xs = case xs of
  Nil -> False
  Cons y ys -> if eq x y then True else elemBy x ys

any :: (a -> Bool) -> List a -> Bool
any p xs = case xs of
  Nil -> False
  Cons y ys -> if p y then True else any p ys

all :: (a -> Bool) -> List a -> Bool
all p xs = case xs of
  Nil -> True
  Cons y ys -> if p y then all p ys else False

find :: (a -> Bool) -> List a -> Maybe a
find p xs = case xs of
  Nil -> Nothing
  Cons y ys -> if p y then Just y else find p ys

isPrefixOf :: Eq a => List a -> List a -> Bool
isPrefixOf xs ys = case xs of
  Nil -> True
  Cons x xt -> case ys of
      Nil -> False
      Cons y yt -> if eq x y then isPrefixOf xt yt else False

isSuffixOf :: Eq a => List a -> List a -> Bool
isSuffixOf xs ys = isPrefixOf (reverse xs) (reverse ys)

partition :: (a -> Bool) -> List a -> (List a, List a)
partition p xs = case xs of
  Nil -> (Nil, Nil)
  Cons y ys -> case partition p ys of
    (l, r) -> if p y then (Cons y l, r) else (l, Cons y r)

-- merge sort: n log n on every input (a quicksort pivoting on the head was quadratic on a sorted
-- list) and stable: equal elements keep their order
sort :: Ord a => List a %1 -> List a
sort xs = case sortTake (sortLength xs 0) xs of
  (s, _) -> s

-- its own counter: a user's `length` replaces the prelude one, so sort must not call it
sortLength :: List a -> Int -> Int
sortLength xs n = case xs of
  Nil -> n
  Cons y ys -> sortLength ys (n + 1)

-- the first n elements, sorted, and the rest of the list: a split by count that copies nothing
sortTake :: Ord a => Int -> List a %1 -> (List a, List a)
sortTake n xs = if n < 2 then sortLeaf n xs else case sortTake (div n 2) xs of
  (a, r) -> case sortTake (n - div n 2) r of
    (b, r2) -> (sortMerge a b, r2)

sortLeaf :: Int -> List a %1 -> (List a, List a)
sortLeaf n xs = if n < 1 then (Nil, xs) else case xs of
  Nil -> (Nil, Nil)
  Cons x xt -> (Cons x Nil, xt)

sortMerge :: Ord a => List a %1 -> List a %1 -> List a
sortMerge xs ys = case xs of
  Nil -> ys
  Cons x xt -> sortMergeL x xt ys

-- the merge holds one list's head unpacked, so a step never rebuilds the cell it took apart:
-- one cell per output element. Ties take the left element first (stable).
sortMergeL :: Ord a => a -> List a %1 -> List a %1 -> List a
sortMergeL x xt ys = case ys of
  Nil -> Cons x xt
  Cons y yt -> if le x y then Cons x (sortMergeR y yt xt) else Cons y (sortMergeL x xt yt)

sortMergeR :: Ord a => a -> List a %1 -> List a %1 -> List a
sortMergeR y yt xs = case xs of
  Nil -> Cons y yt
  Cons x xt -> if le x y then Cons x (sortMergeR y yt xt) else Cons y (sortMergeL x xt yt)

intersperse :: a -> List a -> List a
intersperse sep xs = case xs of
  Nil -> Nil
  Cons y ys -> Cons y (if null ys then ys else Cons sep (intersperse sep ys))

intercalate :: List a -> List (List a) -> List a
intercalate sep xss = concat (intersperse sep xss)

-- renamed `copy~` when the prelude is loaded (see `copyreuse`): a copy of a reused argument
preludeCopyReused :: a -> a
preludeCopyReused x = x

takeWhile :: (a -> Bool) -> List a -> List a
takeWhile p xs = case xs of
  Nil -> Nil
  Cons y ys -> if p y then Cons y (takeWhile p ys) else Nil

dropWhile :: (a -> Bool) -> List a -> List a
dropWhile p xs = case xs of
  Nil -> Nil
  Cons y ys -> if p y then dropWhile p ys else Cons y ys

consFst :: a -> (List a, List a) -> (List a, List a)
consFst y ab = case ab of
  (a, b) -> (Cons y a, b)

span :: (a -> Bool) -> List a -> (List a, List a)
span p xs = case xs of
  Nil -> (Nil, Nil)
  Cons y ys -> if p y then consFst y (span p ys) else (Nil, Cons y ys)

splitAt :: Int -> List a -> (List a, List a)
splitAt n xs = case xs of
  Nil -> (Nil, Nil)
  Cons y ys -> if n < 1 then (Nil, Cons y ys) else consFst y (splitAt (n - 1) ys)

concatMap :: (a -> List b) -> List a -> List b
concatMap f xs = concat (map f xs)

product :: List Int -> Int
product xs = case xs of
  Nil -> 1
  Cons y ys -> y * product ys

and :: List Bool -> Bool
and xs = case xs of
  Nil -> True
  Cons y ys -> if y then and ys else False

or :: List Bool -> Bool
or xs = case xs of
  Nil -> False
  Cons y ys -> if y then True else or ys

lookup :: Eq k => k -> List (k, v) -> Maybe v
lookup k xs = case xs of
  Nil -> Nothing
  Cons p ps -> case p of
    (a, b) -> if eq a k then Just b else lookup k ps

incMaybe :: Maybe Int -> Maybe Int
incMaybe m = case m of
  Nothing -> Nothing
  Just i -> Just (i + 1)

findIndex :: (a -> Bool) -> List a -> Maybe Int
findIndex p xs = case xs of
  Nil -> Nothing
  Cons y ys -> if p y then Just 0 else incMaybe (findIndex p ys)

elemIndex :: Eq a => a -> List a -> Maybe Int
elemIndex x xs = findIndex (\\y -> eq x y) xs

-- function combinators ------------------------------------------------------

id :: a -> a
id x = x

const :: a -> b -> a
const x y = x

flip :: (a -> b -> c) -> b -> a -> c
flip f x y = f y x

fst :: (a, b) -> a
fst p = case p of
  (a, b) -> a

snd :: (a, b) -> b
snd p = case p of
  (a, b) -> b

curry :: ((a, b) -> c) -> a -> b -> c
curry f x y = f (x, y)

uncurry :: (a -> b -> c) -> (a, b) -> c
uncurry f p = case p of
  (a, b) -> f a b

-- Maybe extensions ----------------------------------------------------------

mapMaybe :: (a -> Maybe b) -> List a -> List b
mapMaybe f xs = case xs of
  Nil -> Nil
  Cons y ys -> case f y of
    Nothing -> mapMaybe f ys
    Just z -> Cons z (mapMaybe f ys)

maybeToList :: Maybe a -> List a
maybeToList m = case m of
  Nothing -> Nil
  Just x -> Cons x Nil

listToMaybe :: List a -> Maybe a
listToMaybe xs = case xs of
  Nil -> Nothing
  Cons y ys -> Just y

-- List extensions (batch 2) -------------------------------------------------

scanl :: (b -> a -> b) -> b -> List a -> List b
scanl f z xs = Cons z (scanlGo f z xs)
scanlGo :: (b -> a -> b) -> b -> List a -> List b
scanlGo f z xs = case xs of
  Nil -> Nil
  Cons y ys -> scanl f (f z y) ys

zipWith3 :: (a -> b -> c -> d) -> List a -> List b -> List c -> List d
zipWith3 f xs ys zs = case xs of
  Nil -> Nil
  Cons a as_ -> case ys of
    Nil -> Nil
    Cons b bs -> case zs of
      Nil -> Nil
      Cons c cs -> Cons (f a b c) (zipWith3 f as_ bs cs)

findIndicesFrom :: (a -> Bool) -> Int -> List a -> List Int
findIndicesFrom p i xs = case xs of
  Nil -> Nil
  Cons y ys -> if p y then Cons i (findIndicesFrom p (i + 1) ys) else findIndicesFrom p (i + 1) ys

findIndices :: (a -> Bool) -> List a -> List Int
findIndices p xs = findIndicesFrom p 0 xs

elemIndices :: Eq a => a -> List a -> List Int
elemIndices x xs = findIndicesFrom (\\y -> eq x y) 0 xs

-- comparison combinators ----------------------------------------------------

comparing :: Ord b => (a -> b) -> a -> a -> Bool
comparing f x y = le (f x) (f y)

on :: (b -> b -> c) -> (a -> b) -> a -> a -> c
on g f x y = g (f x) (f y)

-- `sortBy`: merge sort with a user `<=` predicate, as `sort`: n log n, stable
sortBy :: (a -> a -> Bool) -> List a %1 -> List a
sortBy leq xs = case sortByTake leq (sortLength xs 0) xs of
  (s, _) -> s

sortByTake :: (a -> a -> Bool) -> Int -> List a %1 -> (List a, List a)
sortByTake leq n xs = if n < 2 then sortLeaf n xs else case sortByTake leq (div n 2) xs of
  (a, r) -> case sortByTake leq (n - div n 2) r of
    (b, r2) -> (sortByMerge leq a b, r2)

sortByMerge :: (a -> a -> Bool) -> List a %1 -> List a %1 -> List a
sortByMerge leq xs ys = case xs of
  Nil -> ys
  Cons x xt -> sortByMergeL leq x xt ys

sortByMergeL :: (a -> a -> Bool) -> a -> List a %1 -> List a %1 -> List a
sortByMergeL leq x xt ys = case ys of
  Nil -> Cons x xt
  Cons y yt -> if leq x y then Cons x (sortByMergeR leq y yt xt) else Cons y (sortByMergeL leq x xt yt)

sortByMergeR :: (a -> a -> Bool) -> a -> List a %1 -> List a %1 -> List a
sortByMergeR leq y yt xs = case xs of
  Nil -> Cons y yt
  Cons x xt -> if leq x y then Cons x (sortByMergeR leq y yt xt) else Cons y (sortByMergeL leq x xt yt)

-- `sortArray`: sorts an `Array` in place, ascending. An introsort, like C++ `std::sort`:
-- quicksort around a median of three, insertion sort below 17 elements, and heapsort once
-- the recursion gets 2·log2 n deep, so the worst case stays n log n. Not stable (equal
-- elements may swap; `sort` on a List is stable). At a heap element type (String, a record)
-- it runs natively as a clone at that type, like any generic array function.
-- Prelude helpers call no shadowable name (no `not`, no `length`).
sortArray :: Ord a => Array a %1 -> Array a
sortArray a = let n = lenArray a in sortArrIntro a 0 n (sortArrDepth n 0)
sortArrDepth :: Int -> Int -> Int
sortArrDepth n d = if n < 2 then 2 * d else sortArrDepth (div n 2) (d + 1)
sortArrSwap :: Array a %1 -> Int -> Int -> Array a
sortArrSwap a i j =
  let x = getArray a i in
  let y = getArray a j in
  let a1 = setArray a i y in
  setArray a1 j x
-- sorts the slice [lo, hi)
sortArrIntro :: Ord a => Array a %1 -> Int -> Int -> Int -> Array a
sortArrIntro a lo hi d =
  if hi - lo <= 16 then sortArrIns a lo (lo + 1) hi
  else if d == 0 then sortArrHeap a lo hi
  else case sortArrPart (sortArrPivot a lo hi) lo (lo + 1) (hi - 1) of
    (a2, p) -> sortArrIntro (sortArrIntro a2 lo p (d - 1)) (p + 1) hi (d - 1)
sortArrOrder :: Ord a => Array a %1 -> Int -> Int -> Array a
sortArrOrder a i j = if le (getArray a i) (getArray a j) then a else sortArrSwap a i j
-- the median of a[lo], a[mid], a[hi-1] moves to a[lo]; a[hi-1] ≥ it bounds the scans
sortArrPivot :: Ord a => Array a %1 -> Int -> Int -> Array a
sortArrPivot a lo hi =
  let m = lo + div (hi - lo) 2 in
  let a1 = sortArrOrder a lo m in
  let a2 = sortArrOrder a1 m (hi - 1) in
  let a3 = sortArrOrder a2 lo m in
  sortArrSwap a3 lo m
-- Hoare partition around the pivot a[lo]: both scans stop on equal elements, so runs of
-- equal keys split evenly; returns the array and the pivot's final index
sortArrPart :: Ord a => Array a %1 -> Int -> Int -> Int -> (Array a, Int)
sortArrPart a lo i j =
  let i2 = sortArrUp a lo i j in
  let j2 = sortArrDown a lo j i2 in
  if i2 >= j2 then (sortArrSwap a lo j2, j2)
  else sortArrPart (sortArrSwap a i2 j2) lo (i2 + 1) (j2 - 1)
sortArrUp :: Ord a => Array a -> Int -> Int -> Int -> Int
sortArrUp a lo i j =
  if i <= j then (if le (getArray a lo) (getArray a i) then i else sortArrUp a lo (i + 1) j) else i
sortArrDown :: Ord a => Array a -> Int -> Int -> Int -> Int
sortArrDown a lo j i =
  if j >= i then (if le (getArray a j) (getArray a lo) then j else sortArrDown a lo (j - 1) i) else j
sortArrIns :: Ord a => Array a %1 -> Int -> Int -> Int -> Array a
sortArrIns a lo k hi = if k >= hi then a else sortArrIns (sortArrSink a lo k) lo (k + 1) hi
sortArrSink :: Ord a => Array a %1 -> Int -> Int -> Array a
sortArrSink a lo k =
  if k <= lo then a
  else if le (getArray a (k - 1)) (getArray a k) then a
  else sortArrSink (sortArrSwap a (k - 1) k) lo (k - 1)
sortArrHeap :: Ord a => Array a %1 -> Int -> Int -> Array a
sortArrHeap a lo hi = sortArrHeapOut (sortArrHeapify a lo (hi - lo) (div (hi - lo) 2 - 1)) lo (hi - lo)
sortArrHeapify :: Ord a => Array a %1 -> Int -> Int -> Int -> Array a
sortArrHeapify a lo n i = if i < 0 then a else sortArrHeapify (sortArrSift a lo i n) lo n (i - 1)
sortArrHeapOut :: Ord a => Array a %1 -> Int -> Int -> Array a
sortArrHeapOut a lo n =
  if n <= 1 then a else sortArrHeapOut (sortArrSift (sortArrSwap a lo (lo + n - 1)) lo 0 (n - 1)) lo (n - 1)
-- max-heap of the slice's first n elements, rooted at offset lo
sortArrSift :: Ord a => Array a %1 -> Int -> Int -> Int -> Array a
sortArrSift a lo i n =
  let c = 2 * i + 1 in
  if c >= n then a
  else
    let c2 = if c + 1 < n then (if le (getArray a (lo + c + 1)) (getArray a (lo + c)) then c else c + 1) else c in
    if le (getArray a (lo + c2)) (getArray a (lo + i)) then a
    else sortArrSift (sortArrSwap a (lo + i) (lo + c2)) lo c2 n

-- List extensions (batch 3) — comparator/predicate HOFs. `nubBy` is `nub` with a user
-- equality, the same shape (`nubByDrop` frees each match and hands the pivot back).
-- `maximumByOr`/`minimumByOr` take a `>`/`<` predicate + a default (safe on `[]`, like maxOr).
nubBy :: (a -> a -> Bool) -> List a %1 -> List a
nubBy p xs = case xs of
  Nil -> Nil
  Cons y ys -> case nubByDrop p y ys of
    (y2, rest) -> Cons y2 (nubBy p rest)
nubByDrop :: (a -> a -> Bool) -> a -> List a %1 -> (a, List a)
nubByDrop p y xs = case xs of
  Nil -> (y, Nil)
  Cons z zs -> if p y z then nubByDrop p y zs else case nubByDrop p y zs of
    (y2, r) -> (y2, Cons z r)

maximumByOr :: (a -> a -> Bool) -> a -> List a -> a
maximumByOr gt d xs = case xs of
  Nil -> d
  Cons y ys -> if gt y d then maximumByOr gt y ys else maximumByOr gt d ys

minimumByOr :: (a -> a -> Bool) -> a -> List a -> a
minimumByOr lt d xs = case xs of
  Nil -> d
  Cons y ys -> if lt y d then minimumByOr lt y ys else minimumByOr lt d ys

scanl1 :: (a -> a -> a) -> List a -> List a
scanl1 f xs = case xs of
  Nil -> Nil
  Cons y ys -> scanl f y ys

count :: (a -> Bool) -> List a -> Int
count p xs = case xs of
  Nil -> 0
  Cons y ys -> if p y then 1 + count p ys else count p ys

-- `deleteBy`/`delete`: remove the FIRST element matching the predicate/`==`. A VIEW function —
-- on a match it returns the tail directly (aliasing the input's spine), so the list arg is
-- auto-moved (`returns_var_directly`, core.rs) and the removed prefix leaks conservatively,
-- like `drop`/`dropWhile` (sound, no double-free; excluded from the leak-free gate).
deleteBy :: (a -> a -> Bool) -> a -> List a -> List a
deleteBy f x xs = case xs of
  Nil -> Nil
  Cons y ys -> if f x y then ys else Cons y (deleteBy f x ys)

delete :: Eq a => a -> List a %1 -> List a
delete x xs = case xs of
  Nil -> Nil
  Cons y ys -> if x == y then ys else Cons y (delete x ys)

-- `unzip`/`zip3`: tuple-building/consuming list HOFs — leak-free now that container destructors
-- reclaim tuple cells (drop_way handles tuples). `zip3` reuses the prelude `zipWith3`.
unzip :: List (a, b) -> (List a, List b)
unzip xs = case xs of
  Nil -> (Nil, Nil)
  Cons p ps -> case p of
    (a, b) -> consBoth a b (unzip ps)
consBoth :: a -> b -> (List a, List b) -> (List a, List b)
consBoth a b ab = case ab of
  (as_, bs) -> (Cons a as_, Cons b bs)

zip3 :: List a -> List b -> List c -> List (a, b, c)
zip3 xs ys zs = zipWith3 (\\a b c -> (a, b, c)) xs ys zs

-- `Map k v`: a finite map ordered by its keys (`Ord k`), as an AVL tree (each node holds its
-- height; the two subtrees of a node differ in height by at most one), so `mapInsert`,
-- `mapLookup` and `mapDelete` take O(log n). Updates consume the map (`%1`) and return the new
-- one; lookups borrow it and return a copy of the value, so the map stays usable.
-- `Set a` is a `Map a Int` whose values are unused. Helpers call no shadowable name, and the
-- constructors (`MapTip`, `MapBin`, `MkSet`) keep out of the names a program picks (`Tip`).
data Map k v = MapTip | MapBin Int k v (Map k v) (Map k v)
mapEmpty :: Map k v
mapEmpty = MapTip
mapSingleton :: k -> v -> Map k v
mapSingleton k v = MapBin 1 k v MapTip MapTip
mapHeight :: Map k v -> Int
mapHeight m = case m of
  MapTip -> 0
  MapBin h _ _ _ _ -> h
mapNode :: k -> v -> Map k v %1 -> Map k v %1 -> Map k v
mapNode k v l r =
  let hl = mapHeight l in
  let hr = mapHeight r in
  MapBin (1 + (if hl < hr then hr else hl)) k v l r
-- rebuilds a node whose subtrees may differ in height by two, with one or two rotations
mapBalance :: k -> v -> Map k v %1 -> Map k v %1 -> Map k v
mapBalance k v l r =
  let hl = mapHeight l in
  let hr = mapHeight r in
  if hr + 1 < hl then mapRotR k v l r else if hl + 1 < hr then mapRotL k v l r else mapNode k v l r
mapRotR :: k -> v -> Map k v %1 -> Map k v %1 -> Map k v
mapRotR k v l r = case l of
  MapTip -> mapNode k v MapTip r
  MapBin _ lk lv ll lr -> if mapHeight ll < mapHeight lr then mapRotRL k v lk lv ll lr r else mapNode lk lv ll (mapNode k v lr r)
mapRotRL :: k -> v -> k -> v -> Map k v %1 -> Map k v %1 -> Map k v %1 -> Map k v
mapRotRL k v lk lv ll lr r = case lr of
  MapTip -> mapNode lk lv ll (mapNode k v MapTip r)
  MapBin _ mk mv ml mr -> mapNode mk mv (mapNode lk lv ll ml) (mapNode k v mr r)
mapRotL :: k -> v -> Map k v %1 -> Map k v %1 -> Map k v
mapRotL k v l r = case r of
  MapTip -> mapNode k v l MapTip
  MapBin _ rk rv rl rr -> if mapHeight rr < mapHeight rl then mapRotLR k v rk rv l rl rr else mapNode rk rv (mapNode k v l rl) rr
mapRotLR :: k -> v -> k -> v -> Map k v %1 -> Map k v %1 -> Map k v %1 -> Map k v
mapRotLR k v rk rv l rl rr = case rl of
  MapTip -> mapNode rk rv (mapNode k v l MapTip) rr
  MapBin _ mk mv ml mr -> mapNode mk mv (mapNode k v l ml) (mapNode rk rv mr rr)
-- adds a binding, replacing the value of a key already present
mapInsert :: Ord k => k -> v -> Map k v %1 -> Map k v
mapInsert k v m = case m of
  MapTip -> MapBin 1 k v MapTip MapTip
  MapBin h k2 v2 l r ->
    if k < k2 then mapBalance k2 v2 (mapInsert k v l) r
    else if k2 < k then mapBalance k2 v2 l (mapInsert k v r)
    else MapBin h k v l r
mapLookup :: Ord k => k -> Map k v -> Maybe v
mapLookup k m = case m of
  MapTip -> Nothing
  MapBin _ k2 v l r -> if k < k2 then mapLookup k l else if k2 < k then mapLookup k r else Just v
mapMember :: Ord k => k -> Map k v -> Bool
mapMember k m = case m of
  MapTip -> False
  MapBin _ k2 _ l r -> if k < k2 then mapMember k l else if k2 < k then mapMember k r else True
-- removes a key (the map unchanged if absent)
mapDelete :: Ord k => k -> Map k v %1 -> Map k v
mapDelete k m = case m of
  MapTip -> MapTip
  MapBin _ k2 v l r ->
    if k < k2 then mapBalance k2 v (mapDelete k l) r
    else if k2 < k then mapBalance k2 v l (mapDelete k r)
    else mapGlue l r
-- joins two balanced trees, every key of `l` below every key of `r`
mapGlue :: Map k v %1 -> Map k v %1 -> Map k v
mapGlue l r = case mapDeleteMin r of
  Nothing -> l
  Just t -> case t of
    (k, v, r2) -> mapBalance k v l r2
mapDeleteMin :: Map k v %1 -> Maybe (k, v, Map k v)
mapDeleteMin m = case m of
  MapTip -> Nothing
  MapBin _ k v l r -> case l of
    MapTip -> Just (k, v, r)
    MapBin lh lk lv ll lr -> case mapDeleteMin (MapBin lh lk lv ll lr) of
      Nothing -> Just (k, v, r)
      Just t -> case t of
        (mk, mv, l2) -> Just (mk, mv, mapBalance k v l2 r)
mapSize :: Map k v -> Int
mapSize m = case m of
  MapTip -> 0
  MapBin _ _ _ l r -> mapSize l + 1 + mapSize r
-- the bindings in ascending key order
mapToList :: Map k v -> List (k, v)
mapToList m = mapToListAcc m Nil
mapToListAcc :: Map k v -> List (k, v) %1 -> List (k, v)
mapToListAcc m acc = case m of
  MapTip -> acc
  MapBin _ k v l r -> mapToListAcc l (Cons (k, v) (mapToListAcc r acc))
mapKeys :: Map k v -> List k
mapKeys m = mapKeysAcc m Nil
mapKeysAcc :: Map k v -> List k %1 -> List k
mapKeysAcc m acc = case m of
  MapTip -> acc
  MapBin _ k _ l r -> mapKeysAcc l (Cons k (mapKeysAcc r acc))
mapElems :: Map k v -> List v
mapElems m = mapElemsAcc m Nil
mapElemsAcc :: Map k v -> List v %1 -> List v
mapElemsAcc m acc = case m of
  MapTip -> acc
  MapBin _ _ v l r -> mapElemsAcc l (Cons v (mapElemsAcc r acc))
-- a later binding of the same key wins
mapFromList :: Ord k => List (k, v) %1 -> Map k v
mapFromList xs = mapFromListAcc xs MapTip
mapFromListAcc :: Ord k => List (k, v) %1 -> Map k v %1 -> Map k v
mapFromListAcc xs m = case xs of
  Nil -> m
  Cons p rest -> case p of
    (k, v) -> mapFromListAcc rest (mapInsert k v m)
data Set a = MkSet (Map a Int)
setEmpty :: Set a
setEmpty = MkSet MapTip
setInsert :: Ord a => a -> Set a %1 -> Set a
setInsert x s = case s of
  MkSet m -> MkSet (mapInsert x 0 m)
setMember :: Ord a => a -> Set a -> Bool
setMember x s = case s of
  MkSet m -> mapMember x m
setDelete :: Ord a => a -> Set a %1 -> Set a
setDelete x s = case s of
  MkSet m -> MkSet (mapDelete x m)
setSize :: Set a -> Int
setSize s = case s of
  MkSet m -> mapSize m
-- the elements in ascending order
setToList :: Set a -> List a
setToList s = case s of
  MkSet m -> mapKeys m
setFromList :: Ord a => List a %1 -> Set a
setFromList xs = setFromListAcc xs (MkSet MapTip)
setFromListAcc :: Ord a => List a %1 -> Set a %1 -> Set a
setFromListAcc xs s = case xs of
  Nil -> s
  Cons x rest -> setFromListAcc rest (setInsert x s)
";

/// Lowers the typeclass instances: each method of each `instance`
/// becomes a top-level function with a mangled name (`eq$Int`), which the
/// interpreter's dynamic dispatch calls by the 1st argument's type head. The
/// `ClassDecl`s stay in the module (they give the overloaded method names to check,
/// infer e interp).
fn lower_classes(module: &mut ast::Module) {
    // (class, method) → template signature (class var marked) to specialize
    let mut sigs: crate::fxhash::HashMap<(String, String), ast::Type> =
        crate::fxhash::HashMap::default();
    for c in &module.classes {
        for (m, ty) in &c.methods {
            sigs.insert((c.name.clone(), m.clone()), subst_head(ty, &c.tyvar));
        }
    }
    let mut impls = Vec::new();
    for inst in &module.instances {
        for m in &inst.methods {
            let mut impl_fn = m.clone();
            impl_fn.name = ast::method_impl_name(&m.name, &inst.ty_head);
            // specialized signature: the class's, with the class var replaced by
            // the FULL instance type (`eq :: a->a->Bool` @ `Maybe a` →
            // `Maybe a -> Maybe a -> Bool`). Without this, the instance body
            // (unsigned) would look polymorphic and its method uses would fire
            // false "no constraint" errors.
            if let Some(tmpl) = sigs.get(&(inst.class_name.clone(), m.name.clone())) {
                impl_fn.sig = Some(specialize_with(tmpl, &inst.head_ty));
            }
            // context constraints (`Eq a =>`) let the method body use methods over
            // the parameter (`eq` on a field of type `a`) without AX0405.
            impl_fn.constraints = inst.constraints.clone();
            impls.push(impl_fn);
        }
    }
    module.funcs.extend(impls);
    module
        .funcs
        .extend(synth_ord_cmp_helpers(&module.instances));
}

/// For each USER `Ord` instance, synthesize strict `lt$T`/`gt$T` from the instance's `le`
/// (≤) and prelude `not`, using the total-order identities `a < b ⟺ ¬(b ≤ a)` and
/// `a > b ⟺ ¬(a ≤ b)`. This lets the resolver map the comparison operators `<`/`>` over a user
/// type to a plain function NAME (`lt$T`/`gt$T`) — the operand flip lives inside the helper, so
/// no expression surgery is needed. (`==` maps directly to the `Eq` method `eq$T`.)
fn synth_ord_cmp_helpers(instances: &[ast::InstanceDecl]) -> Vec<ast::Func> {
    use ast::{Body, Clause, Expr, Func, Mult, Pat, Type};
    const SP: ast::Span = (0, 0);
    let var = |n: &str| Expr::Var(n.to_string(), SP);
    // `f a b` as nested application.
    let app2 = |f: Expr, a: Expr, b: Expr| {
        Expr::App(
            Box::new(Expr::App(Box::new(f), Box::new(a), SP)),
            Box::new(b),
            SP,
        )
    };
    let mut out = Vec::new();
    for inst in instances {
        if inst.class_name != "Ord" {
            continue;
        }
        let t = &inst.ty_head;
        // primitive Ord instances use native `< >`; no strict helper needed (would be dead code).
        if infer::is_primitive_num(t) || matches!(t.as_str(), "String" | "Bool") {
            continue;
        }
        // A parametric `T` (`Box a`) calls the class method `le`, so the helper specializes at
        // its argument (`le$Box$Int`) like any constrained function; `le$Box` alone would
        // compare the fields with an `le` nothing fixes. That `le` resolves by its span, so it
        // takes the instance's own (unique) span — at `SP` the rewrite would also hit `not`.
        let le = if matches!(inst.head_ty, Type::App(..)) {
            Expr::Var("le".to_string(), inst.span)
        } else {
            var(&ast::method_impl_name("le", t))
        };
        // sig `T -> T -> Bool` (T = the instance head type).
        let bool_t = Type::Con("Bool".to_string());
        let arrow = |from: Type, to: Type| Type::Arrow {
            mult: Mult::Many,
            from: Box::new(from),
            to: Box::new(to),
        };
        let sig = arrow(inst.head_ty.clone(), arrow(inst.head_ty.clone(), bool_t));
        // lt x y = not (le y x) ; gt x y = not (le x y)
        for (name, lhs, rhs) in [
            (ast::method_impl_name("lt", t), "y", "x"),
            (ast::method_impl_name("gt", t), "x", "y"),
        ] {
            let body = Expr::App(
                Box::new(var("not")),
                Box::new(app2(le.clone(), var(lhs), var(rhs))),
                SP,
            );
            out.push(Func {
                name,
                sig: Some(sig.clone()),
                clauses: vec![Clause {
                    pats: vec![Pat::Var("x".to_string(), SP), Pat::Var("y".to_string(), SP)],
                    body: Body::Plain(body),
                    wher: vec![],
                    span: SP,
                }],
                span: SP,
                constraints: inst.constraints.clone(),
            });
        }
    }
    out
}

/// Marks the class variable in a type, replacing it with a unique sentinel
/// (`$cls`) so that `specialize` later swaps it for the instance's concrete type.
fn subst_head(ty: &ast::Type, tyvar: &str) -> ast::Type {
    match ty {
        ast::Type::Var(v) if v == tyvar => ast::Type::Var("$cls".to_string()),
        ast::Type::Var(_) | ast::Type::Con(_) | ast::Type::Unit => ty.clone(),
        ast::Type::App(f, a) => ast::Type::App(
            Box::new(subst_head(f, tyvar)),
            Box::new(subst_head(a, tyvar)),
        ),
        ast::Type::Arrow { mult, from, to } => ast::Type::Arrow {
            mult: *mult,
            from: Box::new(subst_head(from, tyvar)),
            to: Box::new(subst_head(to, tyvar)),
        },
        ast::Type::Tuple(ts) => ast::Type::Tuple(ts.iter().map(|t| subst_head(t, tyvar)).collect()),
    }
}

/// Swaps the `$cls` sentinel for the instance's full type (`Maybe a`, `Color`, …).
fn specialize_with(ty: &ast::Type, repl: &ast::Type) -> ast::Type {
    match ty {
        ast::Type::Var(v) if v == "$cls" => repl.clone(),
        ast::Type::Var(_) | ast::Type::Con(_) | ast::Type::Unit => ty.clone(),
        ast::Type::App(f, a) => ast::Type::App(
            Box::new(specialize_with(f, repl)),
            Box::new(specialize_with(a, repl)),
        ),
        ast::Type::Arrow { mult, from, to } => ast::Type::Arrow {
            mult: *mult,
            from: Box::new(specialize_with(from, repl)),
            to: Box::new(specialize_with(to, repl)),
        },
        ast::Type::Tuple(ts) => {
            ast::Type::Tuple(ts.iter().map(|t| specialize_with(t, repl)).collect())
        }
    }
}

/// Desugars `deriving (Eq, Ord, …)` on `data` declarations into synthesized
/// `instance` declarations. Each instance is generated as Axion SOURCE and
/// parsed (like the prelude), so its internal method uses get real, distinct
/// spans (the monomorphization keys on `(function, span)`) and reuse the whole
/// pipeline. Runs after `inject_prelude` (so the prelude's `Eq`/`Ord`/`Show`
/// classes exist) and before `lower_classes`.
fn derive_instances(module: &mut ast::Module, diags: &mut Diagnostics) {
    let mut existing: crate::fxhash::HashSet<(String, String)> = module
        .instances
        .iter()
        .map(|i| (i.class_name.clone(), i.ty_head.clone()))
        .collect();
    let datas = module.datas.clone();
    let mut src = String::new();
    for d in &datas {
        for class in &d.deriving {
            // a user-written instance wins over the derived one (no clash).
            if !existing.insert((class.clone(), d.name.clone())) {
                continue;
            }
            match class.as_str() {
                "Eq" => src.push_str(&derive_eq(d)),
                "Ord" => src.push_str(&derive_ord(d)),
                "Show" => src.push_str(&derive_show(d)),
                "Copy" => src.push_str(&derive_copy(d)),
                other => diags.push(
                    Diagnostic::error(
                        "AX0411",
                        format!("cannot derive `{other}` (unknown or unsupported class)"),
                    )
                    .label(d.span.0, d.span.1, "in this `deriving` clause")
                    .with_help("derivable classes: Eq, Ord, Show, Copy."),
                ),
            }
        }
    }
    if src.is_empty() {
        return;
    }
    let lines = LineMap::new(&src);
    let Ok(tokens) = lexer::lex(&src) else {
        return;
    };
    let ltokens = layout::layout(&tokens, &lines);
    let Ok(mut parsed) = parser::parse_module(&ltokens) else {
        return;
    };
    band_module_spans(&mut parsed, diag::DERIVED_SPAN_BAND);
    module.instances.extend(parsed.instances);
}

/// The instance type in a derived header: `Color`, or `(Maybe a)` for parametric.
fn inst_head(d: &ast::DataDecl) -> String {
    if d.params.is_empty() {
        d.name.clone()
    } else {
        format!("({} {})", d.name, d.params.join(" "))
    }
}

/// The context for a derived instance: `` for non-parametric, `C a => ` for one
/// parameter, `(C a, C b) => ` for several (each parameter must also be `C`).
fn deriving_context(class: &str, params: &[String]) -> String {
    match params {
        [] => String::new(),
        [p] => format!("{class} {p} => "),
        _ => format!(
            "({}) => ",
            params
                .iter()
                .map(|p| format!("{class} {p}"))
                .collect::<Vec<_>>()
                .join(", ")
        ),
    }
}

/// The full `instance <context><Class> <head> where` line for a derived class.
fn inst_header(class: &str, d: &ast::DataDecl) -> String {
    format!(
        "instance {}{class} {} where\n",
        deriving_context(class, &d.params),
        inst_head(d)
    )
}

/// A constructor pattern `Con v0 v1 …` binding fresh vars with the given prefix,
/// plus the list of bound var names.
fn con_pattern(con: &ast::ConDecl, prefix: &str) -> (String, Vec<String>) {
    let vars: Vec<String> = (0..con.fields.len())
        .map(|i| format!("{prefix}{i}"))
        .collect();
    let mut pat = con.name.clone();
    for v in &vars {
        pat.push(' ');
        pat.push_str(v);
    }
    (pat, vars)
}

/// A constructor pattern with wildcard fields (`Con _ _`).
fn wildcard_pattern(con: &ast::ConDecl) -> String {
    let mut pat = con.name.clone();
    for _ in &con.fields {
        pat.push_str(" _");
    }
    pat
}

/// `deriving Ord`: lexicographic `le` (≤) via nested `case`. Constructors compare
/// by declaration order (earlier < later); within the same constructor, fields
/// compare lexicographically. Uses only `le` (no `Eq` dependency): for a field,
/// `if le a b then (if le b a then <rest> else True) else False` — equal keeps
/// going, strictly-less is True, strictly-greater is False.
#[allow(clippy::many_single_char_names)]
fn derive_ord(d: &ast::DataDecl) -> String {
    let mut s = format!("{}  le x y = case x of\n", inst_header("Ord", d));
    for (i, ci) in d.cons.iter().enumerate() {
        let (xpat, xs) = con_pattern(ci, "a");
        s.push_str(&format!("    {xpat} -> case y of\n"));
        // y is an earlier constructor → y < x → `x <= y` is False.
        for cj in d.cons.iter().take(i) {
            s.push_str(&format!("      {} -> False\n", wildcard_pattern(cj)));
        }
        // same constructor → lexicographic compare of the fields.
        let (ypat, ys) = con_pattern(ci, "b");
        let n = xs.len();
        let mut lexi = "True".to_string();
        for k in (0..n).rev() {
            let (a, b) = (&xs[k], &ys[k]);
            lexi = if k == n - 1 {
                format!("le {a} {b}")
            } else {
                format!("if le {a} {b} then (if le {b} {a} then {lexi} else True) else False")
            };
        }
        s.push_str(&format!("      {ypat} -> {lexi}\n"));
        // y is a later constructor → x < y → `x <= y` is True.
        s.push_str("      _ -> True\n");
    }
    s
}

/// `deriving Show`: `show x = case x of Con … -> "Con" `strAppend` " " `strAppend`
/// show f0 …`. Nullary constructors show as just the name; fields are separated by
/// spaces and shown recursively (`show`, so field types must be `Show`).
fn derive_show(d: &ast::DataDecl) -> String {
    // Two methods: `show` (top level, no outer parens) and `showArg` (argument
    // position — wraps a constructor-WITH-ARGS in parens so nested terms are
    // unambiguous: `Some (Some 3)`, not `Some Some 3`). Both build the same
    // "Con field field" body; the FIELDS recurse via `showArg`, and `showArg`
    // wraps the whole body in parens when the constructor is not nullary.
    let body = |c: &ast::ConDecl, vars: &[String]| -> String {
        let mut expr = format!("\"{}\"", c.name);
        for v in vars {
            expr = format!("strAppend (strAppend ({expr}) \" \") (showArg {v})");
        }
        expr
    };
    let mut s = format!("{}  show x = case x of\n", inst_header("Show", d));
    for c in &d.cons {
        let (pat, vars) = con_pattern(c, "a");
        s.push_str(&format!("    {pat} -> {}\n", body(c, &vars)));
    }
    s.push_str("  showArg x = case x of\n");
    for c in &d.cons {
        let (pat, vars) = con_pattern(c, "a");
        let e = body(c, &vars);
        // a nullary constructor needs no parens (an atom); one with fields does.
        let wrapped = if vars.is_empty() {
            e
        } else {
            format!("strAppend (strAppend \"(\" ({e})) \")\"")
        };
        s.push_str(&format!("    {pat} -> {wrapped}\n"));
    }
    s
}

/// `deriving Copy`: `copy x = case x of Con a0 a1 -> Con (copy a0) (copy a1)`, each field
/// copied by its own type's `Copy` (a field type without one is a type error at the instance).
/// `x` is only read, so the caller keeps it: the explicit copy the ownership rules ask for when
/// a value is taken out of a structure that keeps it (nothing is shared implicitly).
fn derive_copy(d: &ast::DataDecl) -> String {
    let mut s = format!("{}  copy x = case x of\n", inst_header("Copy", d));
    for c in &d.cons {
        let (pat, vars) = con_pattern(c, "a");
        let mut e = c.name.clone();
        for v in &vars {
            e.push_str(&format!(" (copy {v})"));
        }
        s.push_str(&format!("    {pat} -> {e}\n"));
    }
    s
}

/// `deriving Eq`: structural equality via nested `case` (outer on `x`, inner on
/// `y`), field-by-field `eq` (conjunction as `if … then … else False`).
fn derive_eq(d: &ast::DataDecl) -> String {
    let mut s = format!("{}  eq x y = case x of\n", inst_header("Eq", d));
    let multi = d.cons.len() > 1;
    for c in &d.cons {
        let (xpat, xs) = con_pattern(c, "a");
        let (ypat, ys) = con_pattern(c, "b");
        // conjunction of `eq ai bi` (right-folded), `True` when nullary.
        let mut conj = "True".to_string();
        for (a, b) in xs.iter().zip(&ys).rev() {
            conj = if conj == "True" {
                format!("eq {a} {b}")
            } else {
                format!("if eq {a} {b} then {conj} else False")
            };
        }
        s.push_str(&format!(
            "    {xpat} -> case y of\n      {ypat} -> {conj}\n"
        ));
        if multi {
            s.push_str("      _ -> False\n");
        }
    }
    s
}

/// The import declarations of a source (lex + layout + parse; empty on any error).
/// Used to walk the import graph when loading files into the salsa engine.
pub fn module_imports(src: &str) -> Vec<ast::ImportDecl> {
    let Ok(tokens) = lexer::lex(src) else {
        return Vec::new();
    };
    let lines = LineMap::new(src);
    let lt = layout::layout(&tokens, &lines);
    parser::parse_module(&lt)
        .map(|m| m.imports)
        .unwrap_or_default()
}

/// The `.axi` file an import names, relative to the importer's directory.
pub fn import_target_path(dir: &std::path::Path, import: &ast::ImportDecl) -> std::path::PathBuf {
    let mod_path = import
        .module
        .iter()
        .fold(std::path::PathBuf::new(), |p, seg| p.join(seg))
        .with_extension("axi");
    dir.join(mod_path)
}

/// Lex + layout + parse an imported module's source. Import lex/parse errors are
/// reported at the IMPORT site (`AX0901` / the parser's own error). Shared by the
/// disk (CLI) and salsa (LSP) import resolvers so both surface identical
/// diagnostics.
pub fn parse_import_text(
    src: &str,
    import: &ast::ImportDecl,
    diags: &mut Diagnostics,
) -> Option<ast::Module> {
    let tokens = match lexer::lex(src) {
        Ok(t) => t,
        Err(e) => {
            diags.push(
                Diagnostic::error("AX0901", "lex error in imported module").label(
                    import.span.0,
                    import.span.1,
                    format!("lex: {e:?}"),
                ),
            );
            return None;
        }
    };
    let lines = LineMap::new(src);
    let lt = layout::layout(&tokens, &lines);
    match parser::parse_module(&lt) {
        Ok(m) => Some(m),
        Err(e) => {
            diags.push(e);
            None
        }
    }
}

/// Resolves one import to its parsed module and the filesystem path to resolve ITS
/// (transitive) imports against. Returns `None` after pushing a diagnostic when the
/// file is missing or malformed. The CLI reads the file from disk; the salsa engine
/// reads it from a tracked input so dependents are invalidated when it changes.
pub type ImportResolver<'a> = dyn Fn(&std::path::Path, &ast::ImportDecl, &mut Diagnostics) -> Option<(ast::Module, String)>
    + 'a;

/// Disk-backed import resolution (the CLI path): read the file, then parse it.
pub fn disk_import_resolver(
    dir: &std::path::Path,
    import: &ast::ImportDecl,
    diags: &mut Diagnostics,
) -> Option<(ast::Module, String)> {
    let file = import_target_path(dir, import);
    let src = match std::fs::read_to_string(&file) {
        Ok(s) => s,
        Err(e) => {
            diags.push(
                Diagnostic::error("AX0900", "could not import module").label(
                    import.span.0,
                    import.span.1,
                    format!("{e}"),
                ),
            );
            return None;
        }
    };
    let module = parse_import_text(&src, import, diags)?;
    Some((module, file.to_str().unwrap_or("").to_string()))
}

/// Import resolution parameterized over how a module is fetched (disk vs. salsa
/// input). The merge logic — dedup, qualified prefixing, "skip locally defined",
/// transitive recursion — is identical for both.
pub fn resolve_imports_with(
    module: &mut ast::Module,
    path: &str,
    diags: &mut Diagnostics,
    resolve: &ImportResolver,
) {
    // `resolved` is shared across the WHOLE transitive closure (not per-call), so each module
    // is loaded+merged at most once: this both dedups a diamond (A and B both import C → C
    // merged once) and terminates an import CYCLE (A→B→A → the second A is skipped) that would
    // otherwise recurse until stack overflow.
    let mut resolved = crate::fxhash::HashSet::default();
    resolve_imports_rec(module, path, diags, resolve, &mut resolved);
}

fn resolve_imports_rec(
    module: &mut ast::Module,
    path: &str,
    diags: &mut Diagnostics,
    resolve: &ImportResolver,
    resolved: &mut crate::fxhash::HashSet<Vec<String>>,
) {
    if module.imports.is_empty() {
        return;
    }
    let dir = std::path::Path::new(path)
        .parent()
        .unwrap_or(std::path::Path::new("."));

    let has_data: crate::fxhash::HashSet<String> =
        module.datas.iter().map(|d| d.name.clone()).collect();
    let has_func: crate::fxhash::HashSet<String> =
        module.funcs.iter().map(|f| f.name.clone()).collect();
    let has_class: crate::fxhash::HashSet<String> =
        module.classes.iter().map(|c| c.name.clone()).collect();
    let has_inst: crate::fxhash::HashSet<(String, String)> = module
        .instances
        .iter()
        .map(|i| (i.class_name.clone(), i.ty_head.clone()))
        .collect();

    for import in std::mem::take(&mut module.imports) {
        let key = import.module.clone();
        // already loaded somewhere in the closure (a repeated, diamond, or cyclic import)?
        if !resolved.insert(key.clone()) {
            continue;
        }
        let Some((mut imported, resolved_path)) = resolve(dir, &import, diags) else {
            continue;
        };
        // its contracts travel with its refinements (`contracts.rs`)
        contracts::attach(&mut imported, diags);
        imported.contracts.clear();
        // each imported module in its own span band, after the prelude's (see `band_module_spans`)
        band_module_spans(&mut imported, diag::PRELUDE_SPAN_BAND + resolved.len());
        diag::register_import_band(diag::PRELUDE_SPAN_BAND + resolved.len(), &resolved_path);
        resolve_imports_rec(&mut imported, &resolved_path, diags, resolve, resolved);
        // prepend imported definitions, skipping those already defined locally.
        // qualified imports: prefix names with the alias (or last module component).
        let prefix = if import.qualified {
            import
                .alias
                .clone()
                .or_else(|| import.module.last().cloned())
                .map(|a| format!("{a}_"))
        } else {
            None
        };
        // The functions the merge renames — every one under a qualified import's prefix, and
        // under a plain import each the importing file defines too (`Lib_helper`: the file keeps
        // its own `helper`) — and the module's own references to them, so it still calls its
        // own definitions (they went to the importing file's `helper`, or to no function at all
        // under a qualified import).
        let renames: crate::fxhash::HashMap<String, String> = imported
            .funcs
            .iter()
            .filter_map(|f| {
                let to = match &prefix {
                    Some(p) => p.clone() + &f.name,
                    None if has_func.contains(&f.name) => {
                        format!("{}_{}", import.module.join("_"), f.name)
                    }
                    None => return None,
                };
                Some((f.name.clone(), to))
            })
            .collect();
        letlift::rename_globals(&mut imported.funcs, &renames);
        for i in &mut imported.instances {
            letlift::rename_globals(&mut i.methods, &renames);
        }
        // under a qualified import its types and constructors are prefixed too (`S.Shape`,
        // `S.Circle` → `S_Shape`, `S_Circle`), everywhere the module mentions them
        if let Some(p) = &prefix {
            let types: crate::fxhash::HashMap<String, String> = imported
                .datas
                .iter()
                .map(|d| (d.name.clone(), format!("{p}{}", d.name)))
                .collect();
            let cons: crate::fxhash::HashMap<String, String> = imported
                .datas
                .iter()
                .flat_map(|d| &d.cons)
                .map(|c| (c.name.clone(), format!("{p}{}", c.name)))
                .collect();
            rename_types_and_cons(&mut imported, &types, &cons);
        }
        for d in imported.datas.into_iter().rev() {
            if !has_data.contains(&d.name) {
                module.datas.insert(0, d);
            }
        }
        for mut f in imported.funcs.into_iter().rev() {
            let name = renames
                .get(&f.name)
                .cloned()
                .unwrap_or_else(|| f.name.clone());
            if !has_func.contains(&name) {
                f.name = name;
                module.funcs.insert(0, f);
            }
        }
        for mut r in imported.refinements {
            if let Some(to) = renames.get(&r.func) {
                r.func = to.clone();
            }
            if !has_func.contains(&r.func) {
                module.refinements.push(r);
            }
        }
        for c in imported.classes.into_iter().rev() {
            if !has_class.contains(&c.name) {
                module.classes.insert(0, c);
            }
        }
        for i in imported.instances.into_iter().rev() {
            let key = (i.class_name.clone(), i.ty_head.clone());
            if !has_inst.contains(&key) {
                module.instances.insert(0, i);
            }
        }
        for f in imported.foreigns.into_iter().rev() {
            module.foreigns.insert(0, f);
        }
    }
}

/// The parsed prelude, lexed+parsed once per process. The prelude is a compile-time
/// constant, so `inject_prelude` re-parsing it on every `compile_front` was pure
/// waste; cloning the cached AST is far cheaper (and helps the salsa path too).
/// The prelude functions that take ownership of a parameter, with those parameters' indices: the
/// prelude's own consume inference, run once on the prelude alone. A reused argument passed to
/// one of these is copied first (`copy_reused_prelude_args`).
fn prelude_consumed_params() -> &'static crate::fxhash::HashMap<String, Vec<usize>> {
    static TABLE: std::sync::OnceLock<crate::fxhash::HashMap<String, Vec<usize>>> =
        std::sync::OnceLock::new();
    TABLE.get_or_init(|| {
        let mut m = prelude_module().clone();
        infer_consumed_ownership(&mut m);
        m.funcs
            .iter()
            .filter_map(|f| {
                let sig = f.sig.as_ref()?;
                // A higher-order function's consumption is only inferred once it is specialized
                // to its function argument (`takeWhile$$isBlank` keeps the elements it returns):
                // there, a list whose element type appears in the result counts as consumed.
                let ptys = sig.param_types();
                let hof = ptys.iter().any(|t| matches!(t, ast::Type::Arrow { .. }));
                let mut res = sig;
                while let ast::Type::Arrow { to, .. } = res {
                    res = to;
                }
                let mut res_vars = std::collections::BTreeSet::new();
                ty_vars(res, &mut res_vars);
                let idx: Vec<usize> = sig
                    .param_mults()
                    .iter()
                    .zip(ptys)
                    .enumerate()
                    .filter(|(_, (m, t))| {
                        copyable_value_ty(t)
                            && (**m == ast::Mult::One || hof && is_list_of_res_var(t, &res_vars))
                    })
                    .map(|(i, _)| i)
                    .collect();
                (!idx.is_empty()).then(|| (f.name.clone(), idx))
            })
            .collect()
    })
}

fn ty_vars(t: &ast::Type, out: &mut std::collections::BTreeSet<String>) {
    match t {
        ast::Type::Var(v) => {
            out.insert(v.clone());
        }
        ast::Type::App(a, b) => {
            ty_vars(a, out);
            ty_vars(b, out);
        }
        ast::Type::Arrow { from, to, .. } => {
            ty_vars(from, out);
            ty_vars(to, out);
        }
        ast::Type::Tuple(ts) => ts.iter().for_each(|x| ty_vars(x, out)),
        ast::Type::Con(_) | ast::Type::Unit => {}
    }
}

/// `List a` where `a` is one of `vars`.
fn is_list_of_res_var(t: &ast::Type, vars: &std::collections::BTreeSet<String>) -> bool {
    matches!(t, ast::Type::App(h, a)
        if matches!(&**h, ast::Type::Con(n) if n == "List")
            && matches!(&**a, ast::Type::Var(v) if vars.contains(v)))
}

/// A value type with a deep copy: lists, `Maybe`/`Either`, tuples, `String`, `Integer` and type
/// variables over those. Not a resource (a handle, socket, buffer, array, closure), which is
/// never duplicated behind the program's back.
fn copyable_value_ty(t: &ast::Type) -> bool {
    match t {
        ast::Type::Var(_) => true,
        ast::Type::Con(n) => matches!(n.as_str(), "String" | "Integer" | "Int" | "Bool" | "Float"),
        ast::Type::App(..) => {
            let (mut head, mut args) = (t, Vec::new());
            while let ast::Type::App(h, a) = head {
                args.push(a.as_ref());
                head = h;
            }
            matches!(head, ast::Type::Con(n) if matches!(n.as_str(), "List" | "Maybe" | "Either"))
                && args.into_iter().all(copyable_value_ty)
        }
        ast::Type::Tuple(ts) => ts.iter().all(copyable_value_ty),
        _ => false,
    }
}

fn prelude_module() -> &'static ast::Module {
    static PRELUDE_AST: std::sync::OnceLock<ast::Module> = std::sync::OnceLock::new();
    PRELUDE_AST.get_or_init(|| {
        let lines = LineMap::new(PRELUDE);
        let tokens = lexer::lex(PRELUDE).unwrap_or_else(|e| panic!("prelude: lex: {e:?}"));
        let lt = layout::layout(&tokens, &lines);
        let mut m = parser::parse_module(&lt).unwrap_or_else(|e| panic!("prelude: parse: {e:?}"));
        // the identity `copyreuse` inserts, under a name no program can write (or redefine)
        for f in &mut m.funcs {
            if f.name == "preludeCopyReused" {
                f.name = copyreuse::COPY_FN.to_string();
            }
        }
        band_module_spans(&mut m, diag::PRELUDE_SPAN_BAND);
        m
    })
}

/// Render a (field) type back to source text, for the generated struct constructor/selector
/// signatures. Covers the shapes a `foreign struct` field (and `Buffer a`) use.
fn ty_to_src(t: &ast::Type) -> String {
    match t {
        ast::Type::Con(n) => n.clone(),
        ast::Type::Var(n) => n.clone(),
        ast::Type::Unit => "()".to_string(),
        ast::Type::App(f, a) => format!("{} ({})", ty_to_src(f), ty_to_src(a)),
        ast::Type::Tuple(ts) => {
            let inner: Vec<String> = ts.iter().map(ty_to_src).collect();
            format!("({})", inner.join(", "))
        }
        ast::Type::Arrow { from, to, .. } => format!("({} -> {})", ty_to_src(from), ty_to_src(to)),
    }
}

/// The `poke`/`peek` builtins + any pointer/float wrapping for a struct field of type `ty` with the
/// given byte `size`. Returns `(poke_store_expr_fn, peek_load_expr)` fragments as source text, given
/// the buffer/record variable, field offset, and (for poke) the value expression.
fn field_access_src(
    ty: &ast::Type,
    size: usize,
    buf: &str,
    off: usize,
    val: &str,
) -> (String, String) {
    let width = match size {
        1 => "U8",
        2 => "U16",
        4 => "U32",
        _ => "U64",
    };
    match ty.head_con() {
        Some("F64" | "Float") => (
            format!("pokeF64 {buf} {off} {val}"),
            format!("peekF64 {buf} {off}"),
        ),
        Some("Ptr") => (
            format!("pokeU64 {buf} {off} (ptrToInt {val})"),
            format!("intToPtr (peekU64 {buf} {off})"),
        ),
        _ => (
            format!("poke{width} {buf} {off} {val}"),
            format!("peek{width} {buf} {off}"),
        ),
    }
}

/// `foreign struct` (§18) front-end expansion: each declaration becomes an ordinary
/// buffer-allocating constructor plus one `peek`-selector per field (offsets from the C-ABI
/// `c_layout`), so no later stage needs a struct concept. The runtime value is a `Buffer` of the
/// struct's size — reclaimed by the usual `DropWay::Buf`. Record construction `S { f = e, … }` is
/// then rewritten to a positional call of the generated constructor.
fn expand_foreign_structs(module: &mut ast::Module, diags: &mut Diagnostics) {
    if module.foreign_structs.is_empty() {
        return;
    }
    let structs = module.foreign_structs.clone();
    // field order per struct, for the record→positional rewrite.
    let mut field_order: crate::fxhash::HashMap<String, Vec<String>> =
        crate::fxhash::HashMap::default();
    let mut src = String::new();
    for fs in &structs {
        let Some((offsets, size)) = fs.c_layout() else {
            diags.push(
                Diagnostic::error(
                    "AX0110",
                    format!(
                        "`foreign struct {}` has a field of an unsupported type",
                        fs.name
                    ),
                )
                .label(
                    fs.span.0,
                    fs.span.1,
                    "field types must be fixed-width ints, F64, or Ptr",
                ),
            );
            continue;
        };
        field_order.insert(
            fs.name.clone(),
            fs.fields.iter().map(|f| f.name.clone()).collect(),
        );
        let params: Vec<String> = fs.fields.iter().map(|f| f.name.clone()).collect();
        let sig_args: Vec<String> = fs.fields.iter().map(|f| ty_to_src(&f.ty)).collect();
        // constructor `mk__S` (a valid lowercase VarId — the struct's own ConId can't name a
        // function; record construction is rewritten to call this). Its result is `Buffer a` (the
        // struct's runtime rep), so it type-checks and reclaims via the usual Buffer machinery:
        //   mk__S :: T0 -> … -> Buffer a ;  mk__S p0 … =
        //     let b = newBuffer SZ in let t = <poke0> + … in if t < 1 then b else b
        let ctor = format!("mk__{}", fs.name);
        src.push_str(&format!(
            "{} :: {} -> Buffer a\n",
            ctor,
            sig_args.join(" -> ")
        ));
        let pokes: Vec<String> = fs
            .fields
            .iter()
            .zip(&offsets)
            .map(|(f, &off)| {
                let size = ast::ffi_type_size_align(&f.ty).map_or(8, |(s, _)| s);
                field_access_src(&f.ty, size, "axsb", off, &f.name).0
            })
            .collect();
        src.push_str(&format!(
            "{} {} = let axsb = newBuffer {} in let axst = {} in if axst < 1 then axsb else axsb\n",
            ctor,
            params.join(" "),
            size,
            if pokes.is_empty() {
                "0".to_string()
            } else {
                pokes.join(" + ")
            },
        ));
        // one selector per field:  f :: Buffer a -> T ;  f axsr = <peek>
        for (f, &off) in fs.fields.iter().zip(&offsets) {
            let size = ast::ffi_type_size_align(&f.ty).map_or(8, |(s, _)| s);
            let peek = field_access_src(&f.ty, size, "axsr", off, "").1;
            src.push_str(&format!("{} :: Buffer a -> {}\n", f.name, ty_to_src(&f.ty)));
            src.push_str(&format!("{} axsr = {}\n", f.name, peek));
        }
    }
    // A foreign import whose RESULT is a `foreign struct` (`nextEvent :: Int -> Event`): the C
    // function is handed the address of a zeroed struct as its first argument and fills it (its
    // own int result is ignored); the call's value is that struct. The import becomes
    // `name__out :: Int -> … -> Int`, and `name` a wrapper that allocates the struct, hands C its
    // address (`bufPtrN`, checked against the struct's size) and returns it once C is done.
    let layouts: crate::fxhash::HashMap<String, (Vec<ast::Type>, usize)> = structs
        .iter()
        .filter_map(|s| {
            let (_, size) = s.c_layout()?;
            let tys = s.fields.iter().map(|f| f.ty.clone()).collect();
            Some((s.name.clone(), (tys, size)))
        })
        .collect();
    for f in &mut module.foreigns {
        let mut args: Vec<ast::Type> = Vec::new();
        let mut t = &f.sig;
        while let ast::Type::Arrow { from, to, .. } = t {
            args.push((**from).clone());
            t = to;
        }
        let Some((fields, size)) = t.head_con().and_then(|s| layouts.get(s)) else {
            continue;
        };
        let zero = |ty: &ast::Type| match ty.head_con() {
            Some("F64" | "Float") => "0.0",
            Some("Ptr") => "nullPtr",
            _ => "0",
        };
        let sname = t.head_con().unwrap_or_default().to_string();
        let wrapper = f.name.clone();
        let raw = format!("{wrapper}__out");
        f.symbol = Some(f.c_symbol());
        f.name = raw.clone();
        let int = || ast::Type::Con("Int".into());
        let mut sig = int();
        for a in args.iter().rev() {
            sig = ast::Type::Arrow {
                mult: ast::Mult::Many,
                from: Box::new(a.clone()),
                to: Box::new(sig),
            };
        }
        // the address is a `Ptr`: a pointer import is native-only (the interpreter's buffer is
        // not memory C can write), so the interpreter refuses the call instead of handing C a
        // made-up address
        f.sig = ast::Type::Arrow {
            mult: ast::Mult::Many,
            from: Box::new(ast::Type::App(
                Box::new(ast::Type::Con("Ptr".into())),
                Box::new(int()),
            )),
            to: Box::new(sig),
        };
        let xs: Vec<String> = (0..args.len()).map(|i| format!("axsx{i}")).collect();
        let mut wsig: Vec<String> = args
            .iter()
            .map(|a| ty_to_src(&a.strip_ffi_wrappers()))
            .collect();
        wsig.push("Buffer a".into());
        src.push_str(&format!("{wrapper} :: {}\n", wsig.join(" -> ")));
        src.push_str(&format!(
            "{wrapper} {} = let axsb = mk__{sname} {} in let axsr = {raw} (intToPtr (bufPtrN axsb {size})) {} in if axsr < 1 then axsb else axsb\n",
            xs.join(" "),
            fields.iter().map(zero).collect::<Vec<_>>().join(" "),
            xs.join(" "),
        ));
    }
    if src.is_empty() {
        return;
    }
    // parse the generated functions (same path as the prelude) and merge the ones the user did not
    // define themselves (so a hand-written override wins, as for the prelude).
    let lines = LineMap::new(&src);
    let Ok(tokens) = lexer::lex(&src) else {
        return;
    };
    let lt = layout::layout(&tokens, &lines);
    let Ok(mut generated) = parser::parse_module(&lt) else {
        return;
    };
    band_module_spans(&mut generated, diag::STRUCT_SPAN_BAND);
    let has_func: crate::fxhash::HashSet<String> =
        module.funcs.iter().map(|f| f.name.clone()).collect();
    for f in generated.funcs {
        if !has_func.contains(&f.name) {
            module.funcs.push(f);
        }
    }
    rewrite_struct_record_cons(module, &field_order);
}

/// `foreign enum` (§18) front-end expansion: each member becomes a global `Int` constant. A member
/// used as a VALUE (`Expr::Con "SDL_QUIT"`) is rewritten to its `Int` literal; used as a `case`
/// PATTERN (`Pat::Con "SDL_QUIT"`) it becomes an `Int` pattern — so the existing integer-`case`
/// machinery matches it by equality, turning `if ty == 256 …` chains into readable `case`s.
fn expand_foreign_enums(module: &mut ast::Module) {
    if module.foreign_enums.is_empty() {
        return;
    }
    let vals: crate::fxhash::HashMap<String, i64> = module
        .foreign_enums
        .iter()
        .flat_map(|e| e.members.iter().cloned())
        .collect();

    fn rpat(p: &mut ast::Pat, v: &crate::fxhash::HashMap<String, i64>) {
        match p {
            ast::Pat::Con(name, args, sp) if args.is_empty() && v.contains_key(name) => {
                *p = ast::Pat::Int(v[name], *sp);
            }
            ast::Pat::Con(_, args, _) => args.iter_mut().for_each(|a| rpat(a, v)),
            ast::Pat::Tuple(ps, _) => ps.iter_mut().for_each(|a| rpat(a, v)),
            _ => {}
        }
    }
    fn rexpr(e: &mut ast::Expr, v: &crate::fxhash::HashMap<String, i64>) {
        use ast::Expr::{
            App, BinOp, Case, Con, Float, If, Int, Lam, Let, RecordCon, RecordUpd, Str, Tuple, Var,
        };
        match e {
            Con(name, sp) if v.contains_key(name) => *e = Int(v[name], *sp),
            App(f, a, _) => {
                rexpr(f, v);
                rexpr(a, v);
            }
            BinOp(_, l, r, _) => {
                rexpr(l, v);
                rexpr(r, v);
            }
            If(c, t, el, _) => {
                rexpr(c, v);
                rexpr(t, v);
                rexpr(el, v);
            }
            Let(binds, body, _) => {
                for b in binds.iter_mut() {
                    rfuncs_clauses(b, v);
                }
                rexpr(body, v);
            }
            Case(s, arms, _) => {
                rexpr(s, v);
                for (p, b) in arms.iter_mut() {
                    rpat(p, v);
                    rexpr(b, v);
                }
            }
            Tuple(es, _) => {
                for x in es {
                    rexpr(x, v);
                }
            }
            Lam(ps, b, _) => {
                ps.iter_mut().for_each(|p| rpat(p, v));
                rexpr(b, v);
            }
            RecordCon(_, assigns, _) => assigns.iter_mut().for_each(|(_, x)| rexpr(x, v)),
            RecordUpd(base, assigns, _) => {
                rexpr(base, v);
                assigns.iter_mut().for_each(|(_, x)| rexpr(x, v));
            }
            Int(..) | Float(..) | Str(..) | Var(..) | Con(..) => {}
        }
    }
    fn rfuncs_clauses(f: &mut ast::Func, v: &crate::fxhash::HashMap<String, i64>) {
        for c in &mut f.clauses {
            for p in &mut c.pats {
                rpat(p, v);
            }
            match &mut c.body {
                ast::Body::Plain(x) => rexpr(x, v),
                ast::Body::Guarded(arms) => {
                    for (g, r) in arms.iter_mut() {
                        rexpr(g, v);
                        rexpr(r, v);
                    }
                }
            }
            for w in &mut c.wher {
                rfuncs_clauses(w, v);
            }
        }
    }
    for f in &mut module.funcs {
        rfuncs_clauses(f, &vals);
    }
}

/// Rewrite `S { f = e, … }` record construction of a `foreign struct` into a positional call of the
/// generated constructor `S e_f0 e_f1 …` (fields in declaration order). A missing field is an error.
fn rewrite_struct_record_cons(
    module: &mut ast::Module,
    field_order: &crate::fxhash::HashMap<String, Vec<String>>,
) {
    fn go(e: &mut ast::Expr, fo: &crate::fxhash::HashMap<String, Vec<String>>) {
        use ast::Expr::{
            App, BinOp, Case, Con, Float, If, Int, Lam, Let, RecordCon, RecordUpd, Str, Tuple, Var,
        };
        match e {
            RecordCon(name, assigns, sp) if fo.contains_key(name) => {
                let order = &fo[name];
                let sp = *sp;
                let name = name.clone();
                // reorder the named assignments into declaration order (skip unknown/missing —
                // a missing field just yields an arity-short call the type-checker then flags).
                let mut args: Vec<ast::Expr> = Vec::new();
                for fname in order {
                    if let Some((_, v)) = assigns.iter().find(|(n, _)| n == fname) {
                        let mut v = v.clone();
                        go(&mut v, fo);
                        args.push(v);
                    }
                }
                let mut call = ast::Expr::Var(format!("mk__{name}"), sp);
                for a in args {
                    call = ast::Expr::App(Box::new(call), Box::new(a), sp);
                }
                *e = call;
            }
            App(f, a, _) => {
                go(f, fo);
                go(a, fo);
            }
            BinOp(_, l, r, _) => {
                go(l, fo);
                go(r, fo);
            }
            If(c, t, el, _) => {
                go(c, fo);
                go(t, fo);
                go(el, fo);
            }
            Let(binds, body, _) => {
                for b in binds.iter_mut() {
                    for c in &mut b.clauses {
                        match &mut c.body {
                            ast::Body::Plain(x) => go(x, fo),
                            ast::Body::Guarded(arms) => {
                                for (g, r) in arms.iter_mut() {
                                    go(g, fo);
                                    go(r, fo);
                                }
                            }
                        }
                    }
                }
                go(body, fo);
            }
            Case(s, arms, _) => {
                go(s, fo);
                for (_, r) in arms.iter_mut() {
                    go(r, fo);
                }
            }
            Tuple(es, _) => {
                for x in es {
                    go(x, fo);
                }
            }
            Lam(_, b, _) => go(b, fo),
            RecordCon(_, assigns, _) => {
                for (_, v) in assigns.iter_mut() {
                    go(v, fo);
                }
            }
            RecordUpd(base, assigns, _) => {
                go(base, fo);
                for (_, v) in assigns.iter_mut() {
                    go(v, fo);
                }
            }
            Int(..) | Float(..) | Str(..) | Var(..) | Con(..) => {}
        }
    }
    for f in &mut module.funcs {
        for c in &mut f.clauses {
            match &mut c.body {
                ast::Body::Plain(x) => go(x, field_order),
                ast::Body::Guarded(arms) => {
                    for (g, r) in arms.iter_mut() {
                        go(g, field_order);
                        go(r, field_order);
                    }
                }
            }
        }
    }
}

/// The prelude functions that would call a BUILT-IN the program redefines (`lenArray :: Int -> Int`),
/// directly or through other prelude functions: the program's definition is what every reference
/// means, so such a prelude function would no longer typecheck. They are left out; a program that
/// shadows `lenArray` and also calls `sortArray` gets an undefined-name error instead of a type
/// error inside the prelude.
fn prelude_users_of_shadowed(
    prelude: &ast::Module,
    user_funcs: &crate::fxhash::HashSet<String>,
) -> crate::fxhash::HashSet<String> {
    use crate::fxhash::HashSet;
    let prelude_names: HashSet<&str> = prelude.funcs.iter().map(|f| f.name.as_str()).collect();
    let mut bad: HashSet<String> = user_funcs
        .iter()
        .filter(|n| !prelude_names.contains(n.as_str()))
        .cloned()
        .collect();
    // the free names of each prelude function (a parameter or local binder named like a
    // user function is not a use of it)
    fn names_in(e: &ast::Expr, bound: &mut HashSet<String>, out: &mut HashSet<String>) {
        // an operator (`BinOp`, backticks included) keeps its built-in meaning in the prelude
        // whatever the program defines (`desugar_user_operators`), so only names count
        if let ast::Expr::Var(n, _) = e {
            if !bound.contains(n) {
                out.insert(n.clone());
            }
        }
        for_each_subexpr_scoped(e, bound, &mut |sub, b| names_in(sub, b, out));
    }
    fn func_names(f: &ast::Func, bound: &HashSet<String>, out: &mut HashSet<String>) {
        for c in &f.clauses {
            let mut b = bound.clone();
            c.pats.iter().for_each(|p| pat_bound(p, &mut b));
            b.extend(c.wher.iter().map(|w| w.name.clone()));
            match &c.body {
                ast::Body::Plain(e) => names_in(e, &mut b, out),
                ast::Body::Guarded(gs) => {
                    for (g, r) in gs {
                        names_in(g, &mut b, out);
                        names_in(r, &mut b, out);
                    }
                }
            }
            for w in &c.wher {
                func_names(w, &b, out);
            }
        }
    }
    let uses: Vec<(String, HashSet<String>)> = prelude
        .funcs
        .iter()
        .filter(|f| !user_funcs.contains(&f.name))
        .map(|f| {
            let mut s = HashSet::default();
            func_names(f, &HashSet::default(), &mut s);
            (f.name.clone(), s)
        })
        .collect();
    let mut out = HashSet::default();
    loop {
        let before = out.len();
        for (name, used) in &uses {
            if !out.contains(name) && used.iter().any(|u| bad.contains(u)) {
                out.insert(name.clone());
                bad.insert(name.clone());
            }
        }
        if out.len() == before {
            return out;
        }
    }
}

fn inject_prelude(module: &mut ast::Module) {
    let prelude = prelude_module().clone();
    let has_data: crate::fxhash::HashSet<String> =
        module.datas.iter().map(|d| d.name.clone()).collect();
    let has_func: crate::fxhash::HashSet<String> =
        module.funcs.iter().map(|f| f.name.clone()).collect();
    let skipped = prelude_users_of_shadowed(&prelude, &has_func);
    // prepend only what the user doesn't redefine (no clashes)
    for d in prelude.datas.into_iter().rev() {
        if !has_data.contains(&d.name) {
            module.datas.insert(0, d);
        }
    }
    for f in prelude.funcs.into_iter().rev() {
        if !has_func.contains(&f.name) && !skipped.contains(&f.name) {
            module.funcs.insert(0, f);
        }
    }
    // prelude classes and instances: inject only those the user doesn't
    // redefine — a class by name, an instance by the (class, type) pair —
    // so redeclaring `class Eq` or `instance Eq Int` replaces the prelude's
    // without clashing (duplicate method/impl names).
    let has_class: crate::fxhash::HashSet<String> =
        module.classes.iter().map(|c| c.name.clone()).collect();
    let has_inst: crate::fxhash::HashSet<(String, String)> = module
        .instances
        .iter()
        .map(|i| (i.class_name.clone(), i.ty_head.clone()))
        .collect();
    for c in prelude.classes.into_iter().rev() {
        if !has_class.contains(&c.name) {
            module.classes.insert(0, c);
        }
    }
    for i in prelude.instances.into_iter().rev() {
        if !has_inst.contains(&(i.class_name.clone(), i.ty_head.clone())) {
            module.instances.insert(0, i);
        }
    }
    for f in prelude.foreigns.into_iter().rev() {
        if !module.foreigns.iter().any(|u| u.name == f.name) {
            module.foreigns.insert(0, f);
        }
    }
}

/// Prints the Auto-Drop report (`--emit drops`).
fn print_drops(drops: &[check::DropPoint], path: &str, lines: &LineMap) {
    if drops.is_empty() {
        println!("Auto-Drop: no 'free' inserted.");
        return;
    }
    println!("Auto-Drop — {} 'free'(s) inserted:", drops.len());
    for d in drops {
        let (l, c) = lines.pos(d.span.0);
        println!(
            "  free({}) : {} %1  @ {path}:{l}:{c}  (in '{}', {})",
            d.var, d.ty, d.func, d.reason
        );
    }
}

/// Prints the record updates eligible for in-place mutation (`--emit inplace`).
fn print_inplace(sites: &[check::InPlace], path: &str, lines: &LineMap) {
    if sites.is_empty() {
        println!("Linear Elision: no in-place update.");
        return;
    }
    println!("Linear Elision — {} in-place update(s):", sites.len());
    for s in sites {
        let (l, c) = lines.pos(s.span.0);
        println!(
            "  '{}' mutated in-place  @ {path}:{l}:{c}  (in '{}': last live mention)",
            s.var, s.func
        );
    }
}

/// Prints the NLL reset points of sub-arenas (`--emit arenas`).
fn print_arenas(resets: &[check::ArenaReset], path: &str, lines: &LineMap) {
    if resets.is_empty() {
        println!("NLL reset: no sub-arena.");
        return;
    }
    println!("NLL reset — {} sub-arena(s):", resets.len());
    for r in resets {
        let (l, c) = lines.pos(r.span.0);
        println!(
            "  reset '{}' @ {path}:{l}:{c}  (in '{}': after the last mention of '{}')",
            r.sub, r.func, r.last_var
        );
    }
}

/// CLI `--explain`: print the long-form explanation of an `AXnnnn` code.
fn explain(code: &str) -> ExitCode {
    match explain_text(code) {
        Some(text) => {
            println!("{text}");
            ExitCode::SUCCESS
        }
        None => {
            eprintln!("unknown code: {code}");
            ExitCode::from(2)
        }
    }
}

/// The long-form text for an `AXnnnn` code (§8), or `None` if unknown. One source
/// of truth for both the CLI `--explain` and the LSP's hover.
pub fn explain_text(code: &str) -> Option<&'static str> {
    let text = match code.to_uppercase().as_str() {
        "AX0001" => {
            "AX0001 — contraction of a linear resource (consumed more than once).\n\
             READING (borrowing) a %1 is free and unlimited — Borrow Elision.\n\
             CONSUMING (moving ownership: a %1 argument, %1 field, or return) may\n\
             only happen once. To share it by ownership, use 'split' into two\n\
             %0.5 halves (§2)."
        }
        "AX0002" => {
            "AX0002 — must-use resource dropped without being consumed.\n\
             Types WITHOUT Drop (Ep, Token, handles) are must-use: they must be\n\
             consumed or returned. Droppable types, by contrast, are managed by\n\
             Auto-Drop (the compiler inserts 'free' at the death point). Only\n\
             forgetting a must-use is an error (§2)."
        }
        "AX0007" => {
            "AX0007 — a borrowed resource is consumed. A parameter whose type has no\n\
             %1 is borrowed: the caller keeps ownership of the resource (a handle,\n\
             socket or endpoint) and consumes it itself, so consuming it in the\n\
             callee as well — passing it to an Own/%1 position, or storing it —\n\
             would consume it twice (a double close). Mark the parameter %1 to take\n\
             ownership (the caller then gives it up), or only borrow it (§2)."
        }
        "AX0100" => {
            "AX0100 — syntax error. The parser could not recognize the\n\
             construct. Check parentheses, '=' and indentation."
        }
        "AX0003" => {
            "AX0003 — sub-arena escape. A value allocated in a sub-arena\n\
             (allocateCell sub) cannot be returned from withSubArena — on reset\n\
             the sub-arena's RAM is reclaimed and the value would dangle. Move it\n\
             to the parent arena before the reset with 'promote parent value' (§3)."
        }
        "AX0004" => {
            "AX0004 — use-after-move. Once you move ownership of a %1 (consume:\n\
             a %1 argument, %1 field, or return), you cannot read or consume it\n\
             again. Reading BEFORE consuming is free; reading AFTER is an error (§2)."
        }
        "AX0005" => {
            "AX0005 — use-after-release of an arena mark. 'arena_release mark'\n\
             reclaims everything allocated after 'arena_mark'; using one of those\n\
             values after the release is an error (the memory is already reclaimed).\n\
             Consume it before the release, or don't allocate it under the mark\n\
             (§3, Listing 3.6)."
        }
        "AX0006" => {
            "AX0006 — write through a %0.5 half. 'split' divides a %1 into two\n\
             shared-read %0.5 halves; a half can only be read, never written. To\n\
             recover write access, recombine the two halves with 'join a b' (which\n\
             returns the %1) (§2, Listing 2.3)."
        }
        "AX0101" => {
            "AX0101 — name not found. The identifier is not in scope\n\
             (not a parameter, local, top-level function, nor a builtin)."
        }
        "AX0200" => {
            "AX0200 — type mismatch. Unification (HM inference, Algorithm W)\n\
             failed: two types that would have to be equal are not. Check the\n\
             signatures and the arguments of applications (§16)."
        }
        "AX0201" => {
            "AX0201 — infinite type (occurs-check). Unification would require a\n\
             recursive type (a variable occurring inside the type it would be bound\n\
             to), which HM inference rejects."
        }
        "AX0300" => {
            "AX0300 — channel operation does not follow the session type. 'send'\n\
             requires an endpoint at 'Send', 'recv' at 'Recv', 'close' at 'End', and\n\
             the label of 'select' must belong to the 'Select'. Protocol fidelity is\n\
             checked statically (§6)."
        }
        "AX0301" => {
            "AX0301 — incomplete session protocol. An endpoint must be carried all\n\
             the way to 'close' (or consumed by 'offer'/'cancel'); dropping it\n\
             midway leaves the protocol unfinished (§6)."
        }
        "AX0302" => {
            "AX0302 — endpoint escape from the 'bound' nursery. Endpoints are born\n\
             confined to the 'bound' so the communication graph is a tree\n\
             (deadlock-freedom, §9); they cannot be returned from the block. Consume\n\
             them inside (close/send/recv). It is the analog of arena escape (AX0003)."
        }
        "AX0303" => {
            "AX0303 — external choice ('Offer') without the 'Closed' branch. Every\n\
             '&' must offer 'Closed' — the label that Linear Unwinding sends when\n\
             cancelling (§7); without it, cancellation of a panicking peer would go\n\
             unhandled."
        }
        "AX0304" => {
            "AX0304 — non-exhaustive 'case offer c'. A 'case' over an external choice\n\
             must handle ALL branches the 'Offer' provides (including 'Closed').\n\
             Add an arm for each label (§6/§7)."
        }
        "AX0305" => {
            "AX0305 — the 'spawn' closure captures an endpoint from outside. A\n\
             spawned child communicates with the parent only through its endpoint\n\
             parameter (parent↔child edge); capturing outside channels could form a\n\
             cycle → deadlock. The topology must be a tree (§9)."
        }
        "AX0400" => {
            "AX0400 — instance of an unknown class. 'instance C T' requires class\n\
             'C' to have been declared with 'class C a where …'. Check the spelling\n\
             of the class name."
        }
        "AX0401" => {
            "AX0401 — incomplete instance: a class method is not implemented.\n\
             An 'instance C T' must implement ALL methods declared in 'class C'\n\
             (there are no default methods yet)."
        }
        "AX0402" => {
            "AX0402 — the instance implements a method the class does not declare.\n\
             Only the methods of 'class C' may appear in an 'instance C T'. Check\n\
             the name, or add the method signature to the class."
        }
        "AX0403" => {
            "AX0403 — duplicate instance (incoherence). There can be only ONE\n\
             'instance C T' for each (class, type) pair, otherwise method resolution\n\
             would be ambiguous. Remove the repeated instance."
        }
        "AX0404" => {
            "AX0404 — method over a concrete type without an instance. A class\n\
             method used over a type T requires 'instance C T', and so does a call\n\
             to a constrained function ('elemBy :: Eq a => …' at T needs 'Eq T').\n\
             Declare the missing instance (or 'deriving (C)'), or use a type that\n\
             already has one (use-site constraint checking)."
        }
        "AX0405" => {
            "AX0405 — method used over a polymorphic type without a constraint. If a\n\
             function applies a class-C method to a value of generic type 'a', its\n\
             signature must declare 'C a =>' (otherwise there is no guarantee an\n\
             instance exists at the call site)."
        }
        "AX0406" => {
            "AX0406 — ambiguous type. A class method is used at a type with a part\n\
             nothing in the program fixes (`show (replicate 2 [])`: a list of lists\n\
             of what?), so no instance can be chosen for it. Give the value a type: a\n\
             signature on the binding or a typed helper (`emptyInts :: List Int`)."
        }
        "AX0202" => {
            "AX0202 — non-exhaustive patterns. A `case` does not cover every\n\
             constructor of the scrutinee's type (or lacks a catch-all `_` for an\n\
             open/large domain like Int). Add the missing arms, or a wildcard\n\
             `_ -> …`. Non-exhaustiveness is an error: there is no runtime\n\
             'pattern match failure' fallback (§ exhaustiveness)."
        }
        "AX0008" => {
            "AX0008 — FFI in a program built without it. With `--no-ffi`, or the\n\
             pragma `{-# NO_FFI #-}` in the main file, no file of the program may\n\
             declare a `foreign` import or `foreign struct`, read or write C memory\n\
             at an address (`peekAddr*`/`pokeAddr*`) or make a pointer from an\n\
             integer (`intToPtr`): everything it runs is then checked by Axión\n\
             (the runtime aside). Axión's `forbid(unsafe_code)`. `axionc --emit ffi`\n\
             lists the boundary of a program that has one."
        }
        "AX0206" => {
            "AX0206 — no such field. A record construction (`C { x = 1 }`) or update\n\
             (`c { x = 1 }`) names a field the record's type does not have — often a\n\
             field of another record. Name a field of that record, or update the\n\
             record that has it (`(inner c) { x = 1 }`). Accepted before: the value\n\
             was written into whatever slot the field has in its own record."
        }
        "AX0203" => {
            "AX0203 — unreachable pattern (warning). An arm can never match because\n\
             an earlier arm (a catch-all `_`, or a subsuming/duplicate pattern)\n\
             already covers it. Remove it or reorder the arms."
        }
        "AX0411" => {
            "AX0411 — cannot derive that class. `deriving (…)` named a class the\n\
             compiler cannot derive (only Eq, Ord, Show — incl. 1-parameter\n\
             parametric types natively). Write the instance by hand, or drop it\n\
             from the `deriving` list."
        }
        "AX0500" => {
            "AX0500 — declaration exceeds the module's LEVEL ceiling. `{-# LEVEL Ln #-}`\n\
             caps what each declaration may WRITE (its own multiplicities, level-\n\
             defining types, and builtins), on the L0–L3 progressive-disclosure scale\n\
             (§8): L0 plain strict-Haskell, L1 linear resources/arenas, L2 channels/\n\
             session types, L3 Trit/coupling. The ceiling only TIGHTENS and governs\n\
             what a decl writes, NOT what it calls — an L0 module may still depend on\n\
             an L3 library. Raise the ceiling, or drop the higher-level feature."
        }
        "AX0204" => {
            "AX0204 — a `case` with string-literal patterns is malformed. String\n\
             patterns are never exhaustive on their own, so such a `case` must be a\n\
             run of `\"lit\" -> …` arms followed by exactly one catch-all (`_` or a\n\
             variable); a constructor pattern mixed in, or an arm after the catch-all,\n\
             is rejected. (String `case`s desugar to an `if`-chain over `==`.)"
        }
        "AX0900" => {
            "AX0900 — could not import module. The imported module file was not\n\
             found or could not be read. Check the module name, the file path, and\n\
             the search roots."
        }
        "AX0901" => {
            "AX0901 — lex error in an imported module. The imported file itself does\n\
             not tokenize (a stray character or malformed literal there). Fix the\n\
             imported module; the error location points into it."
        }
        "AX0920" => {
            "AX0920 — an effectful value (a command run, a filesystem mutation, a\n\
             stdin read, process exit, console output, or a call to a `foreign`\n\
             import not declared `foreign pure` — directly or through a function\n\
             that makes one) is bound in a `where` clause but never used. `where` bindings are demand-evaluated, so an\n\
             unreferenced one is dropped and its EFFECT NEVER RUNS — silently, because\n\
             Axion types effects as ordinary String/Int values. Move the call into a\n\
             `do` block (or a `let` in the function body), which is evaluated strictly\n\
             and in order."
        }
        "AX0921" => {
            "AX0921 — a String built one step at a time with `++` (warning). A String\n\
             is one flat block, so `a ++ b` copies both strings. A function whose result is\n\
             `++` around a call to itself (`x ++ f rest`), or that calls itself with\n\
             `acc ++ x`, copies everything built so far at every step: its time grows with\n\
             the square of the result's length. Collect the pieces in a `List String` (a\n\
             list `++` copies only its left list's cells) and join them once with\n\
             `strConcat` (or `strJoin sep`), which costs the length of the result."
        }
        "AX0922" => {
            "AX0922 — a `let` whose name is never used, bound to an effect (hint). The\n\
             effect runs (a `let` is strict, in order), so nothing is lost: the name only\n\
             stands in for an order. A `do` block states it directly, in any function and at\n\
             any type: one effect per line, `x <- e` for a result that is used, the last line\n\
             is the value; `if … then do … else do …` lines `else` up under the `if`. A name\n\
             starting with `_` is not reported. Shown by `--check` and the editor, not when\n\
             a program runs."
        }
        "AX0914" => {
            "AX0914 — this `Array` operation cannot be compiled natively. A native\n\
             Array of heap values (String, Integer, List, tuple, a `data` value with\n\
             fields) owns its elements: `newArray` and `setArray` store copies,\n\
             `getArray` returns a copy, `setArray` frees the element it replaces, and\n\
             dropping the array frees every element. That needs the element's concrete\n\
             type at the operation itself. A generic function with a signature\n\
             (`fill :: Int -> a -> Array a`) is cloned at each heap type it is used at, so\n\
             that works. It is refused when the element cannot be copied (a closure, an\n\
             Array, a Buffer or a handle, or a type holding one), or when the type is only\n\
             known through a generic function WITHOUT a signature, or one still generic\n\
             where it is called. Keep such values in a List, or give the function a\n\
             signature. Scalar\n\
             elements (Int, Float, Bool, Char, field-less `data`) are stored as is. The\n\
             interpreter runs the program unchanged."
        }
        "AX0700" => {
            "AX0700 — a function declared total may not terminate. `{-# TOTAL f #-}` asks\n\
             the compiler to prove that every recursive call makes something smaller: a\n\
             value a pattern took apart, or an Int that is >= 0 at the call and decreases\n\
             (`n - 1` with `n > 0` known), or counts up to a bound (`i + 1` with `i < n`, or\n\
             `i < strLen s`, `i < lenArray a`). Mutual recursion and lexicographic orders\n\
             (Ackermann) are found automatically. `i <= n` then `i + 1` is refused: it\n\
             never stops when n is the largest Int. See docs/totality.md."
        }
        "AX0701" => {
            "AX0701 — a function declared total may fail at run time: a pattern match or\n\
             clause list that does not cover every value (nested patterns included), guards\n\
             that may all fail, an array access or SIMD lane not proven in range, a division\n\
             whose divisor may be zero, or a built-in that does not return normally\n\
             (`exitWith`, an FFI call). Guard the operation (`if b == 0 then … else a `div` b`,\n\
             `if i >= 0 && i < lenArray a then …`) or cover the missing patterns."
        }
        "AX0702" => {
            "AX0702 — a function declared total calls one that is not. Everything a total\n\
             function uses must be total too; the message says why the callee is not.\n\
             Declare the callee total to see its own errors."
        }
        "AX0703" => {
            "AX0703 — a name in `{-# TOTAL … #-}` is not a top-level function of this module."
        }
        "AX0704" => {
            "AX0704 — a function declared `{-# PURE f #-}` has an effect: it calls, directly or\n\
             through the functions it calls by name, an effect (output, a command, a file\n\
             written, exit, a socket, raw C memory, a `foreign` import not declared\n\
             `foreign pure`), a read of the world (`getEnv`, `readFile`, `getArgs`, `randHex`,\n\
             ...), a channel, session or task, or a `Buffer` written in place. The message\n\
             gives the path (`f -> g -> rand`). A class method reaches what any of its\n\
             instances reaches. A function given as an argument (`map f xs`) is the caller's:\n\
             a caller passing an effectful one has that effect. Do the effect in the caller\n\
             and pass the result in. See docs/by-example.md section 18."
        }
        "AX0705" => {
            "AX0705 — a name in `{-# PURE … #-}` is not a top-level function of this file.\n\
             `{-# PURE module #-}` declares every function of the file pure."
        }
        "AX0706" => {
            "AX0706 — a `where` value (a `where` definition without parameters) has an effect\n\
             and is used in a way that makes when it happens depend on the path taken: in a\n\
             branch and again after it, in a guard and its result, inside a lambda or a local\n\
             function, or by another `where` definition and again. A `where` value is\n\
             evaluated at its first use and kept (docs/spec.md R22). Bind it with `let`, or\n\
             `x <- …` in a `do`, where it is evaluated once at that point, or make it a\n\
             function and call it at each place. Used once, or several times on one path, it\n\
             is fine."
        }
        "AX0603" => {
            "AX0603 — a malformed contract. Write\n\
             \n\
             \x20   {-# CONTRACT f requires <predicate> ensures <predicate> #-}\n\
             \n\
             for a top-level function `f` with a type signature, at most one contract per\n\
             function, with any number of `requires`/`ensures` clauses. The predicates are\n\
             those of refinements (AX0601). A contract is proven where it can be and checked\n\
             at run time where it cannot; `--emit contracts` shows which. See\n\
             docs/contracts.md."
        }
        "AX0800" => {
            "AX0800 — a `parFor` kernel has an effect. `parFor a k` replaces every\n\
             element `i` of `a` by `k i a[i]` on several threads at once, in no fixed\n\
             order, so the result is the same as a sequential loop only if the kernel\n\
             just computes: it may read what it captures and allocate, but not do I/O,\n\
             exit, use channels or sessions, start tasks, or write a Buffer or an arena\n\
             in place. The check looks into the kernel and every function it calls by\n\
             name. Compute the values with `parFor`, then do the effects after it.\n\
             See docs/parallel.md."
        }
        "AX0801" => {
            "AX0801 — `parFor` is used without both of its arguments (as a value, or\n\
             partially applied). Its kernel has to be visible where it is called, so\n\
             that it can be checked for effects (AX0800): write `parFor a (\\i x -> …)`\n\
             or `parFor a kernel`. See docs/parallel.md."
        }
        "AX0916" => {
            "AX0916 — `main` cannot be compiled natively. A native build compiles `main`\n\
             and every function it calls; one of them is outside the native subset. The\n\
             message shows the chain of calls from `main` to that function and why it\n\
             is outside: no signature and no single concrete type (give it one), a type\n\
             native code does not represent, or a class method used at a type with no\n\
             instance (a tuple has no `Eq`/`Ord`). The interpreter runs the program."
        }
        "AX0917" => {
            "AX0917 — there is no `main` to compile. A native build starts at\n\
             `main :: IO ()` (or `main :: Int`). A file without one is a library: import\n\
             it from a program."
        }
        "AX0918" => {
            "AX0918 — a construct the native backends do not compile yet: a session value\n\
             outside the native subset, or fractional ownership (`split` into `%0.5`\n\
             halves). The interpreter runs the program."
        }
        "AX0915" => {
            "AX0915 — a SIMD vector cannot go here natively. A vector (F64x2, F64x4,\n\
             I64x2, I64x4) is a plain value, but a native build keeps it in vector\n\
             registers rather than in the 64-bit slot every other value uses. So it can\n\
             be a variable, a parameter, a result, loop state or the result of an\n\
             `if`/`case`, but not a field of a tuple, record or constructor (nor a list\n\
             element), a closure capture, an argument or result of a function value, or\n\
             the result of `main`. Store its lanes instead (`storeF64x4` into an\n\
             `Array Float`, or the Floats themselves). The interpreter runs the program\n\
             unchanged. See docs/simd.md."
        }
        _ => return None,
    };
    Some(text)
}

fn print_usage() {
    eprintln!(
        "axionc — the Axion compiler\n\n\
         usage:\n  \
         axionc <file.axi>              compile and run\n  \
         axionc --check <file>          compile only (parse + typecheck + Auto-Drop)\n  \
         axionc --emit json <file>      diagnostics as JSON\n  \
         axionc --emit drops <file>     'free's inserted by Auto-Drop\n  \
         axionc --emit inplace <file>   in-place updates (Linear Elision)\n  \
         axionc --emit arenas <file>    NLL reset points of sub-arenas (static)\n  \
         axionc --emit ownership <file> each heap value: created, lent, moved, copied (why), freed\n  \
         axionc --emit core <file>      Axion Core IR (ANF) — the shared lowering\n  \
         axionc --emit verify <file>    drop-balance verifier: prove no double-free/UAF\n  \
         axionc --emit contracts <file> each contract obligation: proven, or checked at run time\n  \
         axionc --emit sct-certs <file> totality's size-change certificates (Lean, AxionSct)\n  \
         axionc --emit cover-certs <file> totality's pattern-coverage certificates (Lean, AxionCover)\n  \
         axionc --emit extract-tags <f> ownership tags on heap-field case-extractions (report)\n  \
         axionc --emit arg-modes <f>  each heap parameter as the checker, lowering and verifier see it (report)\n  \
         axionc --emit tag-check <file> second-opinion tag-checker: double-free report (non-gating)\n  \
         axionc --emit ffi <file>       every FFI import and call site: C symbol, ownership, effects\n  \
         axionc --emit clif <file>      Cranelift IR of the Int core (--dev backend)\n  \
         axionc --emit llvm <file>      LLVM IR of the Int core (--release backend)\n  \
         axionc --backend cranelift <f> JIT-compile and run main :: Int (--dev)\n  \
         axionc --release <file>        compile with clang -O2 and run (--release)\n  \
         axionc -o <exe> <file>         compile to a standalone executable (implies --release)\n  \
         axionc --no-verify <file>      skip the default-on drop-balance safety gate\n  \
         axionc --allow-leaks <file>    permit leaks (AX0911); still gate on corruption\n  \
         axionc --certified --release <file>  native build that MUST pass the verifier (no bypass), stamped\n  \
         axionc --no-ffi <file>         refuse `foreign`, raw C memory and `intToPtr` in every file (AX0008)\n  \
         axionc --explain AX0001        explain an error code"
    );
}

#[cfg(test)]
mod span_band_tests {
    use super::*;

    /// A user call placed at the same byte offsets as a prelude call must not share its
    /// span-keyed result type. `length`'s recursive `length ys` (an `Int`) used to pick up the
    /// type of a user `range 2 2` (`List Int`) sitting at those offsets, so the native build
    /// dropped the count as a list and crashed.
    #[test]
    fn prelude_spans_do_not_collide_with_user_spans() {
        let needle = "Cons y ys -> 1 + length ys";
        let off =
            PRELUDE.find(needle).expect("prelude `length`") + needle.len() - "length ys".len();
        let pre = "main :: IO ()\nmain = putStrLn (show (length (map fromInt (";
        let pad = off - pre.len() - 4;
        let src = format!("-- {}\n{pre}range 2 2))))\n", "x".repeat(pad));
        assert_eq!(src.get(off..off + 9), Some("range 2 2"));
        let mut diags = Diagnostics::default();
        let (module, analysis) = compile_front(&src, "band.axi", &mut diags);
        assert!(module.is_some(), "{diags:?}");
        let user = analysis.makecon_tys.get(&(off, off + 9));
        assert!(
            matches!(user, Some(ast::Type::App(..))),
            "user `range 2 2`: {user:?}"
        );
        let d = diag::PRELUDE_SPAN_BAND * diag::CLONE_SPAN_STRIDE;
        let prel = analysis.makecon_tys.get(&(off + d, off + 9 + d));
        assert!(
            matches!(prel, Some(ast::Type::Con(n)) if n == "Int"),
            "prelude `length ys`: {prel:?}"
        );
    }
    /// Derived instances are parsed from generated source at offset 0; in the user's band a
    /// derived method's call shared its span-keyed result type with the user call at the same
    /// offsets (a `map` over Strings was then dropped as a bare list, leaking its elements).
    #[test]
    fn derived_instance_spans_have_their_own_band() {
        let src =
            "data Color = Red | Green deriving (Eq, Show)\nmain :: IO ()\nmain = putStrLn \"x\"\n";
        let lines = LineMap::new(src);
        let tokens = lexer::lex(src).expect("lex");
        let mut module = parser::parse_module(&layout::layout(&tokens, &lines)).expect("parse");
        let mut diags = Diagnostics::default();
        derive_instances(&mut module, &mut diags);
        assert!(!module.instances.is_empty(), "{diags:?}");
        for i in &module.instances {
            for f in &i.methods {
                assert_eq!(
                    f.span.0 / diag::CLONE_SPAN_STRIDE,
                    diag::DERIVED_SPAN_BAND,
                    "{}",
                    f.name
                );
            }
        }
    }
}
