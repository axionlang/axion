//! The drop-balance verifier's validation gate (translation validation, §soundness).
//!
//! The verifier re-derives the linear-resource discipline over the FINAL drop-inserted
//! Core and reports any double-free / use-after-free / unbalanced drop. Its correctness is
//! cross-checked against ground truth: every committed fixture is ASan-clean (see
//! `scripts/sanitize.sh`), so the verifier MUST report zero corruption findings over the
//! whole corpus. `--emit verify` exits 0 iff there are no corruption findings.
#![allow(clippy::unwrap_used, clippy::expect_used)]

use std::process::Command;

mod common;

fn axionc() -> Command {
    Command::new(env!("CARGO_BIN_EXE_axionc"))
}

/// `--emit verify` over every fixture and example must report NO corruption (exit 0) —
/// the verifier agrees with the ASan corruption gate over the entire clean corpus.
#[test]
fn verifier_reports_no_corruption_over_all_fixtures() {
    // `../examples/pass` is included so the real `pass.axi` workload is gated — the fzf-path
    // double-free that slipped through (16ceefb) was in a subdir the sweep didn't cover.
    // Skipped: `recover_partial.axi` is deliberately malformed — it doesn't lower to Core.
    // `user_alias_borrow.axi` is GENUINELY UNSAFE, AX0912-rejected: a polymorphic USER
    // alias-borrower in two type variables (`grabHeads :: List a -> List b -> Maybe (a, b)`,
    // params not `%1`, so not cloned per type) returns BORROWED heap elements embedded in its
    // owned result, so the caller double-frees. Native compilation is BLOCKED by AX0912, so
    // this never reaches ASan (it is not ASan-clean — it is unsafe-and-refused). The
    // verifier CATCHES this class directly (the element-alias interior share), so it is
    // EXPECTED to report a corruption here — the drop-balance analysis independently
    // agreeing with AX0912's rejection is the soundness win, not a false positive. Asserted
    // below. (The prelude's own `head`/`take`/`last`/`drop` mark the list `%1` and so
    // verify clean — see `structural_borrowers_reclaim.axi`.)
    let files = common::axi_files(
        &["tests/fixtures", "../examples", "../examples/pass"],
        &[
            "recover_partial.axi",
            "user_alias_borrow.axi",
            // genuinely unsafe, refused natively: asserted below
            "closure_lent_and_given.axi",
        ],
    );
    // per file: (verified clean, corruption report, gate-worthy leaks)
    let results = common::par_map(&files, |path| {
        let out = axionc()
            .args(["--emit", "verify", path.to_str().unwrap()])
            .output()
            .unwrap();
        let stdout = String::from_utf8_lossy(&out.stdout);
        // Key on an actual corruption finding (`FAIL:`), NOT exit status: a rejection
        // fixture (type error, AX0001, undefined op) fails to compile and never reaches
        // the verify stage — it prints neither `ok:` nor `FAIL:`, so it is skipped.
        let name = path.file_name().unwrap().to_string_lossy();
        let failure = stdout.contains("FAIL:").then(|| {
            let detail: Vec<&str> = stdout
                .lines()
                .filter(|l| l.contains("Free") || l.contains("Alias") || l.contains("Unbalanced"))
                .collect();
            format!("{name}: {}", detail.join("; "))
        });
        // LEAK precision: every leak the verifier reports over the (LSan-clean) corpus
        // must be WHITELISTED (a synthetic session/parmap `*$step` worker — the
        // documented conservative class). A leak in ordinary code would be a gate-worthy
        // false positive (the leak analysis is precise, cross-checked by scripts/
        // sanitize.sh). `Leak: `var` in `func` @span`.
        let leaks: Vec<String> = stdout
            .lines()
            .filter(|l| l.trim_start().starts_with("Leak:"))
            .filter(|l| {
                let func = l
                    .split(" in `")
                    .nth(1)
                    .and_then(|s| s.split('`').next())
                    .unwrap_or("");
                !func.ends_with("$step")
            })
            .map(|l| format!("{name}: {}", l.trim()))
            .collect();
        // only fixtures that actually lowered + verified count
        (stdout.contains("ok:"), failure, leaks)
    });
    let checked = results.iter().filter(|(ok, _, _)| *ok).count();
    let mut failures = Vec::new();
    let mut leak_fps = Vec::new();
    for (_, failure, leaks) in results {
        failures.extend(failure);
        leak_fps.extend(leaks);
    }
    assert!(checked > 100, "expected many fixtures, verified {checked}");
    assert!(
        failures.is_empty(),
        "the drop-balance verifier flagged {} corruption(s) on ASan-clean fixtures \
         (false positives, or a real regression):\n{}",
        failures.len(),
        failures.join("\n")
    );
    assert!(
        leak_fps.is_empty(),
        "the drop-balance verifier reported {} GATE-WORTHY leak(s) on the corpus (leak \
         false-positives, or a real Auto-Drop regression — cross-check scripts/sanitize.sh):\n{}",
        leak_fps.len(),
        leak_fps.join("\n")
    );
}

