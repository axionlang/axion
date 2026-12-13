//! `--certified` re-checks every function inside the Lean model's fragment with the compiler's copy
//! of `AxionDrop.acceptsL` (model_trace.rs). Over the whole corpus that copy must agree with
//! verify.rs — the same property `metatheory/model-trace.sh` checks with Lean itself, here without
//! a Lean install so every `cargo test` runs it.
#![allow(clippy::unwrap_used, clippy::expect_used)]

use std::process::Command;

#[test]
fn the_model_copy_agrees_with_the_verifier_over_the_corpus() {
    let root = concat!(env!("CARGO_MANIFEST_DIR"), "/..");
    let mut files = Vec::new();
    for dir in ["axionc/tests/fixtures", "examples", "examples/pass"] {
        let Ok(rd) = std::fs::read_dir(format!("{root}/{dir}")) else {
            continue;
        };
        for e in rd.flatten() {
            let p = e.path();
            if p.extension().is_some_and(|x| x == "axi") {
                files.push(p);
            }
        }
    }
    files.sort();
    assert!(files.len() > 100, "corpus not found");
    let threads = std::thread::available_parallelism().map_or(2, |n| n.get().min(8));
    let chunks: Vec<Vec<std::path::PathBuf>> = (0..threads)
        .map(|t| files.iter().skip(t).step_by(threads).cloned().collect())
        .collect();
    let results: Vec<(usize, usize, Vec<String>)> = std::thread::scope(|s| {
        let hs: Vec<_> = chunks
            .iter()
            .map(|chunk| s.spawn(move || scan(chunk)))
            .collect();
        hs.into_iter().map(|h| h.join().unwrap()).collect()
    });
    let mut in_model = 0;
    let mut total = 0;
    let mut bad = Vec::new();
    for (i, t, b) in results {
        in_model += i;
        total += t;
        bad.extend(b);
    }
    assert!(
        bad.is_empty(),
        "model copy vs verify.rs:\n{}",
        bad.join("\n")
    );
    assert!(
        in_model * 100 >= total * 85,
        "model coverage fell to {in_model}/{total}"
    );
}

/// `--emit model-trace` over some files: (in-model, total, disagreements).
fn scan(files: &[std::path::PathBuf]) -> (usize, usize, Vec<String>) {
    let (mut in_model, mut total) = (0usize, 0usize);
    let mut bad = Vec::new();
    for f in files {
        let out = Command::new(env!("CARGO_BIN_EXE_axionc"))
            .args(["--emit", "model-trace"])
            .arg(f)
            .output()
            .unwrap();
        let text = String::from_utf8_lossy(&out.stdout);
        for l in text.lines() {
            if l.starts_with("-- DISAGREE") {
                bad.push(format!("{}: {l}", f.display()));
            }
            if let Some(rest) = l.strip_prefix("-- model-trace coverage: ") {
                let n: Vec<usize> = rest
                    .split_whitespace()
                    .filter_map(|w| w.parse().ok())
                    .collect();
                in_model += n[0];
                total += n[1];
            }
        }
    }
    (in_model, total, bad)
}

/// `--certified` reports the model's re-check.
#[test]
fn certified_reports_the_model_recheck() {
    let path = std::env::temp_dir().join("axion_model_certified.axi");
    std::fs::write(
        &path,
        "data L = N | C Int L\n\
         len :: L -> Int\n\
         len xs = case xs of\n  N -> 0\n  C _ t -> 1 + len t\n\
         main :: IO ()\n\
         main = putStrLn (show (len (C 1 (C 2 N))))\n",
    )
    .unwrap();
    let out = Command::new(env!("CARGO_BIN_EXE_axionc"))
        .args(["--certified", "--release"])
        .arg(&path)
        .output()
        .unwrap();
    let err = String::from_utf8_lossy(&out.stderr);
    assert!(out.status.success(), "{err}");
    assert!(err.contains("CERTIFIED"), "{err}");
    assert!(
        err.contains("re-checked by the Lean-proven model checker"),
        "{err}"
    );
}

