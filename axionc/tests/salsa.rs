//! Tests for the salsa incremental engine (§8). Built only under `--features salsa`.
#![cfg(feature = "salsa")]
#![allow(clippy::unwrap_used, clippy::expect_used, let_underscore_drop)]

use std::sync::{Arc, Mutex};

use axionc::db::{self, AxionDb};

mod common;

/// How many times the `parse` query actually executed (a `WillExecute` event for
/// the `parse` tracked fn), per the event log.
fn parse_runs(log: &Arc<Mutex<Vec<String>>>) -> usize {
    log.lock()
        .unwrap()
        .iter()
        .filter(|e| e.contains("WillExecute") && e.contains("parse"))
        .count()
}

#[test]
fn unchanged_text_reuses_the_memoized_parse() {
    let log = Arc::new(Mutex::new(Vec::new()));
    let mut db = AxionDb::with_event_logger(Arc::clone(&log));

    let file = db.set_file("/mem.axi", "main :: Int\nmain = 0\n".to_string());
    let _ = db::diagnostics_of(&db, file);
    let after_first = parse_runs(&log);
    assert_eq!(after_first, 1, "first query should parse once");

    // Re-setting IDENTICAL text is a no-op (set_file skips it), so re-querying must
    // NOT re-parse — this is the memoization.
    let file = db.set_file("/mem.axi", "main :: Int\nmain = 0\n".to_string());
    let _ = db::diagnostics_of(&db, file);
    assert_eq!(
        parse_runs(&log),
        after_first,
        "unchanged text must reuse the memoized parse"
    );

    // Editing the text bumps the input revision, so parse re-executes.
    let file = db.set_file("/mem.axi", "main :: Int\nmain = 1\n".to_string());
    let _ = db::diagnostics_of(&db, file);
    assert!(
        parse_runs(&log) > after_first,
        "a real edit must re-run parse"
    );
}

fn fixture(name: &str) -> String {
    format!("{}/tests/fixtures/{name}", env!("CARGO_MANIFEST_DIR"))
}

/// How many times the per-declaration `check_decl` query executed.
fn check_runs(log: &Arc<Mutex<Vec<String>>>) -> usize {
    log.lock()
        .unwrap()
        .iter()
        .filter(|e| e.contains("WillExecute") && e.contains("check_decl"))
        .count()
}

#[test]
fn editing_one_body_rechecks_only_that_declaration() {
    let log = Arc::new(Mutex::new(Vec::new()));
    let mut db = AxionDb::with_event_logger(Arc::clone(&log));

    // Three declarations; g is in the MIDDLE.
    let v1 = "f :: Int -> Int\nf x = x\n\ng :: Int -> Int\ng y = y\n\nmain :: Int\nmain = 0\n";
    let file = db.set_file("/two.axi", v1.to_string());
    let _ = db::diagnostics_of(&db, file);
    let after_first = check_runs(&log);
    assert!(
        after_first >= 2,
        "first run should check every declaration (>=2 incl. prelude), got {after_first}"
    );

    // Edit g's body with a LENGTH-CHANGING edit. Thanks to the relative-offset
    // normalization, `main` (which shifts in the file) has an unchanged normalized
    // body and is reused; `f` (before g) is unchanged. Only g re-checks.
    let v2 =
        "f :: Int -> Int\nf x = x\n\ng :: Int -> Int\ng y = y + 1234\n\nmain :: Int\nmain = 0\n";
    let file = db.set_file("/two.axi", v2.to_string());
    let _ = db::diagnostics_of(&db, file);
    let delta = check_runs(&log) - after_first;
    assert_eq!(
        delta, 1,
        "a length-changing edit to a middle declaration must re-check exactly one, re-checked {delta}"
    );
}

/// How many times the per-declaration `infer_decl` query executed.
fn infer_runs(log: &Arc<Mutex<Vec<String>>>) -> usize {
    log.lock()
        .unwrap()
        .iter()
        .filter(|e| e.contains("WillExecute") && e.contains("infer_decl"))
        .count()
}