/// The element-alias double-free class the verifier used to MISS (an AX0912 false-negative): a
/// polymorphic alias-borrower over a heap element type shares a BORROWED input element into its
/// OWNED result, so the caller frees the input AND the aliasing result → a double-free of the
/// shared element. AX0912 rejects this at the front-end, but the drop-balance verifier is the
/// independent soundness net and must ALSO catch it. The interprocedural element-alias summary
/// (`grabHeads` → borrows the param's interior) fires only for a BORROWED (not moved) heap-typed
/// arg — so genuine consumers (`head`/`take`/`last`/`uncons`, which MOVE the list `%1` and return
/// a fresh owned part) stay clean. Asserts the verifier reports corruption here (`FAIL:`).
#[test]
fn element_alias_double_free_is_caught_by_verifier() {
    let path = format!(
        "{}/tests/fixtures/user_alias_borrow.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    // (the getter is cloned per type pair now and copies the heads out: the verifier is shown
    // the uncopied shape)
    let verify = axionc()
        .env("AXION_NO_ALIAS_COPY", "1")
        // the owning clones would take the lists over and remove the double free shown here
        .env("AXION_NO_OWNING_CLONES", "1")
        .args(["--emit", "verify", &path])
        .output()
        .unwrap();
    let vstdout = String::from_utf8_lossy(&verify.stdout);
    assert!(
        vstdout.contains("FAIL:") && vstdout.contains("Free"),
        "the verifier must catch the element-alias double-free (the AX0912 class), got:\n{vstdout}"
    );
}

/// The consume-of-borrowed-interior-TUPLE-field class (previously unguarded + verifier-blind): a
/// borrowed interior tuple `h` passed to a CONSUMING callee (`fstof`, which owns its tuple) is
/// double-freed against the owner's deep-drop. The verifier now tracks borrowed tuple-scrutinee
/// fields (`bind_pattern`'s `CPat::Tuple` arm + transitive borrows), so it must report
/// `DropOfAlias`. Reproducible in plain user code (no `uncons`); the interpreter still runs it.
/// Auto-Drop now COPIES such a field before the consuming call (so the programs compile and
/// verify clean — asserted too); `AXION_NO_ALIAS_COPY` shows the verifier the uncopied shape.
/// A borrow handed back by a getter call and stored in a new value shares its owner's memory
/// through the call: the verifier follows the borrow through the argument (`nameOf y`, `y` out of
/// the borrowed list) to the list. It used to stop at `y`, so the double free was not reported.
#[test]
fn getter_result_stored_is_caught_by_verifier() {
    let path = format!(
        "{}/tests/fixtures/getter_result_embedded.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let verify = axionc()
        .env("AXION_NO_ALIAS_COPY", "1")
        // the owning clones would take the lists over and remove the double free shown here
        .env("AXION_NO_OWNING_CLONES", "1")
        .args(["--emit", "verify", &path])
        .output()
        .unwrap();
    let vstdout = String::from_utf8_lossy(&verify.stdout);
    assert!(
        vstdout.contains("FAIL:"),
        "the verifier must catch the stored getter result, got:\n{vstdout}"
    );
    let copied = axionc().args(["--emit", "verify", &path]).output().unwrap();
    let cstdout = String::from_utf8_lossy(&copied.stdout);
    assert!(
        cstdout.contains("ok:") && !cstdout.contains("FAIL:"),
        "with the copy it must verify clean, got:\n{cstdout}"
    );
}

#[test]
fn borrowed_tuple_field_consume_is_caught_by_verifier() {
    for fx in [
        "borrowed_tuple_field_consume.axi",
        "uncons_peel_tuple_reject.axi",
    ] {
        let path = format!("{}/tests/fixtures/{fx}", env!("CARGO_MANIFEST_DIR"));
        let verify = axionc()
            .env("AXION_NO_ALIAS_COPY", "1")
            .args(["--emit", "verify", &path])
            .output()
            .unwrap();
        let vstdout = String::from_utf8_lossy(&verify.stdout);
        assert!(
            vstdout.contains("FAIL:") && vstdout.contains("DropOfAlias"),
            "the verifier must catch the borrowed-tuple-field consume in {fx}, got:\n{vstdout}"
        );
        let copied = axionc().args(["--emit", "verify", &path]).output().unwrap();
        let cstdout = String::from_utf8_lossy(&copied.stdout);
        assert!(
            !cstdout.contains("FAIL:"),
            "with the copy, {fx} must verify clean, got:\n{cstdout}"
        );
    }
}

/// A parameter the caller MOVES in (neither `%1` nor borrowed: the body hands it on) is owned
/// by the function, container types included. With the alias copies off, `condUpd` in
/// sharing_regressions frees a moved-in record its caller still uses (ASan: heap use after
/// free); when the verifier tracked a moved-in container only as "may be handed on once" it
/// passed that Core with leak notes alone.
#[test]
fn moved_in_container_param_is_owned_by_verifier() {
    let path = format!(
        "{}/tests/fixtures/sharing_regressions.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let raw = axionc()
        .env("AXION_NO_ALIAS_COPY", "1")
        .args(["--emit", "verify", &path])
        .output()
        .unwrap();
    let rs = String::from_utf8_lossy(&raw.stdout);
    assert!(
        rs.contains("FAIL:"),
        "the verifier must catch the uncopied sharing_regressions, got:\n{rs}"
    );
    let copied = axionc().args(["--emit", "verify", &path]).output().unwrap();
    let cs = String::from_utf8_lossy(&copied.stdout);
    assert!(
        cs.contains("ok:") && !cs.contains("FAIL:"),
        "with the copies, sharing_regressions must verify clean, got:\n{cs}"
    );
}

/// R-1 (docs/call-site-ownership.md): the `ret_alias` whole-value param-return relation.
/// `ident` returns its param, `orDefault` returns one of two params across an `if`, `app`
/// returns its tail param on the base case, and `plusOne` returns a fresh scalar (absent).
/// Decoupled from ownership — the foundation the call-site copy decision (R-2) will consume.
#[test]
fn ret_alias_relation_tracks_whole_value_param_returns() {
    let path = format!(
        "{}/tests/fixtures/ret_alias_facts.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let out = axionc()
        .args(["--emit", "ret-alias", &path])
        .output()
        .unwrap();
    let s = String::from_utf8_lossy(&out.stdout);
    assert!(out.status.success(), "ret-alias emit should succeed:\n{s}");
    for want in ["ident: {0}", "orDefault: {0,1}", "app: {1}"] {
        assert!(s.contains(want), "ret-alias missing `{want}`, got:\n{s}");
    }
    assert!(
        !s.contains("plusOne"),
        "plusOne returns a fresh scalar, not a param — must NOT be in ret_alias:\n{s}"
    );
    assert!(
        s.contains("3 function(s)"),
        "expected exactly 3 param-returning functions, got:\n{s}"
    );
}

/// V-1 (docs/call-site-ownership.md): the drop-verifier is a SOUND NET for the
/// conditional-param-return alias — it catches the use-after-free on the RAW Core (Auto-Drop's
/// copy-normalization disabled via AXION_NO_ALIAS_COPY), not merely by codegen dodging it. The
/// normal build (copy on) verifies clean; with the copy off it reports a corruption finding.
#[test]
fn verifier_catches_conditional_param_return_alias_without_the_copy() {
    let path = format!(
        "{}/tests/fixtures/alias_return_net.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    // copy ON (normal) → clean.
    let ok = axionc().args(["--emit", "verify", &path]).output().unwrap();
    let oks = String::from_utf8_lossy(&ok.stdout);
    assert!(
        oks.contains("no corruption"),
        "normal build must verify clean, got:\n{oks}"
    );
    // copy OFF (raw unsafe Core) → the verifier must CATCH it.
    let bad = axionc()
        .args(["--emit", "verify", &path])
        .env("AXION_NO_ALIAS_COPY", "1")
        .output()
        .unwrap();
    let bads = String::from_utf8_lossy(&bad.stdout);
    assert!(
        bads.contains("FAIL:") && (bads.contains("DropOfAlias") || bads.contains("UseAfterFree")),
        "without the copy the verifier must catch the conditional-param-return alias, got:\n{bads}"
    );
}

/// R-5 (docs/call-site-ownership.md): the container conditional-param-return class. The normal
/// build (copy on) emits a generated deep-copier `axion_copy_Lst` and verifies clean; with the
/// copy off (AXION_NO_ALIAS_COPY) the raw Core aliases the reused `Lst` arg into the dropped
/// result and the verifier catches it (DropOfAlias) — the same sound net as V-1, now over a
/// container the copier makes safe to compile.
#[test]
fn verifier_catches_container_param_return_alias_without_the_copy() {
    let path = format!(
        "{}/tests/fixtures/container_copy_reclaim.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let ok = axionc().args(["--emit", "verify", &path]).output().unwrap();
    assert!(
        String::from_utf8_lossy(&ok.stdout).contains("no corruption"),
        "normal build must verify clean (the container deep-copier makes it sound)"
    );
    let bad = axionc()
        .args(["--emit", "verify", &path])
        .env("AXION_NO_ALIAS_COPY", "1")
        .output()
        .unwrap();
    let bads = String::from_utf8_lossy(&bad.stdout);
    assert!(
        bads.contains("FAIL:") && (bads.contains("DropOfAlias") || bads.contains("UseAfterFree")),
        "without the copy the verifier must catch the container param-return alias, got:\n{bads}"
    );
}

/// The BORROWED-CONTAINER-ELEMENT double-free (the `axpass show` fzf-path bug, reverted in
/// 16ceefb): a `String` element extracted from a BORROWED `List String` and passed to a callee that
/// FREES it, while the owner deep-drops the list, is double-freed. The element's heap-ness is
/// poly-erased inside the generic consumer, so the verifier resolves it from the callee genuinely
/// dropping a value there (`frees_heap`). Owned-String reclaim is now default-on, but the precise
/// `bep` (borrowed-elem-param) exclusion keeps `work`'s borrowed element a borrow, so the normal
/// build verifies clean; AXION_STRING_RECLAIM=1 BYPASSES that exclusion (forcing the reverted-16ceefb
/// unsound blanket reclaim), the callee then frees the element, and the verifier must catch the
/// double-free at compile time (AX0910) — this proves the verifier is the backstop behind `bep`.
#[test]
fn verifier_catches_borrowed_list_element_double_free() {
    let path = format!(
        "{}/tests/fixtures/borrowed_list_elem_consume.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let ok = axionc().args(["--emit", "verify", &path]).output().unwrap();
    assert!(
        String::from_utf8_lossy(&ok.stdout).contains("no corruption"),
        "normal build must verify clean (the callee borrows the element)"
    );
    // `consume` may return its element whole, so Auto-Drop now copies that return (a borrowed
    // element is passed to it) — which by itself removes the unsound free. AXION_NO_ALIAS_COPY
    // keeps the raw Core, so the verifier is shown to be the backstop on its own.
    let bad = axionc()
        .args(["--emit", "verify", &path])
        .env("AXION_STRING_RECLAIM", "1")
        .env("AXION_NO_ALIAS_COPY", "1")
        .output()
        .unwrap();
    let bads = String::from_utf8_lossy(&bad.stdout);
    assert!(
        bads.contains("FAIL:") && bads.contains("DropOfAlias") && bads.contains("work"),
        "the verifier must catch the borrowed-list-element double-free in `work`, got:\n{bads}"
    );
}

/// V-2 (docs/call-site-ownership.md): the verifier catches the multi-param-sum mis-key
/// bad-free (a scalar payload of `Either Int Int` dropped as the bogus container key `Int$Int`)
/// via the scalar-base-key check — INDEPENDENTLY of the fixed `cond_elem_key`. With the old
/// naive key (AXION_NAIVE_ELEM_KEY) the raw Core is a bad-free and the verifier flags
/// WrongDropKey; the normal build verifies clean.
#[test]
fn verifier_catches_multiparam_sum_miskey_without_the_fix() {
    let path = format!(
        "{}/tests/fixtures/either_map_reclaim.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let ok = axionc().args(["--emit", "verify", &path]).output().unwrap();
    assert!(
        String::from_utf8_lossy(&ok.stdout).contains("no corruption"),
        "normal build must verify clean"
    );
    let bad = axionc()
        .args(["--emit", "verify", &path])
        .env("AXION_NAIVE_ELEM_KEY", "1")
        .output()
        .unwrap();
    let bads = String::from_utf8_lossy(&bad.stdout);
    assert!(
        bads.contains("FAIL:") && bads.contains("WrongDropKey"),
        "with the naive elem key the verifier must catch the scalar-as-container bad-free, got:\n{bads}"
    );
}

/// R-3 (docs/call-site-ownership.md): the reuse-gated Integer copy must NOT touch fold
/// accumulators. A combiner returns its `acc` param but `foldl` never reuses it after the
/// call, so the reuse gate leaves it a zero-cost move — no per-iteration `axion_bignum_copy`
/// (the exact regression that reverted the first, ungated Integer attempt). Guards RSA-shaped
/// Integer folds against re-introducing it: their Core must contain no `axion_bignum_copy`.
/// An update of a record read out of another (`(st o) { n = 1 }`, a where-local's `(st q) { … }`)
/// shares the fields it does not set with the outer record. With the copies that prevent it off
/// (`AXION_NO_FIELD_READ_COPY`), the verifier must reject the Core: the outer record freed while
/// the update is read (a use after free Cranelift ran into, which the verifier once accepted),
/// and an update of a borrowed parameter's field handed to the caller, who frees it whole.
#[test]
fn verifier_catches_field_read_updates_without_the_copies() {
    let path = format!(
        "{}/tests/fixtures/field_read_updates.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let ok = axionc().args(["--emit", "verify", &path]).output().unwrap();
    let oks = String::from_utf8_lossy(&ok.stdout);
    assert!(
        oks.contains("no corruption"),
        "normal build must verify clean, got:\n{oks}"
    );
    // (`main`'s record now gives its pieces away instead, read through a nested field: that
    // rule off too, for the copies to be what stands between it and the use after free)
    let bad = axionc()
        .args(["--emit", "verify", &path])
        .env("AXION_NO_FIELD_READ_COPY", "1")
        .env("AXION_NO_NESTED_FIELD_FRESH", "1")
        .output()
        .unwrap();
    let bads = String::from_utf8_lossy(&bad.stdout);
    assert!(
        bads.contains("FAIL:") && bads.contains("UseAfterFree: `k0` in `main`"),
        "without the copies the verifier must catch the use after free in `main`, got:\n{bads}"
    );
    for f in ["twice", "viaLocal$f2", "chain"] {
        assert!(
            bads.contains(&format!("EmbeddedBorrow: `_t0` in `{f}`")),
            "…and the update of a borrowed parameter's field in `{f}`, got:\n{bads}"
        );
    }
}

/// A record updated with a field of a borrowed value chosen by an `if`/`case`
/// (`x { dm = if b then pd x else dm x }`): the lowering copies each branch's read, and without
/// those copies the verifier refuses it (the join's value is a read of the borrowed parameter,
/// built into the new record). Before, the native build freed the list twice and verified clean.
#[test]
fn verifier_catches_conditional_field_reads_built_into_updates() {
    let path = format!(
        "{}/tests/fixtures/conditional_field_updates.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let ok = axionc().args(["--emit", "verify", &path]).output().unwrap();
    let oks = String::from_utf8_lossy(&ok.stdout);
    assert!(
        oks.contains("no corruption"),
        "normal build must verify clean:\n{oks}"
    );
    let bad = axionc()
        .args(["--emit", "verify", &path])
        .env("AXION_NO_FIELD_READ_COPY", "1")
        .output()
        .unwrap();
    let bads = String::from_utf8_lossy(&bad.stdout);
    for want in [
        "EmbeddedBorrow: `_t1` in `commit`",
        "EmbeddedBorrow: `_t2` in `pick`",
    ] {
        assert!(
            bads.contains(want),
            "missing {want:?} without the copies:\n{bads}"
        );
    }
}

#[test]
fn integer_accumulators_are_not_copied() {
    for fx in [
        "integer_accumulator.axi",
        "list_foldl_accum.axi",
        "rsa_modexp.axi",
    ] {
        let path = format!("{}/tests/fixtures/{fx}", env!("CARGO_MANIFEST_DIR"));
        let out = axionc().args(["--emit", "core", &path]).output().unwrap();
        let core = String::from_utf8_lossy(&out.stdout);
        assert!(
            !core.contains("axion_bignum_copy"),
            "{fx}: reuse gate failed — a fold accumulator was copied per iteration:\n{}",
            core.lines()
                .filter(|l| l.contains("bignum_copy"))
                .collect::<Vec<_>>()
                .join("\n")
        );
    }
}

/// The dual of the above: safe list deconstruction (`head`/`tail`/`last`/`uncons`) over a heap
/// element type must NOT be flagged. These CONSUME (`%1`, `moves{xs}`) the list and return a
/// FRESH owned part — ownership transfers to the result, so there is no shared element the
/// caller could double-free. Guards the move-vs-borrow discriminator of the element-alias hook
/// against regressing into a false positive on legitimate consumers.
#[test]
fn safe_consumers_over_heap_elements_verify_clean() {
    let path = format!(
        "{}/tests/fixtures/list_deconstruct.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let verify = axionc().args(["--emit", "verify", &path]).output().unwrap();
    let vstdout = String::from_utf8_lossy(&verify.stdout);
    assert!(
        vstdout.contains("ok:") && !vstdout.contains("FAIL:"),
        "safe list deconstruction (moving consumers) must verify clean, got:\n{vstdout}"
    );
}

/// The leak gate whitelists compiler-synthesized session/parmap workers: `session_parmap_
/// integer` genuinely leaks (LSan-confirmed, 296 bytes) but entirely inside its `worker$step`
/// state machine (hand-rolled memory, the documented conservative class). The leak gate must
/// run, detect it, and WHITELIST it — so `--release` still compiles. If the `$step` whitelist
/// regresses, this fixture would start failing AX0911; guards that boundary.
#[test]
fn leak_gate_whitelists_synthetic_worker() {
    let path = format!(
        "{}/tests/fixtures/session_parmap_integer.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let out = axionc().args(["--release", &path]).output().unwrap();
    let combined = format!(
        "{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(
        !combined.contains("AX0911"),
        "the leak gate must whitelist the synthetic worker's leak, got:\n{combined}"
    );
    assert!(
        out.status.success(),
        "session_parmap_integer should still compile+run:\n{combined}"
    );
}

/// Regions/lifetimes: a borrow-returning function (`grab w = inner w`, an interior heap
/// alias of a param) is now compiled SOUNDLY — the caller does not free the borrow, the
/// argument's owner does. This was the last undefended double-free class; the fix makes it
/// legal instead of merely rejected. Assert the verifier reports NO corruption on it (it is
/// clean, not flagged). Its runtime correctness (output 2, ASan-clean on every backend) is
/// covered by the run oracle + sanitize.sh; this guards the verifier's view of the fix.
#[test]
fn borrow_returning_function_verifies_clean() {
    let path = format!(
        "{}/tests/fixtures/field_alias_return.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let verify = axionc().args(["--emit", "verify", &path]).output().unwrap();
    let vstdout = String::from_utf8_lossy(&verify.stdout);
    assert!(
        vstdout.contains("ok:") && !vstdout.contains("FAIL:"),
        "the borrow-returning `grab` should verify clean now that lowering makes it sound, got:\n{vstdout}"
    );
}

/// The dual of the param-borrow-return `grab`: a function projecting a heap field of a
/// FRESH LOCAL and returning it (`mkGrab n = inner (W {..})`) cannot return a borrow (the
/// local dies at exit) — so regions MOVE the projected field out instead. The local's
/// destructor skips the moved-out slot (`drop W skip{inner}`), reclaiming the siblings +
/// shell while the returned field escapes owned. The verifier models the move-out (promotes
/// the skipped-slot projection to owned) and reports clean; the default-on gate compiles it;
/// and it runs leak-free (`main = length (mkGrab 7) = 1`) on every backend.
#[test]
fn escaping_local_field_is_moved_out_not_rejected() {
    let path = format!(
        "{}/tests/fixtures/escape_local_borrow.axi",
        env!("CARGO_MANIFEST_DIR")
    );

    let verify = axionc().args(["--emit", "verify", &path]).output().unwrap();
    let vstdout = String::from_utf8_lossy(&verify.stdout);
    assert!(
        vstdout.contains("ok:") && !vstdout.contains("FAIL:"),
        "the move-out should verify clean (no dangling borrow), got:\n{vstdout}"
    );

    // the default-on gate must now ACCEPT it and every backend agrees on `1`.
    for backend in ["interp", "cranelift", "llvm"] {
        let run = axionc()
            .args(["run", "--backend", backend, &path])
            .output()
            .unwrap();
        assert!(
            run.status.success(),
            "{backend}: the move-out should compile and run, got:\n{}{}",
            String::from_utf8_lossy(&run.stdout),
            String::from_utf8_lossy(&run.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&run.stdout).trim(),
            "1",
            "{backend}: mkGrab's moved-out field length should be 1"
        );
    }
}

/// The case-extraction dual of the move-out: a fn that case-extracts a heap field of a
/// FRESH LOCAL scrutinee and returns it, while a SIBLING field is a dead heap discard
/// (`grabBox n = case Box (Cons n Nil) (Cons 9 Nil) of Box x _ -> x`). This was a real
/// reclaim bug — the non-deep arm freed the discarded sibling with `loadraw s+off` but
/// emitted the scrutinee's shell-free BEFORE the load (reading the freed cell → UAF, the
/// gate refused). The fix orders the shell-free LAST so every discarded-field load reads a
/// live scrutinee. Asserts it now verifies clean and runs leak-free (= 1) on every backend.
#[test]
fn case_extracted_local_field_escape_is_reclaimed_in_order() {
    for fixture in ["case_extract_escape", "tuple_extract_escape"] {
        let path = format!(
            "{}/tests/fixtures/{fixture}.axi",
            env!("CARGO_MANIFEST_DIR")
        );
        let verify = axionc().args(["--emit", "verify", &path]).output().unwrap();
        let vstdout = String::from_utf8_lossy(&verify.stdout);
        assert!(
            vstdout.contains("ok:") && !vstdout.contains("FAIL:"),
            "{fixture}: the case-extraction move-out should verify clean, got:\n{vstdout}"
        );
        for backend in ["interp", "cranelift", "llvm"] {
            let run = axionc()
                .args(["run", "--backend", backend, &path])
                .output()
                .unwrap();
            assert!(
                run.status.success(),
                "{fixture}/{backend}: should compile and run, got:\n{}{}",
                String::from_utf8_lossy(&run.stdout),
                String::from_utf8_lossy(&run.stderr)
            );
            assert_eq!(
                String::from_utf8_lossy(&run.stdout).trim(),
                "1",
                "{fixture}/{backend}: the moved-out field length should be 1"
            );
        }
    }
}

/// Closure-argument linearity for an UNSIGNED closure: a predicate with no user signature
/// passed to `filter` over a heap element type (`List Integer`). Specialization recovers the
/// closure's concrete type via inference (`infer_unsigned_sigs`), signs it, and specializes
/// `filter$$isBig` — so the element-aliasing double-free (AX0912) cannot arise. Before this
/// the unsigned closure had no type for the type-directed specialization → AX0912-rejected.
/// Asserts the gate now ACCEPTS it (no AX0912) and every backend agrees (= 2).
#[test]
fn unsigned_closure_over_heap_specializes_not_rejected() {
    let path = format!(
        "{}/tests/fixtures/hof_unsigned_closure.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let gate = axionc().args(["--release", &path]).output().unwrap();
    let combined = format!(
        "{}{}",
        String::from_utf8_lossy(&gate.stdout),
        String::from_utf8_lossy(&gate.stderr)
    );
    assert!(
        !combined.contains("AX0912"),
        "an unsigned closure over a heap type should specialize, not hit AX0912:\n{combined}"
    );
    for backend in ["interp", "cranelift", "llvm"] {
        let run = axionc()
            .args(["run", "--backend", backend, &path])
            .output()
            .unwrap();
        assert_eq!(
            String::from_utf8_lossy(&run.stdout).trim(),
            "2",
            "{backend}: filter isBig should keep 2 elements"
        );
    }
}

/// Closure-argument linearity for a LAMBDA-LITERAL closure: a non-capturing lambda predicate
/// passed to `filter` over a heap element type. Specialization LIFTS the lambda to a
/// top-level function (only if MONOMORPHIC — a polymorphic lambda stays inline to keep
/// generalizing), recovers its type, and specializes `filter$$hoflam<N>` — so AX0912 cannot
/// arise. Before this a lambda closure over a heap type was AX0912-rejected. Asserts the gate
/// accepts it (no AX0912) and every backend agrees (= 2, the elements > 2 of {1,5,9}).
#[test]
fn lambda_closure_over_heap_specializes_not_rejected() {
    let path = format!(
        "{}/tests/fixtures/hof_lambda_closure.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let gate = axionc().args(["--release", &path]).output().unwrap();
    let combined = format!(
        "{}{}",
        String::from_utf8_lossy(&gate.stdout),
        String::from_utf8_lossy(&gate.stderr)
    );
    assert!(
        !combined.contains("AX0912"),
        "a lambda closure over a heap type should specialize, not hit AX0912:\n{combined}"
    );
    for backend in ["interp", "cranelift", "llvm"] {
        let run = axionc()
            .args(["run", "--backend", backend, &path])
            .output()
            .unwrap();
        assert_eq!(
            String::from_utf8_lossy(&run.stdout).trim(),
            "2",
            "{backend}: filter (\\x -> x > 2) should keep 2 elements"
        );
    }
}

/// Native currying: a point-free curried CAF (`add = \x -> \y -> …`) applied to several
/// args used to produce native GARBAGE (interp correct) — its value is an arity-1 closure
/// over-applied by `callclo`. `absorb_lambda_caf` merges the leading lambdas into the clause
/// (`add x y = …`) → a direct multi-parameter call that lowers correctly. Asserts every
/// backend agrees (= 41), pinning the fix against a return to the closure over-application.
#[test]
fn curried_caf_applied_over_arity_agrees_across_backends() {
    let path = format!(
        "{}/tests/fixtures/curried_caf.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    for backend in ["interp", "cranelift", "llvm"] {
        let run = axionc()
            .args(["run", "--backend", backend, &path])
            .output()
            .unwrap();
        assert_eq!(
            String::from_utf8_lossy(&run.stdout).trim(),
            "41",
            "{backend}: a curried-CAF applied over arity should compute 41, not garbage"
        );
    }
}

/// Closure-argument linearity for a PARTIAL-APPLICATION closure: a named predicate applied
/// to some of its args (`gt (fromInt 2)`) passed to `filter` over a heap element type.
/// Specialization threads the pre-applied arg as a LEADING param of the clone (`filter$$gt
/// cap xs`) so the concrete element type lets consume-inference mark it `%1` — AX0912 cannot
/// arise. Before this a partial application (head `App`, not a bare name) was AX0912-rejected.
/// Asserts the gate accepts it (no AX0912) and every backend agrees (= 2).
#[test]
fn partial_application_closure_over_heap_specializes_not_rejected() {
    let path = format!(
        "{}/tests/fixtures/hof_partial_closure.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let gate = axionc().args(["--release", &path]).output().unwrap();
    let combined = format!(
        "{}{}",
        String::from_utf8_lossy(&gate.stdout),
        String::from_utf8_lossy(&gate.stderr)
    );
    assert!(
        !combined.contains("AX0912"),
        "a partial-application closure over a heap type should specialize, not hit AX0912:\n{combined}"
    );
    for backend in ["interp", "cranelift", "llvm"] {
        let run = axionc()
            .args(["run", "--backend", backend, &path])
            .output()
            .unwrap();
        assert_eq!(
            String::from_utf8_lossy(&run.stdout).trim(),
            "2",
            "{backend}: filter (gt 2) should keep 2 elements"
        );
    }
}

/// Nested-parametric tuple element reclamation: a `%1`-consumed tuple whose discarded element is
/// itself a parametric heap container (`(List Integer, Integer)`, drop `List Integer`). The tuple
/// mono-key `tuple$List$Integer$Integer` is ambiguous under a flat `$`-split, so it used to
/// shell-free only and leak the element; `split_tuple_key` now segments it with constructor
/// arities and frees the element via `axion_drop_List$Integer`. Asserts every backend agrees (= 7)
/// and the verifier reports no corruption (the LSan leak-freedom is gated by sanitize.sh).
#[test]
fn nested_parametric_tuple_element_is_reclaimed() {
    let path = format!(
        "{}/tests/fixtures/tuple_nested_elem_reclaim.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let verify = axionc().args(["--emit", "verify", &path]).output().unwrap();
    assert!(
        verify.status.success(),
        "verifier must report no corruption:\n{}",
        String::from_utf8_lossy(&verify.stderr)
    );
    for backend in ["interp", "cranelift", "llvm"] {
        let run = axionc()
            .args(["run", "--backend", backend, &path])
            .output()
            .unwrap();
        assert_eq!(
            String::from_utf8_lossy(&run.stdout).trim(),
            "7",
            "{backend}: sndOf (…, 7) should return 7"
        );
    }
}

/// Closure-argument linearity for a CAPTURING-LAMBDA closure: a lambda capturing an enclosing
/// local (`\x -> x > n`) passed to `filter` over a heap element type. A preliminary inference
/// recovers the lambda's in-context type; specialization lifts it to a concretely-signed
/// top-level function whose leading param is the capture (`filter (hoflamcap0 n) xs`), so
/// `filter$$hoflamcap0` gets the concrete element type — AX0912 cannot arise. Before this a
/// capturing lambda over a heap type was AX0912-rejected (its captures had no name/type for the
/// lift). Asserts the gate accepts it (no AX0912) and every backend agrees (= 2).
#[test]
fn capturing_lambda_closure_over_heap_specializes_not_rejected() {
    let path = format!(
        "{}/tests/fixtures/hof_capturing_closure.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let gate = axionc().args(["--release", &path]).output().unwrap();
    let combined = format!(
        "{}{}",
        String::from_utf8_lossy(&gate.stdout),
        String::from_utf8_lossy(&gate.stderr)
    );
    assert!(
        !combined.contains("AX0912"),
        "a capturing-lambda closure over a heap type should specialize, not hit AX0912:\n{combined}"
    );
    for backend in ["interp", "cranelift", "llvm"] {
        let run = axionc()
            .args(["run", "--backend", backend, &path])
            .output()
            .unwrap();
        assert_eq!(
            String::from_utf8_lossy(&run.stdout).trim(),
            "2",
            "{backend}: keepAbove 2 over {{1,5,9}} should keep 2 elements"
        );
    }
}

/// Native currying, non-nullary: a function WITH params whose body is a curried lambda chain
/// (`foo x = \y -> \z -> …`) applied past its clause arity (`foo 10 20 30`). Its arity-1
/// returned closure was over-applied by `callclo` → native garbage. `absorb_lambda_caf`
/// merges ALL leading lambdas into the clause → a direct call. Asserts every backend agrees
/// (= 60), pinning the general fix (not just the nullary-CAF case).
#[test]
fn curried_partial_applied_over_arity_agrees_across_backends() {
    let path = format!(
        "{}/tests/fixtures/curried_partial.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    for backend in ["interp", "cranelift", "llvm"] {
        let run = axionc()
            .args(["run", "--backend", backend, &path])
            .output()
            .unwrap();
        assert_eq!(
            String::from_utf8_lossy(&run.stdout).trim(),
            "60",
            "{backend}: `foo x = \\y -> \\z -> …` applied to 3 args should compute 60, not garbage"
        );
    }
}

/// The drop verifier models closure ownership: without Auto-Drop's closure copies
/// (`AXION_NO_CLOSURE_COPIES`), the closures stored twice / borrowed into a structure
/// (`closure_in_structures.axi`) and the closure field shared by a returned record update
/// (`closure_fields.axi`) are native double frees — and the verifier must refuse them. With the
/// copies, both verify clean.
#[test]
fn verifier_refuses_shared_closures_without_the_copies() {
    for name in ["closure_in_structures.axi", "closure_fields.axi"] {
        let path = format!("{}/tests/fixtures/{name}", env!("CARGO_MANIFEST_DIR"));
        let ok = axionc().args(["--emit", "verify", &path]).output().unwrap();
        assert!(
            String::from_utf8_lossy(&ok.stdout).contains("no corruption"),
            "{name}: must verify clean with the copies"
        );
        let bad = axionc()
            .args(["--emit", "verify", &path])
            .env("AXION_NO_CLOSURE_COPIES", "1")
            // an owning clone takes the shared closure over, which removes the double free
            .env("AXION_NO_OWNING_CLONES", "1")
            .output()
            .unwrap();
        let out = String::from_utf8_lossy(&bad.stdout);
        assert!(
            out.contains("FAIL:"),
            "{name}: without the closure copies the verifier must refuse it, got:\n{out}"
        );
    }
}

/// No leak exemption for a MOVED-IN parameter: without the closure copies
/// (`AXION_NO_CLOSURE_COPIES`), `pick b f g = if b then f else g` takes both closures and
/// returns one — the other is never freed, and the verifier must report it (it used to be
/// exempt as a "moved-in leaf"). With the copies, `pick` borrows both and verifies clean.
#[test]
fn verifier_reports_a_moved_in_parameter_never_freed() {
    let path = format!(
        "{}/tests/fixtures/closure_fuzz_regressions.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let bad = axionc()
        .args(["--emit", "verify", &path])
        .env("AXION_NO_CLOSURE_COPIES", "1")
        .output()
        .unwrap();
    let out = String::from_utf8_lossy(&bad.stdout);
    assert!(
        out.contains("Leak: `g` in `pick`") && out.contains("Leak: `f` in `pick`"),
        "the unchosen moved-in closure must be reported as a leak, got:\n{out}"
    );
    let ok = axionc().args(["--emit", "verify", &path]).output().unwrap();
    assert!(String::from_utf8_lossy(&ok.stdout).contains("no corruption"));
}

/// A by-copy record update shares the base's non-updated heap fields with its result, and the
/// verifier models that sharing WITHIN a function too: without the two update-skip fixes
/// (`AXION_NO_UPDATE_SKIP_FIX`) a base freed whole while its result still lives — the base dying
/// first (`record_update_base_dies_first.axi`), or a closure body returning `p { v = … }` and then
/// freeing `p` (`axmpv_regressions.axi`) — is refused. With the fixes, both verify clean.
#[test]
fn verifier_refuses_a_base_freed_before_its_update_result() {
    for name in ["record_update_base_dies_first.axi", "axmpv_regressions.axi"] {
        let path = format!("{}/tests/fixtures/{name}", env!("CARGO_MANIFEST_DIR"));
        let ok = axionc().args(["--emit", "verify", &path]).output().unwrap();
        let oks = String::from_utf8_lossy(&ok.stdout);
        assert!(
            oks.contains("no corruption"),
            "{name}: must verify clean with the fixes, got:\n{oks}"
        );
        let bad = axionc()
            .args(["--emit", "verify", &path])
            .env("AXION_NO_UPDATE_SKIP_FIX", "1")
            .output()
            .unwrap();
        let out = String::from_utf8_lossy(&bad.stdout);
        assert!(
            out.contains("FAIL:") && out.contains("UseAfterFree"),
            "{name}: without the fixes the verifier must refuse it, got:\n{out}"
        );
    }
}

/// A generic function that returns pieces of a container it only BORROWS, reached through other
/// generic functions (a plain wrapper, a `where`-local, one holding a lambda, a lookup of the value
/// in a list of pairs, a pair of lists nested in `Just`), at heap types: the caller's container
/// and the result share elements. These compiled natively and double-freed (the call summaries
/// lost the sharing at an unresolved result type, and a field taken out of the result in a `case`
/// arm forgot it); the verifier must report each one with the copies off (`AXION_NO_ALIAS_COPY`).
/// With them on, the getters over several variables and the `where` wrapper are cloned per type
/// combination and copy the pieces out (verified clean); the ones with a lambda stay refused.
#[test]
fn sharing_through_generic_wrappers_is_caught() {
    let cases: [(&str, &str); 5] = [
        (
            "wrapper_two_vars",
            "grabHeads :: List a -> List b -> Maybe (a, b)
grabHeads xs ys = case xs of
  Nil -> Nothing
  Cons x _ -> case ys of
    Nil -> Nothing
    Cons y _ -> Just (x, y)

both :: List a -> List b -> Maybe (a, b)
both xs ys = grabHeads xs ys

main :: IO ()
main = case both (Cons (\"a\" ++ \"\") Nil) (Cons (\"c\" ++ \"\") Nil) of
  Nothing -> putStrLn \"none\"
  Just p -> case p of
    (x, y) -> putStrLn (x ++ y)
",
        ),
        (
            "where_wrapper",
            "b0 :: List a -> List b -> Maybe (a, b)
b0 xs ys = case xs of
  Nil -> Nothing
  Cons x _ -> case ys of
    Nil -> Nothing
    Cons y _ -> Just (x, y)

w0 :: List a -> List b -> Maybe (a, b)
w0 xs ys = go xs ys
  where
    go xs ys = b0 xs ys

main :: IO ()
main = do
  let l = [(\"s0\" ++ \"\")]
  let m = [(\"s1\" ++ \"\")]
  putStrLn (case w0 l m of
    Nothing -> \"-\"
    Just p -> case p of
      (x, y) -> x ++ y)
  putStrLn (show (length l))
",
        ),
        (
            "lambda_in_wrapper",
            "grabHead :: List a -> Maybe a
grabHead xs = case xs of
  Nil -> Nothing
  Cons y ys -> Just y

firstOf :: List a -> Maybe a
firstOf xs = let f = \\n -> n + 1 in if f 1 > 0 then grabHead xs else Nothing

main :: IO ()
main = case firstOf (Cons (\"a\" ++ \"\") (Cons \"b\" Nil)) of
  Nothing -> putStrLn \"none\"
  Just x -> putStrLn x
",
        ),
        (
            "tuple_in_list_lookup",
            "b2 :: Int -> List (Int, a) -> Maybe a
b2 k ps = case ps of
  Nil -> Nothing
  Cons p rest -> case p of
    (j, v) -> if j == k then Just v else b2 k rest

w0 :: Int -> List (Int, a) -> Maybe a
w0 k ps = let f = \\n -> n in b2 (f k) ps

main :: IO ()
main = do
  let a0 = [(1, (\"s0\" ++ \"\")), (2, (\"s20\" ++ \"\"))]
  putStrLn (case w0 2 a0 of
    Nothing -> \"-\"
    Just x -> x)
  putStrLn (show (length a0))
",
        ),
        (
            "nested_pair",
            "-- fuzz:wrappers
b0 :: Int -> List (Int, a) -> Maybe a
b0 k ps = case ps of
  Nil -> Nothing
  Cons p rest -> case p of
    (j, v) -> if j == k then Just v else b0 k rest

b1 :: List a -> List b -> Maybe (a, b)
b1 xs ys = case xs of
  Nil -> Nothing
  Cons x _ -> case ys of
    Nil -> Nothing
    Cons y _ -> Just (x, y)

b2 :: Int -> List (Int, a) -> Maybe a
b2 k ps = case ps of
  Nil -> Nothing
  Cons p rest -> case p of
    (j, v) -> if j == k then Just v else b2 k rest

w0 :: List a -> List b -> Maybe (a, b)
w0 xs ys = b1 xs ys

main :: IO ()
main = do
  let l0 = [[0, 1], [10, 11]]
  let m0 = [[30, 31]]
  putStrLn (case w0 l0 m0 of
    Nothing -> \"-\"
    Just p -> case p of
      (x, y) -> show x ++ show y)
  putStrLn (show (length m0))
  putStrLn (show (length l0))
",
        ),
    ];
    for (name, src) in cases {
        let path = std::env::temp_dir().join(format!("axion_verify_wrapper_{name}.axi"));
        std::fs::write(&path, src).unwrap();
        let out = axionc()
            .env("AXION_NO_ALIAS_COPY", "1")
            .env("AXION_NO_OWNING_CLONES", "1")
            .args(["--emit", "verify", path.to_str().unwrap()])
            .output()
            .unwrap();
        let text = String::from_utf8_lossy(&out.stdout);
        assert!(
            text.contains("FAIL:"),
            "{name}: the verifier must catch it, got:
{text}"
        );
        let copied = axionc()
            .args(["--emit", "verify", path.to_str().unwrap()])
            .output()
            .unwrap();
        let ctext = String::from_utf8_lossy(&copied.stdout);
        let cloned = matches!(
            name,
            "wrapper_two_vars"
                | "where_wrapper"
                | "nested_pair"
                | "lambda_in_wrapper"
                | "tuple_in_list_lookup"
        );
        assert_eq!(
            ctext.contains("FAIL:"),
            !cloned,
            "{name}: cloned = {cloned}, got:
{ctext}"
        );
    }
    // a lambda taking a generic heap value: the function is cloned at the call's type
    // (`firstOf$String`), where the lambda owns and frees a `List String`
    let path = std::env::temp_dir().join("axion_verify_wrapper_generic_lambda.axi");
    std::fs::write(
        &path,
        "grabHead :: List a -> Maybe a
grabHead xs = case xs of
  Nil -> Nothing
  Cons y ys -> Just y

firstOf :: List a -> Maybe a
firstOf xs = (\\z -> grabHead z) xs

main :: IO ()
main = case firstOf (Cons (\"a\" ++ \"\") (Cons \"b\" Nil)) of
  Nothing -> putStrLn \"none\"
  Just x -> putStrLn x
",
    )
    .unwrap();
    let out = axionc()
        .args(["--release", path.to_str().unwrap()])
        .output()
        .unwrap();
    let text = format!(
        "{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(out.status.success() && text.trim() == "a", "{text}");
    // inside a generic `where` function too: the local borrows the parameter it hands the lambda
    // (a copy goes to the closure call), so the caller keeps `s`
    let path = std::env::temp_dir().join("axion_verify_wrapper_local_lambda.axi");
    std::fs::write(
        &path,
        "wrap :: List a -> Maybe a
wrap xs = go xs
  where
    go zs = (\\v -> case v of
      Nil -> Nothing
      Cons y _ -> Just y) zs

main :: IO ()
main = do
  let s = [\"x\" ++ \"y\", \"z\"]
  putStrLn (case wrap s of
    Nothing -> \"-\"
    Just x -> x)
  putStrLn (show (length s))
",
    )
    .unwrap();
    let out = axionc()
        .args(["--release", path.to_str().unwrap()])
        .output()
        .unwrap();
    let text = format!(
        "{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(out.status.success() && text.trim() == "xy\n2", "{text}");
    // a local holding a lambda used at TWO types keeps its generic type: still refused (AX0916)
    let path = std::env::temp_dir().join("axion_verify_wrapper_local_two_types.axi");
    std::fs::write(
        &path,
        "both :: List String -> List (List Int) -> (Int, Int)
both xs ys = (go xs, go ys)
  where
    go zs = (\\v -> length v) zs

main :: IO ()
main = do
  let a = [\"a\" ++ \"b\", \"c\"]
  putStrLn (show (both a [[1], [2, 3]]))
",
    )
    .unwrap();
    let out = axionc()
        .args(["--check", "--release", path.to_str().unwrap()])
        .output()
        .unwrap();
    let text = format!(
        "{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(
        !out.status.success() && text.contains("AX0916") && text.contains("holds a lambda"),
        "{text}"
    );
}

/// Runs `axionc ARGS file` on `src`, returning (success, stdout + stderr).
fn run_src(name: &str, args: &[&str], src: &str) -> (bool, String) {
    let path = std::env::temp_dir().join(format!("axion_verify_{name}.axi"));
    std::fs::write(&path, src).unwrap();
    let out = axionc()
        .args(args)
        .arg(path.to_str().unwrap())
        .output()
        .unwrap();
    let text = format!(
        "{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
    (out.status.success(), text)
}

/// Local functions: a `where` nested in a local's `where`, a `where` lined up under `case` arms,
/// a local passed by name to `map` (the caller only lends its list), a `let` function capturing
/// a String it concatenates — native and equal to the interpreter; a `++` at a type variable is
/// refused natively (it was compiled as the list `append` on a String).
#[test]
fn local_functions_nested_and_by_name() {
    let src = "tag :: String -> List String -> List String
tag pre xs = go xs
  where
    go ys = map mark ys
      where
        mark s = pre ++ \":\" ++ s

count :: List (List String) -> Int
count xss = go xss
  where
    go ys = case ys of
      Nil -> 0
      Cons zs rest -> sz zs + go rest
      where
        sz l = length l

names :: String -> List String -> List String
names sep xs =
  let deco s = sep ++ s in map deco xs

main :: IO ()
main = do
  let p = \"p\" ++ \"\"
  let l = [\"ab\" ++ \"\", \"c\"]
  putStrLn (strJoin \",\" (tag p l))
  putStrLn (strJoin \",\" (names \"-\" l))
  putStrLn (strJoin \",\" l)
  putStrLn (show (count [l, [\"x\"]]))
";
    let want = "p:ab,p:c\n-ab,-c\nab,c\n3";
    let (ok, text) = run_src("local_fns_interp", &[], src);
    assert!(ok && text.trim() == want, "{text}");
    let (ok, text) = run_src("local_fns_native", &["--release"], src);
    assert!(ok && text.trim() == want, "{text}");
    let poly = "cat :: a -> a -> a
cat x y = x ++ y

main :: IO ()
main = putStrLn (cat \"a\" \"b\")
";
    let (ok, text) = run_src("poly_concat", &["--check", "--release"], poly);
    assert!(
        !ok && text.contains("AX0916") && text.contains("`++`"),
        "{text}"
    );
    let (ok, text) = run_src("poly_concat_interp", &[], poly);
    assert!(ok && text.trim() == "ab", "{text}");
}

/// Values built into constructors and lambdas' captures: a String stored in a constructor and
/// used again, the same String twice in a list (copied, the checker exempting Strings from
/// AX0001); a lambda building its capture into the values it makes (`\x -> Cons x ys`, `\_ -> Box
/// s`, a record, a tuple in a generic function — spec R11c: each run builds in a copy, the capture
/// stays usable and its owner frees it), a record getter passed by name. Native and equal to the
/// interpreter; the generic tuple double-freed natively, the others were refused or leaked.
#[test]
fn values_built_into_constructors_and_captures() {
    let src = "data Box = Box String
data P = P { nm :: String, k :: Int }

unb :: Box -> String
unb b = case b of
  Box t -> t

reuse :: String -> String
reuse a = let p = Box a in unb p ++ a

boxes :: String -> List Box
boxes s = map (\\_ -> Box s) [1, 2]

folded :: String -> List Box
folded s = foldr (\\n acc -> Cons (Box s) acc) Nil [1, 2]

prepend :: List String -> List (List String)
prepend ys = map (\\x -> Cons x ys) [\"a\", \"b\"] ++ [ys]

recs :: String -> List P
recs s = map (\\i -> P { nm = s, k = i }) [1, 2]

pairs :: a -> List Int -> List (a, Int)
pairs s ns = map (\\n -> (s, n)) ns

main :: IO ()
main = do
  let s = \"x\" ++ \"y\"
  putStrLn (reuse s)
  putStrLn (strConcat [s, chr 33, s])
  putStrLn (strJoin \",\" (map unb (boxes s)))
  putStrLn (strJoin \",\" (map unb (folded s)))
  putStrLn (show (length (prepend [s, \"z\"])))
  putStrLn (strJoin \",\" (map nm (recs s)))
  putStrLn (show (length (pairs [1, 2] [1, 2, 3])))
  putStrLn s
";
    let want = "xyxy\nxy!xy\nxy,xy\nxy,xy\n3\nxy,xy\n3\nxy";
    let (ok, text) = run_src("built_in_interp", &[], src);
    assert!(ok && text.trim() == want, "{text}");
    let (ok, text) = run_src("built_in_native", &["--release"], src);
    assert!(ok && text.trim() == want, "{text}");
}

/// Strings are bytes on every backend: `chr` of a byte above 127 is that one byte, `strLen` and
/// `charAt` count bytes, `substr` may cut a UTF-8 character in two (the interpreter held UTF-8
/// text: `chr 200` was two bytes there, a cut character became U+FFFD).
#[test]
fn strings_are_bytes_on_every_backend() {
    let src = "sumB :: String -> Int -> Int
sumB s i = if i >= strLen s then 0 else charAt i s * (i + 1) + sumB s (i + 1)

main :: IO ()
main = do
  let c = chr 200
  let t = \"aç\" ++ c
  putStrLn (show (strLen c))
  putStrLn (show (strLen t))
  putStrLn (show (sumB t 0))
  putStrLn (show (charAt 2 t))
  putStrLn (show (strLen (substr 0 2 t)))
  putStrLn (show (sumB (substr 2 2 t) 0))
";
    let want = "1\n4\n1788\n167\n2\n567";
    for (name, args) in [
        ("bytes_interp", &[][..]),
        ("bytes_cranelift", &["--backend", "cranelift"][..]),
        ("bytes_native", &["--release"][..]),
    ] {
        let (ok, text) = run_src(name, args, src);
        assert!(ok && text.trim() == want, "{name}: {text}");
    }
}

/// A list `++` of heap elements read by a borrowing callee: the caller's drop of the result
/// must be keyed at the element type. Without that key (`AXION_NO_CONCAT_KEY`), `drop r : List`
/// freed no element — a leak the verifier passed, as a bare key agreed with any `List$…`.
#[test]
fn verifier_catches_concat_results_dropped_without_their_elements() {
    let path = format!(
        "{}/tests/fixtures/concat_heap_elements.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let ok = axionc().args(["--emit", "verify", &path]).output().unwrap();
    let oks = String::from_utf8_lossy(&ok.stdout);
    assert!(
        oks.contains("no corruption"),
        "normal build must verify clean:\n{oks}"
    );
    let bad = axionc()
        .args(["--emit", "verify", &path])
        .env("AXION_NO_CONCAT_KEY", "1")
        .output()
        .unwrap();
    let bads = String::from_utf8_lossy(&bad.stdout);
    assert!(
        bads.contains("TypeMismatch: `") && bads.contains("in `main`"),
        "the bare-key drop must be refused:\n{bads}"
    );
}

/// A field read handed to a function that keeps it, with the same field read again later
/// (`step (st o1)` twice): the first read is a copy. Without it (`AXION_NO_FIELD_REREAD_COPY`)
/// both results hold `o1`'s record, and the verifier refuses the build.
#[test]
fn verifier_catches_a_field_read_given_away_then_read_again() {
    let path = format!(
        "{}/tests/fixtures/field_read_passed_twice.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let ok = axionc().args(["--emit", "verify", &path]).output().unwrap();
    let oks = String::from_utf8_lossy(&ok.stdout);
    assert!(
        oks.contains("no corruption"),
        "normal build must verify clean:\n{oks}"
    );
    let bad = axionc()
        .args(["--emit", "verify", &path])
        .env("AXION_NO_FIELD_REREAD_COPY", "1")
        // (the earlier-read copy covers this shape too)
        .env("AXION_NO_EARLIER_READ_COPY", "1")
        .output()
        .unwrap();
    let bads = String::from_utf8_lossy(&bad.stdout);
    assert!(
        bads.contains("DropOfAlias: `_t6` in `main`"),
        "the shared field must be refused without the copy:\n{bads}"
    );
}

/// `update_capture_shapes.axi` verifies clean; each fix turned off brings back what it fixed.
#[test]
fn verifier_catches_each_update_capture_shape_without_its_fix() {
    let path = format!(
        "{}/tests/fixtures/update_capture_shapes.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let ok = axionc().args(["--emit", "verify", &path]).output().unwrap();
    let oks = String::from_utf8_lossy(&ok.stdout);
    assert!(
        oks.contains("no corruption findings (0 leak note(s))"),
        "normal build must verify clean:\n{oks}"
    );
    for (knob, want) in [
        (
            "AXION_NO_UPDATE_CAPTURE_TYPE",
            "DropOfAlias: `p2` in `lam$0`",
        ),
        ("AXION_NO_COND_CAPTURE_TYPE", "DropOfAlias: `p2` in `lam$1`"),
        ("AXION_NO_CLOSURE_DIES_FREE", "Leak: `p2` in `pickS`"),
        (
            "AXION_NO_UPDATE_MOVED_FIELDS",
            "UseAfterFree: `_t3` in `addAll`",
        ),
        ("AXION_NO_PATH_SHARES", "UseAfterFree: `_t6` in `step`"),
        (
            "AXION_NO_MOVEOUT_THROUGH_DO",
            "DropOfAlias: `_t3` in `leftover`",
        ),
    ] {
        let bad = axionc()
            .args(["--emit", "verify", &path])
            .env(knob, "1")
            .output()
            .unwrap();
        let bads = String::from_utf8_lossy(&bad.stdout);
        assert!(bads.contains(want), "{knob}: expected `{want}`:\n{bads}");
    }
}

/// `tail_update_arm_shapes.axi` verifies clean; with the tail-update arms turned off, the record
/// whose field was moved out is left unfreed in the arms that update it (its field freed with it
/// elsewhere), and a read of it used after its update is freed before that use.
#[test]
fn verifier_catches_each_tail_update_arm_shape_without_its_fix() {
    let path = format!(
        "{}/tests/fixtures/tail_update_arm_shapes.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let ok = axionc().args(["--emit", "verify", &path]).output().unwrap();
    let oks = String::from_utf8_lossy(&ok.stdout);
    assert!(
        oks.contains("no corruption findings (0 leak note(s))"),
        "normal build must verify clean:\n{oks}"
    );
    let bad = axionc()
        .args(["--emit", "verify", &path])
        .env("AXION_NO_TAIL_UPDATE_ARMS", "1")
        .output()
        .unwrap();
    let bads = String::from_utf8_lossy(&bad.stdout);
    for want in [
        "DropOfAlias: `_t0` in `a1`",
        "Leak: `h` in `a2`",
        "Leak: `h` in `a4`",
        "DropOfAlias: `_t0` in `a6`",
        "UseAfterFree: `q` in `st`",
    ] {
        assert!(bads.contains(want), "expected `{want}`:\n{bads}");
    }
}

/// `mixed_borrow_tails.axi` verifies clean; without the copies of its borrowed arms, the value they
/// make (owned on one path, the caller's element on another) is caught where it is freed: by a
/// callee, inside a list a callee frees; and where it is only read, its fresh path leaks; a field
/// of an owned value read after its owner is used up; a getter's result beside a fresh value.
#[test]
fn verifier_catches_mixed_borrow_tails_without_their_copies() {
    let path = format!(
        "{}/tests/fixtures/mixed_borrow_tails.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let ok = axionc().args(["--emit", "verify", &path]).output().unwrap();
    let oks = String::from_utf8_lossy(&ok.stdout);
    assert!(
        oks.contains("no corruption findings (0 leak note(s))"),
        "normal build must verify clean:\n{oks}"
    );
    let bad = axionc()
        .args(["--emit", "verify", &path])
        .env("AXION_NO_MIXED_TAIL_COPY", "1")
        .output()
        .unwrap();
    let bads = String::from_utf8_lossy(&bad.stdout);
    for want in [
        "DoubleFree: `a` in `go`",
        "DoubleFree: `b` in `go2`",
        "Leak: `a` in `peek`",
        "UseAfterFree: `v` in `fieldOrFresh`",
        "Leak: `v` in `getterOrFresh`",
        "Unbalanced: `a0` in `paramOrFresh`",
    ] {
        assert!(bads.contains(want), "expected `{want}`:\n{bads}");
    }
}

/// `update_base_dies.axi` verifies clean; with both sides of the update skipping the fields they
/// share (the result's skip left as if the base outlived it), the leak is caught.
#[test]
fn verifier_catches_an_update_whose_both_sides_skip_shared_fields() {
    let path = format!(
        "{}/tests/fixtures/update_base_dies.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let ok = axionc().args(["--emit", "verify", &path]).output().unwrap();
    let oks = String::from_utf8_lossy(&ok.stdout);
    assert!(
        oks.contains("no corruption findings (0 leak note(s))"),
        "normal build must verify clean:\n{oks}"
    );
    let bad = axionc()
        .args(["--emit", "verify", &path])
        .env("AXION_NO_UPDATE_OWNER_FIX", "1")
        .output()
        .unwrap();
    let bads = String::from_utf8_lossy(&bad.stdout);
    assert!(
        bads.contains("Leak: `_t3` in `both`"),
        "expected the leak:\n{bads}"
    );
}

/// `update_borrowed_base.axi` verifies clean; with the dies-at-update rule applied to any base (as
/// 471e99d did), the update of a getter's result goes whole to an owning call, which the verifier
/// refuses: it frees the fields the result shares with a record not owned there.
#[test]
fn verifier_catches_an_update_of_a_borrowed_base_handed_on_whole() {
    let path = format!(
        "{}/tests/fixtures/update_borrowed_base.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let ok = axionc().args(["--emit", "verify", &path]).output().unwrap();
    let oks = String::from_utf8_lossy(&ok.stdout);
    assert!(
        oks.contains("no corruption findings (0 leak note(s))"),
        "normal build must verify clean:\n{oks}"
    );
    let bad = axionc()
        .args(["--emit", "verify", &path])
        .env("AXION_UPDATE_OWNER_ANY_BASE", "1")
        .output()
        .unwrap();
    let bads = String::from_utf8_lossy(&bad.stdout);
    assert!(
        bads.contains("DoubleFree: `_t3` in `f1`"),
        "expected the double free:\n{bads}"
    );
    let blind = axionc()
        .args(["--emit", "verify", &path])
        .env("AXION_UPDATE_OWNER_ANY_BASE", "1")
        .env("AXION_NO_FOREIGN_SHARE_MOVE", "1")
        .output()
        .unwrap();
    assert!(
        !String::from_utf8_lossy(&blind.stdout).contains("DoubleFree"),
        "without the move check the verifier was blind to it"
    );
}

/// `field_read_branch_shapes.axi` verifies clean; each of its two fixes turned off brings back
/// what it fixed: the record left unfreed in the arm that updates it, and the base drop of one
/// arm skipping the fields the other arm's result shares.
#[test]
fn verifier_catches_each_field_read_branch_shape_without_its_fix() {
    let path = format!(
        "{}/tests/fixtures/field_read_branch_shapes.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let ok = axionc().args(["--emit", "verify", &path]).output().unwrap();
    let oks = String::from_utf8_lossy(&ok.stdout);
    assert!(
        oks.contains("no corruption findings (0 leak note(s))"),
        "normal build must verify clean:\n{oks}"
    );
    for (knob, want) in [
        (
            "AXION_NO_SCALAR_READ_ALIAS",
            "Unbalanced: `s` in `recopied`",
        ),
        ("AXION_NO_SCALAR_READ_ALIAS", "Unbalanced: `s` in `fresh`"),
        (
            "AXION_NO_UPDATE_SKIP_CONFLICT",
            "UseAfterFree: `_d1000000` in `either2`",
        ),
        (
            "AXION_NO_UPDATE_SKIP_CONFLICT",
            "UseAfterFree: `_d1000000` in `chained`",
        ),
    ] {
        // (`fresh` reads a field of a field: the nested-field rule keeps `s` owned there too)
        let bad = axionc()
            .args(["--emit", "verify", &path])
            .env(knob, "1")
            .env("AXION_NO_NESTED_FIELD_FRESH", "1")
            // (the owner swap's newer rules cover the skip-conflict shapes too)
            .env("AXION_NO_SWAP_KEEPS_MOVED", "1")
            .env("AXION_NO_SWAP_ARM_DROPS", "1")
            .output()
            .unwrap();
        let bads = String::from_utf8_lossy(&bad.stdout);
        assert!(bads.contains(want), "{knob}: expected `{want}`:\n{bads}");
    }
}

/// `arm_reclaim_shapes.axi` verifies clean; each fix turned off brings back what it fixed. And
/// the verifier's scalar binder rule stays to scalars: a `Maybe String` binder still points into
/// its record, read after the record was moved it is a use after free.
#[test]
fn verifier_catches_each_arm_reclaim_shape_without_its_fix() {
    let path = format!(
        "{}/tests/fixtures/arm_reclaim_shapes.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let ok = axionc().args(["--emit", "verify", &path]).output().unwrap();
    let oks = String::from_utf8_lossy(&ok.stdout);
    assert!(
        oks.contains("no corruption findings (0 leak note(s))"),
        "normal build must verify clean:\n{oks}"
    );
    for (knob, want) in [
        ("AXION_NO_PATH_PROJ_SKIPS", "Leak: `_t9` in `tagged`"),
        ("AXION_NO_FIELD_SCRUT_CASE", "Leak: `g` in `handed`"),
        (
            "AXION_NO_BORROWED_SCALAR_FIELD",
            "UseAfterFree: `k` in `counted`",
        ),
    ] {
        let bad = axionc()
            .args(["--emit", "verify", &path])
            .env(knob, "1")
            .output()
            .unwrap();
        let bads = String::from_utf8_lossy(&bad.stdout);
        assert!(bads.contains(want), "{knob}: expected `{want}`:\n{bads}");
    }
    let src = "data G = G { found :: Maybe Int, left :: List Int, note :: Maybe String }

keep :: G -> Int
keep g = length (left g)

sink :: G -> G
sink g = g

noted :: Int -> String
noted n = do
  let g = G (Just n) [n] (Just (\"t\" ++ \"o\"))
  case note g of
    Just s -> if n > 2 then s ++ show (keep (sink g)) else s
    Nothing -> \"e\"

main :: IO ()
main = putStrLn (noted 3)
";
    let path = std::env::temp_dir().join("axion_verify_heap_binder_after_move.axi");
    std::fs::write(&path, src).unwrap();
    let out = axionc()
        .args(["--emit", "verify", path.to_str().unwrap()])
        .output()
        .unwrap();
    let outs = String::from_utf8_lossy(&out.stdout);
    assert!(
        outs.contains("UseAfterFree: `s` in `noted`"),
        "a heap binder read after its record moved must be refused:\n{outs}"
    );
}

/// A lambda that reads a value given to the same call (`apply (\\t -> bump (cn c) t) c`): the
/// lambda's capture becomes a parameter beside `c`, lent, while `c` is handed over; the callee
/// frees `c`, then reads what it was lent — a use after free ASan saw in axwl. Refused; with the
/// check off (`AXION_NO_LENT_AND_GIVEN`) nothing else notices it.
#[test]
fn verifier_catches_a_value_lent_and_given_to_one_call() {
    let src = "\
data St = St { n :: Int, xs :: List Int }
data C = C { cn :: Int, cst :: St, tag :: String }

apply :: (St -> St) -> C %1 -> C
apply f c = case c of
  C i t g -> C i (f t) g

bump :: Int -> St -> St
bump k t = t { n = n t + k }

main :: IO ()
main = do
  let cs = [C 1 (St 0 [1]) \"a\", C 2 (St 0 [2]) \"b\"]
  let cs2 = map (\\c -> apply (\\t -> bump (cn c) t) c) cs
  putStrLn (showInt (sum (map (\\c -> n (cst c)) cs2)))
";
    let path = std::env::temp_dir().join("axion_verify_lent_and_given.axi");
    std::fs::write(&path, src).unwrap();
    let out = axionc()
        .args(["--emit", "verify", path.to_str().unwrap()])
        .output()
        .unwrap();
    let outs = String::from_utf8_lossy(&out.stdout);
    assert!(
        outs.contains("UseAfterFree: `c` in `hoflam"),
        "a value lent and given to one call must be refused:\n{outs}"
    );
    let off = axionc()
        .args(["--emit", "verify", path.to_str().unwrap()])
        .env("AXION_NO_LENT_AND_GIVEN", "1")
        .output()
        .unwrap();
    let offs = String::from_utf8_lossy(&off.stdout);
    assert!(
        offs.contains("no corruption findings"),
        "without the check the verifier misses it (the hole this closes):\n{offs}"
    );
}

/// The verifier knows a parametric field's instance: freed at the bare head (the old lowering,
/// `AXION_NO_FIELD_INST_DROP`) it is a TypeMismatch — the elements would leak, as every String of
/// a `Set String` did through `setToList`.
#[test]
fn verifier_catches_a_parametric_field_freed_at_its_bare_head() {
    let path = format!(
        "{}/tests/fixtures/param_field_inst_drop.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let ok = axionc().args(["--emit", "verify", &path]).output().unwrap();
    let oks = String::from_utf8_lossy(&ok.stdout);
    assert!(
        oks.contains("no corruption findings (0 leak note(s))"),
        "normal build must verify clean:\n{oks}"
    );
    let bad = axionc()
        .args(["--emit", "verify", &path])
        .env("AXION_NO_FIELD_INST_DROP", "1")
        .output()
        .unwrap();
    let bads = String::from_utf8_lossy(&bad.stdout);
    for want in [
        "TypeMismatch: `m` in `bagLen$String`",
        "TypeMismatch: `m` in `tallyKeys$String`",
    ] {
        assert!(bads.contains(want), "expected `{want}`:\n{bads}");
    }
}

/// `case_field_shapes.axi` verifies clean; each of its four fixes turned off brings back what it
/// fixed: the scrutinee unfreed beside a returned scalar field (`AXION_NO_SCALAR_VIEW_BINDERS`),
/// the list element taken for a heap value (`AXION_NO_SHARE_KEY_SCALAR`), the `_` field's owner
/// leaked (`AXION_NO_WILD_FIELD_NAMES`), the arm's temp leaked — now seen by the verifier
/// (`AXION_NO_LET_COND_ARMS`).
#[test]
fn verifier_catches_each_case_field_shape_without_its_fix() {
    let path = format!(
        "{}/tests/fixtures/case_field_shapes.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let ok = axionc().args(["--emit", "verify", &path]).output().unwrap();
    let oks = String::from_utf8_lossy(&ok.stdout);
    assert!(
        oks.contains("no corruption findings (0 leak note(s))"),
        "normal build must verify clean:\n{oks}"
    );
    // (the list tail of (2) is keyed both by its share key and, as a parametric field, by its
    // instance (`AXION_NO_FIELD_INST_KEY`): either one alone tells its `Int` is a value)
    for (knobs, want) in [
        (
            &["AXION_NO_SCALAR_VIEW_BINDERS"][..],
            "Unbalanced: `a` in `keep`",
        ),
        (
            &["AXION_NO_SHARE_KEY_SCALAR", "AXION_NO_FIELD_INST_KEY"][..],
            "Duplicated: `c` in `pick`",
        ),
        (
            &["AXION_NO_WILD_FIELD_NAMES"][..],
            "Leak: `sc` in `release`",
        ),
        // (a value dying in the arms walks them too: `AXION_NO_LET_COND_DYING`)
        (
            &["AXION_NO_LET_COND_ARMS", "AXION_NO_LET_COND_DYING"][..],
            "Leak: `_t",
        ),
    ] {
        let knob = knobs.join("+");
        let mut cmd = axionc();
        cmd.args(["--emit", "verify", &path]);
        for k in knobs {
            cmd.env(k, "1");
        }
        let bad = cmd.output().unwrap();
        let bads = String::from_utf8_lossy(&bad.stdout);
        assert!(bads.contains(want), "{knob}: expected `{want}`:\n{bads}");
    }
}

/// A `where`-local calling a function whose lambda call gets a copy of the parameter
/// (`go xs = viaLam xs`, `viaLam xs = (\z -> firstOf z) xs`) borrows it. Without the copy seen in
/// the locals' analysis (`AXION_NO_WHERE_CALLEE_CLOCOPY`) the local owns and frees the caller's
/// list, and the verifier refuses the build.
#[test]
fn verifier_catches_a_where_local_freeing_a_lambda_wrappers_argument() {
    let path = format!(
        "{}/tests/fixtures/where_calls_lambda_wrapper.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let ok = axionc().args(["--emit", "verify", &path]).output().unwrap();
    let oks = String::from_utf8_lossy(&ok.stdout);
    assert!(
        oks.contains("no corruption"),
        "normal build must verify clean:\n{oks}"
    );
    let bad = axionc()
        .args(["--emit", "verify", &path])
        .env("AXION_NO_WHERE_CALLEE_CLOCOPY", "1")
        .output()
        .unwrap();
    let bads = String::from_utf8_lossy(&bad.stdout);
    assert!(
        bads.contains("UseAfterFree: `ws` in `main`"),
        "the freed list must be refused without the copy:\n{bads}"
    );
}

/// `closure_lent_and_given.axi`: a capture of a closure handed to a call that is also given to it
/// (`foldr (\\x acc -> v) v xs`) is freed by the call while the closure still reads it. The verifier
/// reports it; without the rule it saw nothing, and the program compiled to a use after free.
#[test]
fn verifier_catches_a_capture_given_to_the_call_its_closure_is_lent_to() {
    let path = format!(
        "{}/tests/fixtures/closure_lent_and_given.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let out = axionc().args(["--emit", "verify", &path]).output().unwrap();
    let s = String::from_utf8_lossy(&out.stdout);
    assert!(
        s.contains("UseAfterFree: `v` in `keepLast$String$Int`"),
        "{s}"
    );
    let off = axionc()
        .args(["--emit", "verify", &path])
        .env("AXION_NO_LENT_BY_CLOSURE", "1")
        .output()
        .unwrap();
    let s = String::from_utf8_lossy(&off.stdout);
    assert!(s.contains("ok: no corruption findings"), "{s}");
}

/// `nested_piece_freed.axi`: a field of a field (`acts (rio r)`) used after the record is freed at
/// its last read, which frees `rio` too. The drop pass no longer places it so; with the placement
/// brought back (`AXION_NO_PIECES_DEAD_CHECK=1`) the verifier refuses it, where it was blind to a
/// piece read out of a freed field (`AXION_NO_NESTED_PROJECTION_KILL=1`): a native crash in axwl.
#[test]
fn verifier_catches_a_nested_piece_used_after_its_record_is_freed() {
    let path = format!(
        "{}/tests/fixtures/nested_piece_freed.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let run = |env: &[(&str, &str)]| {
        let mut c = axionc();
        c.args(["--emit", "verify", &path]);
        for (k, v) in env {
            c.env(k, v);
        }
        String::from_utf8_lossy(&c.output().unwrap().stdout).into_owned()
    };
    let s = run(&[]);
    assert!(s.contains("ok: no corruption findings"), "{s}");
    // (the move-out's wait for pieces at any depth places it right too: AXION_NO_DEEP_PIECES)
    let s = run(&[
        ("AXION_NO_PIECES_DEAD_CHECK", "1"),
        ("AXION_NO_DEEP_PIECES", "1"),
    ]);
    assert!(
        s.contains("UseAfterFree:") && s.contains("in `main`"),
        "{s}"
    );
    let s = run(&[
        ("AXION_NO_PIECES_DEAD_CHECK", "1"),
        ("AXION_NO_DEEP_PIECES", "1"),
        ("AXION_NO_NESTED_PROJECTION_KILL", "1"),
    ]);
    assert!(s.contains("ok: no corruption findings"), "{s}");
}

/// `let_case_binder_owned.axi`: a let-bound `case` arm freeing the Maybe's shell owns `p`; without
/// that (`AXION_NO_LET_CASE_BINDERS=1`) `p` leaks and the verifier says so.
#[test]
fn verifier_catches_a_let_bound_case_binder_never_freed() {
    let path = format!(
        "{}/tests/fixtures/let_case_binder_owned.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let ok = axionc().args(["--emit", "verify", &path]).output().unwrap();
    let oks = String::from_utf8_lossy(&ok.stdout);
    assert!(
        oks.contains("no corruption findings (0 leak note(s))"),
        "{oks}"
    );
    let bad = axionc()
        .args(["--emit", "verify", &path])
        .env("AXION_NO_LET_CASE_BINDERS", "1")
        .output()
        .unwrap();
    let bads = String::from_utf8_lossy(&bad.stdout);
    for want in ["Leak: `p` in `found`", "Leak: `p` in `made`"] {
        assert!(bads.contains(want), "expected `{want}`:\n{bads}");
    }
}

/// `let_cond_dying_field.axi`: a record dying in a let-bound conditional is taken apart on each
/// branch; freed whole after its last mention (`AXION_NO_LET_COND_DYING=1`) the verifier refuses
/// the list then consumed (UseAfterFree) and the one only read (Leak).
#[test]
fn verifier_catches_a_record_freed_whole_while_its_field_is_consumed() {
    let path = format!(
        "{}/tests/fixtures/let_cond_dying_field.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let ok = axionc().args(["--emit", "verify", &path]).output().unwrap();
    let oks = String::from_utf8_lossy(&ok.stdout);
    assert!(
        oks.contains("no corruption findings (0 leak note(s))"),
        "{oks}"
    );
    let bad = axionc()
        .args(["--emit", "verify", &path])
        .env("AXION_NO_LET_COND_DYING", "1")
        // (the arm-path skips alone already keep `flat`'s `else` arm from the `then` arm's skip)
        .env("AXION_NO_ARM_PATH_SKIPS", "1")
        // (the earlier-read copy covers `nested` too)
        .env("AXION_NO_EARLIER_READ_COPY", "1")
        .output()
        .unwrap();
    let bads = String::from_utf8_lossy(&bad.stdout);
    for want in ["UseAfterFree: `_t2` in `nested`", "Leak: `_t2` in `flat`"] {
        assert!(bads.contains(want), "expected `{want}`:\n{bads}");
    }
}

/// `skip_untaken_leak.axi`: a skip-drop leaving a heap field nobody took on its path is a leak.
/// The refused owning-clone version (kept by `AXION_OWNING_KEEP_REFUSED=1`) is reported; without
/// the check (`AXION_NO_SKIP_UNTAKEN_LEAK=1`) it was not — a leak LSan found and the verifier
/// passed (fuzz `nested_fields`).
#[test]
fn verifier_catches_a_skipped_field_nobody_took() {
    let path = format!(
        "{}/tests/fixtures/skip_untaken_leak.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let run = |env: &[(&str, &str)]| {
        let mut c = axionc();
        c.args(["--emit", "verify", &path]);
        for (k, v) in env {
            c.env(k, v);
        }
        String::from_utf8_lossy(&c.output().unwrap().stdout).into_owned()
    };
    let s = run(&[]);
    assert!(
        s.contains("ok: no corruption findings (0 leak note(s))"),
        "{s}"
    );
    // (with the arm-path skips on, the clone's `Nothing` arm no longer gets the skip at all)
    let s = run(&[
        ("AXION_OWNING_KEEP_REFUSED", "1"),
        ("AXION_NO_ARM_PATH_SKIPS", "1"),
    ]);
    assert!(s.contains("Leak: `r` in `f1`"), "{s}");
    let s = run(&[
        ("AXION_OWNING_KEEP_REFUSED", "1"),
        ("AXION_NO_ARM_PATH_SKIPS", "1"),
        ("AXION_NO_SKIP_UNTAKEN_LEAK", "1"),
    ]);
    assert!(!s.contains("Leak: `r` in `f1`"), "{s}");
}

/// `arm_field_moves.axi`: each knob turning off one of the fixes for a field moved out inside a
/// branch leaves code the verifier refuses (and none is refused with all on).
#[test]
fn verifier_catches_a_field_moved_out_in_one_branch() {
    let path = format!(
        "{}/tests/fixtures/arm_field_moves.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let run = |knob: Option<&str>| {
        let mut c = axionc();
        c.args(["--emit", "verify", &path]);
        if let Some(k) = knob {
            c.env(k, "1");
            // (the earlier-read copy covers several of these shapes too)
            c.env("AXION_NO_EARLIER_READ_COPY", "1");
            c.env("AXION_NO_LIVE_ROOT_PIECE", "1");
        }
        String::from_utf8_lossy(&c.output().unwrap().stdout).into_owned()
    };
    let s = run(None);
    assert!(
        s.contains("ok: no corruption findings (0 leak note(s))"),
        "{s}"
    );
    for (knob, want) in [
        ("AXION_NO_ARM_PATH_SKIPS", "Leak: `r` in `pathArm`"),
        ("AXION_NO_EVEN_ARMS", "Leak: `r` in `evenArm`"),
        ("AXION_NO_RET_MOVED_SLOTS", "Leak: `r` in `evenArm`"),
        ("AXION_NO_JOIN_MOVEOUT", "DropOfAlias: `_t2` in `evenArm`"),
        (
            "AXION_NO_JOIN_REREAD_COPY",
            "DropOfAlias: `_t3` in `nestedArm`",
        ),
    ] {
        let s = run(Some(knob));
        assert!(s.contains(want), "{knob}: {s}");
    }
}

/// `update_shared_moves.axi`: each knob turning off one of the lowering fixes for fields moved
/// out of by-copy updates leaves code the verifier refuses (none refused with all on).
#[test]
fn verifier_refuses_closure_lent_elements_without_their_clones() {
    // a higher-order function borrowing its lists hands their elements to a closure
    // (`hof_elem_clones.axi`): it is cloned at their types, where they are copied first; without
    // those clones the generic body is reached with heap elements, and the verifier must refuse
    // the calls (it used to accept them all: shipped double frees in `zip`, `mapMaybe`, …)
    let path = format!(
        "{}/tests/fixtures/hof_elem_clones.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let run = |knobs: &[&str]| {
        let mut c = axionc();
        c.args(["--emit", "verify", &path]);
        for k in knobs {
            c.env(k, "1");
        }
        String::from_utf8_lossy(&c.output().unwrap().stdout).into_owned()
    };
    let s = run(&[]);
    assert!(
        s.contains("ok: no corruption findings (0 leak note(s))"),
        "{s}"
    );
    let s = run(&["AXION_NO_HOF_ELEM_CLONES"]);
    for f in [
        "main",
        "anyOf$String",
        "sizes$String",
        "zip$(Int,Int)$String",
    ] {
        assert!(s.contains(&format!("in `{f}`")), "{f}: {s}");
    }
    let s = run(&["AXION_NO_HOF_ELEM_CLONES", "AXION_NO_CLOSURE_LENT_CHECK"]);
    assert!(s.contains("ok: no corruption findings"), "{s}");
}

#[test]
fn verifier_refuses_let_bound_pieces_built_into_new_values() {
    // a piece of a borrowed value bound by a `let` and taken apart (`let_bound_pieces.axi`): the
    // lowering copies the field it builds into a new value; without that copy the verifier must
    // refuse each function itself (it used to accept them all: a shipped double free), and it is
    // the embedded-interior rule that does
    let path = format!(
        "{}/tests/fixtures/let_bound_pieces.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let run = |knobs: &[&str]| {
        let mut c = axionc();
        c.args(["--emit", "verify", &path]);
        for k in knobs {
            c.env(k, "1");
        }
        String::from_utf8_lossy(&c.output().unwrap().stdout).into_owned()
    };
    let s = run(&[]);
    assert!(
        s.contains("ok: no corruption findings (0 leak note(s))"),
        "{s}"
    );
    let s = run(&["AXION_NO_LET_PIECE_COPY"]);
    for f in ["boxed", "eitherHalf", "sndTaken", "hoflamcap1"] {
        assert!(
            s.contains(&format!("EmbeddedBorrow: `tok` in `{f}`")),
            "{f}: {s}"
        );
    }
    let s = run(&["AXION_NO_LET_PIECE_COPY", "AXION_NO_EMBEDDED_INTERIOR"]);
    assert!(
        !s.contains("in `boxed`") && !s.contains("in `eitherHalf`"),
        "{s}"
    );
}

#[test]
fn verifier_refuses_update_moves_without_their_fixes() {
    let path = format!(
        "{}/tests/fixtures/update_shared_moves.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let run = |knob: Option<&str>| {
        let mut c = axionc();
        c.args(["--emit", "verify", &path]);
        if let Some(k) = knob {
            c.env(k, "1");
            // (the earlier-read copy covers several of these shapes too)
            c.env("AXION_NO_EARLIER_READ_COPY", "1");
            // (and the owner rewrite keeping a moved-out shared slot skipped, `freshUpdate`)
            if k == "AXION_NO_FRESH_UPDATE_READ" {
                c.env("AXION_NO_SWAP_MOVED_SHARED", "1");
            }
        }
        String::from_utf8_lossy(&c.output().unwrap().stdout).into_owned()
    };
    let s = run(None);
    assert!(
        s.contains("ok: no corruption findings (0 leak note(s))"),
        "{s}"
    );
    for (knob, want) in [
        ("AXION_NO_SCALAR_SKIP_MOVEOUT", "in `scalarSkip`"),
        ("AXION_NO_HANDED_OVER_AHEAD", "in `aheadBase`"),
        ("AXION_NO_SKIP_DROP_MOVEOUT", "in `resultLeaves`"),
        ("AXION_NO_UPDATE_BASE_COPY", "in `baseCopy`"),
        ("AXION_NO_DEAD_SHARES", "in `deadShares`"),
        ("AXION_NO_FRESH_UPDATE_READ", "in `freshUpdate`"),
    ] {
        let s = run(Some(knob));
        assert!(s.contains(want) && s.contains("FAIL"), "{knob}: {s}");
    }
}

/// A part of a field that a record shares with its by-copy update (`ml (om r)` after `u1 = r {
/// ot = … }`), handed to a consumer while the update is used on, was a double free natively that
/// the verifier passed (fuzz `nested_fields` seed 20261221): the read out of the shared slot of
/// the freed base is now a borrow of freed memory too. With the copy off, `sharedPart` is refused;
/// with the verifier's rule off as well, it passes again (the hole this closes).
#[test]
fn verifier_refuses_a_part_of_a_shared_field_given_away() {
    let path = format!(
        "{}/tests/fixtures/field_piece_moves.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let run = |knobs: &[&str]| {
        let mut c = axionc();
        c.args(["--emit", "verify", &path]);
        for k in knobs {
            c.env(k, "1");
        }
        String::from_utf8_lossy(&c.output().unwrap().stdout).into_owned()
    };
    let s = run(&[]);
    assert!(
        s.contains("ok: no corruption findings (0 leak note(s))"),
        "{s}"
    );
    let s = run(&["AXION_NO_SHARER_COPY"]);
    assert!(s.contains("UseAfterFree: `_t3` in `sharedPart`"), "{s}");
    let s = run(&["AXION_NO_SHARER_COPY", "AXION_NO_SHARED_NESTED_KILL"]);
    assert!(!s.contains("in `sharedPart`"), "{s}");
}

/// `update_share_chain.axi`: without the lowering fix the update in the middle of the chain
/// hands over a field it only shares, and the verifier refuses the double free; with the
/// verifier's chain rule off as well it passes it (the hole: fuzz `sharing` seed 20261222).
#[test]
fn verifier_refuses_a_field_handed_over_down_an_update_chain() {
    let path = format!(
        "{}/tests/fixtures/update_share_chain.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let run = |knobs: &[&str]| {
        let mut c = axionc();
        c.args(["--emit", "verify", &path]);
        for k in knobs {
            c.env(k, "1");
        }
        String::from_utf8_lossy(&c.output().unwrap().stdout).into_owned()
    };
    let s = run(&[]);
    assert!(
        s.contains("ok: no corruption findings (0 leak note(s))"),
        "{s}"
    );
    let s = run(&["AXION_NO_HANDED_OVER_CHAIN"]);
    assert!(
        s.contains("in `two`") && s.contains("in `shellFirst`") && s.contains("FAIL"),
        "{s}"
    );
    let s = run(&["AXION_NO_HANDED_OVER_CHAIN", "AXION_NO_SHARE_CHAIN"]);
    assert!(s.contains("ok: no corruption findings"), "{s}");
}

/// `field_alias_reads.axi`: without the lowering fix the moved-out field is freed while a piece
/// read through its other read is used, and the verifier refuses it; with the verifier's alias
/// rule off as well it passes it (the hole: fuzz seeds 20261224 i1672, 20261227 i1150).
#[test]
fn verifier_refuses_a_piece_read_through_an_alias_of_a_freed_field() {
    let path = format!(
        "{}/tests/fixtures/field_alias_reads.axi",
        env!("CARGO_MANIFEST_DIR")
    );
    let run = |knobs: &[&str]| {
        let mut c = axionc();
        c.args(["--emit", "verify", &path]);
        for k in knobs {
            c.env(k, "1");
        }
        String::from_utf8_lossy(&c.output().unwrap().stdout).into_owned()
    };
    let s = run(&[]);
    assert!(
        s.contains("ok: no corruption findings (0 leak note(s))"),
        "{s}"
    );
    let s = run(&["AXION_NO_ALIAS_PIECES"]);
    assert!(s.contains("UseAfterFree: `a1` in `aliased`"), "{s}");
    let s = run(&["AXION_NO_ALIAS_PIECES", "AXION_NO_ALIAS_HEIR_KILL"]);
    assert!(s.contains("ok: no corruption findings"), "{s}");
}