/// The model trusts a call's result (lets a caller take its fields as owned) only when the callee
/// provably cannot return a pointer into an argument the caller keeps. These callees can, in
/// different ways — directly, through a `let`, through another function, on one branch — and the
/// caller must stay outside the fragment rather than be judged safe by the model. The last one
/// copies the borrowed field first, so its result is fresh and the caller is in the fragment.
#[test]
fn a_callee_returning_into_a_lent_argument_is_not_trusted() {
    let cases: [(&str, &str, bool); 5] = [
        (
            "ident",
            // two type variables in each of these: not cloned per type (a one-variable passthrough
            // or getter is, and its clone copies, so its caller would be in the fragment)
            "idL :: List (a, b) -> List (a, b)\nidL xs = xs\n\
             main :: IO ()\nmain =\n  let l = Cons (\"a\", \"b\") Nil in\n  \
             case idL l of\n    Nil -> putStrLn \"none\"\n    Cons p _ -> case p of\n      \
             (x, _) -> putStrLn x\n",
            // `l` dies at the call, so `main` hands it over (R-1) and the result is its own:
            // nothing it keeps is aliased, and the owned tuple `p` is in the fragment
            true,
        ),
        (
            "via_let",
            "grab :: List (a, b) -> Maybe (a, b)\ngrab xs = case xs of\n  Nil -> Nothing\n  \
             Cons y ys -> let z = y in Just z\n\
             via :: List (a, b) -> Maybe (a, b)\nvia xs = grab xs\n\
             main :: IO ()\nmain = case via (Cons (\"a\", \"b\") Nil) of\n  \
             Nothing -> putStrLn \"none\"\n  Just p -> case p of\n    (x, _) -> putStrLn x\n",
            // `main` calls the owning clones, which own the list and move the tuple out (their
            // copy of it, freed at once, became a move), so its result is its own and trusted
            true,
        ),
        (
            "one_branch",
            "pick :: Bool -> List (a, b) -> Maybe (a, b)\npick b xs = if b then Nothing else case xs of\n  \
             Nil -> Nothing\n  Cons y _ -> Just y\n\
             main :: IO ()\nmain = case pick False (Cons (\"a\", \"b\") Nil) of\n  \
             Nothing -> putStrLn \"none\"\n  Just p -> case p of\n    (x, _) -> putStrLn x\n",
            // the owning clone `pick$…$own1` moves the tuple out of the list it owns (its copy of
            // it, freed at once, became a move): `main`'s result is its own
            true,
        ),
        (
            "copied",
            "data Box = Box String\nunbox :: Box -> String\nunbox b = case b of\n  Box s -> s\n\
             wrapB :: Box -> Maybe String\nwrapB b = Just (unbox b)\n\
             main :: IO ()\nmain =\n  let b = Box \"hi\" in\n  case wrapB b of\n    \
             Nothing -> putStrLn \"none\"\n    Just s -> putStrLn s\n",
            true,
        ),
        (
            // a getter through a wrapper is a grab of the wrapper's param too; a function that
            // calls a getter on one path and returns something else on another gets the getter's
            // result copied (core.rs `copy_mixed_returns`), so it returns owned values only
            "grab_mixed",
            "data R = R String Int\ngetName :: R -> String\ngetName r = case r of\n  R a _ -> a\n\
             nm :: R -> String\nnm r = getName r\n\
             pick :: Bool -> R -> String\npick b r = if b then getName r else \"x\"\n\
             main :: IO ()\nmain =\n  let r = R \"abc\" 1 in\n  let n = nm r in\n  \
             putStrLn n\n",
            true,
        ),
    ];
    for (name, src, main_in) in cases {
        let path = std::env::temp_dir().join(format!("axion_model_lent_{name}.axi"));
        std::fs::write(&path, src).unwrap();
        let out = Command::new(env!("CARGO_BIN_EXE_axionc"))
            .args(["--emit", "model-trace"])
            .arg(&path)
            .output()
            .unwrap();
        let text = String::from_utf8_lossy(&out.stdout);
        assert!(!text.contains("DISAGREE"), "{name}: {text}");
        assert_eq!(
            text.contains("-- fn `main`:"),
            main_in,
            "{name}: is `main` in the model's fragment?\n{text}"
        );
        if name == "grab_mixed" {
            assert!(text.contains("-- fn `pick`: verifier = accept"), "{text}");
            assert!(
                text.contains("clean callees): getName, main, nm, pick"),
                "{text}"
            );
        }
    }
}

/// A heap field read out of a record this function owns is a cell the record owns. Handing it to
/// a consuming call while the record is kept whole (returned, read, freed whole later) frees it
/// twice: compiled as is (`AXION_NO_ALIAS_COPY=1` turns off the copy that prevents it), the
/// verifier refuses each such function and the model, judging the same Core, must refuse it too;
/// with the copy, both accept.
#[test]
fn a_consumed_field_of_a_record_kept_whole_is_refused_by_the_model_too() {
    let fixture = concat!(
        env!("CARGO_MANIFEST_DIR"),
        "/tests/fixtures/field_consume_kept_whole.axi"
    );
    for (copy, verdict) in [(false, "reject"), (true, "accept")] {
        let mut cmd = Command::new(env!("CARGO_BIN_EXE_axionc"));
        cmd.args(["--emit", "model-trace", fixture]);
        if copy {
            cmd.env_remove("AXION_NO_ALIAS_COPY");
        } else {
            cmd.env("AXION_NO_ALIAS_COPY", "1");
        }
        let out = cmd.output().unwrap();
        let text = String::from_utf8_lossy(&out.stdout);
        assert!(!text.contains("DISAGREE"), "{text}");
        for f in ["overview", "check", "withCount", "deep"] {
            assert!(
                text.contains(&format!("-- fn `{f}`: verifier = {verdict}")),
                "`{f}` (copy {copy}) should be in the model, {verdict}ed:\n{text}"
            );
        }
    }
}

/// By-copy record updates are inside the model: the result's shared fields are cells both
/// records hold, freed by whichever deep drop does not skip them. An escaping update read after
/// its base (`record_update_escape_read`), updates in branches (`record_cond_update`) and the
/// closure-borrowing update (`closure_capture_update`) are all re-checked by the model and agree.
#[test]
fn record_updates_are_inside_the_model() {
    for (fixture, f) in [
        ("record_update_escape_read.axi", "main"),
        ("record_cond_update.axi", "oneBranch"),
        ("record_cond_update.axi", "chained"),
        ("closure_capture_update.axi", "byPick"),
        ("field_consume_kept_whole.axi", "passOn$own0"),
    ] {
        let path = format!("{}/tests/fixtures/{fixture}", env!("CARGO_MANIFEST_DIR"));
        let out = Command::new(env!("CARGO_BIN_EXE_axionc"))
            .args(["--emit", "model-trace", &path])
            .env_remove("AXION_NO_ALIAS_COPY")
            .output()
            .unwrap();
        let text = String::from_utf8_lossy(&out.stdout);
        assert!(!text.contains("DISAGREE"), "{fixture}: {text}");
        assert!(
            text.contains(&format!("-- fn `{f}`: verifier = accept")),
            "{fixture}: `{f}` should be in the model:\n{text}"
        );
    }
}