#[test]
fn editing_one_isolated_body_reinfers_only_that_declaration() {
    let log = Arc::new(Mutex::new(Vec::new()));
    let mut db = AxionDb::with_event_logger(Arc::clone(&log));

    // Two isolated functions: annotated, calling only builtins.
    let v1 =
        "f :: Int -> Int\nf x = x + 1\n\ng :: Int -> Int\ng y = y + 2\n\nmain :: Int\nmain = 0\n";
    let file = db.set_file("/iso.axi", v1.to_string());
    let _ = db::diagnostics_of(&db, file);
    let after_first = infer_runs(&log);
    assert!(
        after_first >= 2,
        "first run infers each isolated decl, got {after_first}"
    );

    // Edit g's body with a LENGTH-CHANGING edit. The relative-offset normalization
    // keeps `main`'s normalized body identical despite its shift in the file, so it
    // is reused; only g re-infers.
    let v2 = "f :: Int -> Int\nf x = x + 1\n\ng :: Int -> Int\ng y = y + 999999\n\nmain :: Int\nmain = 0\n";
    let file = db.set_file("/iso.axi", v2.to_string());
    let _ = db::diagnostics_of(&db, file);
    assert_eq!(
        infer_runs(&log) - after_first,
        1,
        "a length-changing edit to a middle isolated body must re-infer exactly one declaration"
    );
}

/// A stable, order-independent key for one diagnostic: (code, first-label span,
/// message). Lets us compare the engine's diagnostic SET to whole-module's.
fn keys(diags: &[axionc::Diagnostic]) -> Vec<(String, usize, usize, String)> {
    let mut out: Vec<_> = diags
        .iter()
        .map(|d| {
            let (s, e) = d.labels.first().map_or((0, 0), |l| (l.start, l.end));
            (d.code.clone(), s, e, d.message.clone())
        })
        .collect();
    out.sort();
    out
}

#[test]
fn engine_diagnostics_match_whole_module() {
    // The correctness gate for per-declaration inference: for every fixture, the
    // salsa engine's diagnostics (isolated per-decl inference + residual + per-decl
    // linearity + whole-module checks) must equal whole-module `compile_front`
    // EXACTLY — otherwise the isolation predicate is unsound.
    let files = common::axi_files(&["tests/fixtures"], &[]);
    common::par_map(&files, |path| {
        let p = path.to_str().unwrap();
        let src = std::fs::read_to_string(path).unwrap();

        let whole = axionc::compile_diagnostics(&src, p);

        let mut db = AxionDb::default();
        let file = db.set_file(p, src);
        let engine = db::diagnostics_of(&db, file);

        assert_eq!(
            keys(&whole),
            keys(&engine),
            "engine diagnostics diverge from whole-module for {p}"
        );
    });
    let checked = files.len();
    assert!(
        checked > 20,
        "expected to exercise many fixtures, got {checked}"
    );
}

#[test]
fn lending_hof_calls_agree_between_engine_and_batch() {
    // A higher-order call lends a variable when its closure is a monomorphic function consuming
    // nothing (`ast::Lends`): the batch build checks the specialized clone (its caller view), the
    // engine the generic call; both must accept the lending calls (named or lambda) and refuse
    // the same others — a storing closure, a lambda (capturing or not) storing or aliasing its
    // parameter, a partial application of a consuming function and a closure returned by a
    // complete call each still own the list, as does a function whose `where`-local rebuilds
    // from it (`rev`); a partial application of a lending function, a
    // capturing lambda that only reads, and a built-in consuming nothing, by name or partially
    // applied (`lending_builtins`), lend (user HOFs:
    // a reused argument of a prelude one is copied instead, `copyreuse`).
    let src = "\
keep :: String -> List String -> List String
keep s acc = Cons s acc

len2 :: String -> Int
len2 s = strLen s

big :: Int -> String -> Int
big n s = strLen s + n

sumWith :: (String -> Int) -> List String -> Int
sumWith f xs = case xs of
  Nil -> 0
  Cons x rest -> f x + sumWith f rest

lends :: List String -> Int
lends v = sumWith len2 v + sumWith len2 v

lambda :: List String -> Int
lambda v = sumWith (\\s -> strLen s) v + sumWith (\\_ -> 1) v

storing :: List String -> Int
storing v = sumWith (\\s -> length (Cons s Nil)) v + sumWith len2 v

aliasing :: List String -> Int
aliasing v = sumWith (\\s -> let u = s in strLen u) v + sumWith len2 v

partial :: List String -> Int
partial v = sumWith (big 1) v + sumWith (big 1) v

builtin :: List String -> Int
builtin v = sumWith strLen v + sumWith strLen v

bpartial :: List String -> Int
bpartial v = sumWith (strCmp \"b\") v + sumWith (strCmp \"b\") v

capture :: Int -> List String -> Int
capture n v = sumWith (\\s -> strLen s + n) v + sumWith (\\s -> n) v

capstore :: Int -> List String -> Int
capstore n v = sumWith (\\s -> length (Cons s Nil) + n) v + sumWith len2 v

eat :: Int -> String -> Int
eat n s = length (keep s Nil) + n

eating :: List String -> Int
eating v = sumWith (eat 1) v + sumWith len2 v

mk :: Int -> String -> Int
mk n = big n

made :: List String -> Int
made v = sumWith (mk 1) v + sumWith (mk 2) v

fold :: (String -> List String -> List String) -> List String -> List String
fold f xs = case xs of
  Nil -> Nil
  Cons x rest -> f x (fold f rest)

stores :: List String -> List String
stores v = append (fold keep v) (fold keep v)

rev :: List String -> List String
rev xs = go Nil xs
  where
    go acc Nil = acc
    go acc (Cons y ys) = go (Cons y acc) ys

reversing :: List String -> Int
reversing v = length (rev v) + length v

main :: IO ()
main = putStrLn (showInt (lends [\"a\"]))
";
    let p = "lends.axi";
    let whole = axionc::compile_diagnostics(src, p);
    let mut db = AxionDb::default();
    let file = db.set_file(p, src.to_string());
    let engine = db::diagnostics_of(&db, file);
    assert_eq!(keys(&whole), keys(&engine), "engine diverges from batch");
    let refused: Vec<usize> = whole
        .iter()
        .filter(|d| d.code == "AX0001" || d.code == "AX0004")
        .filter_map(|d| {
            d.labels
                .first()
                .map(|l| src.as_bytes()[..l.start].split(|&b| b == b'\n').count())
        })
        .collect();
    let line_of = |f: &str| {
        src.lines()
            .position(|l| {
                l.starts_with(&format!("{f} v =")) || l.starts_with(&format!("{f} n v ="))
            })
            .unwrap()
            + 1
    };
    for f in [
        "stores",
        "storing",
        "aliasing",
        "capstore",
        "eating",
        "made",
        "reversing",
    ] {
        assert!(
            refused.contains(&line_of(f)),
            "`{f}` not refused: {refused:?}\n{whole:?}"
        );
    }
    for f in [
        "lends", "lambda", "partial", "capture", "builtin", "bpartial",
    ] {
        assert!(!refused.contains(&line_of(f)), "`{f}` refused: {whole:?}");
    }
}

#[test]
fn editing_an_imported_file_updates_the_importer() {
    // A imports B and uses B's `helper`. Editing B (an open buffer) through the
    // engine must invalidate A's diagnostics — the salsa-tracked cross-file link.
    let dir = std::env::temp_dir().join(format!("axion_import_{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    let a_path = dir.join("A.axi");
    let b_path = dir.join("B.axi");
    let a_src = "import B\n\nmain :: Int\nmain = helper 0\n";
    std::fs::write(&a_path, a_src).unwrap();
    std::fs::write(&b_path, "helper :: Int -> Int\nhelper x = x\n").unwrap();

    let mut db = AxionDb::default();
    let a = db.set_file(a_path.to_str().unwrap(), a_src.to_string());
    // B is an OPEN buffer defining `helper`.
    db.set_file(
        b_path.to_str().unwrap(),
        "helper :: Int -> Int\nhelper x = x\n".to_string(),
    );
    db.load_imports(a_path.to_str().unwrap());

    let d1 = db::diagnostics_of(&db, a);
    assert!(
        d1.iter().all(|d| d.code != "AX0101"),
        "A should resolve `helper` from B: {d1:?}"
    );

    // Edit B: `helper` is gone. A's use of it must now be unresolved.
    db.set_file(
        b_path.to_str().unwrap(),
        "other :: Int -> Int\nother x = x\n".to_string(),
    );
    let d2 = db::diagnostics_of(&db, a);
    assert!(
        d2.iter().any(|d| d.code == "AX0101"),
        "editing the imported file must invalidate A, surfacing AX0101: {d2:?}"
    );

    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn diagnostics_flow_through_the_engine() {
    let mut db = AxionDb::default();

    // A well-formed program: the engine reports nothing.
    let clean = db.set_file("/ok.axi", "main :: Int\nmain = 0\n".to_string());
    assert!(
        db::diagnostics_of(&db, clean).is_empty(),
        "well-formed program should have no diagnostics"
    );

    // A use-after-consume surfaces AX0001, same as a direct compile.
    let path = fixture("use_after_consume.axi");
    let src = std::fs::read_to_string(&path).unwrap();
    let file = db.set_file(&path, src);
    let diags = db::diagnostics_of(&db, file);
    assert!(
        diags.iter().any(|d| d.code == "AX0001"),
        "expected AX0001 through the engine, got: {diags:?}"
    );
}
