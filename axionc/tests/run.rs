//! Integration tests for the walking skeleton: parse → typecheck → run,
//! and the rejection of use-after-consume (the Phase 1 goal, §17).
//!
//! Test code deliberately uses `unwrap`/`expect` (a failure IS the test failure)
//! and drops process handles with `let _`; the crate-wide restriction lints
//! (`Cargo.toml [lints]`) do not fit integration tests, so relax them here.
#![allow(
    clippy::unwrap_used,
    clippy::expect_used,
    clippy::string_slice,
    unused_qualifications,
    let_underscore_drop
)]

use std::process::Command;

fn axionc() -> Command {
    Command::new(env!("CARGO_BIN_EXE_axionc"))
}

fn example(name: &str) -> String {
    format!("{}/../examples/{name}", env!("CARGO_MANIFEST_DIR"))
}

fn fixture(name: &str) -> String {
    format!("{}/tests/fixtures/{name}", env!("CARGO_MANIFEST_DIR"))
}

#[test]
fn hello_compiles_and_runs() {
    let out = axionc().arg(example("01_hello.axi")).output().unwrap();
    assert!(out.status.success());
    assert_eq!(String::from_utf8_lossy(&out.stdout), "Hello, Axion!\n");
}

#[test]
fn certified_build_mode_enforces_verification() {
    // M5 (metatheory/GUARANTEE.md §5): `--certified` makes the guarantee-bearing
    // configuration explicit and unbypassable. Uses `--backend cranelift` so the test
    // needs no clang — the same verifier gate + certification logic run there.

    // 1. A clean native build is certified: it succeeds, runs, and STAMPS the status to
    //    stderr (stdout stays the program's own output).
    let ok = axionc()
        .args([
            "--certified",
            "--backend",
            "cranelift",
            &fixture("heap_loop.axi"),
        ])
        .output()
        .unwrap();
    assert!(
        ok.status.success(),
        "{}",
        String::from_utf8_lossy(&ok.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&ok.stdout), "90300\n");
    assert!(
        String::from_utf8_lossy(&ok.stderr).contains("CERTIFIED"),
        "a clean certified build must stamp its status: {}",
        String::from_utf8_lossy(&ok.stderr)
    );

    // 2. The escape hatches are REFUSED (exit 2) — a certified build cannot silence the
    //    verifier, in either direction.
    for bypass in [["--no-verify"], ["--allow-leaks"]] {
        let mut c = axionc();
        c.args(["--certified", "--backend", "cranelift"]);
        c.args(bypass);
        let r = c.arg(fixture("heap_loop.axi")).output().unwrap();
        assert_eq!(
            r.status.code(),
            Some(2),
            "--certified {bypass:?} must be refused with exit 2"
        );
    }

    // 3. `--certified` on the interpreter is refused (nothing to certify — no manual
    //    reclamation).
    let interp = axionc()
        .args(["--certified", &fixture("heap_loop.axi")])
        .output()
        .unwrap();
    assert_eq!(
        interp.status.code(),
        Some(2),
        "--certified interp must be refused"
    );

    // 4. A program the verifier REJECTS cannot be certified: the build fails (AX0910 — the
    //    drop-balance verifier catches consuming a borrowed interior tuple field; Auto-Drop
    //    copies that field unless `AXION_NO_ALIAS_COPY` is set) and is NOT stamped. The whole
    //    point — a certified artifact provably went through the gate.
    let bad = axionc()
        .env("AXION_NO_ALIAS_COPY", "1")
        .args([
            "--certified",
            "--backend",
            "cranelift",
            &fixture("uncons_peel_tuple_reject.axi"),
        ])
        .output()
        .unwrap();
    assert!(
        !bad.status.success(),
        "a gate-rejected program must not certify"
    );
    let bad_err = String::from_utf8_lossy(&bad.stderr);
    assert!(
        bad_err.contains("AX0910"),
        "expected the rejection diagnostic: {bad_err}"
    );
    assert!(
        !bad_err.contains("CERTIFIED"),
        "a rejected build must NOT be stamped: {bad_err}"
    );
}

#[test]
fn fib_compiles_and_runs() {
    let out = axionc().arg(example("02_fib.axi")).output().unwrap();
    assert!(out.status.success());
    assert_eq!(String::from_utf8_lossy(&out.stdout), "832040\n");
}

#[test]
fn handing_a_list_field_to_a_consumer_owns_the_list() {
    // `secondOr` passes a field of its list (`ys`) to `firstOr`, which consumes it. Borrowing
    // the list there freed memory the caller still held (a native double free, later caught by
    // the verifier as AX0910 DropOfAlias). Ownership inference now sees the hand-off of the
    // field: `secondOr` owns its list, and the program runs.
    let src = r#"firstOr :: String -> List String -> String
firstOr d xs = case xs of
  Nil -> d
  Cons c _ -> c
secondOr :: String -> List String -> String
secondOr d xs = case xs of
  Nil -> d
  Cons _ ys -> firstOr d ys
main :: IO ()
main = putStrLn (secondOr "none" (words "a b c"))
"#;
    let dir = std::env::temp_dir().join(format!("axion_reject_{}", std::process::id()));
    let _ = std::fs::create_dir_all(&dir);
    let path = dir.join("consume_borrowed.axi");
    std::fs::write(&path, src).unwrap();
    let out = axionc()
        .args(["run", "--backend", "cranelift", path.to_str().unwrap()])
        .output()
        .unwrap();
    let text = format!(
        "{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(out.status.success(), "should compile and run: {text}");
    assert_eq!(String::from_utf8_lossy(&out.stdout), "b\n", "{text}");
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn partial_consumer_hofs_over_heap_run_on_all_backends() {
    // Tier-2 (§): a partial-consumer HOF with a closure param — `takeWhile`/`dropWhile`
    // (spine-discarding, once AX0912-rejected over a heap element type) and `filter` — now
    // specializes and runs natively over `String`, so the drop-insertion reclaims precisely.
    // Scalar Int result; all backends must agree (= 7).
    let fx = fixture("hof_heap_element.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout).trim(),
            "7",
            "{backend}: takeWhile/dropWhile/filter over String"
        );
    }
}

#[test]
fn multi_file_imports_resolve_and_handle_cycles() {
    // Module system (§): `import Foo` loads Foo.axi from the same directory and merges its
    // definitions. A basic import must run identically on every backend; an import CYCLE must
    // terminate cleanly (it used to recurse to a stack overflow) — the shared visited set.
    let dir = std::env::temp_dir().join(format!("axion_mods_{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    let write = |name: &str, body: &str| std::fs::write(dir.join(name), body).unwrap();

    // basic: Main imports Lib and uses its functions.
    write("Lib.axi", "double :: Int -> Int\ndouble n = n + n\n");
    write("Main.axi", "import Lib\nmain :: Int\nmain = double 21\n");
    // cycle: CycA <-> CycB.
    write("CycA.axi", "import CycB\nfa :: Int\nfa = 1\n");
    write(
        "CycB.axi",
        "import CycA\nfb :: Int\nfb = 2\nmain :: Int\nmain = fa + fb\n",
    );
    // a name both files define: each keeps calling its own (the module's `helper` went to the
    // importing file's, silently)
    write(
        "Helpers.axi",
        "helper :: Int -> Int\nhelper x = x * 10\nuseHelper :: Int -> Int\nuseHelper x = helper x + 1\n",
    );
    write(
        "Clash.axi",
        "import Helpers\nhelper :: Int -> Int\nhelper x = x + 1000\n\
         main :: IO ()\nmain = putStrLn (showInt (useHelper 2) ++ \" \" ++ showInt (helper 2))\n",
    );

    let run = |file: &str, backend: &str| {
        axionc()
            .args([
                "run",
                "--backend",
                backend,
                dir.join(file).to_str().unwrap(),
            ])
            .output()
            .unwrap()
    };
    for backend in ["interp", "cranelift", "llvm"] {
        let out = run("Main.axi", backend);
        assert!(
            out.status.success(),
            "{backend} import: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout).trim(),
            "42",
            "{backend}: imported `double`"
        );
        // the cycle must compile+run (no stack overflow) and give fa+fb=3.
        let cyc = run("CycB.axi", backend);
        assert!(
            cyc.status.success(),
            "{backend} cycle: {}",
            String::from_utf8_lossy(&cyc.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&cyc.stdout).trim(),
            "3",
            "{backend}: cyclic import resolves"
        );
        let clash = run("Clash.axi", backend);
        assert_eq!(
            String::from_utf8_lossy(&clash.stdout).trim(),
            "21 1002",
            "{backend}: {}",
            String::from_utf8_lossy(&clash.stderr)
        );
    }
    let _ = std::fs::remove_dir_all(&dir);
}

/// `import qualified Shapes as S` is used as in Haskell: `S.double`, `S.area`, the type `S.Shape`
/// and its constructors `S.Circle`/`S.Square` in expressions and patterns, a module path without
/// `as` by its last component (`Shapes.area`). The importing file's own `double` and `Shape` do not
/// clash. `S.double . S.double` (spaces) is still composition. Before, `S.double` parsed as a
/// composition with a constructor and the module's types were renamed but not its signatures.
#[test]
fn qualified_imports_are_used_with_dotted_names() {
    let dir = std::env::temp_dir().join(format!("axion_qual_{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(dir.join("Geo")).unwrap();
    let shapes = "data Shape = Circle Int | Square Int\n\
                  area :: Shape -> Int\n\
                  area s = case s of\n  Circle r -> 3 * r * r\n  Square w -> w * w\n\
                  double :: Int -> Int\ndouble n = helper n + helper n\n\
                  helper :: Int -> Int\nhelper n = n\n";
    std::fs::write(dir.join("Shapes.axi"), shapes).unwrap();
    std::fs::write(dir.join("Geo/Shapes.axi"), shapes).unwrap();
    std::fs::write(
        dir.join("Main.axi"),
        "import qualified Shapes as S\nimport qualified Geo.Shapes\n\
         double :: Int -> Int\ndouble n = n * 100\n\
         data Shape = Dot\n\
         total :: List S.Shape -> Int\n\
         total xs = case xs of\n  Nil -> 0\n  Cons s rest -> S.area s + total rest\n\
         isCircle :: S.Shape -> Bool\n\
         isCircle s = case s of\n  S.Circle _ -> True\n  S.Square _ -> False\n\
         main :: IO ()\nmain = do\n\
         \x20 putStrLn (showInt (S.double 21 + double 1))\n\
         \x20 putStrLn (showInt (total [S.Circle 2, S.Square 3]))\n\
         \x20 putStrLn (if isCircle (S.Square 1) then \"circle\" else \"square\")\n\
         \x20 putStrLn (showInt (S.area (S.Circle 1) + (S.double . S.double) 1))\n\
         \x20 putStrLn (showInt (Geo.Shapes.area (Geo.Shapes.Square 5)))\n",
    )
    .unwrap();
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend])
            .arg(dir.join("Main.axi"))
            .output()
            .unwrap();
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "142\n21\nsquare\n7\n25\n",
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
    }
    let _ = std::fs::remove_dir_all(&dir);
}

/// A record updated with a field of the found surface chosen by an `if` or `case` — axwl's
/// damage moving into the shown frame — runs the same on every backend (it was a double free
/// natively).
/// A field read given to a function that keeps it, then read again (`field_read_passed_twice.axi`;
/// under ASan/LSan in sanitize.sh): native, and the same answer as the interpreter.
#[test]
fn a_field_read_given_away_twice_is_copied() {
    agree_across_backends("field_read_passed_twice.axi", "19\none one! one\n");
}

/// Record-update and capture shapes from axwl's popups (`update_capture_shapes.axi`; LSan in
/// sanitize.sh): a captured update or conditional returned from a lambda, an update handed to a
/// function that stores it, an update and a field read in sibling branches, a heap field handed
/// on out of a record read again later — native, same answer.
#[test]
fn update_capture_shapes_run_natively() {
    agree_across_backends(
        "update_capture_shapes.axi",
        "[7, 3, 7]\n[70, 3]\n[2, 9]\nxy,bc,xy\nzz,bc\n26\n10\n16\n26\n6\n1\ngot\n2\nnone\n",
    );
}

/// `fdOpen`/`fdMapAt`/`fdRead` (`wire_dev_fds.axi`; LSan in sanitize.sh): a missing device, an
/// empty read, a mapping at an offset that keeps its fd open, a read back — same answer on every
/// backend.
#[test]
fn device_fds_open_map_at_and_read() {
    agree_across_backends("wire_dev_fds.axi", "-2\n0\n4096\n305419896\n4\n");
}

/// Records freed per path (`arm_reclaim_shapes.axi`; LSan in sanitize.sh): a field moved out on
/// one path and only read on another, a record moved in one arm of a `case` on one of its scalar
/// fields — native, same answer.
#[test]
fn arm_reclaim_shapes_run_natively() {
    agree_across_backends("arm_reclaim_shapes.axi", "1\nnx!\n2\ne\n3\n1\n");
}

/// A record's field read in a condition or before a branch and the record updated by copy in an
/// arm, or updated differently in two arms (`field_read_branch_shapes.axi`; ASan/LSan in
/// sanitize.sh) — each refused natively before; native, same answer.
#[test]
fn field_read_branch_shapes_run_natively() {
    agree_across_backends(
        "field_read_branch_shapes.axi",
        "7 2 p s | 0 0 p s\n7 2 p s | 0 0 z z\n2 1 c s | 0 0 p s\n5 | 0\n0 2 d e | 0 0 p s\n\
         2 2 p new | 0 9 q s\n2 7 q a | 0 0 p c\n0 0 p s | 2 2 two s | 3 1 x s\n",
    );
}

/// A record's heap field moved out and the record updated by copy at the end of each arm of a
/// tail conditional (one a `_ <- …` statement makes, nested ones, an arm where it is dead), or a
/// read of it used after its update (`tail_update_arm_shapes.axi`; ASan/LSan in sanitize.sh) —
/// each refused natively before; native, same answer.
#[test]
fn tail_update_arm_shapes_run_natively() {
    agree_across_backends(
        "tail_update_arm_shapes.axi",
        "3/1/s/0/w 2/1/s/0/w\n3/1/s/0/w 3/0/fresh/0/w\n3/1/big/0/w 3/1/s/0/w\n\
         3/1/s/1/w 2/1/zero/0/w 3/1/s/0/w!\n3/1/s/0/w1 3/1/s/0/w\n3/1/x/0/s 3/1/s/0/w\n\
         3/1/s/0/w1\n3/1/s/0/w 3/0/s/0/w\n2/1/zero/0/w 3/2/one/1/w1 3/1/s/0/w\nw3 d3\n",
    );
}

/// A `let`-bound `if`/`case` some arms of which hand back a piece of a borrowed value and others a
/// fresh one (`mixed_borrow_tails.axi`; ASan/LSan in sanitize.sh): the borrowed arms return a copy,
/// so a callee freeing the value, a list built of it or a value only read is native and leak-free —
/// as is a field of a value the function owns (read after the owner is used up), a getter's result,
/// a borrowed parameter itself, and such a value handed back to the caller (who frees it).
#[test]
fn mixed_borrow_tails_run_natively() {
    agree_across_backends(
        "mixed_borrow_tails.axi",
        "218 2 5\n252 416 4\n127 98\ncy! anon!\nann,1 ann,bo\n3 2\n2 3\n2 abcd s2 abcd\n",
    );
}

/// A let-bound `if`/`case` handing back one of the parameters, then only read
/// (`branch_param_alias.axi`; ASan/LSan in sanitize.sh): the parameters stay the caller's (was
/// refused natively: lowering took each as moved).
#[test]
fn a_branch_choosing_a_parameter_borrows_it() {
    agree_across_backends("branch_param_alias.axi", "26 11 10\nab,c\n");
}

/// A list read after `++` took it (`concat_then_read.axi`; ASan/LSan in sanitize.sh): the side used
/// again gets a copy, so it is native (was refused, a use after free) and leak-free.
#[test]
fn a_list_read_after_concat_runs_natively() {
    agree_across_backends(
        "concat_then_read.axi",
        "left read\n5 5 9\n511 4\n5 2\nhi! hi\n",
    );
}

/// A `case` on a field read of a borrowed parameter (`field_case_binder.axi`; ASan/LSan in
/// sanitize.sh): a binder moved into the result is copied, as for a `case` on the parameter itself
/// (was refused natively, DropOfAlias).
#[test]
fn a_binder_of_a_case_on_a_field_read_is_copied_when_moved() {
    agree_across_backends(
        "field_case_binder.axi",
        "text/plain\ntext/plain\npair 9\npair 2\ntext/plain 1 1\n",
    );
}

/// A lambda naming a runtime built-in while it captures something, and locals of built-ins' names
/// (`lambda_builtin.axi`; ASan/LSan in sanitize.sh): the built-in is not captured (was "variable
/// 'chr' not bound" natively) and a local shadows it (natively the built-in was called).
#[test]
fn lambdas_call_builtins_and_locals_shadow_them() {
    agree_across_backends("lambda_builtin.axi", "hi\na\n108109 30\n[x]\n");
}

/// A field read of a record named again in an `if`/`case`, then the record updated
/// (`branch_reads_update.axi`; ASan/LSan in sanitize.sh): freed after the update when nothing of
/// it moves in the branch (was refused natively, a leak), and right when a branch does take a part.
#[test]
fn a_record_whose_read_a_branch_names_is_freed_after_its_update() {
    agree_across_backends(
        "branch_reads_update.axi",
        "0 3 0 done t 2\n1 3 0 - t! 2\n1 3 0 - t 2\n8 3 8 - t 2\n5 3 2 - t 2\n5 1 2 - t 2\n",
    );
}

/// An update of a getter's result handed to an owning call (`update_borrowed_base.axi`; ASan/LSan
/// in sanitize.sh): the fields it shares with the record that lends them are not freed with it
/// (they were: a use after free, fuzz seed 2029).
#[test]
fn an_update_of_a_borrowed_base_leaves_its_shared_fields() {
    agree_across_backends("update_borrowed_base.axi", "131\n85\n");
}

/// Functions whose result is a function, through generic higher-order code (`closure_generic.axi`;
/// ASan/LSan in sanitize.sh): `map max3 xs` was a type error (the specializer took `max3` as
/// applied to one argument first), `foldr` building a function gave garbage natively, and a
/// closure returned from a `case` arm read the caller's list after the caller freed it.
#[test]
fn functions_returning_functions_through_generic_code() {
    agree_across_backends(
        "closure_generic.axi",
        "[5, 20]\n[13, 30, 10]\n16\n[5, 1]\n31\n",
    );
}

/// A field of a record matched out of a value the function owns (`find`'s result, a call's
/// `Maybe`) consumed while another field of it is read later (`piece_field_reread.axi`; ASan/LSan
/// in sanitize.sh): the field is copied — natively it was refused (AX0910 DropOfAlias), axwl's
/// lookups over its clients worked around it.
#[test]
fn a_field_of_an_owned_case_binder_read_again_is_copied() {
    agree_across_backends("piece_field_reread.axi", "9\n19\n5\n");
}

/// A prelude higher-order function over a list of records holding a resource
/// (`prelude_clone_resources.axi`; ASan/LSan in sanitize.sh): `concatMap` over axwl's windows was
/// refused (AX0007 in the prelude's clone, shown on an unrelated line of the program).
#[test]
fn a_prelude_clone_over_a_list_of_resources_compiles() {
    agree_across_backends("prelude_clone_resources.axi", "[1, 2, 3, 4]\n10\nok\n");
}

/// A record found with `find` and read twice through a nested field, a linear list threaded
/// through every arm (`nested_field_found.axi`; ASan/LSan in sanitize.sh): the record leaked
/// (AX0911), the nested read making it look aliased; `AXION_NO_NESTED_FIELD_FRESH=1` brings it back.
#[test]
fn a_found_record_read_through_nested_fields_is_freed() {
    agree_across_backends(
        "nested_field_found.axi",
        "[0, 1, 640, 7]\n[0]\n[0, 2, 3, 9]\nok\n",
    );
}

/// A piece of a field still used after the record's last read (`nested_piece_freed.axi`; ASan in
/// sanitize.sh): the record is freed after the piece, not at that read (axwl's evdevIn crashed).
#[test]
fn a_nested_piece_outlives_its_records_last_read() {
    agree_across_backends("nested_piece_freed.axi", "9\n");
}

/// A let-bound `case` arm that takes its element over, hands it to a function and reads a field of
/// it (`let_case_binder_owned.axi`; ASan in sanitize.sh): natively refused as a leak (AX0911).
#[test]
fn a_let_bound_case_arm_frees_the_element_it_took() {
    agree_across_backends("let_case_binder_owned.axi", "60\n10\n8\n1\n");
}

/// A record dying in a let-bound conditional, a field of it consumed on one branch and read on the
/// other (`let_cond_dying_field.axi`; ASan in sanitize.sh): refused natively (AX0910, AX0911).
#[test]
fn a_record_dying_in_a_let_bound_conditional_is_taken_apart_per_branch() {
    agree_across_backends("let_cond_dying_field.axi", "101\n115\n202\n213\n");
}

/// A record dying in a let-bound `case`, a field read on one arm only (`skip_untaken_leak.axi`;
/// ASan/LSan in sanitize.sh): an owning clone's version of it freed that field nowhere.
#[test]
fn a_field_read_on_one_arm_only_is_freed_on_the_other() {
    agree_across_backends("skip_untaken_leak.axi", "9\n3\n");
}

/// A field moved out inside one branch of a let-bound `if`, the record dying in the branches or
/// used after the join (`arm_field_moves.axi`; ASan/LSan in sanitize.sh).
#[test]
fn a_field_moved_out_in_one_branch_is_freed_on_every_path() {
    agree_across_backends("arm_field_moves.axi", "67\n2\n28\n3\n31\n6\n");
}

/// Fields moved out of by-copy updates and the records they share fields with
/// (`update_shared_moves.axi`, all refused before; ASan/LSan in sanitize.sh).
/// Higher-order functions borrowing their lists hand elements to closures they could not be
/// specialized for (`hof_elem_clones.axi`; ASan/LSan in sanitize.sh): `zip` over Strings or
/// tuples, `mapMaybe (\s -> Just s)`, … freed the caller's elements twice natively.
#[test]
fn closure_lent_elements_are_copied_in_element_clones() {
    agree_across_backends(
        "hof_elem_clones.axi",
        "1 ax\n2 by\naxax\nbyby\n6\nnone\n6\n20 t-0\n21 t-1\nend\n",
    );
}

/// A piece of a borrowed value bound by a `let` and taken apart, a field of it built into a new
/// value (`let_bound_pieces.axi`; ASan/LSan in sanitize.sh): natively the caller's String was
/// freed twice.
#[test]
fn let_bound_pieces_are_copied_where_they_are_built_in() {
    agree_across_backends("let_bound_pieces.axi", "4\n7\n5\n9\n");
}

/// A field read twice, a piece taken through the first read and the field moved out through
/// the second (`field_alias_reads.axi`; ASan/LSan in sanitize.sh): natively the piece was read
/// after free (fuzz `nested_fields` seeds 20261224 i1672, 20261227 i1150).
#[test]
fn a_piece_read_through_another_read_of_a_moved_field_stays_alive() {
    agree_across_backends("field_alias_reads.axi", "224\n144\n");
}

/// A chain of by-copy updates all read after (`update_share_chain.axi`; ASan/LSan in
/// sanitize.sh): natively `xs` was freed twice (fuzz `sharing` seed 20261222).
#[test]
fn a_chain_of_updates_frees_each_shared_field_once() {
    agree_across_backends("update_share_chain.axi", "31\n41\n13\n2\n");
}

/// Fields moved out of a record while another piece of it is still used (`field_piece_moves.axi`;
/// ASan/LSan in sanitize.sh; fuzz `nested_fields` seed 20261220): each shape was refused
/// natively, and comes back refused with its rule turned off.
#[test]
fn fields_move_out_while_other_pieces_live() {
    agree_across_backends(
        "field_piece_moves.axi",
        "15\n17\n15 9\n17\n26\n26 5\n20 13\n42 42\n22 6\n",
    );
    let fx = fixture("field_piece_moves.axi");
    for (knob, fun) in [
        ("AXION_NO_EARLIER_READ_COPY", "earlier"),
        ("AXION_NO_SWAP_KEEPS_MOVED", "moved"),
        ("AXION_NO_SWAP_ARM_DROPS", "movedArms"),
        ("AXION_NO_PIECE_LIVE_DROP", "sibling"),
        ("AXION_NO_PIECE_LIVE_DROP", "shared"),
        ("AXION_NO_DEAD_HEIR", "shared"),
        ("AXION_NO_EARLIER_READ_COPY", "inArm"),
        ("AXION_NO_LIVE_ROOT_PIECE", "liveRoot"),
        ("AXION_NO_LIVE_ROOT_PIECE", "armPiece"),
        ("AXION_NO_SHARER_COPY", "sharedPart"),
        ("AXION_NO_SHARER_COPY", "sharedField"),
    ] {
        let mut c = axionc();
        c.env(knob, "1");
        // (an arm giving a part away while a piece of its record is used after the join is
        // copied by the newer rule as well)
        if fun == "inArm" {
            c.env("AXION_NO_JOIN_PIECE_ROOT", "1");
        }
        let out = c
            .args(["run", "--backend", "cranelift", &fx])
            .output()
            .unwrap();
        let err = String::from_utf8_lossy(&out.stderr);
        assert!(
            !out.status.success() && err.contains(&format!("in `{fun}`")),
            "{knob}: expected `{fun}` refused, got {err}"
        );
    }
}

/// The nested-field shapes the overnight fuzz found refused natively (seeds 20261222–31;
/// `nested_field_gaps.axi`, ASan/LSan in sanitize.sh): each compiles and agrees with the
/// interpreter, and comes back refused with its rule — in the lowering or the verifier — off.
#[test]
fn nested_field_gaps_compile() {
    agree_across_backends(
        "nested_field_gaps.axi",
        "43\n48\n183\n222\n110\n39\n442\n262\n1279\n492\n832\n324\n290\n",
    );
    let fx = fixture("nested_field_gaps.axi");
    for (knob, fun) in [
        ("AXION_NO_EARLIER_PIECE_COPY", "earlierPiece"),
        ("AXION_NO_ALIAS_SELF_PIECE", "selfPiece"),
        ("AXION_NO_MOVEOUT_ARM_READS", "armReads"),
        ("AXION_NO_ALIAS_SHARER", "aliasSharer"),
        ("AXION_NO_DEAD_SHARER_KILL", "aliasSharer"),
        ("AXION_NO_JOIN_PIECE_ROOT", "joinRoot"),
        ("AXION_NO_SKIP_MOVEOUT_PIECES", "skipPieces"),
        ("AXION_NO_DEEP_PIECES", "skipPieces"),
        ("AXION_NO_SHARE_DESC", "shareDesc"),
        ("AXION_NO_HANDED_OVER_ARMS", "armsHanded"),
        ("AXION_NO_SWAP_MOVED_SHARED", "movedShared"),
        ("AXION_NO_SHARER_PIECE_COPY", "sharerPiece"),
        ("AXION_NO_EARLIER_BASE_READ", "baseRead"),
        ("AXION_NO_EARLY_HEIR", "earlyHeir"),
    ] {
        let out = axionc()
            .env(knob, "1")
            .args(["--emit", "verify", &fx])
            .output()
            .unwrap();
        let s = String::from_utf8_lossy(&out.stdout);
        assert!(
            s.contains(&format!("in `{fun}`")),
            "{knob}: expected a finding in `{fun}`, got {s}"
        );
    }
}

#[test]
fn fields_move_out_of_updates_sharing_with_their_base() {
    agree_across_backends("update_shared_moves.axi", "27\n70\n112\n95\n68\n77\n48\n");
}

/// Closures in tuples, read with `fst`/`snd` and by pattern (`tuple_closures.axi`; ASan/LSan in
/// sanitize.sh): natively `fst p 10` was refused (AX0910) and `snd` failed to link.
#[test]
fn closures_in_tuples_compile() {
    agree_across_backends(
        "tuple_closures.axi",
        "13\n30\n57\nhello, ana\nrui! hello\nabc:\n13\n",
    );
}

/// Generic functions whose lambda returns its capture (`generic_lambda_capture.axi`; ASan/LSan
/// in sanitize.sh): refused natively for the never-called generic original, and mis-typed with
/// two type variables.
#[test]
fn generic_lambdas_returning_their_captures_compile() {
    agree_across_backends(
        "generic_lambda_capture.axi",
        "[\"ab\", \"ab\", \"ab\"]\n[7, 7]\n[[1, 2], [1, 2]]\n[\"z\", \"z\"]\n[(\"k\", [3]), (\"k\", [3])]\n[[\"t\"], [\"t\"]]\n",
    );
}

/// Closures called with another number of arguments than their lambda takes, lambdas with
/// pattern parameters, closures kept in structures (`closure_arity.axi`; ASan/LSan in
/// sanitize.sh): natively these gave wrong values, crashed, or did not compile.
#[test]
fn closures_take_as_many_arguments_as_their_type_has_arrows() {
    agree_across_backends(
        "closure_arity.axi",
        "100 42 18\n96 96\n[<7>a][<7>b)\n25 25\n42 42 12\n23\n38\n6 15\nx12!x12? pq/r\nhello, you; hi, a | hi, b\n12\n",
    );
}

/// A by-copy update of an owned parameter never named again, lent to a function
/// (`update_base_dies.axi`; ASan/LSan in sanitize.sh): the parameter is freed first and the
/// result frees the fields they share.
#[test]
fn an_update_of_a_dying_parameter_frees_its_shared_fields() {
    agree_across_backends("update_base_dies.axi", "7 3\n8 7\n11\n");
}

/// A `data` field built from the type parameters (`MkBag (List a)`, a `Set`'s map) is freed at
/// its instance, elements and all (`param_field_inst_drop.axi`; LSan in sanitize.sh).
#[test]
fn a_parametric_field_is_freed_at_its_instance() {
    agree_across_backends("param_field_inst_drop.axi", "2\n1\n0\nk1,k2\n3\nx,y\n");
}

/// Four `case` shapes from axwl's move/resize (`case_field_shapes.axi`; under ASan/LSan in
/// sanitize.sh): a scalar field returned beside the stored scrutinee, an `Int` list element stored
/// twice, a `_` over a heap field, a temp made in an arm of a let-bound `case` — native, same answer.
#[test]
fn case_field_shapes_run_natively() {
    agree_across_backends(
        "case_field_shapes.axi",
        "5 7 8 mods,key\n20\nw1 4 free\nw2 held\n",
    );
}

/// A `where`-local calling a function that applies a lambda to its parameter
/// (`where_calls_lambda_wrapper.axi`; under ASan/LSan in sanitize.sh): the function borrows, so
/// the caller's list is kept and used again — native (it was refused, AX0910), same answer.
#[test]
fn a_where_local_calling_a_lambda_wrapper_borrows() {
    agree_across_backends(
        "where_calls_lambda_wrapper.axi",
        "13\n3\none\n2\n[1, 2]x\n21\n3\n3\n",
    );
}

/// `map f ks ++ [m]` of heap elements, read by a borrowing callee, frees its elements
/// (`concat_heap_elements.axi`; under ASan/LSan in sanitize.sh).
#[test]
fn concat_results_free_their_elements() {
    agree_across_backends("concat_heap_elements.axi", "21\n4\n");
}

#[test]
fn conditional_field_reads_in_updates_are_copied() {
    agree_across_backends("conditional_field_updates.axi", "92\n132\n52\n153\n");
}

#[test]
fn buffer_peek_poke_roundtrip_on_all_backends() {
    // First-class Buffer (§4): newBuffer + the peek/poke family over every width + f64, LE. The
    // buffer is linear (auto-freed via axion_buf_free when it dies); interp models it as a byte
    // array, native as a libc buffer — all three must decode the same bytes.
    let fx = fixture("buffer_roundtrip.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "200\n40000\n4000000000\n1234567890123\n2.5\n",
            "{backend}: buffer peek/poke roundtrip"
        );
    }
}

#[test]
fn typestate_handle_enforces_the_protocol() {
    // docs/ownership.md: a phantom state on `Handle` gives Rust-style typestate, and unlike Rust
    // an abandoned session is rejected too. The correct sequence compiles; each mistake does not.
    let path = fixture("typestate_handle.axi");
    let ok = axionc().args(["--check", &path]).output().unwrap();
    assert!(
        ok.status.success(),
        "{}",
        String::from_utf8_lossy(&ok.stdout)
    );
    let src = std::fs::read_to_string(&path).unwrap();
    let good = "session n = let s = authS (connectS (openS n)) in sendS s + sendS s + closeS s";
    assert!(src.contains(good));
    let dir = std::env::temp_dir().join(format!("axion_typestate_{}", std::process::id()));
    let _ = std::fs::create_dir_all(&dir);
    for (tag, body, code) in [
        // send before authenticating: wrong state
        ("skip_auth", "session n = let s = connectS (openS n) in sendS s + closeS s", "AX0200"),
        // never closed
        ("no_close", "session n = let s = authS (connectS (openS n)) in sendS s", "AX0002"),
        // the disconnected handle reused after it moved on
        ("reuse", "session n = let d = openS n in let s = authS (connectS d) in closeS s + closeS (authS (connectS d))", "AX0001"),
        // used after close
        ("after_close", "session n = let s = authS (connectS (openS n)) in closeS s + sendS s", "AX0004"),
    ] {
        let p = dir.join(format!("{tag}.axi"));
        std::fs::write(&p, src.replace(good, body)).unwrap();
        let out = axionc().arg("--check").arg(&p).output().unwrap();
        let text = format!("{}{}", String::from_utf8_lossy(&out.stdout), String::from_utf8_lossy(&out.stderr));
        assert!(!out.status.success() && text.contains(code), "{tag}: expected {code}, got:\n{text}");
    }
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn early_return_with_a_live_handle_must_close_it() {
    // docs/ownership.md "Error paths": a `<-!` short-circuit while a handle is open leaks it on the
    // `Left` path (AX0002); writing the `case` out and closing in both arms compiles. Ordinary heap
    // data on the same early-return path is freed automatically (no annotation needed).
    let head = "data Dev = Dev\nforeign \"libc.so.6\" openD = \"abs\" :: Int -> Handle Dev\n\
                foreign \"libc.so.6\" readD = \"abs\" :: Borrow (Handle Dev) -> Int\n\
                foreign \"libc.so.6\" closeD = \"abs\" :: Own (Handle Dev) -> Int\n\
                check :: Int -> Either String Int\ncheck n = if n > 0 then Right n else Left \"bad\"\n\
                work :: Int -> Either String Int\n";
    let bang = "work n = do\n  let h = openD n\n  x <-! check (readD h)\n  Right (x + closeD h)\n";
    let explicit = "work n = let h = openD n in case check (readD h) of\n  Left e -> case closeD h of\n    _ -> Left e\n  Right x -> Right (x + closeD h)\n";
    let data = "check :: Int -> Either String Int\ncheck n = if n > 0 then Right n else Left \"bad\"\n\
                work :: Int -> Either String Int\nwork n = do\n  let s = show n\n  x <-! check (strLen s - 2)\n  Right (x + strLen s)\n";
    let dir = std::env::temp_dir().join(format!("axion_errpath_{}", std::process::id()));
    let _ = std::fs::create_dir_all(&dir);
    let run = |tag: &str, src: String| {
        let p = dir.join(format!("{tag}.axi"));
        std::fs::write(&p, src + "main :: Int\nmain = 0\n").unwrap();
        let out = axionc()
            .args(["--emit", "verify"])
            .arg(&p)
            .output()
            .unwrap();
        (
            out.status.success(),
            format!(
                "{}{}",
                String::from_utf8_lossy(&out.stdout),
                String::from_utf8_lossy(&out.stderr)
            ),
        )
    };
    let (ok, text) = run("bang", format!("{head}{bang}"));
    assert!(
        !ok && text.contains("AX0002"),
        "`<-!` with a live handle: {text}"
    );
    let (ok, text) = run("explicit", format!("{head}{explicit}"));
    assert!(ok, "closing in both arms: {text}");
    let (ok, text) = run("data", data.to_string());
    assert!(
        ok && text.contains("no corruption findings (0 leak"),
        "heap data on the early path: {text}"
    );
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn bracket_closes_on_every_outcome() {
    // docs/ownership.md "Error paths": the bracket compiles; its body cannot close the handle it
    // is lent (AX0007), and the bracket itself must close it on every path (AX0002).
    let path = fixture("bracket_handle.axi");
    let ok = axionc().args(["--check", &path]).output().unwrap();
    assert!(
        ok.status.success(),
        "{}",
        String::from_utf8_lossy(&ok.stdout)
    );
    let src = std::fs::read_to_string(&path).unwrap();
    let dir = std::env::temp_dir().join(format!("axion_bracket_{}", std::process::id()));
    let _ = std::fs::create_dir_all(&dir);
    for (tag, from, to, code) in [
        (
            "body_closes",
            "  Right (x + y))",
            "  Right (x + y + closeD h))",
            "AX0007",
        ),
        (
            "never_closes",
            "let r = body h in case closeD h of",
            "let r = body h in case 0 of",
            "AX0002",
        ),
    ] {
        assert!(src.contains(from), "{tag}");
        let p = dir.join(format!("{tag}.axi"));
        std::fs::write(&p, src.replace(from, to)).unwrap();
        let out = axionc().arg("--check").arg(&p).output().unwrap();
        let text = String::from_utf8_lossy(&out.stdout);
        assert!(
            !out.status.success() && text.contains(code),
            "{tag}: expected {code}, got:\n{text}"
        );
    }
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn borrowed_resource_parameter_cannot_be_consumed() {
    // A non-`%1` resource parameter is borrowed: closing it in the callee while the caller also
    // closes it is a double close. It used to compile; it is AX0007, and `%1` is the fix.
    let dir = std::env::temp_dir().join(format!("axion_ax0007_{}", std::process::id()));
    let _ = std::fs::create_dir_all(&dir);
    let head = "data Dev = Dev\nforeign \"libc.so.6\" openD = \"abs\" :: Int -> Handle Dev\n\
                foreign \"libc.so.6\" closeD = \"abs\" :: Own (Handle Dev) -> Int\n";
    for (tag, body, want) in [
        (
            "borrowed",
            "sneaky :: Handle Dev -> Int\nsneaky h = closeD h\nmain :: Int\nmain = let h = openD 1 in sneaky h + closeD h\n",
            Some("AX0007"),
        ),
        (
            "owned",
            "owner :: Handle Dev %1 -> Int\nowner h = closeD h\nmain :: Int\nmain = owner (openD 1)\n",
            None,
        ),
    ] {
        let p = dir.join(format!("{tag}.axi"));
        std::fs::write(&p, format!("{head}{body}")).unwrap();
        let out = axionc().arg("--check").arg(&p).output().unwrap();
        let text = String::from_utf8_lossy(&out.stdout);
        match want {
            Some(code) => assert!(!out.status.success() && text.contains(code), "{tag}: {text}"),
            None => assert!(out.status.success(), "{tag}: {text}"),
        }
    }
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn ownership_report_shows_the_final_decisions() {
    // `--emit ownership` reads the FINAL Core (after Auto-Drop and the copy passes): each heap
    // value's creation, lends, moves, compiler copies with their reason, branch-only frees and
    // frees that skip a shared field, at source positions.
    let out = axionc()
        .args(["--emit", "ownership", &fixture("closure_live_moves.axi")])
        .output()
        .unwrap();
    assert!(out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    for line in [
        "23:7    `cs` — new Closure, owned here",
        // `pairWith` is cloned over both its variables, and its clone copies the closure it puts
        // in the pair: `usePair` only borrows `cs`
        "25:22   `cs` — lent to `usePair` (still owned here)",
        "28:12   a copy of `cs` — made by the compiler: given away here but used again later",
        "26:28   `cs` — lent to `pick` (still owned here)",
        "27:23   `cs` — lent to `idG` (still owned here)",
        "28:12   a copy of `cs` — now called `f0`",
        "29:30   `cs` — freed",
        "[then] a copy of `f` — made by the compiler: a borrowed value is returned: the caller gets its own",
        "the result of `pairWith` — freed, except field 0 (moved out, or shared with another value)",
        "idG x   (specialized for Closure)",
    ] {
        assert!(text.contains(line), "missing `{line}` in:\n{text}");
    }
    // the prelude and generated code stay out; scalar parameters are not listed as borrowed
    assert!(
        !text.contains("`map`") && !text.contains("axion_drop"),
        "{text}"
    );
    assert!(!text.contains("`k` — parameter"), "{text}");

    let out = axionc()
        .args(["--emit", "ownership", &fixture("sharing_regressions.axi")])
        .output()
        .unwrap();
    let text = String::from_utf8_lossy(&out.stdout);
    for line in [
        "[then] a copy of field `xs` of `p` — made by the compiler: a record update copies the field it keeps",
        "[Cons a rest › then] a copy of `p` — made by the compiler: a closure call takes ownership of its argument",
        "`b2` — freed, except fields 2, 3 (moved out, or shared with another value)",
    ] {
        assert!(text.contains(line), "missing `{line}` in:\n{text}");
    }
}

#[test]
fn ffi_linear_handle_lifecycle_enforced() {
    // §18 linear handles: `Handle a` is must-use when threaded as a `%1` parameter. The correct
    // threaded pattern compiles (ffi_handle.axi); forgetting to destroy is AX0002, double-destroy
    // AX0001 — the handle-lifecycle guarantee. (Compile-checked; the C symbols aren't linked.)
    let ok = axionc()
        .args(["build", "--emit", "verify", &fixture("ffi_handle.axi")])
        .output()
        .unwrap();
    assert!(
        ok.status.success(),
        "threaded handle must verify: {}",
        String::from_utf8_lossy(&ok.stderr)
    );

    let dir = std::env::temp_dir().join(format!("axion_handle_{}", std::process::id()));
    let _ = std::fs::create_dir_all(&dir);
    let cases = [
        // forget to destroy a %1 handle param → AX0002.
        (
            "data D = D\nforeign \"l\" del = \"d\" :: Own (Handle D) -> Int\nf :: Handle D %1 -> Int\nf h = 0\nmain :: Int\nmain = 0\n",
            "AX0002",
        ),
        // destroy twice → AX0001.
        (
            "data D = D\nforeign \"l\" del = \"d\" :: Own (Handle D) -> Int\nf :: Handle D %1 -> Int\nf h = del h + del h\nmain :: Int\nmain = 0\n",
            "AX0001",
        ),
        // destroyed on one branch, leaked on the other → AX0002 (was accepted: branches took the max).
        (
            "data D = D\nforeign \"l\" del = \"d\" :: Own (Handle D) -> Int\nf :: Handle D %1 -> Int -> Int\nf h n = if n == 0 then del h else 5\nmain :: Int\nmain = 0\n",
            "AX0002",
        ),
        // a `let`-bound handle from a creating FFI is tracked from its binding (was untracked):
        // never destroyed → AX0002, destroyed twice → AX0001, moved into two `%1` calls → AX0001.
        (
            "data D = D\nforeign \"l\" mk = \"m\" :: Int -> Handle D\nforeign \"l\" del = \"d\" :: Own (Handle D) -> Int\nmain :: Int\nmain = let h = mk 1 in 3\n",
            "AX0002",
        ),
        (
            "data D = D\nforeign \"l\" mk = \"m\" :: Int -> Handle D\nforeign \"l\" del = \"d\" :: Own (Handle D) -> Int\nmain :: Int\nmain = let h = mk 1 in del h + del h\n",
            "AX0001",
        ),
        (
            "data D = D\nforeign \"l\" mk = \"m\" :: Int -> Handle D\nforeign \"l\" del = \"d\" :: Own (Handle D) -> Int\nf :: Handle D %1 -> Int\nf h = del h\nmain :: Int\nmain = let h = mk 1 in f h + f h\n",
            "AX0001",
        ),
        // the same branch rule covers every must-use type, e.g. a socket closed on one path only.
        (
            "f :: Sock %1 -> Int -> IO ()\nf s n = if n == 0 then netClose s else putStrLn \"kept\"\nmain :: IO ()\nmain = putStrLn \"x\"\n",
            "AX0002",
        ),
    ];
    for (i, (src, code)) in cases.iter().enumerate() {
        let p = dir.join(format!("bad{i}.axi"));
        std::fs::write(&p, src).unwrap();
        let out = axionc()
            .args(["build", "--emit", "llvm", p.to_str().unwrap()])
            .output()
            .unwrap();
        assert!(!out.status.success(), "case {i} must be rejected");
        let text = format!(
            "{}{}",
            String::from_utf8_lossy(&out.stdout),
            String::from_utf8_lossy(&out.stderr)
        );
        assert!(
            text.contains(code),
            "case {i}: expected {code}, got: {text}"
        );
    }
}

#[test]
fn foreign_enum_runs_on_all_backends() {
    // §18 `foreign enum`: named C-integer constants used as values AND as `case` patterns (matched
    // by equality), with C-style auto-increment (Red=0, Green=1, Blue=5, Alpha=6). All backends agree.
    let fx = fixture("ffi_enum.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "quit\nkey\nother\n768\n1\n5\n6\n",
            "{backend}: foreign enum values + case patterns + auto-increment"
        );
    }
}

#[test]
fn foreign_struct_runs_on_all_backends() {
    // §18 `foreign struct`: the compiler computes C-ABI field offsets (incl. padding) and the size;
    // construction pokes, selectors peek. `Pad { a::I8, b::I32, c::I8 }` reads `b` back as 777 only
    // if the alignment engine padded it to offset 4 (not 1). Runtime value is a Buffer (reclaimed).
    let fx = fixture("ffi_struct.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "1150\n1\n777\n9\n",
            "{backend}: foreign struct construction + selectors + padding"
        );
    }
}

/// §18: a `foreign` import whose result is a `foreign struct` — C fills a zeroed struct handed to
/// it as its first argument, and the call is that struct, read by field name. Native only: the
/// interpreter refuses the pointer call explicitly (it used to be able to pass C a made-up
/// address).
#[test]
fn foreign_struct_results_are_filled_by_c() {
    let fx = fixture("ffi_struct_return.axi");
    for backend in ["cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "72340172838076673 0\n2 514 0\npipe\n",
            "{backend}"
        );
    }
    let interp = axionc().args(["run", &fx]).output().unwrap();
    assert!(
        !interp.status.success() && String::from_utf8_lossy(&interp.stderr).contains("native-only"),
        "the interpreter must refuse the pointer call: {}",
        String::from_utf8_lossy(&interp.stderr)
    );
}

/// Prefix negation of any operand (`-p`, `-(p + 1)`, `-p * 3 + 1` = `-(p * 3) + 1`) over Int,
/// Float (`-(0.0)` is `-0.0`) and Integer, the same on every executor; `strIndex`/`strFind`.
#[test]
fn prefix_negation_negates_any_operand() {
    let fx = fixture("prefix_negation.axi");
    for flags in [&[][..], &["--backend", "cranelift"], &["--release"]] {
        let out = axionc().args(flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "-7\n-20\n-8\n4\n-2.5\n-0\n-123456789012345678901234567890\n17\n7\n6\n3 -1 6 -1\n",
            "{flags:?}"
        );
    }
}

/// AX0205: a signature's type variable that the body fixes (`inc :: a -> a; inc x = x + 1`) or
/// merges with another is an error — it was accepted and specialization compiled `inc 2.5` as
/// Int addition on a Float's bits.
#[test]
fn a_signature_variable_the_body_fixes_is_an_error() {
    let fx = fixture("sig_too_general.axi");
    let out = axionc().arg("--check").arg(&fx).output().unwrap();
    let err =
        String::from_utf8_lossy(&out.stderr).into_owned() + &String::from_utf8_lossy(&out.stdout);
    assert!(!out.status.success(), "{err}");
    assert!(
        err.contains("`inc`'s signature promises any type for `a`, but its body needs `Int`"),
        "{err}"
    );
    assert!(
        err.contains("`pick`'s signature has two type variables, `a` and `b`"),
        "{err}"
    );
}

/// A closure capturing a record whose list field is replaced in a branch (`if c then st else st
/// { cls = map (\c -> … view st …) (cls st) }`): native (was AX0910 Unbalanced) and the same on
/// every executor; an escaping closure keeps its record.
#[test]
fn a_closure_borrowing_an_updated_record_lets_it_be_freed_after() {
    let fx = fixture("closure_capture_update.axi");
    for flags in [&[][..], &["--backend", "cranelift"], &["--release"]] {
        let out = axionc().args(flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "55\n21\n20\n0\n53\n67\n",
            "{flags:?}"
        );
    }
}

/// A `foreign` import's `String` result: C's string copied into a fresh Axión String (NULL is
/// ""), including a pointer into the argument just passed; each copy freed once. Native-only.
#[test]
fn foreign_string_results_are_copied() {
    let fx = fixture("ffi_string_result.axi");
    for backend in ["cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .env_remove("AXION_FFI_STRING_RESULT_UNSET")
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "[]\nNo such file or directory\nllo\n\n3893\n",
            "{backend}"
        );
    }
    let interp = axionc().args(["run", &fx]).output().unwrap();
    assert!(
        !interp.status.success() && String::from_utf8_lossy(&interp.stderr).contains("native-only"),
        "the interpreter must refuse the pointer result: {}",
        String::from_utf8_lossy(&interp.stderr)
    );
}

/// `deriving (Copy)`: `copy x` shares nothing with `x` and only reads it (a record picked out of
/// a list that keeps it, a sum type, a record of records and lists and a `Maybe`), and the
/// built-in instances (Int, String, lists). Every executor agrees.
#[test]
fn derived_copy_shares_nothing() {
    let fx = fixture("derive_copy.axi");
    let want = "bb[3]22.5\n2 b\nc3\n[4, 5]\nb[\"q\", \"r\"]\n5x[1, 2]\n";
    for flags in [&[][..], &["--backend", "cranelift"], &["--release"]] {
        let out = axionc().args(flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), want, "{flags:?}");
    }
}

/// The advisory lints: `0 - 5` (AX0925), an `if` chain over one variable's integer values
/// (AX0926), and hand-written walks that are the prelude's `any`, `all`, `find`, `filter` and
/// `map` (AX0927). Hints: `--check` and the editor show them, a run does not. Walks that keep
/// state, or that do something else besides, are not flagged.
#[test]
fn simpler_forms_are_suggested() {
    let fx = fixture("lint_simpler_forms.axi");
    let out = axionc().arg(&fx).output().unwrap();
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(
        String::from_utf8_lossy(&out.stdout),
        "-3 -2 2 true false 7 [2, 4] [2, 3, 4] 9 17 [1, 200][1, 200] 21 [4] 1\n"
    );
    assert!(!String::from_utf8_lossy(&out.stderr).contains("[AX092"));
    let out = axionc().arg("--check").arg(&fx).output().unwrap();
    let err =
        String::from_utf8_lossy(&out.stderr).into_owned() + &String::from_utf8_lossy(&out.stdout);
    // `0 - 3` and `flipS`'s `0 - x`
    assert_eq!(err.matches("[AX0925]").count(), 2, "{err}");
    assert_eq!(err.matches("[AX0926]").count(), 1, "{err}");
    for (f, prelude) in [
        ("hasBig", "any"),
        ("allSmall", "all"),
        ("firstBig", "find"),
        ("evens", "filter"),
        ("bump", "map"),
        ("total", "sum"),
        ("count", "length"),
        ("prod", "product"),
        ("alt", "foldr"),
        ("keepState", "foldl"),
    ] {
        assert!(
            err.contains(&format!(
                "`{f}` walks its list as the prelude's `{prelude}`"
            )),
            "{f} not flagged as {prelude}: {err}"
        );
    }
    for f in ["twoChain", "twoAcc", "swap", "headOr", "lenOf", "same2"] {
        assert!(!err.contains(&format!("`{f}`")), "{f} flagged: {err}");
    }
    // `same`'s rebuilt `Cons y rest` is `xs`; `lenOf`'s `Left e` is another type
    assert_eq!(err.matches("[AX0928]").count(), 1, "{err}");
    assert!(err.contains("it is `xs`"), "{err}");
}

#[test]
fn buffer_borrow_scope_runs_on_all_backends() {
    // §18 FFI: `borrow <buf> as <p> in <body>` leases the buffer's data pointer for the block,
    // keeps the buffer live across it, then reclaims it (freed exactly once — LSan-clean). Body is
    // pure (`p - p` = 0) so it is backend-stable; all three agree.
    let fx = fixture("buffer_borrow.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "0\n",
            "{backend}: borrow scope"
        );
    }
}

#[test]
fn a_buffer_address_reaches_c_natively_and_is_refused_by_the_interpreter() {
    // `bufPtrN` handed to a C function that writes through it: natively C fills the buffer; the
    // interpreter has no C address for its buffers and does not call C (it passed 0, and libc
    // crashed the whole interpreter with SIGSEGV — axwl's clock, found by its interpreted server):
    // the call fails (-1) and says why on stderr, once
    let fx = fixture("ffi_buffer_to_c.axi");
    let out = axionc()
        .args(["run", "--backend", "cranelift", &fx])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "cranelift: {}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(
        String::from_utf8_lossy(&out.stdout),
        "8\nclock read\nclock read\n"
    );
    let out = axionc()
        .args(["run", "--backend", "interp", &fx])
        .output()
        .unwrap();
    assert!(out.status.success(), "interp: a failed call, not a crash");
    assert_eq!(
        String::from_utf8_lossy(&out.stdout),
        "8\nno clock (-1)\nno clock (-1)\n"
    );
    let err = String::from_utf8_lossy(&out.stderr);
    assert!(
        err.contains("'clock_gettime' was handed a buffer's address")
            && err.contains("--backend cranelift"),
        "interp: {err}"
    );
    assert_eq!(err.matches("was handed").count(), 1, "said once: {err}");
}

#[test]
fn buffer_ptr_checked_aborts_when_undersized() {
    // §18 FFI hardening: `bufPtrN buf minBytes` returns the data pointer only if the buffer holds
    // >= minBytes, else aborts — converting a silent out-of-bounds C access into a clean failure.
    // In-bounds: runs on all backends. Under-sized: fails with the "too small for FFI" message.
    let fx = fixture("buffer_ptr_checked.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "11\n22\n",
            "{backend}: in-bounds bufPtrN"
        );
    }

    // under-sized → abort (newBuffer 4, asks for 128). Checked on each native backend + interp.
    let dir = std::env::temp_dir().join(format!("axion_bufptrn_{}", std::process::id()));
    let _ = std::fs::create_dir_all(&dir);
    let src = "main :: IO ()\nmain = putStrLn (showInt (bufPtrN (newBuffer 4) 128))\n";
    let p = dir.join("undersized.axi");
    std::fs::write(&p, src).unwrap();
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, p.to_str().unwrap()])
            .output()
            .unwrap();
        assert!(
            !out.status.success(),
            "{backend}: an under-sized bufPtrN must abort"
        );
        let err = String::from_utf8_lossy(&out.stderr);
        assert!(
            err.contains("too small for FFI"),
            "{backend}: expected a too-small abort, got: {err}"
        );
    }
}

#[test]
fn division_operator_runs_on_all_backends() {
    // §4 ergonomics: `/` is overloaded division — Int → truncated `div`, Float → `/.`, Integer →
    // `div#I` — at `infixl 7` (same precedence/assoc as `*`). All three backends must agree.
    let fx = fixture("division_operator.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "3\n5\n5\n10\n3.5\n0.75\n142857142857\n",
            "{backend}: `/` over Int/Float/Integer"
        );
    }
}

#[test]
fn num_division_user_instances_run_on_all_backends() {
    // `Num` (`+ - *`) and `Division` (`/`) are user-extensible classes (no longer hardcoded): a
    // user 2-vector gets arithmetic by declaring `instance Num`/`instance Division`, and the
    // operator use dispatches to the instance method (`+$V2`), while the primitive types keep the
    // fast built-in rewrite. All three backends agree.
    agree_across_backends("num_user_instance.axi", "4 6\n7 5\n6 12\n4 3\n");
}

#[test]
fn num_constrained_poly_specializes_at_primitive_and_user_type() {
    // A `Num a =>`-constrained function used at BOTH `Int` (resolved to the built-in `+`) and a
    // user type (`V2`, specialized to `+$V2`). Guards that the constrained-function specializer
    // emits the fast primitive op at a primitive and the instance method at a user type — it must
    // NOT call a non-existent `+$Int`.
    agree_across_backends("num_constrained_poly.axi", "6\n6\n");
}

#[test]
fn num_without_instance_is_rejected() {
    // Coherence intact: `+` over a type with NO `Num` instance → AX0404 on every backend. Proves
    // making `Num` a real class did not weaken instance checking.
    let fx = fixture("num_no_instance_rejected.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            !out.status.success(),
            "{backend}: a missing `Num` instance must be rejected, not compiled"
        );
        let diag = format!(
            "{}{}",
            String::from_utf8_lossy(&out.stdout),
            String::from_utf8_lossy(&out.stderr)
        );
        assert!(
            diag.contains("AX0404"),
            "{backend}: expected AX0404, got {diag}"
        );
    }
}

#[test]
fn num_literal_overloading_runs_on_all_backends() {
    // Integer literals over a user `Num` type via `fromInteger` (`3 + half` → `Rational 3 1 +
    // half`). All three backends agree.
    agree_across_backends("num_literal_overload.axi", "7/2\n3/2\n");
}

#[test]
fn user_type_comparisons_run_on_all_backends() {
    // `== < > <=` over user types — a `deriving (Eq, Ord)` type and a hand-written instance —
    // dispatched to `eq$T` / synthesized strict `lt$T`/`gt$T` (over `le$T`).
    agree_across_backends("user_eq_ord.axi", "T\nF\nT\nT\nT\nT\nT\n");
}

#[test]
fn user_integral_div_mod_runs_on_all_backends() {
    // `Integral` (`div`/`mod`) as a real class: backtick-infix over a user type dispatches to
    // `div$T`/`mod$T`; the primitive Int path is unchanged.
    agree_across_backends("user_integral.axi", "3\n2\n3\n2\n");
}

#[test]
fn num_without_from_integer_is_rejected() {
    // Coherence: `fromInteger` is a required `Num` method → an instance omitting it is AX0401.
    let fx = fixture("num_no_fromInteger_rejected.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            !out.status.success(),
            "{backend}: an incomplete `Num` instance must be rejected"
        );
        let diag = format!(
            "{}{}",
            String::from_utf8_lossy(&out.stdout),
            String::from_utf8_lossy(&out.stderr)
        );
        assert!(
            diag.contains("AX0401"),
            "{backend}: expected AX0401, got {diag}"
        );
    }
}

#[test]
fn ffi_ptr_opaque_handle_runs_on_all_backends() {
    // §18 richer FFI: the type-safe opaque handle `Ptr a` + `intToPtr`/`ptrToInt`/`nullPtr`. No
    // FFI call (so all backends run it); exercises the Ptr vocabulary and its i64-scalar lowering.
    let fx = fixture("ffi_ptr.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "1000\n2000\nnull\nnonnull\n",
            "{backend}: Ptr opaque-handle vocabulary"
        );
    }
}

#[test]
fn ffi_float_args_and_results_run_natively() {
    // §18 richer FFI: `Float` args/results cross the C ABI as `double` in FP registers (the i64
    // bit-pattern is bitcast at the boundary). Into libm: cos 0 = 1, sqrt 4 = 2, pow 2 10 = 1024.
    // Native only (FFI island); libm is always present on Linux.
    let fx = fixture("ffi_float.axi");
    for backend in ["cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "1\n2\n1024\n",
            "{backend}: FFI float ABI (cos/sqrt/pow)"
        );
    }
}

#[test]
fn ffi_nullary_c_functions_are_called_at_each_mention() {
    // `rand :: I32` has no arguments: each mention is a call (a `let` keeps one result), on every
    // executor; it was left unbound natively and an unapplied function in the interpreter
    let fx = fixture("ffi_nullary.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "same seed, same number\na let keeps one result\neach mention calls\npid ok\n",
            "{backend}: nullary C functions"
        );
    }
    // the audit lists each mention as a call
    let out = axionc().args(["--emit", "ffi", &fx]).output().unwrap();
    let audit = String::from_utf8_lossy(&out.stdout);
    assert!(
        audit
            .lines()
            .filter(|l| l.contains("rand (rand)"))
            .all(|l| l.ends_with("call")),
        "{audit}"
    );
}

#[test]
fn unit_is_a_value_and_a_pattern_on_every_executor() {
    // `()` as an expression (the branch of an `if`/`case` where a `void` effect does not happen)
    // and as a pattern (`case`, a clause head, a lambda): same answers on all three executors
    let fx = fixture("unit_value.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "42\n5\n6\nunit ok\n",
            "{backend}: unit values"
        );
    }
    // `()` is no number, and a `()` pattern matches only a `()`
    let dir = std::env::temp_dir().join(format!("axion_unit_{}", std::process::id()));
    let _ = std::fs::create_dir_all(&dir);
    for (name, src, want) in [
        (
            "unit_arith.axi",
            "main :: IO ()\nmain = putStrLn (showInt (() + 1))\n",
            "Int vs ()",
        ),
        (
            "unit_pat.axi",
            "f :: Int -> Int\nf () = 1\n\nmain :: IO ()\nmain = putStrLn (showInt (f 3))\n",
            "() vs Int",
        ),
    ] {
        let p = dir.join(name);
        std::fs::write(&p, src).unwrap();
        let out = axionc()
            .args(["--check", p.to_str().unwrap()])
            .output()
            .unwrap();
        let msg = format!(
            "{}{}",
            String::from_utf8_lossy(&out.stdout),
            String::from_utf8_lossy(&out.stderr)
        );
        assert!(!out.status.success(), "{name}: accepted");
        assert!(
            msg.contains("AX0200") && msg.contains(want),
            "{name}: {msg}"
        );
    }
}

#[test]
fn ffi_narrow_ints_and_void_results_cross_the_c_abi() {
    // §18: a C `int` result leaves the upper half of the 64-bit register undefined, so a result
    // declared `I32` is sign-extended (`ntohl 255` read as an int is -16777216, not 4278190080),
    // `U16`/`U32` zero-extended, an argument truncated to its width (`abs` of 4294967289 is abs(-7));
    // a `()` result is a C `void`; `abs` imported at two C types (Cranelift calls the second
    // through the symbol's address). Same answers on all three executors.
    let fx = fixture("ffi_c_widths.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "7\n7\n13330\n13326\n-16777216\n9\nvoid ok\n",
            "{backend}: narrow C ints / void"
        );
    }
    // a `void` result has no value: using it as an Int is a type error, not register garbage
    let dir = std::env::temp_dir().join(format!("axion_ffi_void_{}", std::process::id()));
    let _ = std::fs::create_dir_all(&dir);
    let p = dir.join("void_arith.axi");
    std::fs::write(
        &p,
        "foreign \"libc.so.6\" srand :: U32 -> ()\n\nmain :: IO ()\nmain = putStrLn (showInt (srand 1 + 1))\n",
    )
    .unwrap();
    let out = axionc()
        .args(["--check", p.to_str().unwrap()])
        .output()
        .unwrap();
    let msg =
        String::from_utf8_lossy(&out.stdout).to_string() + &String::from_utf8_lossy(&out.stderr);
    assert!(
        !out.status.success() && msg.contains("AX0200"),
        "a void FFI result used as an Int must be AX0200, got: {msg}"
    );
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn ffi_raw_memory_reads_and_writes_at_c_addresses() {
    // §18: pokeAddr*/peekAddr* at a C address (here a buffer's own data pointer): little-endian,
    // unaligned, `I32` sign-extended, narrow writes truncated. Native-only: the interpreter's
    // buffers have no C address, so it refuses instead of reading garbage.
    let fx = fixture("ffi_raw_memory.axi");
    for backend in ["cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "81985529216486895\n239 43981 591751049\n4294967295 -1 4660 1\n81985529216486895 1\n",
            "{backend}: raw memory round trip"
        );
    }
    let interp = axionc()
        .args(["run", "--backend", "interp", &fx])
        .output()
        .unwrap();
    assert!(
        !interp.status.success() && String::from_utf8_lossy(&interp.stderr).contains("native-only"),
        "the interpreter must refuse raw memory access"
    );
    // listed by the trust-boundary audit
    let audit = axionc().args(["--emit", "ffi", &fx]).output().unwrap();
    let a = String::from_utf8_lossy(&audit.stdout);
    assert!(a.contains("raw memory: 12"), "{a}");
}

#[test]
fn ffi_nonfaithful_signatures_refused_on_interp() {
    // §18 #4 — no silent divergence: the interpreter REFUSES an FFI signature it cannot execute
    // faithfully (float ABI, pointer args, arity > 3) with an explicit native-only error, instead
    // of silently returning a wrong value. The faithful scalar subset (Int->Int) still runs — see
    // `ffi_calls_libc_via_dlsym`. libm/libc are present, so the lib loads and the CALL hits the gate.
    let dir = std::env::temp_dir().join(format!("axion_ffi_native_only_{}", std::process::id()));
    let _ = std::fs::create_dir_all(&dir);

    // (a) float signature → refused on interp, runs natively.
    let fx = fixture("ffi_float.axi");
    let interp = axionc()
        .args(["run", "--backend", "interp", &fx])
        .output()
        .unwrap();
    assert!(
        !interp.status.success(),
        "interp must refuse a float FFI, not run it"
    );
    let msg = String::from_utf8_lossy(&interp.stderr);
    assert!(
        msg.contains("native-only"),
        "expected a native-only refusal, got: {msg}"
    );

    // (b) pointer (String) argument → refused on interp. libc's puts is resolved via RTLD_DEFAULT.
    let s = r#"foreign "libc.so.6" c_puts = "puts" :: String -> Int
main :: IO ()
main = putStrLn (showInt (c_puts "hi"))
"#;
    let p = dir.join("str_arg.axi");
    std::fs::write(&p, s).unwrap();
    let out = axionc()
        .args(["run", "--backend", "interp", p.to_str().unwrap()])
        .output()
        .unwrap();
    assert!(
        !out.status.success(),
        "interp must refuse a String-pointer FFI arg"
    );
    assert!(
        String::from_utf8_lossy(&out.stderr).contains("native-only"),
        "expected a native-only refusal for a pointer arg"
    );
}

#[test]
fn ffi_own_arg_transfers_ownership() {
    // §18 richer FFI: an `Own T` arg transfers ownership to C — the value is consumed, so reusing
    // it after the call is a use-after-move (AX0910). The default (`Borrow`) keeps ownership, so
    // reuse is fine. Both checked by compiling (no link needed — the verifier rejects the first).
    let dir = std::env::temp_dir().join(format!("axion_ffi_own_{}", std::process::id()));
    let _ = std::fs::create_dir_all(&dir);

    let own_reuse = r#"foreign "lib.so" sink = "c_take" :: Own String -> Int
main :: IO ()
main =
  let s = strAppend "a" "b" in
  let r = sink s in
  putStrLn s
"#;
    let p = dir.join("own_reuse.axi");
    std::fs::write(&p, own_reuse).unwrap();
    let out = axionc()
        .args(["build", "--emit", "llvm", p.to_str().unwrap()])
        .output()
        .unwrap();
    assert!(!out.status.success(), "reuse after Own must be rejected");
    let text = format!(
        "{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(text.contains("AX0910"), "expected AX0910, got: {text}");

    // the same shape with the DEFAULT (borrow) annotation compiles fine (s stays owned).
    let borrow_reuse = r#"foreign "lib.so" peek = "c_read" :: String -> Int
main :: IO ()
main =
  let s = strAppend "a" "b" in
  let r = peek s in
  putStrLn s
"#;
    let p2 = dir.join("borrow_reuse.axi");
    std::fs::write(&p2, borrow_reuse).unwrap();
    let out2 = axionc()
        .args(["build", "--emit", "llvm", p2.to_str().unwrap()])
        .output()
        .unwrap();
    assert!(
        out2.status.success(),
        "borrow reuse must compile: {}",
        String::from_utf8_lossy(&out2.stderr)
    );
}

#[test]
fn unused_effectful_let_runs_on_all_backends() {
    // Effect consistency (§): an UNUSED effectful `let` binding still runs (Axión is strict)
    // and its output is sequenced before the body — the interpreter used to lazily skip it
    // while native ran it (a backend divergence). All backends must print "AB".
    let fx = fixture("let_effect_forced.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "AB\n",
            "{backend}: unused effectful let must run + sequence"
        );
    }
}

#[test]
fn conditional_escape_of_let_bound_heap_runs_on_all_backends() {
    // Auto-Drop (§): a let-bound fresh heap String that escapes in one `if` branch and
    // is dead in the other must be dropped on the dead path (reclaim_cond_escape seeds
    // such let-bound producers). Previously native rejected this common pattern (AX0910
    // Unbalanced); now it compiles and all backends agree.
    let fx = fixture("cond_escape_let.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .env("COND_VAR", "hello")
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "short\nhello\n",
            "{backend}: conditional-escape reclamation"
        );
    }
}

#[test]
fn hello_cli_spike_runs_on_all_backends() {
    // Phase A gate (§pass): a real CLI shape — argv dispatch via getArg (fresh copy
    // per index, no heap-element aliasing), env via getEnv, subprocess via runCapture
    // — end-to-end. Args after `--` become the program's argv; all backends agree.
    let fx = fixture("hello_cli.axi");
    let expected = "cmd=greet\narg=world\nmissing=\nhome=/home/x\nspawned\n";
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx, "--", "greet", "world"])
            .env("HELLO_HOME", "/home/x")
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            expected,
            "{backend}: hello_cli spike"
        );
    }
}

#[test]
fn capability_layer_runs_on_all_backends() {
    // OS capability layer (§pass): subprocess/env/randomness/filesystem primitives,
    // each reclaiming its String result. Driven with a unique temp dir + known env
    // so the run is deterministic and every backend agrees. Also leak-checked by the
    // drop-verifier gate over the fixture corpus.
    let fx = fixture("capability.axi");
    let dir = std::env::temp_dir().join(format!("axion_cap_{}", std::process::id()));
    let expected = "ok\n7\nenvworks\n32\n0\n0\nroundtrip\n1\n0\n";
    for backend in ["interp", "cranelift", "llvm"] {
        let _ = std::fs::remove_dir_all(&dir);
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .env("CAP_DIR", &dir)
            .env("CAP_VAR", "envworks")
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            expected,
            "{backend}: capability layer output"
        );
    }
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn string_compare_runs_on_all_backends() {
    // String Eq/Ord (§text): `== < >` over String (byte-lexicographic via the
    // native axion_str_cmp), plus lookup/elemBy over String keys. Scalar Int
    // result (no heap alias), so it runs on every backend; all three must agree.
    let fx = fixture("string_compare.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout).trim(),
            "95",
            "{backend}: string comparison expression should evaluate to 95"
        );
    }
}

#[test]
fn stdlib_batch_runs_on_all_backends() {
    // Prelude breadth: id/const/flip/fst/snd/curry/uncurry + mapMaybe/maybeToList/listToMaybe
    // + elemIndex. One expression exercising all of them must agree across every backend
    // (leak-freedom is gated by scripts/sanitize.sh).
    let fx = fixture("stdlib_batch.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout).trim(),
            "82",
            "{backend}: stdlib batch expression should evaluate to 82"
        );
    }
}

#[test]
fn stdlib_batch2_runs_on_all_backends() {
    // Prelude breadth batch 2: scanl, zipWith3, findIndices/elemIndices, comparing, on.
    // One expression exercising all of them agrees across every backend (leak-freedom gated
    // by scripts/sanitize.sh).
    let fx = fixture("stdlib_batch2.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout).trim(),
            "368",
            "{backend}: stdlib batch 2 expression should evaluate to 368"
        );
    }
}

#[test]
fn either_discard_reclaims_multiparam_payload() {
    // A concrete multi-param `Either Integer Integer` discarding a heap payload used to BAD-FREE
    // (the poly-field resolver mis-split the mono key); now each field resolves to its correct
    // type argument. = 8 on every backend; leak-freedom + no-corruption gated by sanitize.sh.
    let fx = fixture("either_discard.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout).trim(),
            "8",
            "{backend}: either_discard should evaluate to 8"
        );
    }
}

#[test]
fn unzip_zip3_run_on_all_backends() {
    // unzip/zip3 — tuple list HOFs, leak-free now that container destructors reclaim tuple cells
    // (the tuple-shell reclamation fix). = 343 on every backend; leak-freedom gated by sanitize.sh.
    let fx = fixture("stdlib_unzip.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout).trim(),
            "343",
            "{backend}: unzip/zip3 expression should evaluate to 343"
        );
    }
}

#[test]
fn delete_runs_on_all_backends() {
    // `delete`/`deleteBy` are VIEW functions (return the tail on a match) — the closure-era
    // view-detection fix (returns_var_directly) auto-moves the list so they are sound (no
    // double-free). delete 3 [1,3,5] = [1,5], sum = 6 on every backend.
    let fx = fixture("stdlib_delete.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout).trim(),
            "6",
            "{backend}: sum of delete 3 [1,3,5] should be 6"
        );
    }
}

#[test]
fn stdlib_batch3_runs_on_all_backends() {
    // Prelude breadth batch 3: nubBy, maximumByOr, minimumByOr, scanl1, count. nubBy exercises
    // the closure-capture borrow fix (its inner filter lambda captures both predicate and pivot).
    // = 26 on every backend; leak-freedom gated by scripts/sanitize.sh.
    let fx = fixture("stdlib_batch3.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout).trim(),
            "26",
            "{backend}: stdlib batch 3 expression should evaluate to 26"
        );
    }
}

#[test]
fn sortby_runs_on_all_backends() {
    // `sortBy` with a user comparator exercises the closure-capture borrow fix (the pivot is
    // captured across two partition closures + `Cons y`). Sorted sum is order-independent, so
    // = 17 on every backend; leak-freedom gated by scripts/sanitize.sh.
    let fx = fixture("stdlib_sortby.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout).trim(),
            "17",
            "{backend}: sum of sortBy [2,9,1,5] should be 17"
        );
    }
}

#[test]
fn hof_specialization_matches_generic_on_all_backends() {
    // Higher-order specialization (opt-in, AXION_SPECIALIZE=1): `foldr addI`/`map sq` are
    // cloned per closure into direct-call `foldr$$addI`/`map$$sq`. The result must equal the
    // generic (default) path on interp AND cranelift, and the specialized Core must actually
    // contain the clones (so the pass is exercised, not silently skipped).
    let fx = fixture("hof_specialize.axi");
    let generic = axionc().arg(&fx).output().unwrap();
    assert!(generic.status.success());
    assert_eq!(String::from_utf8_lossy(&generic.stdout), "55\n");
    for backend in [
        vec![fx.clone()],
        vec!["--backend".into(), "cranelift".into(), fx.clone()],
    ] {
        let out = axionc()
            .args(&backend)
            .env("AXION_SPECIALIZE", "1")
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "specialized run failed: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "55\n", "{backend:?}");
    }
    let core = axionc()
        .args(["--emit", "core", &fx])
        .env("AXION_SPECIALIZE", "1")
        .output()
        .unwrap();
    let core = String::from_utf8_lossy(&core.stdout);
    assert!(
        core.contains("foldr$$addI") && core.contains("map$$sq"),
        "specialization did not clone the HOFs"
    );
}

#[test]
fn a_clone_of_a_clone_keeps_both_sets_of_captures() {
    // `sumK$$hoflamcap0$$hoflamcap0`: the second specialization's captures got the same names as
    // the first's (`_cap0 _cap1 _cap1 n`), so the continuation added the wrong `n` (sumK 10 gave
    // 51, digits 5 gave 11335). Every executor runs the specialized program. `chainK`, whose
    // lambda captures two closure parameters, made the specializer clone without end.
    let fx = fixture("hof_nested_captures.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "55\n12345\n511\n",
            "{backend}"
        );
    }
}

#[test]
fn hof_specialization_of_consuming_closures_is_sound() {
    // The guard lift: a `%1`-CONSUMING closure is now safe to specialize (its direct call MOVES
    // the arg, matching the generic callclo's Route-C move). `pairUp` (whole-param embed, Rule
    // A′ %1) and `fstT` (case-extract %1) were previously EXCLUDED (they crashed); they now
    // specialize and match the generic path. Verify + result parity on interp AND cranelift.
    let fx = fixture("hof_specialize_consume.axi");
    let generic = axionc().arg(&fx).output().unwrap();
    assert!(generic.status.success());
    assert_eq!(String::from_utf8_lossy(&generic.stdout), "15\n");
    for backend in [
        vec![fx.clone()],
        vec!["--backend".into(), "cranelift".into(), fx.clone()],
    ] {
        let out = axionc()
            .args(&backend)
            .env("AXION_SPECIALIZE", "1")
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "specialized consuming-closure run failed: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "15\n", "{backend:?}");
    }
    let core = axionc()
        .args(["--emit", "core", &fx])
        .env("AXION_SPECIALIZE", "1")
        .output()
        .unwrap();
    let core = String::from_utf8_lossy(&core.stdout);
    assert!(
        core.contains("map$$pairUp") && core.contains("map$$fstT"),
        "consuming closures were not specialized"
    );
}

#[test]
fn hof_specialization_of_spine_consuming_filter_is_corruption_free() {
    // A SPINE-CONSUMING partial consumer (`filter` — recurses on the tail on every branch) now
    // specializes: `filter$$gt` runs == generic, corruption-free (the element-aliasing double-
    // free is gone — the concrete direct call is a real %1 consume). Spine-DISCARDING `take`/
    // `takeWhile` stay generic. Validates result parity (a double-free would crash/diverge);
    // filter's discarded elements leak (the conditional-discard gap), so no leak assertion.
    let fx = fixture("hof_specialize_filter.axi");
    let generic = axionc().arg(&fx).output().unwrap();
    assert_eq!(String::from_utf8_lossy(&generic.stdout), "12\n");
    for backend in [
        vec![fx.clone()],
        vec!["--backend".into(), "cranelift".into(), fx.clone()],
    ] {
        let out = axionc()
            .args(&backend)
            .env("AXION_SPECIALIZE", "1")
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "specialized filter failed: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "12\n", "{backend:?}");
    }
    let core = axionc()
        .args(["--emit", "core", &fx])
        .env("AXION_SPECIALIZE", "1")
        .output()
        .unwrap();
    let core = String::from_utf8_lossy(&core.stdout);
    assert!(core.contains("filter$$gt"), "filter was not specialized");
    assert!(
        !core.contains("take$$"),
        "take must NOT be specialized (spine-discarding)"
    );
}

#[test]
fn over_application_runs_on_all_backends() {
    // applying a function beyond its arity (`(f a…) b…`) — a function returning a
    // function that is then applied, for both top-level functions and a `where`-local.
    // The lowering splits it into call-to-arity + apply-the-rest, so interp, cranelift
    // and llvm all agree (→ 150). Previously cranelift errored and `--release`
    // returned garbage (top-level), and the `where`-local case errored natively.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("over_application.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "over-application should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "150\n", "{backend:?}");
    }
}

#[test]
fn stdlib_list_functions_run_on_all_backends() {
    // The stdlib-growth batch — takeWhile, dropWhile, span, splitAt, concatMap, product,
    // and, or, lookup, findIndex — produces identical output on interp, cranelift and llvm.
    // (`dropWhile`/`span`/`splitAt` are VIEW functions — their list arg is auto-moved by
    // the borrow analysis so the aliased suffix isn't double-freed.)
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("stdlib_list.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "stdlib_list should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "720\n10\n11\n21\n21\n12\ntrue\nfalse\n20\n2\n",
            "{backend:?}"
        );
    }
}

#[test]
fn show_containers_run_on_all_backends() {
    // Show for containers: List gets a manual `[1, 2, 3]` instance; Maybe /
    // Ordering / Trit derive Show. Element `show` keeps nested constructors
    // unparenthesised inside the brackets; nested lists nest their brackets.
    // interp == cranelift == llvm.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("show_containers.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "show_containers should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "[2, 4, 6, 8, 10]\nJust 3\n[Just 1, Nothing]\nLT\nTPlus\n[[1], [2, 3]]\n",
            "{backend:?}"
        );
    }
}

#[test]
fn show_tuples_run_on_all_backends() {
    // Show for tuples: the compiler synthesizes a monomorphic `show$(…)` per
    // concrete tuple shape (components shown at their own concrete types, so no
    // 2-param typeclass machinery). Covers constructor / list components and
    // tuples nested in a list / Maybe / another tuple. interp == cranelift == llvm.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("show_tuples.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "show_tuples should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "(1, 2)\n(1, 2, 3)\n(Just 5, 7)\n(1, [2, 3])\n[(1, 2), (3, 4)]\nJust (1, 2)\n((1, 2), (3, 4))\n",
            "{backend:?}"
        );
    }
}

#[test]
fn show_multiparam_run_on_all_backends() {
    // Show for multi-param derived data (Either + user 2/3-param types): the
    // compiler synthesizes a monomorphic show$Name$T1$T2 from the data decl, each
    // field at its own concrete type — fixing the 2-param dispatch bug (`Right
    // True` used to run showInt on a Bool). interp == cranelift == llvm.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("show_multiparam.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "show_multiparam should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "Right true\n[Left 1, Right false]\nTri 1 false 2\nBoth 9 true\nPair (Right false) (Just 4)\nPair (1, 2) true\n",
            "{backend:?}"
        );
    }
}

#[test]
fn eqord_multiparam_run_on_all_backends() {
    // Eq/Ord over multi-param derived data (Pair, Eit): synthesized monomorphically
    // per instantiation, each field compared at its own concrete type — fixing the
    // 2-param dispatch bug (interp errored on Bool `==`; native compared list
    // pointers). `eq nested1 nested2` = true proves STRUCTURAL (not pointer)
    // equality. interp == cranelift == llvm.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("eqord_multiparam.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "eqord_multiparam should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "false\ntrue\nfalse\ntrue\ntrue\n",
            "{backend:?}"
        );
    }
}

#[test]
fn handwritten_multiparam_instances_run_on_all_backends() {
    // Hand-written (non-derived) `(Show a, Show b) =>` / `(Eq a, Eq b) =>`
    // instances specialize natively now that the monomorphizer keys on a VECTOR of
    // constraint vars. Each method use dispatches at its OWN var's type — including
    // reversed arg order (`Pair Bool Int`) and a parametric field (`List Int`).
    // interp == cranelift == llvm.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("handwritten_multiparam.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "handwritten_multiparam should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "<7 | true>\n<false | 42>\n<[1, 2] | true>\ntrue\nfalse\n",
            "{backend:?}"
        );
    }
}

#[test]
fn recursive_instances_run_on_all_backends() {
    // Recursive hand-written instances that recurse via a direct method call on
    // their own type (`show t` where `t : Bin a`) now specialize natively —
    // including multi-param (`Two a b`) and recursion THROUGH a container (rose
    // tree). Previously interp-only. interp == cranelift == llvm.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("recursive_instances.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "recursive_instances should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "((.1.)2(.3.))\ntrue\nL1-trueL2\n1[2[], 3[4[]]]\n",
            "{backend:?}"
        );
    }
}

#[test]
fn list_deconstruct_runs_on_all_backends() {
    // Safe list deconstruction: uncons/head/tail/last. `uncons` yields head + rest
    // (nothing aliased); head/tail/last drop the unreturned part (`%1`-inferred);
    // `Nothing` on empty; composes with drop/map. interp == cranelift == llvm.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("list_deconstruct.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "list_deconstruct should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "Just (1, [2, 3])\nJust 7\nJust [8, 9]\nJust 6\nNothing\nJust 8\n",
            "{backend:?}"
        );
    }
}

#[test]
fn strings_text_run_on_all_backends() {
    // Char-level string processing: strLen/charAt/substr primitives + words/lines/
    // splitOn + Show String. Byte-oriented; charAt returns the byte codepoint (-1
    // out of bounds). interp == cranelift == llvm.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("strings_text.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "strings_text should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "5\n101\n-1\nworld\n[\"the\", \"quick\", \"brown\"]\n[\"a\", \"b\", \"c\"]\n[\"x\", \"\", \"y\"]\nround trip\n4\n",
            "{backend:?}"
        );
    }
}

#[test]
fn list_heap_reclaim_runs_on_all_backends() {
    // A List of HEAP elements (substr strings; nested lists) is deep-dropped by its
    // specialized destructor (axion_str_drop / the inner destructor) — leak-free.
    // interp == cranelift == llvm.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("list_heap_reclaim.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "list_heap_reclaim should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "25\n", "{backend:?}");
    }
}

#[test]
fn filter_over_heap_specializes_and_runs_on_all_backends() {
    // FLIPPED (specialization now DEFAULT-ON): `filter gt2` over a heap element type used to be
    // AX0912-rejected natively (it aliases its kept input elements into the output → double-
    // free). It now SPECIALIZES to a `%1`-consuming `filter$$gt2` — the element-aliasing is gone
    // — so it compiles and runs identically to the interpreter on every backend, corruption-
    // free. (Structural `take`/`drop`/`head`/`last` reach soundness the other way — a `%1` list
    // param — see `ax0912_borrowers_reach_soundness_by_two_routes` and
    // `structural_borrowers_over_heap_reclaim_on_all_backends`.)
    let fx = fixture("filter_heap_reject.axi");
    for backend in [
        vec![fx.clone()],
        vec!["--backend".into(), "cranelift".into(), fx],
    ] {
        let out = axionc().args(&backend).output().unwrap();
        assert!(
            out.status.success(),
            "{backend:?} should compile filter-over-heap (specialized): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "12\n", "{backend:?}");
    }
}

#[test]
fn borrowed_results_outlive_their_temporaries_on_all_backends() {
    // A borrow-returning accessor on a temporary (`strLen (unboxS (BoxS …))`) used to be refused
    // natively (AX0910): the temporary was freed before the borrow was read. Its owner now lives
    // until the borrow's last use, and a borrow moved into a new value is copied.
    let fx = fixture("borrowed_result_lifetime.axi");
    for flags in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "23\n", "{flags:?}");
    }
}

#[test]
fn let_bound_case_of_field_or_literal_is_reclaimed_on_all_backends() {
    // `let s = case m of Just v -> v; Nothing -> ""` (a String field moved out of the scrutinee,
    // or a literal) was refused natively as a leak (AX0911): no arm was a recognized owned value.
    // `nested` also covers two sibling `case`s binding the same name.
    let fx = fixture("let_case_field_or_literal.axi");
    for flags in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "134\n", "{flags:?}");
    }
}

#[test]
fn generic_functions_free_the_heap_values_they_discard() {
    // `pickG True a b` leaked `b`: a bare type-variable parameter has no drop key in the generic
    // body. Heap instantiations are now specialized (`pickG$String`), which free it.
    let fx = fixture("generic_discard_reclaim.axi");
    for flags in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "13\n", "{flags:?}");
    }
}

#[test]
fn partly_typed_constructors_are_freed_on_all_backends() {
    // `Left s :: Either String b` with `b` unconstrained had no destructor key, so the cell and its
    // String leaked natively. The unconstrained variable now defaults to `Int`.
    let fx = fixture("partial_type_con_reclaim.axi");
    for flags in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "7\n", "{flags:?}");
    }
}

#[test]
fn partial_builtin_closures_and_from_left_defaults_are_freed() {
    // `twiceS (strAppend "x") s` leaked its String argument (a generic closure), and `fromLeft`
    // with a heap default leaked it (mixed borrowed/owned result).
    let fx = fixture("residual_leak_reclaim.axi");
    for flags in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "17\n", "{flags:?}");
    }
}

#[test]
fn borrowed_values_returned_whole_are_copied_not_double_freed() {
    // `relJoin rel x` may return `x` itself; with `x` an element of a borrowed list, dropping the
    // result double-freed the element (the verifier said clean). Now the return is copied.
    let fx = fixture("borrowed_passthrough_reclaim.axi");
    for flags in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "23\n", "{flags:?}");
    }
    // without the copy, the verifier alone must report the borrow being freed
    let out = axionc()
        .env("AXION_NO_ALIAS_COPY", "1")
        .args(["--emit", "verify", &fx])
        .output()
        .unwrap();
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(text.contains("DropOfAlias"), "verifier missed it: {text}");
}

#[test]
fn a_generic_duplication_at_a_heap_type_is_refused_natively() {
    // `dup x = (x, x)` at `String` stores one String in two places (the concrete `dupS` is
    // rejected by AX0001). The verifier now tracks the moved-in String parameter of the
    // specialized `dup$String` and reports the second move; the interpreter still runs it.
    let src = "dup :: a -> (a, a)\ndup x = (x, x)\n\
               main :: Int\nmain = case dup (showInt 99) of\n  (a, b) -> strLen a + strLen b\n";
    let path = std::env::temp_dir().join(format!("axion_dup_{}.axi", std::process::id()));
    std::fs::write(&path, src).unwrap();
    let out = axionc()
        .args(["--emit", "verify"])
        .arg(&path)
        .output()
        .unwrap();
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(
        text.contains("Duplicated") && text.contains("dup$String"),
        "verifier missed the double store: {text}"
    );
    let out = axionc()
        .args(["--backend", "cranelift"])
        .arg(&path)
        .output()
        .unwrap();
    assert!(!out.status.success(), "native must refuse it");
    // a program error, so the message must say so, not blame Auto-Drop
    let err = String::from_utf8_lossy(&out.stderr);
    assert!(
        err.contains("duplicated a linear value") && !err.contains("Auto-Drop bug"),
        "{err}"
    );
    let out = axionc().arg(&path).output().unwrap();
    assert_eq!(String::from_utf8_lossy(&out.stdout), "4\n");
    let _ = std::fs::remove_file(&path);
}

#[test]
fn a_returned_record_update_owns_its_fields() {
    // `rename r n = r { name = n }` shared r's other heap fields with the returned record, and the
    // caller freed them twice. The new record now gets its own copies.
    let fx = fixture("record_update_shared_fields.axi");
    for flags in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "21\n", "{flags:?}");
    }
}

#[test]
fn a_specialized_hof_that_only_reads_borrows_its_list() {
    // `sumWith g v + length v`: the clone `sumWith$$g` used to inherit the generic `sumWith`'s
    // inferred `%1` on its list, so the reuse was refused (AX0910). The clone's body is now
    // re-inferred from the written multiplicities; its callers are still checked against the
    // generic `sumWith` (so batch and the LSP agree).
    let fx = fixture("hof_clone_borrows_list.axi");
    for flags in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "8\n8\n8\n11\n",
            "{flags:?}"
        );
    }
}

#[test]
fn a_hof_over_a_borrowed_field_lends_it() {
    // `render j = … JObj ms -> … map member ms`: the generic `map` owns its list, and `render` used
    // to inherit that through the field, so `render j` twice was AX0001 on every backend. A call
    // whose closure arguments are monomorphic functions consuming nothing now lends the list.
    let fx = fixture("hof_borrowed_field.axi");
    for flags in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "{a:1,b:[\"x\",{c:2}],d:{}}\n{a:1,b:[\"x\",{c:2}],d:{}}\n22\n\
             x=1;y=22@3\nx=1;y=22@3\n18\nab,cde,\n20\nx=1y=22\n112\n100\n",
            "{flags:?}"
        );
    }
}

#[test]
fn a_builtin_passed_as_a_closure_lends() {
    // `sumWith strLen ss` twice, `sumWith (strCmp "b") ss` twice, then `map strLen ss`: a
    // built-in consuming nothing lends like a named function (it was AX0001).
    agree_across_backends("builtin_closure_lends.axi", "5\n5\n3\n3\n3\n5\n3\n");
}

#[test]
fn a_clause_form_higher_order_function_is_specialized() {
    // `sumWith f Nil = 0; sumWith f (Cons x xs) = …` is cloned per closure like a `case` body
    // (named, built-in, lambda, capturing, partial, `_` in one clause, guards, a `where`-local
    // calling the closure): `sumWith myLen ss` twice compiles natively (it was AX0910).
    agree_across_backends(
        "clause_hof_specialize.axi",
        "10\n10\n15\n35\n19\n4\n25\n4\n3\n",
    );
}

#[test]
fn a_where_local_accumulator_over_heap_values_is_native_and_leak_free() {
    // `go acc (Cons y ys) = go (Cons y acc) ys`, unsigned (was AX0910) and signed (leaked every
    // String: its cells were keyed `List$Int`), and one over a `data` list calling `rev`.
    agree_across_backends("where_accumulator.axi", "c,1,a\nz,2,x\np=1,7=2\n");
}

#[test]
fn user_generic_borrowers_are_native_and_keep_their_input() {
    // `myTake`/`everyOther`/`pairs`/`bigOnes :: Ord a => …`/`keep p` written by the user, generic,
    // no `%1`, at String, Integer and a record, the input used again: each clone borrows and
    // copies what it keeps (they were AX0912, and `keep longS ws` then `ws` AX0910).
    agree_across_backends(
        "user_generic_borrowers.axi",
        "a,22\na,c\na/22,c/dd\nc,dd\n22,dd\n22\n4:a,22,c,dd\n5,9\n5,1,9\n72,z3\nx1,z3\nx1,72,z3\n",
    );
}

#[test]
fn a_where_local_that_borrows_copies_the_pieces_out() {
    // A `where`-local taking pieces out of its parameters and returning them wrapped (`Just y`, a
    // pair from two lists) borrows like a top-level getter, its generic parent's clones included
    // (`heads$String$Int$go` is typed through the clone's substitution); the caller reuses its
    // lists. It used to own them: AX0910 natively. A rebuilding local (`rev`) still owns.
    agree_across_backends(
        "where_borrowers.axi",
        "bc\nbc\na1\na1\ndefdef\n22?\n1\nabcdefdefbca\n",
    );
}

#[test]
fn integer_fields_of_data_are_reclaimed_and_move_out() {
    // `Integer` fields are reclaimed by their container's destructor, like `String` fields, and an
    // extracted one is moved out. Before, a container dropped with its Integer unread leaked
    // (verifier-blind), and the same field read twice was refused natively (AX0913).
    let fx = fixture("integer_field_reclaim.axi");
    for flags in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "246\n42\n77\n4\n[1, 22]\n",
            "{flags:?}"
        );
    }
}

#[test]
fn a_view_consumes_its_list_and_frees_the_skipped_prefix() {
    // `tail`/`dropWhile`/`delete` and a user view take their list (`%1`, inferred for a generic
    // view) and free the cells and elements they skip, which used to leak.
    let fx = fixture("view_consumes_reclaim.axi");
    for flags in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "Just [\"33\"]\n[\"22\", \"3\"]\n[\"55\"]\n6\n",
            "{flags:?}"
        );
    }
}

#[test]
fn closures_are_reclaimed_and_keep_their_captures_alive() {
    // A closure call borrows the closure (a second call is fine) and the cell is freed after
    // its last call; a capture is freed only after that, never between building the closure
    // and calling it (`singleCall` read a freed String and printed garbage).
    let fx = fixture("closure_reclaim.axi");
    for flags in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "42\n21\n13\n6\n16\n30\n6\n",
            "{flags:?}"
        );
    }
}

#[test]
fn a_tuple_reader_returning_a_scalar_borrows_its_tuple() {
    // `sndof` returns the Int half of a tuple, so it borrows the tuple: `pick` can hand it a
    // tuple inside its own borrowed argument (was AX0910) and `twiceRead` can call it twice
    // (was AX0001). `keyOf` returns the String half and still owns its tuple.
    let fx = fixture("tuple_scalar_reader.axi");
    for flags in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "9\n14\nk7\n3\n8\n5\n",
            "{flags:?}"
        );
    }
}

#[test]
fn constrained_functions_dispatch_operators_at_their_specialized_type() {
    // `==` under `Eq a` calls the user instance (`eq$P`), and a specialization at `Integer` uses
    // the bignum operators (`==#I`, `+#I`) instead of comparing/adding pointers. A constrained
    // function calling a generic owning function (`dropOne`, `delBy`) compiles natively.
    let fx = fixture("eq_constraint_dispatch.axi");
    for flags in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "1\n1\n0\n1\n1\n0\n1\n1\n42\n[2, 3]\n[1, 3]\n[1, 2]\n[2, 3]\n",
            "{flags:?}"
        );
    }
}

#[test]
fn closures_in_constrained_functions_are_specialized_per_type() {
    // A lambda (or a constrained named function) handed to a higher-order function inside
    // `Eq a => …` is specialized per type with its enclosing function: `==` dispatches to the
    // instance (was a pointer compare at `P`: a wrong answer), and the heap elements a closure
    // call hands over are freed at their concrete type (were leaked, or refused natively).
    let fx = fixture("constrained_closures.axi");
    for flags in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "1\n1\n2\n2\n1\n2\n1\n2\n2\n12\n10\n2\n",
            "{flags:?}"
        );
    }
}

#[test]
fn native_arrays_own_their_heap_elements() {
    // An `Array` of String/Integer/List/Maybe/tuple/record elements compiles natively: elements
    // are copied in and out, replaced ones and the array's own are freed (leak-gated in
    // sanitize.sh). A `%1` array parameter is reclaimed (it leaked even with Int elements).
    let fx = fixture("array_heap_elems.axi");
    for flags in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "xhello\n3\n1000007\n36\nqp\n2\n014916\n49\n42\n4\n70\n4\n",
            "{flags:?}"
        );
    }
}

#[test]
fn returned_closures_own_their_heap_captures() {
    let fx = fixture("closure_escape_owned.axi");
    for flags in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "13\n16\n42\n8\n79\n2\n12\n7\n2\n",
            "{flags:?}"
        );
    }
}

#[test]
fn closures_stored_in_structures_are_reclaimed() {
    // A Maybe/list/tuple of closures frees each closure it holds, and owns each one: a closure it
    // does not own or embeds twice goes in as a copy (these were native double frees mid-change),
    // a lambda put in owns copies of its heap captures. Leak-gated in sanitize.sh.
    let fx = fixture("closure_in_structures.axi");
    for flags in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "2\n13\n19\n4\n6\n42\n9\n11\n10\n6\n11\n4\n8\n10\n7\n25\n",
            "{flags:?}"
        );
    }
}

#[test]
fn closure_bugs_found_by_the_fuzzer_stay_fixed() {
    // `pick` returning an argument closure its caller then owned (use after free / double
    // free), an over-applied closure-returning call (a pointer printed), and a complete call in
    // a closure slot specialized as a partial application (a false AX0001). Leak-gated.
    let fx = fixture("closure_fuzz_regressions.axi");
    for flags in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "2\n12\n2\n27\n5\n4\n23\n",
            "{flags:?}"
        );
    }
}

#[test]
fn data_types_with_function_fields_compile_natively() {
    // `data Handler = Handler String (Int -> Int)` and record fields `onClick :: Int -> Int` parse
    // in both parsers; the record owns, frees and copies the closure; `onClick b x` calls it.
    let fx = fixture("closure_fields.axi");
    for flags in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "inc\n40\n28\n21\n12\n15\nok*\n16\n17\n8\n13\n",
            "{flags:?}"
        );
    }
}

#[test]
fn an_escaping_closure_never_frees_its_captures_early() {
    // A returned closure carries `s` out of `mk`. Auto-Drop used to free `s` before the return
    // (the caller then read freed memory and printed garbage); later the capture escaped with the
    // closure and was never freed (refused, AX0911). Now the closure owns a copy of `s`, freed by
    // its destructor when the caller drops it: native runs it, leak-free (closure_escape_owned.axi).
    let src = "mk :: Int -> (Int -> Int)\n\
               mk n = let s = show n in \\z -> strLen s + z\n\
               main :: IO ()\n\
               main = putStrLn (show (mk 12345 1))\n";
    let path = std::env::temp_dir().join(format!("axion_escclo_{}.axi", std::process::id()));
    std::fs::write(&path, src).unwrap();
    let interp = axionc().arg(&path).output().unwrap();
    assert_eq!(String::from_utf8_lossy(&interp.stdout), "6\n");
    for flags in [vec!["--release"], vec!["--backend", "cranelift"]] {
        let native = axionc().args(&flags).arg(&path).output().unwrap();
        assert!(
            native.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&native.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&native.stdout), "6\n", "{flags:?}");
    }
    let _ = std::fs::remove_file(&path);
}

#[test]
fn socket_ops_borrow_their_string_arguments() {
    // `netConnect`/`netSend` only read their host/data strings (the runtime never frees them),
    // but were classified as consuming them, so a session freeing a computed string after the
    // call was refused natively (AX0910). Connecting to a closed port fails fast; the program
    // only has to compile and run.
    let src = "main :: IO ()\n\
               main = bound $ do\n  \
               s <- netConnect (strAppend \"local\" \"host\") 1\n  \
               _ <- netSend s (strAppend \"hel\" \"lo\")\n  \
               netClose s\n";
    let path = std::env::temp_dir().join(format!("axion_netstr_{}.axi", std::process::id()));
    std::fs::write(&path, src).unwrap();
    for flags in [vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&path).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
    }
    let _ = std::fs::remove_file(&path);
}

#[test]
fn generic_array_functions_at_heap_types_run_natively() {
    // A generic function doing array operations (`fill :: Int -> a -> Array a`, `sortArray`) used
    // at a heap element type is cloned at that type, so its array operations copy elements in
    // and out (it used to be AX0914). The clone's own generic helpers are cloned too.
    agree_across_backends("array_heap_elem_generic.axi", "4\n");
    agree_across_backends(
        "array_generic_heap.axi",
        "apple fig pear\nx\nb:2\na:9 b:1 c:0\n40\n",
    );
}

#[test]
fn unsigned_top_level_functions_compile_natively() {
    // A top-level function without a signature gets the concrete signature inference found for
    // it, so it and its callers compile natively instead of dropping native `main`.
    agree_across_backends(
        "unsigned_fns_native.axi",
        "42\nhello, axion!\nk=3\neven\na\nw\n9\n",
    );
}

#[test]
fn let_bound_literals_have_one_type() {
    // A binding with no parameters is not generalized over its number literals' type: its uses
    // fix it (`Integer`, or an array's element type), and using one value at two numeric types
    // is a type error instead of a run-time failure.
    agree_across_backends(
        "let_literal_mono.axi",
        "500000000000000000000\n7000000000000\n2\n1\n10\n",
    );
    let fx = fixture("let_literal_mono_reject.axi");
    for flags in [vec![], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        let err = String::from_utf8_lossy(&out.stderr);
        assert!(!out.status.success(), "{flags:?} must reject: {err}");
        assert!(
            err.contains("AX0200") && err.contains("Int vs Integer"),
            "{flags:?}: {err}"
        );
        assert!(out.stdout.is_empty(), "{flags:?} must not run");
    }
}

#[test]
fn integer_has_eq_and_ord_instances() {
    agree_across_backends(
        "integer_eq_ord.axi",
        "true\ntrue\nfalse\n300000000000000000000\n100000000000000000000\n\
         [100000000000000000000, 100000000000000000001]\n\
         [100000000000000000000, 200000000000000000000, 300000000000000000000]\n\
         99999999999999999993\n500000000000000000000\ntrue\ntrue\n\
         [Acct \"a\" 100000000000000000000, Acct \"a\" 900000000000000000000, \
         Acct \"b\" 100000000000000000000]\ntrue\ntrue\n",
    );
    // a constrained function at a type without the instance is a compile-time AX0404
    let fx = fixture("constrained_no_instance_reject.axi");
    let out = axionc().arg(&fx).output().unwrap();
    let err = String::from_utf8_lossy(&out.stderr);
    assert!(!out.status.success(), "must reject: {err}");
    assert!(
        err.contains("AX0404") && err.contains("no instance of `Eq` for `T`"),
        "{err}"
    );
    assert!(out.stdout.is_empty(), "must not run");
}

#[test]
fn a_native_build_explains_why_main_is_not_native() {
    // AX0916: the chain from `main` to the function outside the native subset, its reason, and
    // the call in the user's code; AX0917: no `main` at all; AX0918: a construct native code
    // does not compile yet. The interpreter runs the first.
    let cases: [(&str, &[&str]); 4] = [
        (
            "native_main_explained_reject.axi",
            &[
                "error[AX0916]",
                "`main` → `report` → `isEmptyList` → `countNone`",
                "`countNone` has no signature",
                "native_main_explained_reject.axi:6:1",
            ],
        ),
        ("drop_ok.axi", &["error[AX0917]", "there is no `main`"]),
        // a function kept in a variable, handed to generic code that calls it with fewer
        // arguments than native code built it to take
        (
            "function_at_generic_reject.axi",
            &[
                "error[AX0916]",
                "`main` hands `map` a function of type `Int -> Int`",
            ],
        ),
        (
            "frac_join.axi",
            &["error[AX0918]", "fractional ownership", "frac_join.axi:"],
        ),
    ];
    for (fx, needles) in cases {
        for backend in [vec!["--release"], vec!["--backend", "cranelift"]] {
            let out = axionc().args(&backend).arg(fixture(fx)).output().unwrap();
            let err = String::from_utf8_lossy(&out.stderr);
            assert!(!out.status.success(), "{fx} {backend:?} must fail: {err}");
            for n in needles {
                assert!(
                    err.contains(n),
                    "{fx} {backend:?}: missing {n:?} in:\n{err}"
                );
            }
            assert!(!err.contains("must be a native function"), "{fx}: {err}");
        }
    }
    let out = axionc()
        .arg(fixture("native_main_explained_reject.axi"))
        .output()
        .unwrap();
    assert!(out.status.success(), "the interpreter runs it");
    assert_eq!(String::from_utf8_lossy(&out.stdout), "yes\n");
}

#[test]
fn tuples_have_eq_and_ord() {
    // `==`/`<`/… over tuples compare the components (natively they compared addresses), and the
    // class-based prelude functions work over pairs; a component without the instance is AX0404.
    agree_across_backends(
        "tuple_eq_ord.axi",
        "true\ntrue\ntrue\nfalse\n[(1, \"a\"), (1, \"b\"), (3, \"c\"), (3, \"c\")]\n\
         [(3, \"c\"), (1, \"b\"), (1, \"a\")]\n(3, \"c\")\ntrue\ntrue\ntrue\ntrue\nfalse\n\
         true\ntrue\n",
    );
    let out = axionc()
        .args(["--check", &fixture("tuple_eq_missing_reject.axi")])
        .output()
        .unwrap();
    // `--check` reports on stdout
    let err = format!(
        "{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(!out.status.success(), "{err}");
    assert_eq!(
        err.matches("no instance of `Eq` for `T`").count(),
        2,
        "{err}"
    );
}

#[test]
fn borrowed_interiors_are_returned_as_copies() {
    // a generic function returning a piece of a container it borrows (`lookup`, a tree `find`,
    // one reached through another generic function) is cloned per heap type, and the clone copies
    // the piece out, so the container stays usable and nothing is freed twice
    agree_across_backends(
        "borrowed_interior_return.axi",
        "two!\nnone\nv1\nnone\n20\nx1\nx1\nA\nC\nnone\n",
    );
}

fn assert_balanced(name: &str) {
    let out = axionc()
        .args(["--backend", "cranelift", &fixture(name)])
        .env("AXION_HEAP_STATS", "1")
        .output()
        .unwrap();
    assert!(out.status.success(), "{out:?}");
    let stats = String::from_utf8_lossy(&out.stderr);
    let (a, f) = stats
        .split_once("heap: ")
        .and_then(|(_, r)| r.split_once(" allocs, "))
        .map(|(a, r)| (a.to_string(), r.split(' ').next().unwrap_or("").to_string()))
        .unwrap();
    assert_eq!(a, f, "stats: {stats}");
}

#[test]
fn a_string_parameter_placed_twice_in_one_value_is_copied() {
    // `twice s = strConcat [s, "-", s]`: AX0001 with a signature, refused natively without one
    agree_across_backends(
        "string_param_dup.axi",
        "abcd-abcd\nxy,xy,xy\npqpq\n18899544228014\nhi!hi\nuv,uv\n",
    );
    assert_balanced("string_param_dup.axi");
}

#[test]
fn unix_sockets_poll_fds_and_mappings() {
    // docs/wire.md: a message with a memfd over a unix socket, polled, the fd mapped, an fd sent
    // back, a mapping resized; the open descriptors end where they started
    agree_across_backends(
        "wire_unix_fds.axi",
        "listening: 1\nready: 1\nsent: 8\ngot: 1 2\nan fd came: 1\n\
         mapped: 16 bytes: 7 11 13 4294967295 first byte 7\nno more fds: -1\nfailed map: -9\n\
         server quiet: 0\nclient ready: 1 1\nclient got: keymap\nkeymap: 42 len 4\n\
         fds back to the start: 1\ndone\n",
    );
    assert_balanced("wire_unix_fds.axi");
}

#[test]
fn fds_and_mappings_are_linear() {
    let dir = std::env::temp_dir().join(format!("axion_wire_{}", std::process::id()));
    let _ = std::fs::create_dir_all(&dir);
    let fd = "  let f = fdFromBuffer (newBuffer 4)\n";
    let cases = [
        // an fd never closed, sent or mapped
        (format!("main :: IO ()\nmain = do\n{fd}  putStrLn (showInt (fdNum f))\n"), "AX0002"),
        // a mapping never unmapped
        (
            format!("main :: IO ()\nmain = do\n{fd}  let m = fdMap f 4\n  putStrLn (showInt (mapLen m))\n"),
            "AX0002",
        ),
        // mapping consumed the fd: closing it too is a second use
        (
            format!("main :: IO ()\nmain = do\n{fd}  let m = fdMap f 4\n  _ <- fdClose f\n  _ <- mapUnmap m\n  putStrLn \"x\"\n"),
            "AX0001",
        ),
        // a mapping read after it was unmapped
        (
            format!("main :: IO ()\nmain = do\n{fd}  let m = fdMap f 4\n  _ <- mapUnmap m\n  putStrLn (showInt (mapLen m))\n"),
            "AX0004",
        ),
        // an fd sent and then closed
        (
            "main :: IO ()\nmain = do\n  let c = unixConnect \"/nonexistent\"\n  let f = fdFromBuffer (newBuffer 4)\n  _ <- netSendFd c f\n  _ <- fdClose f\n  netClose c\n".to_string(),
            "AX0001",
        ),
        // a mapping resized: the old one is gone
        (
            format!("main :: IO ()\nmain = do\n{fd}  let m = fdMap f 4\n  let m2 = mapResize m 8\n  _ <- mapUnmap m\n  mapUnmap m2\n"),
            "AX0001",
        ),
    ];
    for (i, (src, code)) in cases.iter().enumerate() {
        let p = dir.join(format!("bad{i}.axi"));
        std::fs::write(&p, src).unwrap();
        let out = axionc()
            .args(["--check", p.to_str().unwrap()])
            .output()
            .unwrap();
        let text = format!(
            "{}{}",
            String::from_utf8_lossy(&out.stdout),
            String::from_utf8_lossy(&out.stderr)
        );
        assert!(
            !out.status.success() && text.contains(code),
            "case {i} should be {code}:\n{src}\n{text}"
        );
    }
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn destructuring_a_record_moves_its_resources_out() {
    // `case c of C s i -> …` with `s` a Sock: the arm consumes `c` and must consume `s` (both were
    // refused as AX0002 on `c` before, and the wrong cases were accepted only by accident)
    let dir = std::env::temp_dir().join(format!("axion_recmove_{}", std::process::id()));
    let _ = std::fs::create_dir_all(&dir);
    let head = "data C = C { sk :: Sock, n :: Int }\n\nf :: C %1 -> Int\nf c = ";
    let tail = "\n\nmain :: IO ()\nmain = putStrLn \"x\"\n";
    let cases = [
        // the Sock taken out and closed: fine
        ("case c of\n  C s i -> do\n    _ <- netClose s\n    i", None),
        // the Sock taken out and forgotten
        ("case c of\n  C s i -> i", Some("AX0002")),
        // nothing taken out: `c` itself is forgotten
        ("case c of\n  C _ i -> i", Some("AX0002")),
        // closed on one path only
        (
            "case c of\n  C s i -> if i > 0 then netSend s \"x\" else do\n    _ <- netClose s\n    0",
            Some("AX0002"),
        ),
        // `c` read after its Sock was taken out
        (
            "case c of\n  C s i -> do\n    _ <- netClose s\n    netSend (sk c) \"x\"",
            Some("AX0004"),
        ),
        // `c` handed on after its Sock was taken out
        ("case c of\n  C s i -> do\n    _ <- netClose s\n    f c", Some("AX0001")),
    ];
    for (i, (body, code)) in cases.iter().enumerate() {
        let src = format!("{head}{body}{tail}");
        let p = dir.join(format!("c{i}.axi"));
        std::fs::write(&p, &src).unwrap();
        let out = axionc()
            .args(["--check", p.to_str().unwrap()])
            .output()
            .unwrap();
        let text = format!(
            "{}{}",
            String::from_utf8_lossy(&out.stdout),
            String::from_utf8_lossy(&out.stderr)
        );
        match code {
            None => assert!(out.status.success(), "case {i} should pass:\n{src}\n{text}"),
            Some(code) => assert!(
                !out.status.success() && text.contains(code),
                "case {i} should be {code}:\n{src}\n{text}"
            ),
        }
    }
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn a_function_named_like_a_builtin_keeps_its_own_ownership() {
    // a program's own `send` (borrowing a Sock) was checked with the session `send`'s rule
    // (consumes an endpoint): two calls were AX0001
    let dir = std::env::temp_dir().join(format!("axion_shadow_{}", std::process::id()));
    let _ = std::fs::create_dir_all(&dir);
    let p = dir.join("send.axi");
    std::fs::write(
        &p,
        "send :: Sock -> Int -> Int\nsend s n = netSend s (showInt n)\n\nmain :: IO ()\nmain = do\n  let c = unixConnect \"/nonexistent\"\n  _ <- send c 1\n  _ <- send c 2\n  netClose c\n",
    )
    .unwrap();
    let out = axionc()
        .args(["--check", p.to_str().unwrap()])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stdout)
    );
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn a_resource_record_read_then_destructured_in_one_branch() {
    // a Buffer received on the record's Sock, then the record closed on one branch and taken
    // apart on the other: was refused natively (AX0910, `c` unbalanced), the received Buffer
    // counted as a possible alias of the record
    agree_across_backends("record_sock_branch.axi", "got 3 bytes\nclosed\ndone\n");
    assert_balanced("record_sock_branch.axi");
}

#[test]
fn generic_functions_of_two_variables_free_both() {
    // `fromMaybe d (Just x)` leaked a list or record `d` natively (the clone substituted only
    // the `Maybe`'s variable) and was refused for a String (AX0910)
    agree_across_backends(
        "maybe_heap_default.axi",
        "value\ndefault\n1\n2\n3\n7\n6\nfirst 4\n1\nsecond\n",
    );
    assert_balanced("maybe_heap_default.axi");
}

#[test]
fn record_updates_in_place_branches_and_reads() {
    // in place only over scalar fields (`s { surfs = Nil }` leaked the old list), the new fields
    // read the old record (was AX0004), and an update against a branch keeping the record whole
    // compiles natively (was AX0910 Unbalanced)
    agree_across_backends(
        "record_update_shapes.axi",
        " objs 1 serial 0\n1:0 2:0 objs 1 serial 2\n1:0 2:5 objs 1 serial 0\n\
         1:0 2:0 objs 1 serial 0\n1:6 2:0 objs 2 serial 0\n1:0 2:0 objs 1 serial 0\n\
         1:0 2:7 objs 2 serial 0\n1:0 2:0 objs 1 serial 0\n",
    );
    assert_balanced("record_update_shapes.axi");
}

#[test]
fn owned_values_through_conditionals_and_field_reads() {
    // `if k > 0 then drop 1 xs else xs` (was AX0910), a record every branch hands on (was
    // AX0911), fresh Buffers and polls from either branch (AX0911), and an update of a field read
    // twice out of a record (the record was freed while the update shared its fields: a use after
    // free under Cranelift that the verifier let through)
    agree_across_backends(
        "cond_owned_shapes.axi",
        "2\n3 1 2 9\n5 3\n1 2\nk0 100 2 1\n",
    );
    assert_balanced("cond_owned_shapes.axi");
}

#[test]
fn updates_of_a_record_read_out_of_another() {
    // `(st o) { n = 1 }` with `o` used again, a where-local returning an update of its
    // parameter's field, a fresh record or a field read from either branch (was AX0911), an
    // update of an arm's own temp against a field read, and a chain of updates
    agree_across_backends(
        "field_read_updates.axi",
        "99 36\n43\n51 61\n66 86 82\n58\n2 2\n100 15 2\n",
    );
    assert_balanced("field_read_updates.axi");
}

/// AX0206: a record construction or update naming a field its record does not have. It was
/// accepted, and `c { x = 5 }` wrote 5 into the slot `x` has in its own record (memory corruption
/// natively when that slot holds a heap field).
#[test]
fn a_field_the_record_does_not_have_is_an_error() {
    let fx = fixture("record_no_such_field.axi");
    let out = axionc().arg("--check").arg(&fx).output().unwrap();
    let err =
        String::from_utf8_lossy(&out.stderr).into_owned() + &String::from_utf8_lossy(&out.stdout);
    assert!(!out.status.success(), "{err}");
    assert!(
        err.contains("AX0206") && err.contains("`C` has no field `x`"),
        "{err}"
    );
    assert!(err.contains("`x` is a field of `A`"), "{err}");
    assert!(err.contains("`C` has no field `s`"), "{err}");
}

/// A list (or Maybe, tuple, record) holding resources with no Drop is must-use like the resource:
/// dropping `[fdMemfd 16]`, a `List Pool %1` only measured, `drop 1` of a list of descriptors, a
/// `_` over an element, an unused `Maybe Fd` or half a tuple — each leaked every descriptor inside
/// with no error. Taken apart with `case`, consumed element by element, it compiles and runs.
#[test]
fn resource_lists_must_be_consumed() {
    agree_across_backends("resource_lists.axi", "3\n48\n51\n1\n7\n");
    let fx = fixture("resource_lists_dropped.axi");
    let out = axionc().arg("--check").arg(&fx).output().unwrap();
    let err =
        String::from_utf8_lossy(&out.stderr).into_owned() + &String::from_utf8_lossy(&out.stdout);
    assert!(!out.status.success(), "{err}");
    for want in [
        "must-use resource 'fs' dropped without being consumed",
        "must-use resource 'ps' dropped without being consumed",
        "`drop` drops elements of 'fs'",
        "`drop` drops elements of a value holding resources",
        "must-use resource 'a part matched by `_`' dropped",
        "must-use resource 'm' dropped without being consumed",
        "must-use resource 'f' dropped without being consumed",
    ] {
        assert!(err.contains(want), "missing {want:?} in:\n{err}");
    }
    assert_eq!(err.matches("error[AX0002]").count(), 9, "{err}");
}

/// A resource made right there and only lent — `fdNum (fdMemfd 16)`, a user function borrowing its
/// parameter, `fdDup`'s source, a list literal of descriptors handed to `length` — is never
/// consumed: nothing named it, so nothing could close it. Each leaked with no error (AX0002 now);
/// consumed on the spot, or bound, used and closed, it compiles.
#[test]
fn fresh_resources_lent_and_never_consumed() {
    let fx = fixture("resource_lent_fresh.axi");
    let out = axionc().arg("--check").arg(&fx).output().unwrap();
    let err =
        String::from_utf8_lossy(&out.stderr).into_owned() + &String::from_utf8_lossy(&out.stdout);
    assert!(!out.status.success(), "{err}");
    for want in [
        "the resource `fdMemfd` returns is lent to `fdNum`",
        "the resource `fdMap` returns is lent to `mapLen`",
        "the resource `fdMemfd` returns is lent to `size`",
        "the resource `fdDup` returns is lent to `fdNum`",
        "the resource `fdMemfd` returns is lent to `fdDup`",
        "a `List` built around a resource is lent to `count`",
        "resource_lent_fresh.axi:21:20",
    ] {
        assert!(err.contains(want), "missing {want:?} in:\n{err}");
    }
    assert_eq!(err.matches("error[AX0002]").count(), 7, "{err}");
}

/// docs/spec.md §9: Int arithmetic wraps (R24), `div`/`mod` truncate toward zero and `div minInt (-1)`
/// wraps (R25), shift amounts are taken mod 64 (R26), `truncate` saturates (R27) — on constants
/// and on values read at run time, identically on every backend; `readInt` refuses a number past
/// the largest `Int` instead of wrapping it.
#[test]
fn int_arithmetic_is_defined_everywhere() {
    let row = "-9223372036854775808\n9223372036854775807\n-2\n-9223372036854775808\n\
               -9223372036854775808\n-9223372036854775808\n-9223372036854775808\n0\n-3\n1\n\
               -3\n-1\n-9223372036854775808\n1\n2\n-1\n1\n-9223372036854775808\n\
               9223372036854775807\n-9223372036854775808\n0\n";
    let want = format!("{row}--\n{row}--\n9223372036854775807\n-1\n-1\n922337203685477580\n");
    agree_across_backends("int_arith.axi", &want);
}

/// R25: a zero divisor stops the program on every backend with the same message and status,
/// after the effects before it.
#[test]
fn a_zero_divisor_stops_the_program() {
    let fx = fixture("int_div_zero.axi");
    for args in [&[][..], &["--backend", "cranelift"][..], &["--release"][..]] {
        let out = axionc().args(args).arg(&fx).output().unwrap();
        assert_eq!(out.status.code(), Some(1), "{args:?}");
        assert_eq!(String::from_utf8_lossy(&out.stdout), "before\n", "{args:?}");
        assert!(
            String::from_utf8_lossy(&out.stderr).contains("axion: division by zero"),
            "{args:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
    }
}

/// AX0008: `--no-ffi`, or `{-# NO_FFI #-}` in the main file, refuses every `foreign` import,
/// raw C memory access and `intToPtr` in the program (Axión's `forbid(unsafe_code)`); a program
/// without any is accepted, and `--certified` says whether the guarantee covers all of it.
#[test]
fn no_ffi_refuses_the_unchecked_boundary() {
    let err_of = |args: &[&str], fx: &str| {
        let out = axionc().args(args).arg(fixture(fx)).output().unwrap();
        let text = String::from_utf8_lossy(&out.stderr).into_owned()
            + &String::from_utf8_lossy(&out.stdout);
        (out.status.success(), text)
    };
    let (ok, text) = err_of(&["--check"], "no_ffi_pragma.axi");
    assert!(!ok, "{text}");
    for want in [
        "`foreign` import `cAbs`",
        "`peekAddrU8` (raw C memory)",
        "`intToPtr`",
    ] {
        assert!(text.contains(want), "missing {want:?}:\n{text}");
    }
    assert_eq!(text.matches("error[AX0008]").count(), 3, "{text}");
    // the flag does the same for a file without the pragma
    let (ok, text) = err_of(&["--no-ffi", "--check"], "ffi_string_result.axi");
    assert!(!ok && text.contains("error[AX0008]"), "{text}");
    let (ok, text) = err_of(&["--check"], "ffi_string_result.axi");
    assert!(ok, "{text}");
    // no FFI: accepted, and the certified stamp says so
    let (ok, text) = err_of(&["--certified", "--release"], "no_ffi_clean.axi");
    assert!(
        ok && text.contains("49") && text.contains("axionc: no FFI"),
        "{text}"
    );
}

#[test]
fn shared_memory_is_written_copied_and_guarded() {
    // fdMemfd / fdDup / mapWriteU32 / mapFill32 / mapCopy: what one mapping writes the other reads
    agree_across_backends("wire_map_write.axi", "7 305419896 305419896 7\n99 8\n");
    assert_balanced("wire_map_write.axi");
    // a sealed memfd maps read-only: writing into it stops the program on every backend
    let fx = fixture("wire_map_readonly.axi");
    for args in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&args).arg(&fx).output().unwrap();
        assert!(!out.status.success(), "{args:?}: must stop, got {out:?}");
        let err = String::from_utf8_lossy(&out.stderr);
        assert!(
            err.contains("mapWriteU32: the mapping is read-only"),
            "{args:?}: {err}"
        );
    }
}

#[test]
fn a_record_updated_in_one_branch_only_is_freed_on_the_other() {
    // `if c then view (w1 { cs = … }) else w1`: the `else` path kept the update's skip and leaked
    // every field of `w1` (axrwl's `opened`)
    agree_across_backends(
        "update_base_one_branch.axi",
        "4 a,b 5 1\n5 a,b 5 1\n4 a,b 2 0\n",
    );
    assert_balanced("update_base_one_branch.axi");
}

#[test]
fn container_fields_of_a_let_tuple_in_one_expression() {
    // `fst t ++ snd t` over lists, records, `Maybe`s, nested tuples: refused natively before
    agree_across_backends(
        "tuple_container_fields.axi",
        "3\nabcd\nxy\nef\nghij\nklmn\nopqr\n",
    );
    assert_balanced("tuple_container_fields.axi");
}

#[test]
fn both_fields_of_a_let_tuple_in_one_expression() {
    // `fst t ++ snd t`: the second `case` freed `t` under the first's result (use after free)
    agree_across_backends(
        "tuple_accessor_pair.axi",
        "abcdxy\nabcd1xy2\nrspq\nkl7\n9449772114007zz\nmnop\n",
    );
    assert_balanced("tuple_accessor_pair.axi");
}

#[test]
fn a_string_let_built_from_string_lets_is_copied_when_used_twice() {
    // `let s1 = s0 ++ s0` then `[s1, s1]`: refused natively (AX0910), no copy was made
    agree_across_backends(
        "string_let_chain_dup.axi",
        "abab,abab\nababababab-ababababab-abababab\nabababababababababab\n",
    );
    assert_balanced("string_let_chain_dup.axi");
}

#[test]
fn a_field_returned_from_an_owned_argument_is_the_callers() {
    // a clause chain that tests its (moved-in) argument, then takes a field out of it: the call's
    // result was read as a borrow of the caller's argument and never freed
    agree_across_backends("clause_field_result.axi", "3\n4\n5\n5\n");
    let out = axionc()
        .args([
            "--backend",
            "cranelift",
            &fixture("clause_field_result.axi"),
        ])
        .env("AXION_HEAP_STATS", "1")
        .output()
        .unwrap();
    assert!(out.status.success(), "{out:?}");
    let stats = String::from_utf8_lossy(&out.stderr);
    let (a, f) = stats
        .split_once("heap: ")
        .and_then(|(_, r)| r.split_once(" allocs, "))
        .map(|(a, r)| (a.to_string(), r.split(' ').next().unwrap_or("").to_string()))
        .unwrap();
    assert_eq!(a, f, "stats: {stats}");
}

#[test]
fn closure_call_results_are_the_callers() {
    // the closure ABI: a call's result is freed by its caller (it leaked), and a closure returning
    // a capture or a capture's heap field returns a copy (stored in a list, it was freed twice)
    agree_across_backends("closure_results.axi", "a!\nb!\ns7x\nc,c\nc\nd3d\n14\n5\n");
    let out = axionc()
        .args(["--backend", "cranelift", &fixture("closure_results.axi")])
        .env("AXION_HEAP_STATS", "1")
        .output()
        .unwrap();
    assert!(out.status.success(), "{out:?}");
    let stats = String::from_utf8_lossy(&out.stderr);
    assert!(stats.contains("26 allocs, 26 frees"), "stats: {stats}");
}

#[test]
fn nested_tuple_fields_handed_on_one_path() {
    // the outer tuple's drop placement kept the inner tuple's skip (it was rebuilt without it)
    agree_across_backends("nested_tuple_handoff.axi", "100\n");
}

#[test]
fn tuple_types_as_constructor_fields() {
    // `data Entry = Entry (String, Int) Int` (and parametric / nested tuple fields) parse in both
    // parsers, and a concrete tuple field is freed with its constructor (it had no drop slot)
    agree_across_backends("tuple_fields.axi", "key\n7\n8\n9\na+b\nxy\n");
}

#[test]
fn multi_variable_getters_copy_out() {
    // a generic getter over several type variables (`List a -> List b -> Maybe (a, b)`) is cloned
    // per type combination and copies both pieces out, directly, through a `where` wrapper and
    // into a user constructor; the lists stay usable afterwards
    agree_across_backends(
        "multi_var_getters.axi",
        "ana[1, 2]\n[1, 2]ana\nana/ana\na[7]\n2 2 2\nana,bo\n",
    );
}

#[test]
fn tuple_list_elements_through_hand_written_functions() {
    // lists of tuples through hand-written borrowers: a concrete rebuild copies the String and
    // shares nothing through the Int; generic ones are cloned per element type, `(Int, Int)` too
    agree_across_backends(
        "tuple_elements.axi",
        "b:2,c:3\na=1\n1a,2b,3c\n11\n2 2\na:1,b:2,c:3\n",
    );
}

#[test]
fn key_reads_after_stdin_ended_do_not_spin() {
    // with stdin closed, `readKeyTimeout` returns "" and `stdinClosed` says why; the six reads
    // still take their 100 ms each (a key-waiting loop on a dead terminal used to spin at 100%)
    let fx = fixture("stdin_closed.axi");
    for backend in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let start = std::time::Instant::now();
        let out = axionc()
            .args(&backend)
            .arg(&fx)
            .stdin(std::process::Stdio::null())
            .output()
            .unwrap();
        let took = start.elapsed();
        assert!(
            out.status.success(),
            "{backend:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "0\n0\n0\n1\n",
            "{backend:?}"
        );
        assert!(
            took >= std::time::Duration::from_millis(550),
            "{backend:?}: six timed reads took only {took:?}"
        );
    }
}

#[test]
fn user_ord_and_integral_instances() {
    // a user `Ord` drives the comparisons, `compare`/`max`/`min`, `sort` and `Map` order;
    // `Ordering` compares; a user `Integral` serves `div`/`mod`, through a constrained function too
    agree_across_backends(
        "user_ord.axi",
        "true\ntrue\ntrue\na,ab,bb,ccc\nz,long\ntrue\nab\nc\n12\npear\ntrue\n\
         [LT, LT, EQ, GT]\n",
    );
    agree_across_backends("user_integral_constrained.axi", "3\n2\n6\n6\n");
}

#[test]
fn prelude_map_and_set() {
    // the AVL `Map`/`Set` at heap and scalar key and value types, lookups after updates and
    // deletes, conversions in key order
    agree_across_backends(
        "map_set.axi",
        "2\n1\nnone\nbe=2 not=1 or=1 to=2\n101\n153\ntrue\n99\nnone\n194\n[1, 2, 3]\nQ\n\
         F,Q\n3\ntrue\nfig,kiwi,plum\n[1, 3, 5, 9]\n",
    );
}

#[test]
fn functions_with_several_constraints_are_specialized() {
    // `(Eq a, Show a) =>` and `(Show a, Show b) =>` functions are specialized per call, also when
    // they call another constrained function; a missing instance of either class is AX0404.
    agree_across_backends(
        "multi_constraint.axi",
        "Red twice\nP \"a\" 1 and P \"a\" 2\n\
         100000000000000000000 and 100000000000000000001\nBlue\nP \"z\" 1\n[\"a\", \"b\"]\n\
         1/\"x\"\n",
    );
    let out = axionc()
        .args(["--check", &fixture("multi_constraint_missing_reject.axi")])
        .output()
        .unwrap();
    // `--check` reports on stdout
    let err = format!(
        "{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(!out.status.success(), "{err}");
    assert!(
        err.contains("AX0404") && err.contains("`tag` needs `Eq` here"),
        "{err}"
    );
}

#[test]
fn refine_proven_arithmetic_is_nsw_and_unsigned_in_llvm() {
    // `refine` proves `x + 7` cannot overflow and `(x + 7) mod 1000000` has a dividend >= 0: the
    // LLVM backend emits `add nsw` and `urem`. Unproven arithmetic (`wrapsTop`, `(0 - 7) mod 3`)
    // stays plain, and every backend prints the same results, also with each proven fact
    // checked at run time (`AXION_CHECK_NOWRAP=1`, a trap if one fails).
    let expected = "7003\n20\n63\n807\n-9223372036854775802\n-1\n";
    agree_across_backends("nowrap_proven.axi", expected);
    let fx = fixture("nowrap_proven.axi");
    let ir = axionc().args(["--emit", "llvm", &fx]).output().unwrap();
    let ir = String::from_utf8_lossy(&ir.stdout);
    // the unchecked twin of a recursive function (`halves$nochk`) is a copy of it: count once
    let ir: String = ir
        .split_inclusive("\n}\n")
        .filter(|f| {
            !f.lines()
                .any(|l| l.starts_with("define") && l.contains("$nochk\"("))
        })
        .collect();
    assert!(ir.contains("add nsw i64 %arg0, 7"), "{ir}");
    assert!(ir.contains("urem i64"), "{ir}");
    assert!(ir.contains("udiv i64 %arg0, 2"), "{ir}");
    assert_eq!(
        ir.matches(" nsw ").count() + ir.matches("= urem ").count() + ir.matches("= udiv ").count(),
        6,
        "{ir}"
    );
    let out = axionc()
        .env("AXION_CHECK_NOWRAP", "1")
        .args(["--release", &fx])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), expected);
}

#[test]
fn array_of_closures_is_rejected_natively() {
    // A closure cannot be copied in and out of a native array: AX0914 on both native backends,
    // also through a generic function; the interpreter runs it.
    let fx = fixture("array_closure_elem_reject.axi");
    for flags in [vec!["--release"], vec!["--backend", "cranelift"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        let err = String::from_utf8_lossy(&out.stderr);
        assert!(!out.status.success(), "{flags:?} must reject: {err}");
        assert!(
            err.contains("AX0914") && err.contains("Int -> Int"),
            "{flags:?}: {err}"
        );
    }
    let out = axionc().arg(&fx).output().unwrap();
    assert!(out.status.success());
    assert_eq!(String::from_utf8_lossy(&out.stdout), "42\n");
}

#[test]
fn array_out_of_bounds_index_aborts_not_reads_garbage() {
    // Bounds safety: an out-of-bounds `getArray` must be a CONTROLLED abort (the runtime
    // bounds-check), never a silent OOB read returning garbage (UB). Asserts the process does
    // NOT exit 0 with a value — it aborts. Guards codegen against inlining an unchecked load.
    let fx = fixture("array_oob_abort.axi");
    let out = axionc()
        .args(["--backend", "cranelift", &fx])
        .output()
        .unwrap();
    assert!(
        !out.status.success(),
        "OOB index must abort, not succeed — got stdout {:?}",
        String::from_utf8_lossy(&out.stdout)
    );
    assert!(
        String::from_utf8_lossy(&out.stdout).trim().is_empty(),
        "OOB index must not return a (garbage) value"
    );
}

#[test]
fn array_write_loop_past_end_aborts_on_both_native_backends() {
    // The TBAA split lets LLVM cache `len` across element stores (llvm.rs), and Cranelift inlines the
    // same check: a write loop overrunning by one must abort at index 5 of [0, 5) on both, never store.
    let fx = fixture("array_oob_after_stores.axi");
    let tmp = std::env::temp_dir().join(format!("axion-oob-stores-{}", std::process::id()));
    let bin = tmp.to_str().unwrap();
    let built = axionc()
        .args(["--release", "-o", bin, &fx])
        .output()
        .unwrap();
    assert!(built.status.success(), "--release build failed: {built:?}");
    let release = std::process::Command::new(bin).output().unwrap();
    let _ = std::fs::remove_file(&tmp);
    let dev = axionc()
        .args(["--backend", "cranelift", &fx])
        .output()
        .unwrap();
    for out in [release, dev] {
        assert!(!out.status.success(), "must abort, got {out:?}");
        let err = String::from_utf8_lossy(&out.stderr);
        assert!(err.contains("index 5 out of range [0, 5)"), "stderr: {err}");
    }
}

#[test]
fn llvm_ir_separates_array_length_from_elements_in_tbaa() {
    // The gauss speedup rests on these tags; a refactor that drops them regresses silently otherwise.
    let out = axionc()
        .args(["--emit", "llvm", &fixture("array_thread_let.axi")])
        .output()
        .unwrap();
    let ir = String::from_utf8_lossy(&out.stdout);
    assert!(
        ir.contains("load i64, ptr %") && ir.contains("!tbaa !3"),
        "length load untagged"
    );
    assert!(ir.contains("!tbaa !4"), "element access untagged");
    assert!(
        ir.contains("!1 = !{!\"array.len\", !0, i64 0}"),
        "missing TBAA nodes"
    );
}

#[test]
fn clause_form_param_alias_is_a_borrow_not_a_move() {
    // `f 0 a = …` binds `let a = _p1`; that alias used to read as a move, so the caller gave up an
    // array the callee never freed (a leak), and any later use by the caller was a false AX0910.
    agree_across_backends("clause_param_borrow.axi", "21\n");
}

#[test]
fn view_case_in_one_branch_frees_the_consumed_cell() {
    // The view's input escapes on another path, so only the case arms can free the consumed cell.
    agree_across_backends("view_case_in_branch.axi", "8\n");
}

#[test]
fn an_owned_scrutinee_used_whole_in_one_arm_compiles_natively() {
    // Found by the Markdown flagship: an arm that hands its whole scrutinee on (the other arm
    // binds nothing), and a list element moved on by an inner `case`'s wildcard arm.
    agree_across_backends("scrutinee_reuse.axi", "9\n2\n");
}

#[test]
fn a_prelude_call_gets_a_copy_of_a_list_used_again() {
    // Spec R12: `reverse xs` then `xs` again used to be AX0001/AX0004; the call now gets a
    // copy, as does a parameter on its last use (the function then only reads it). A loop
    // handing its list on to itself moves it (`total`'s `drop 1 xs` copies nothing).
    agree_across_backends(
        "move_or_copy.axi",
        "8\ntrue\n24\n13\ntrue false 4\n3\n18\n10\n224\n5\n12\n10\n10\n",
    );
    let fx = concat!(
        env!("CARGO_MANIFEST_DIR"),
        "/tests/fixtures/move_or_copy.axi"
    );
    let out = axionc().args(["--emit", "core", fx]).output().unwrap();
    let core = String::from_utf8_lossy(&out.stdout);
    let body = |f: &str| {
        let start = core
            .find(&format!("\n{f} "))
            .unwrap_or_else(|| panic!("{f}:\n{core}"));
        let rest = &core[start + 1..];
        rest[..rest.find("\n\n").unwrap_or(rest.len())].to_string()
    };
    assert!(body("revBoth").contains("copy~"), "{}", body("revBoth"));
    // a parameter's last use is copied, so the function borrows it…
    assert!(body("startsAt").contains("copy~"), "{}", body("startsAt"));
    // …but not in a loop handing the list to itself, nor where the function owns it anyway
    assert!(!body("total").contains("copy~"), "{}", body("total"));
    assert!(!body("revAcc").contains("copy~"), "{}", body("revAcc"));
}

#[test]
fn a_value_moved_on_one_branch_of_a_non_tail_conditional_compiles_natively() {
    // Found by fuzzing move-or-copy: the branch that only reads the list must free it.
    agree_across_backends("cond_move_one_branch.axi", "5\n93\n");
}

#[test]
fn a_program_function_keeping_its_argument_still_refuses_a_reuse() {
    // The copy is for the prelude's functions only: the program's own function that keeps its
    // list (and a program-defined `reverse`, which replaces the prelude's) still owns it.
    let src = "keep :: List String -> List String\nkeep xs = reverse xs\n\
               reverse :: List String -> List String\nreverse xs = Cons \"r\" xs\n\
               f :: List String -> Int\nf ls = length (keep ls) + length ls\n\
               g :: List String -> List String\ng ls = Cons \"x\" (reverse ls)\n\
               main :: IO ()\nmain = putStrLn (show (f [\"a\"]))\n";
    let p = std::env::temp_dir().join(format!("axion_moc_user_{}.axi", std::process::id()));
    std::fs::write(&p, src).unwrap();
    let out = axionc().arg("--check").arg(&p).output().unwrap();
    let _ = std::fs::remove_file(&p);
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(!out.status.success(), "{text}");
    assert!(text.contains("AX0001") || text.contains("AX0004"), "{text}");
}

#[test]
fn filter_in_a_case_scrutinee_takes_ownership() {
    // Ownership inference used to miss a consuming move inside a `case` scrutinee, so `field`
    // borrowed its argument and the verifier rejected it as an internal error (AX0910). Now the
    // single-use program runs on every backend, and a double use is AX0001 naming `field`.
    agree_across_backends("filter_in_case_scrutinee.axi", "21\n");
    let src = std::fs::read_to_string(fixture("filter_in_case_scrutinee.axi")).unwrap();
    let twice = src.replace(
        "main = field \"2\" (JObj [(show 1, 10), (show 2, 20), (show 3, 30)])",
        "main = let v = JObj [(show 1, 10)] in field \"1\" v + field \"2\" v",
    );
    let p = std::env::temp_dir().join(format!("axion_filter_twice_{}.axi", std::process::id()));
    std::fs::write(&p, twice).unwrap();
    let out = axionc().arg("--check").arg(&p).output().unwrap();
    let _ = std::fs::remove_file(&p);
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(!out.status.success() && text.contains("AX0001"), "{text}");
    assert_eq!(text.matches("given to `field` here").count(), 2, "{text}");
    assert!(!text.contains("AX0910"), "{text}");
}

#[test]
fn tuple_reader_borrows_its_tuple() {
    // A function that only reads a concrete tuple's components borrows it, so `filter`/`any`/
    // `takeWhile` with a named, clause-head, lambda or capturing predicate over a tuple list,
    // and calling a reader twice, compile natively and are leak-free.
    agree_across_backends("tuple_param_borrow.axi", "49\n");
}

#[test]
fn closure_parameters_specialize_natively() {
    // A user HOF that passes its closure parameter on to `filter` (`keepWith p xs`) is cloned
    // per closure it is called with, so the native build no longer stops at AX0912: named,
    // capturing, `let`-bound and two-closure cases, a recursive HOF, and `map` building records
    // from Ints all agree with the interpreter, as does a hand-written records-from-`List Int`
    // builder the verifier used to reject.
    agree_across_backends("hof_closure_param.axi", "12\n2\n2\n2\n3\n40\n15\n5\n");
}

#[test]
fn handing_a_parameter_to_an_owning_prelude_call_copies_it() {
    // `keepW` gives its whole list to `filter big`, which owns it. `keepW` once took ownership
    // too (before that it borrowed, and the native build freed the list twice while the verifier
    // passed it), so `twiceW` was AX0001. Now `filter` gets a copy of the parameter (spec R12):
    // `keepW` only reads its list and calling it twice on one list is fine, on every backend.
    let src = "big :: String -> Bool\nbig s = strLen s > 2\n\
               keepW :: List String -> Int\nkeepW xs = length (filter big xs)\n\
               twiceW :: List String -> Int\ntwiceW xs = keepW xs + keepW xs\n\
               main :: IO ()\nmain = putStrLn (show (twiceW [\"a\", \"abc\"]))\n";
    let p = std::env::temp_dir().join(format!("axion_handoff_{}.axi", std::process::id()));
    std::fs::write(&p, src).unwrap();
    let core = axionc().args(["--emit", "core"]).arg(&p).output().unwrap();
    let interp = axionc().arg(&p).output().unwrap();
    let cl = axionc()
        .args(["--backend", "cranelift"])
        .arg(&p)
        .output()
        .unwrap();
    let rel = axionc().arg("--release").arg(&p).output().unwrap();
    let _ = std::fs::remove_file(&p);
    let core = String::from_utf8_lossy(&core.stdout).to_string();
    let keep = core.split("\ntwiceW").next().unwrap_or("");
    assert!(keep.contains("call copy~"), "{core}");
    for (name, out) in [("interp", interp), ("cranelift", cl), ("llvm", rel)] {
        assert!(
            out.status.success(),
            "{name}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "2\n", "{name}");
    }
}

#[test]
fn strings_are_joined_in_one_allocation() {
    // `strJoin` (and `strConcat`/`unwords`/`unlines` on it) reads its separator and its list:
    // the list is used again afterwards; heap pieces, the empty list and a heap separator.
    agree_across_backends(
        "str_join.axi",
        "def, cde, bcd, abc\ndefcdebcdabc 12\ndef\ncde\nbcd\nabc\ndef cde bcd abc\n[|||fgh]\n\
         bcdcdeabc cde\n18\n",
    );
}

#[test]
fn replicate_copies_a_heap_element_into_every_cell() {
    // `replicate 2 (replicate 3 1)` shared the inner list between both cells and freed it twice
    // natively; the owning specialization now resolves the element type in full.
    agree_across_backends(
        "replicate_heap.axi",
        "[[1, 1, 1], [1, 1, 1]]\n42 42 42\nqq\n[Just \"s\", Just \"s\"]\n20\n[]\n",
    );
}

#[test]
fn constrained_function_at_a_parametric_type_dispatches_inside() {
    // `firstLe :: Ord a => …` at `Box Int` was specialized by the head alone (`firstLe$Box`), so
    // the derived `le` inside found no instance at `Int` and `main` was dropped.
    agree_across_backends(
        "class_spec_parametric.axi",
        "[Box (Box \"a\"), Box (Box \"b\"), Box (Box \"c\")]\n[Box \"y\", Box \"z\"]\n\
         [\"a\", \"bb\", \"ccc\"]\n[[Just \"x\"], [Just \"x\"]]\n[Just [1, 2], Just [1, 2]]\n\
         [Box (Box \"o\"), Box (Box \"o\")]\n[\"s\", \"s\"]\n[[Just [1]], [Just [1]]]\n\
         Box (Box \"b\")\n[Just \"t\"][Just \"t\"]\nfalse [Box 1, Box 2]\n",
    );
}

#[test]
fn lists_and_maybe_are_ordered() {
    // `List` and `Maybe` derive Eq and Ord, so `sort` orders lists of lists and of Maybe.
    agree_across_backends("ord_containers.axi", "[[], [2], [2], [2, 0], [3, 1]]\n[Nothing, Just \"a\", Just \"b\"]\n[Nothing, Just [], Just [1], Just [2, 1]]\n[[\"a\"], [\"a\", \"c\"], [\"b\", \"a\"]]\ntrue false true false\ntrue true false\n[3]\n");
}

#[test]
fn nub_runs_natively_over_heap_elements() {
    // `nub`/`nubBy` hand the pivot back instead of capturing it in a filter lambda, so they
    // compile natively over String, lists, Maybe and records (they were AX0912-refused).
    agree_across_backends(
        "nub_heap.axi",
        "[\"b\", \"a\", \"c\"]\n6\n[[1, 2], [], [3]]\n[Just \"x\", Nothing, Just \"y\"]\n[Pt 1 \"a\", Pt 2 \"b\", Pt 1 \"z\"]\n[\"aa\", \"b\", \"ddd\"]\n[Pt 1 \"a\", Pt 2 \"b\"]\n[\"xy\", \"z\"]\n[]\n[7]\n",
    );
}

#[test]
fn sort_array_is_an_in_place_introsort() {
    // `sortArray` agrees with the list `sort` on random, duplicate-heavy, sorted, reversed and
    // tiny inputs over Int, Float and Bool; `sortArrIntro … 0` forces its heapsort fallback.
    agree_across_backends(
        "sort_array.axi",
        "true\ntrue\ntrue\ntrue\ntrue\n[1, 2, 3, 4, 5]\n[196, 197, 198, 199, 200]\n[2, 3]\n0\n[4]\n-1 0.5 2.5 10\nfalse true true\n",
    );
}

#[test]
fn comparisons_over_parametric_types_specialize() {
    // `==`/`<`/`>` at `Box Int`, `List Int`, `Maybe P`, and inside constrained functions over
    // `Box a` / `List a` / `a`: each dispatches to the element type's own instance.
    agree_across_backends(
        "cmp_parametric.axi",
        "true true true\ntrue false true true\ntrue true true\ntrue true true false\ntrue true true\ntrue false\n",
    );
}

#[test]
fn sort_is_a_stable_merge_sort() {
    // `sort`/`sortBy` merge: n log n on a sorted list too (the head-pivot quicksort was quadratic
    // there), stable on equal keys, heap elements moved through; list `show` and
    // `toUpper`/`toLower` join their pieces once.
    agree_across_backends(
        "sort_merge.axi",
        "[1, 1, 2, 3, 4, 5]\n[1, 2, 3, 4, 5, 6, 7, 8, 9]\n[]\n[7]\napple apple fig pear\n\
         z a1 a2 b1 b2\n5050\nHELLO, WORLD abc def\n",
    );
}

#[test]
fn check_never_runs_the_program_on_any_backend() {
    // `--check` with a native backend used to fall through to the JIT / build-and-run path, so a
    // program waiting on stdin hung the check. Every backend must stop after compiling.
    let p = std::env::temp_dir().join(format!("axion_checkonly_{}.axi", std::process::id()));
    std::fs::write(&p, "main :: IO ()\nmain = putStrLn \"ran\"\n").unwrap();
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["--check", "--backend", backend])
            .arg(&p)
            .stdin(std::process::Stdio::null())
            .output()
            .unwrap();
        let err = String::from_utf8_lossy(&out.stderr).to_string();
        assert!(out.status.success(), "{backend}: {err}");
        assert!(
            !String::from_utf8_lossy(&out.stdout).contains("ran"),
            "{backend} ran the program"
        );
        assert!(err.contains("compiles"), "{backend}: {err}");
    }
    let _ = std::fs::remove_file(&p);
}

#[test]
fn do_blocks_order_effects_in_any_function() {
    // a `do` block in an ordinary function runs its effects in order and gives its last line;
    // `else` (and `then`) lined up under the `if` go on with it (Haskell 2010's DoAndIfThenElse)
    let fx = fixture("do_effects.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "8\n8\n8\n",
            "{backend}"
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stderr),
            "1\n4\n5\n1\n2\n3\n6\n7\n8\n",
            "{backend}: effect order"
        );
    }
    // AX0922: a `let` whose unused name only orders an effect is a hint: `--check` shows it, a
    // run does not; a `_` name and a used one are not reported
    let src = "foreign \"libc.so.6\" srand :: U32 -> ()\n\
               foreign \"libc.so.6\" rand :: I32\n\
               a :: Int -> Int\na s = let u = srand s in rand\n\
               b :: Int -> Int\nb s = let _u = srand s in rand\n\
               c :: Int -> Int\nc s = let r = rand in r + s\n\
               main :: IO ()\nmain = putStrLn (showInt (a 1 - a 1 + b 2 - b 2 + c 0 - c 0))\n";
    let p = std::env::temp_dir().join(format!("axion_unused_eff_{}.axi", std::process::id()));
    std::fs::write(&p, src).unwrap();
    let check = axionc().arg("--check").arg(&p).output().unwrap();
    let run = axionc().arg(&p).output().unwrap();
    let _ = std::fs::remove_file(&p);
    let shown = String::from_utf8_lossy(&check.stdout).to_string();
    assert!(check.status.success(), "{shown}");
    assert_eq!(shown.matches("hint[AX0922]").count(), 1, "{shown}");
    assert!(shown.contains("`u` is never used"), "{shown}");
    let err = String::from_utf8_lossy(&run.stderr);
    assert!(run.status.success() && !err.contains("AX0922"), "{err}");
}

#[test]
fn evaluation_follows_the_written_order_on_every_executor() {
    // docs/spec.md §8: arguments, operands, constructor/tuple/record fields left to right; one
    // branch; `let` before its body; a lambda's body at its call; a partial application's
    // argument once, when it is made (natively it was evaluated again at each call, after the
    // other arguments); a top-level value at each use; a `where` value at its first use and
    // kept (natively it was evaluated at each mention, so `doubling 62` never finished)
    let fx = fixture("eval_order.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "2\n-26\n14\n9\n11\n37\n29\n-1\n342\n21\n90\n122\n4611686018427387904\n",
            "{backend}"
        );
        let trace: Vec<String> = String::from_utf8_lossy(&out.stderr)
            .lines()
            .map(str::to_string)
            .collect();
        let want: Vec<String> = (1..=7)
            .chain([7])
            .chain(8..=26)
            .chain([40, 41])
            .map(|n| n.to_string())
            .collect();
        assert_eq!(trace, want, "{backend}: evaluation order");
    }
}

#[test]
fn a_where_value_with_an_effect_must_have_a_plain_first_use() {
    // AX0706 (spec R22): where the first use depends on the path, the interpreter (which keeps
    // the first value) and native code (which cannot keep it across a branch or into a lambda)
    // would disagree; used once, or several times on one path, it is accepted
    let defs = "say :: Int -> Int\nsay n = do\n  ePutStrLn (showInt n)\n  n\n\n";
    let bad = [
        (
            "br x = (if x > 0 then h else 0) + h",
            "in a branch and again after it",
        ),
        (
            "lam x = foldl (\\a y -> a + y + h) 0 [1, 2]",
            "inside a lambda",
        ),
        (
            "loc x = g 1 + g 2\n  where\n    g y = y + h",
            "inside a local function",
        ),
        (
            "grd x\n  | h > 0 = h\n  | otherwise = 0",
            "in a branch and again after it",
        ),
        (
            "sib x = b + h\n  where\n    b = h + 1",
            "by another `where` definition",
        ),
    ];
    let dir = std::env::temp_dir();
    for (i, (f, why)) in bad.iter().enumerate() {
        let name = f.split(' ').next().unwrap();
        let body = if f.contains("where") {
            format!("{f}\n    h = say x\n")
        } else {
            format!("{f}\n  where\n    h = say x\n")
        };
        let src = format!(
            "{defs}{name} :: Int -> Int\n{body}\nmain :: IO ()\nmain = putStrLn (showInt ({name} 1))\n"
        );
        let p = dir.join(format!("axion_where_eff_{}_{i}.axi", std::process::id()));
        std::fs::write(&p, &src).unwrap();
        let out = axionc().arg("--check").arg(&p).output().unwrap();
        let _ = std::fs::remove_file(&p);
        let shown = String::from_utf8_lossy(&out.stdout).to_string()
            + &String::from_utf8_lossy(&out.stderr);
        assert!(!out.status.success(), "{src}");
        assert_eq!(shown.matches("error[").count(), 1, "{src}\n{shown}");
        assert!(
            shown.contains("error[AX0706]") && shown.contains(why),
            "{src}\n{shown}"
        );
    }
    // accepted: once in a branch, twice on each of two paths; the same on every executor
    let src = format!(
        "{defs}once :: Int -> Int\nonce x = if x > 0 then h else 0\n  where\n    h = say x\n\n\
         two :: Int -> Int\ntwo x = if x > 0 then h + h * 10 else h\n  where\n    h = say x\n\n\
         main :: IO ()\nmain = putStrLn (showInt (once 1 + once 0 + two 2 + two 0))\n"
    );
    let p = dir.join(format!("axion_where_eff_ok_{}.axi", std::process::id()));
    std::fs::write(&p, &src).unwrap();
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend])
            .arg(&p)
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "23\n", "{backend}");
        assert_eq!(
            String::from_utf8_lossy(&out.stderr),
            "1\n2\n0\n",
            "{backend}"
        );
    }
    let _ = std::fs::remove_file(&p);
}

#[test]
fn a_case_binder_naming_a_heap_value_moves_it_once() {
    // `case xs of v -> T v v` (and `v <- xs` in a `do`) names the whole value like `let v = xs`:
    // giving it away twice is AX0001 on every executor; before, only the native verifier
    // refused it (AX0910) and the interpreter ran it
    let src = "data Box = Box Int\ndata V = Vn | Vc Box V\ndata T = T V V\n\n\
               mkC :: V -> T\nmkC xs = case xs of\n  v -> T v v\n\n\
               main :: IO ()\nmain = case mkC (Vc (Box 1) Vn) of\n  T _ _ -> putStrLn \"x\"\n";
    let p = std::env::temp_dir().join(format!("axion_case_alias_{}.axi", std::process::id()));
    std::fs::write(&p, src).unwrap();
    let out = axionc().arg(&p).output().unwrap();
    let _ = std::fs::remove_file(&p);
    let err =
        String::from_utf8_lossy(&out.stderr).to_string() + &String::from_utf8_lossy(&out.stdout);
    assert!(!out.status.success(), "{err}");
    assert!(
        err.contains("error[AX0001]: heap value 'v' consumed 2 times"),
        "{err}"
    );
}

#[test]
fn a_local_named_like_a_called_function_is_a_different_variable() {
    // `f x = (\\say -> say + 9) x + say x`: natively, the second `say` was taken for the
    // lambda's (`variable 'say' not bound in the Core`); lambda, `case`, `let` and clause binders
    let fx = fixture("local_shadows_global.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "20\n23\n90\n6\n32\n",
            "{backend}"
        );
    }
}

#[test]
fn pure_functions_reach_no_effect() {
    // `{-# PURE f #-}` accepted: a function given as an argument, a `foreign pure` import, a
    // parameter named like a built-in, a prelude function and an instance method
    let fx = fixture("pure_functions.axi");
    for backend in ["interp", "cranelift", "llvm"] {
        let out = axionc()
            .args(["run", "--backend", backend, &fx])
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{backend}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "-42\n42\n14\n3\n41\n5\n",
            "{backend}"
        );
        assert_eq!(String::from_utf8_lossy(&out.stderr), "5\n5\n", "{backend}");
    }
    // refused (AX0704), each with the path to the effect: a C call, an effect in a `where`, a
    // read of the world, an effectful instance, an effectful function passed in, a `Buffer`
    // written in place; AX0705 for a name the file does not define; a pragma in a comment
    // declares nothing
    let src = "{-# PURE seeded chatty home size feeds fill nope #-}\n\
               -- not a pragma: {-# PURE say #-}\n\
               foreign \"libc.so.6\" rand :: I32\n\
               data Box = Box Int\n\
               class Describe a where\n  describe :: a -> Int\n\
               instance Describe Box where\n  describe b = case b of\n    Box n -> do\n      ePutStrLn \"d\"\n      n\n\
               twice :: (Int -> Int) -> Int -> Int\ntwice f x = f (f x)\n\
               seeded :: Int -> Int\nseeded s = s + rand\n\
               say :: Int -> Int\nsay n = do\n  ePutStrLn (showInt n)\n  n\n\
               chatty :: Int -> Int\nchatty n = helper n\n  where\n    helper k = say k\n\
               home :: Int -> String\nhome n = getEnv \"HOME\"\n\
               size :: Box -> Int\nsize b = describe b\n\
               feeds :: Int -> Int\nfeeds x = twice say x\n\
               fill b = pokeU8 b 0 1\n\
               main :: IO ()\nmain = putStrLn (showInt (seeded 0 + chatty 1 + size (Box 1) + feeds 1))\n";
    let p = std::env::temp_dir().join(format!("axion_pure_{}.axi", std::process::id()));
    std::fs::write(&p, src).unwrap();
    let out = axionc().arg("--check").arg(&p).output().unwrap();
    let _ = std::fs::remove_file(&p);
    let shown = String::from_utf8_lossy(&out.stdout).to_string();
    assert!(!out.status.success(), "{shown}");
    for want in [
        "error[AX0704]: `seeded` is declared pure but has an effect: seeded -> rand",
        "error[AX0704]: `chatty` is declared pure but has an effect: chatty -> say -> ePutStrLn",
        "error[AX0704]: `home` is declared pure but has an effect: home -> getEnv",
        "error[AX0704]: `size` is declared pure but has an effect: size -> describe -> ePutStrLn",
        "error[AX0704]: `feeds` is declared pure but has an effect: feeds -> say -> ePutStrLn",
        "error[AX0704]: `fill` is declared pure but has an effect: fill -> pokeU8",
        "error[AX0705]: `nope` in a PURE pragma is not a top-level function here",
    ] {
        assert!(shown.contains(want), "missing `{want}` in:\n{shown}");
    }
    assert_eq!(shown.matches("error[").count(), 7, "{shown}");
    // `PURE module`: every function of the file, so here `main` too
    let src = "{-# PURE module #-}\nhalf :: Int -> Int\nhalf x = x / 2\n\
               main :: IO ()\nmain = putStrLn (showInt (half 4))\n";
    let p = std::env::temp_dir().join(format!("axion_pure_mod_{}.axi", std::process::id()));
    std::fs::write(&p, src).unwrap();
    let out = axionc().arg("--check").arg(&p).output().unwrap();
    let _ = std::fs::remove_file(&p);
    let shown = String::from_utf8_lossy(&out.stdout).to_string();
    assert!(
        shown.contains("`main` is declared pure but has an effect: main -> putStrLn")
            && shown.matches("error[").count() == 1,
        "{shown}"
    );
}

#[test]
fn emit_effects_names_each_function_and_the_calls_that_give_it_effects() {
    // `--emit effects`: each function of the file, `pure` or `effect` with the chain of calls
    // down to the effectful built-in or C import, and where the first call is. A `where` is part
    // of its function, mutual recursion ends at the primitive, a `foreign pure` is pure, and a
    // function calling only the prelude's pure functions is pure.
    let src = "foreign pure \"libc.so.6\" abs :: I32 -> I32\n\
               double :: Int -> Int\ndouble x = abs x * 2\n\
               loud :: Int -> Int\nloud x = helper x\n  where\n    helper y = do\n      ePutStrLn \"hi\"\n      y\n\
               ping :: Int -> Int\nping n = if n == 0 then loud 0 else pong (n - 1)\n\
               pong :: Int -> Int\npong n = ping n\n\
               sumTo :: Int -> Int\nsumTo n = foldl (\\a b -> a + b) 0 [1, n]\n\
               main :: IO ()\nmain = putStrLn (showInt (double (ping 3) + sumTo 4))\n";
    let p = std::env::temp_dir().join(format!("axion_effects_{}.axi", std::process::id()));
    std::fs::write(&p, src).unwrap();
    let out = axionc()
        .args(["--emit", "effects"])
        .arg(&p)
        .output()
        .unwrap();
    let _ = std::fs::remove_file(&p);
    let report = String::from_utf8_lossy(&out.stdout).to_string();
    assert!(out.status.success(), "{report}");
    let f = p.display();
    let want = format!(
        "double  pure\n\
         loud    effect  ePutStrLn (built-in) at {f}:8:7\n\
         ping    effect  loud -> ePutStrLn (built-in) at {f}:11:25\n\
         pong    effect  ping -> loud -> ePutStrLn (built-in) at {f}:13:10\n\
         sumTo   pure\n\
         main    effect  putStrLn (built-in) at {f}:17:8\n\
         6 functions: 4 with effects, 2 pure\n"
    );
    assert_eq!(report, want);
}

#[test]
fn growing_a_string_one_step_at_a_time_is_warned() {
    // AX0921: `x ++ f rest` and `f (acc ++ x)` copy the text built so far at every step. Doubling
    // (`acc ++ acc`) and a list joined once with `strConcat` are not flagged; it is a warning, so
    // the program still runs.
    let src = "nested :: Int -> String\nnested n = if n == 0 then \"\" else \"ab\" ++ nested (n - 1)\n\
               accum :: Int -> String -> String\naccum n acc = if n == 0 then acc else accum (n - 1) (acc ++ \"x\")\n\
               grow :: String -> Int -> String\ngrow s k = if strLen s >= k then s else grow (s ++ s) k\n\
               pieces :: Int -> List String\npieces n = if n == 0 then Nil else Cons \"ab\" (pieces (n - 1))\n\
               main :: IO ()\nmain = putStrLn (nested 2 ++ accum 3 \"\" ++ grow \"y\" 4 ++ strConcat (pieces 2))\n";
    let p = std::env::temp_dir().join(format!("axion_strbuild_{}.axi", std::process::id()));
    std::fs::write(&p, src).unwrap();
    let out = axionc().arg(&p).output().unwrap();
    let _ = std::fs::remove_file(&p);
    let err = String::from_utf8_lossy(&out.stderr).to_string();
    assert!(out.status.success(), "{err}");
    assert_eq!(String::from_utf8_lossy(&out.stdout), "ababxxxyyyyabab\n");
    assert_eq!(err.matches("AX0921").count(), 2, "{err}");
    assert!(
        err.contains("`nested` builds a String") && err.contains("`accum` builds a String"),
        "{err}"
    );
    assert!(
        !err.contains("`grow`") && !err.contains("`pieces`"),
        "{err}"
    );
}

#[test]
fn session_tasks_free_the_heap_values_they_own() {
    // A session task's `String`s (a looping accumulator, a temporary given to a reading call, the
    // last value at task end) used to leak every round. The worker also hands its task over to
    // `loop` with a tail call. Leak-freedom itself is checked by sanitize.sh (it leak-gates every fixture).
    agree_across_backends("session_heap_reclaim.axi", "20\n");
}

#[test]
fn not_equal_operator() {
    agree_across_backends(
        "not_equal.axi",
        "true\nfalse\nfalse\ntrue\ntrue\nfalse\nfalse\n",
    );
}

#[test]
fn files_are_read_in_chunks_and_closed_once() {
    // `File` is linear: opened, read into byte Buffers, closed exactly once on every path (a
    // failed open carries its errno and is closed too). The fixture reads itself.
    let src = std::fs::read(fixture("file_read_chunks.axi")).unwrap();
    let sum: u64 = src.iter().map(|&b| u64::from(b)).sum();
    let want = format!("{} bytes, sum {sum}\nerror 2\nnot a file 21\n", src.len());
    agree_across_backends("file_read_chunks.axi", &want);
}

#[test]
fn session_tasks_case_on_data() {
    // `case` on a `data` value inside a session task, with session ops in the arms: an owned
    // scrutinee is consumed (cells freed, fields owned, a `_` heap field freed at once), a
    // catch-all keeps it whole. Also string literals, `showInt` and `&&` in task code.
    agree_across_backends("session_case_data.axi", "20\n");
}

#[test]
fn session_channel_payloads_are_owned_by_the_receiver() {
    // A heap value sent over a channel is freed by its receiver: a fresh one moves, one the sender
    // does not own is sent as a copy, a received one handed to another task moves on, and one
    // received into `_` is freed at once. Payload types come from the endpoints' protocols. They
    // all leaked before. Leak-freedom is checked by sanitize.sh (it leak-gates every fixture).
    agree_across_backends("session_channel_heap.axi", "5\n");
}

#[test]
fn session_tasks_bind_locals_and_run_statements() {
    // `let` and plain statements between channel ops: a `let`-bound String survives a `recv`
    // (saved in the task's state), a statement's discarded String is freed at once. These were
    // outside the native session subset. Leak-freedom is checked by sanitize.sh (it leak-gates every fixture).
    agree_across_backends("session_let_stmt.axi", "42\n");
}

#[test]
fn a_list_element_handed_to_a_storing_function_is_owned() {
    // `keepGood` passes an element of its list to `consRight`, which stores it; the list's
    // elements are therefore given away and `keepGood` must own the list (it borrowed it, so the
    // caller freed the element again: AX0910).
    agree_across_backends("field_handoff_consume.axi", "3\n403\n");
}

#[test]
fn an_owned_value_freed_in_both_branches_is_not_freed_again() {
    // A non-tail `if` whose branches free an owned String at its last use left it in the
    // reclaimer's owned set, which freed it a second time after the `if` (AX0910).
    agree_across_backends(
        "cond_branch_drop_reclaim.axi",
        "root/a/index.html\nroot/b.txt\nroot/c/index.html\nroot/d.css\n",
    );
}

#[test]
fn a_case_bound_value_of_a_polymorphic_field_cannot_be_given_away_twice() {
    // `Right parts` binds a `List String` through `Either`'s type parameter. The contraction
    // check read only the declared field type (`b`), so a double hand-off was accepted and
    // double-freed natively (AX0910). It is now AX0001, naming both sites. (`wrap` stores its
    // argument, so it owns it; a function that only returns a part of it would borrow.)
    let src = "wrap :: List String -> Maybe (List String)\nwrap xs = Just xs\n\
               mlen :: Maybe (List String) -> Int\n\
               mlen m = case m of\n  Just xs -> length xs\n  Nothing -> 0\n\
               both :: Either Int (List String) -> Int\n\
               both e = case e of\n  Left c -> c\n  Right parts -> mlen (wrap parts) + mlen (wrap parts)\n\
               main :: IO ()\nmain = putStrLn (show (both (Right (words \"ab cde\"))))\n";
    let p = std::env::temp_dir().join(format!("axion_case_contract_{}.axi", std::process::id()));
    std::fs::write(&p, src).unwrap();
    let out = axionc().arg("--check").arg(&p).output().unwrap();
    let _ = std::fs::remove_file(&p);
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(!out.status.success() && text.contains("AX0001"), "{text}");
    assert_eq!(text.matches("given to `wrap` here").count(), 2, "{text}");
    assert!(!text.contains("AX0910"), "{text}");
}

#[test]
fn a_linear_param_consumed_twice_names_each_place_it_is_given_away() {
    // AX0001 on a `%1` parameter used to point only at the parameter, leaving the reader to hunt
    // for the two hand-offs. It now labels each one on the most-consuming path, with why.
    let src = "data P = P String String\n\
               eat :: String %1 -> Int\neat s = strLen s\n\
               twice :: String %1 -> P\n\
               twice s = if strLen s > 2 then P s (show (eat s)) else P \"\" s\n\
               main :: IO ()\nmain = putStrLn \"x\"\n";
    let p = std::env::temp_dir().join(format!("axion_lin_sites_{}.axi", std::process::id()));
    std::fs::write(&p, src).unwrap();
    let out = axionc().arg("--check").arg(&p).output().unwrap();
    let _ = std::fs::remove_file(&p);
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(
        !out.status.success() && text.contains("consumed 2 times"),
        "{text}"
    );
    assert!(
        text.contains("stored in the constructor `P` here"),
        "{text}"
    );
    assert!(text.contains("given to `eat` here"), "{text}");
}

#[test]
fn every_bench_kernel_passes_the_verifier() {
    // bench/ is outside the oracle corpus and bench.sh only prints `-` for a kernel that fails to
    // build, so `simd` once sat rejected by a false AX0910 without failing anything.
    let dir = concat!(env!("CARGO_MANIFEST_DIR"), "/../bench");
    for k in [
        "fib", "loop", "alloc", "simd", "dispatch", "sumtype", "tritvec", "dot_i8", "ternmv",
        "i8mv", "i32mv", "gauss",
    ] {
        let path = format!("{dir}/{k}.axi");
        let out = axionc().args(["--emit", "verify", &path]).output().unwrap();
        assert!(
            out.status.success(),
            "bench kernel {k} rejected: {}",
            String::from_utf8_lossy(&out.stdout)
        );
    }
}

#[test]
fn ax0912_borrowers_reach_soundness_by_two_routes() {
    // The two element-borrower classes over a HEAP element type both reach soundness — by
    // DIFFERENT mechanisms — and now compile natively (both were once AX0912-rejected):
    //   · `filter` takes a CLOSURE → higher-order specialization rewrites it to a `%1`-consuming
    //     `filter$$gt`, so the generic alias-borrower call (and thus AX0912) simply vanishes.
    //   · `take` is a STRUCTURAL (non-closure) borrower → the prelude marks its list param `%1`,
    //     so it consumes the list: kept elements move into the result, the cutoff frees the tail.
    // Interp runs both. Guards that neither route regresses into a rejection or a miscompile.
    let filt = fixture("filter_heap_reject.axi");
    let out = axionc()
        .args(["--backend", "cranelift", &filt])
        .env("AXION_SPECIALIZE", "1")
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "specialized filter-over-heap must COMPILE (AX0912 lifted): {}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "12\n");

    let tk = fixture("take_heap_reclaim.axi");
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let mut args = backend.clone();
        args.push(&tk);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "take-over-heap (%1-consuming) must compile + run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "6\n", "{backend:?}");
    }
}

#[test]
fn structural_borrowers_over_heap_reclaim_on_all_backends() {
    // The structural (non-closure) list borrowers `take`/`drop`/`head`/`last` over a HEAP element
    // type (String). Marking their list param `%1` (consume) turns each kept element into a move
    // and each discarded one into a free — closing the AX0912 alias-borrower double-free (and, for
    // `drop`, the discarded-prefix leak). interp == cranelift == llvm; ASan + LSan clean.
    let fx = fixture("structural_borrowers_reclaim.axi");
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "structural borrowers over heap should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "a\nc\n2\n1\n",
            "{backend:?}"
        );
    }
}

#[test]
fn tuple_element_extraction_reclaims_on_all_backends() {
    // The nested-tuple poly-payload residual is CLOSED: a `%1` element-extracting consumer
    // (`take`/`drop`/`head`/`last`/`reverse`) over a TUPLE element type once dropped `main`
    // natively (the monomorphizer bailed on a `Ty::Tuple` in `discharge_owning`); it now
    // materializes the concrete clone (`take$(Integer,Integer)`, key `tuple2$Integer$Integer`)
    // and reclaims the payloads. The fixture (`take 2` over `List (Integer,Integer)`) must now
    // COMPILE + RUN identically on all three backends. (ASan/LSan cleanliness is gated by
    // sanitize.sh; the still-gated `uncons` peel residual is `uncons_peel_over_tuple_is_rejected`.)
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("tuple_element_extract_reclaim.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "{backend:?}: tuple-element extraction should now compile+run: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(out.stdout, b"3\n", "{backend:?}");
    }
}

#[test]
fn uncons_peel_over_tuple_consume_is_copied() {
    // `uncons` over a tuple element returns `Maybe ((K,V), List (K,V))`; CONSUMING the peeled head
    // `h` (a borrowed interior) would double-free. Auto-Drop COPIES a part of a borrowed parameter
    // that is moved into a consuming call or a new value, so native compiles it and agrees with
    // the interpreter (= 1). Without the copy (`AXION_NO_ALIAS_COPY`) the drop-balance verifier
    // still refuses it (AX0910) — it, not a type-shaped pre-rejection, is the net.
    let fx = fixture("uncons_peel_tuple_reject.axi");
    for backend in [
        vec!["--release".into(), fx.clone()],
        vec!["--backend".into(), "cranelift".into(), fx.clone()],
    ] {
        let out = axionc().args(&backend).output().unwrap();
        assert!(
            out.status.success(),
            "{backend:?}: the copied peel head must compile, got {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "1", "{backend:?}");
        let raw = axionc()
            .env("AXION_NO_ALIAS_COPY", "1")
            .args(&backend)
            .output()
            .unwrap();
        assert!(
            String::from_utf8_lossy(&raw.stderr).contains("AX0910"),
            "{backend:?}: without the copy, expected AX0910, got {}",
            String::from_utf8_lossy(&raw.stderr)
        );
    }
    let out = axionc().arg(&fx).output().unwrap();
    assert_eq!(String::from_utf8_lossy(&out.stdout), "1");
}

#[test]
fn uncons_safe_tuple_read_compiles() {
    // Retiring the `peel_result_over_tuple` AX0912 guard removes its OVER-rejection: `uncons` over a
    // tuple element whose consumer only READS the tail (`length rest`) and merely DISCARDS the
    // borrowed head is SOUND — the old guard blanket-rejected it on the result type, the verifier
    // correctly accepts it. Must compile + run identically on all three backends (= 1); ASan/LSan
    // cleanliness is gated by sanitize.sh (`uncons_safe_tuple_read.axi`).
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("uncons_safe_tuple_read.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "{backend:?}: safe uncons-of-tuple read must compile (guard retired): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(out.stdout, b"1", "{backend:?}");
    }
}

#[test]
fn user_polymorphic_alias_borrower_copies_out() {
    // A hand-written polymorphic function that destructures BORROWED lists (no `%1`) and returns
    // heap elements embedded in its result, in two type variables. It used to alias them (AX0912
    // natively); it is now cloned per type pair (`grabHeads$String$String`) and copies them out,
    // so it runs on every backend.
    agree_across_backends("user_alias_borrow.axi", "ac\n");
}

#[test]
fn peel_over_heap_reclaims_on_all_backends() {
    // `uncons` over a HEAP element (String) — the list-argv / dispatch shape. It MOVES its `%1`
    // list and peels the head into an `(a, List a)` tuple (sound Core, the drop-verifier passes).
    // This was formerly rejected by AX0912: both native backends miscompiled the moved-out tuple
    // element to a use-after-free (the whole-tuple deep-drop freed the head that had escaped the
    // tuple). The case-lowering now reclaims a moved-out heap tuple element soundly — a tail-
    // ordered whole-tuple deep-drop when the head is BORROWED, or an `axion_drop_tuple$…_skip_N`
    // skip-destructor when it is MOVED OUT or a heap sibling is DISCARDED — so it compiles and
    // runs leak-free on every backend (ASan + LSan clean; see scripts/sanitize.sh).
    let fx = fixture("peel_heap_reclaim.axi");
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "peel-over-heap should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "a\nnone\n3\n",
            "{backend:?}"
        );
    }
    // scalar `uncons` (List Int) must still compile natively — no regression.
    let sc = fixture("list_deconstruct.axi");
    let out = axionc().args(["--release", &sc]).output().unwrap();
    assert!(
        out.status.success(),
        "scalar uncons must still compile natively: {}",
        String::from_utf8_lossy(&out.stderr)
    );
}

#[test]
fn do_notation_monad_binds_short_circuit_on_all_backends() {
    // Explicit per-monad `do`-bind (§ error-handling ergonomics): `<-?` (Maybe) and `<-!`
    // (Either) short-circuit on `Nothing` / `Left`, `<-` stays IO. Purely a parser desugar to
    // `case`, so the Core is what a hand-written version writes and every backend must agree.
    // `calc 100 5 2` = Just 11; `calc 100 0 2` short-circuits (Nothing); `both 3 4` = Right 7;
    // `both 3 0` short-circuits (Left "not positive"), exercising a HEAP (String) Left payload.
    let fx = fixture("do_monad_bind.axi");
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "do-monad-bind should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "Just 11\nNothing\nRight 7\nLeft not positive\n",
            "{backend:?}"
        );
    }
}

#[test]
fn dead_owned_let_binding_is_reclaimed_on_all_backends() {
    // R-4 (docs/call-site-ownership.md): a dead owned let-binding `let x = producer in
    // body-without-x` (an ignored heap-producing value) used to leak → AX0911 rejected it;
    // the rename now transfers ownership + drop-type to the binding, so it is reclaimed.
    let fx = fixture("dead_binding_reclaim.axi");
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "dead owned let-binding should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "42\n", "{backend:?}");
    }
}

#[test]
fn sort_over_heap_elements_reclaims_on_all_backends() {
    // Regression: prelude `sort`/`sortBy` over a HEAP element type (String). The old quicksort
    // filtered the tail twice (a heap duplication) → AX0912 rejected `sort$String`. Now a
    // one-pass partition consumes its `%1` list and reclaims each element on every backend.
    let fx = fixture("sort_heap_reclaim.axi");
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "sort over heap elements should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "date\nfig\nkiwi\npear\na\nbb\nccc\ndddd\n",
            "{backend:?}"
        );
    }
}

#[test]
fn mixed_conditional_param_return_reclaims_on_all_backends() {
    // Regression for the conditional param-return UAF: a non-`%1` String param returned BARE
    // on one branch while another returns a FRESH value (condRet/fromMaybe/chomp shape) makes
    // the result a runtime alias-or-fresh; a caller reusing the arg freed it via the result
    // then used it → native use-after-free (interp + verifier missed it). core.rs now
    // copy-normalizes the bare-param return so it is uniformly owned and the param borrowed.
    let fx = fixture("mixed_param_return_reclaim.axi");
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "mixed conditional param-return should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "bob|bob\n<none>|\n",
            "{backend:?}"
        );
    }
    // The same class over an INTEGER param (R-3) — copy-normalized via axion_bignum_copy, but
    // only because `useI` reuses `n`; fold accumulators (never reused) stay copy-free.
    let fi = fixture("mixed_param_return_integer.axi");
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let mut args = backend.clone();
        args.push(&fi);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "integer conditional param-return should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "6\n", "{backend:?}");
    }
    // The same class over a CONTAINER param (R-5): `tagOr` returns its `Lst` param bare on one
    // branch + fresh on another, and `use2` reuses `xs` after the call. This was fail-closed
    // (no container copy primitive → verifier rejects the alias, AX0910); R-5 emits a per-type
    // deep-copier `axion_copy_Lst` and the reuse gate copies the bare return, so it compiles and
    // runs, ASan/LSan clean, on all three backends.
    let fc = fixture("container_copy_reclaim.axi");
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let mut args = backend.clone();
        args.push(&fc);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "container conditional param-return should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "12\n42\n",
            "{backend:?}"
        );
    }
}

#[test]
fn borrowed_list_element_consumer_runs_on_all_backends() {
    // The borrowed-container-element shape (`axpass show` fzf path): `work` borrows a `List String`
    // and passes each element to `consume`. In the normal build `consume` borrows the element, so
    // it runs leak-free on every backend (the verifier catches the double-free only under the
    // AXION_STRING_RECLAIM hook — see tests/verify.rs).
    let fx = fixture("borrowed_list_elem_consume.axi");
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "borrowed-list-element consumer should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "xyxyxy\n",
            "{backend:?}"
        );
    }
}

#[test]
fn either_map_over_multiparam_sum_reclaims_on_all_backends() {
    // Regression for a PRE-EXISTING multi-type-parameter reclamation double-free (core.rs
    // `cond_elem_key`): `case e of Right y -> Right (f y); Left x -> Left x` over `Either a b`
    // dropped the `Right` arm's SCALAR payload as a bogus `Int$Int` container (naive
    // `split_once('$')` on the mono key) = a bad free on the native backends, while interp (and
    // thus the drop verifier) passed. Now resolves the field's own type parameter first.
    let fx = fixture("either_map_reclaim.axi");
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "either-map reclamation should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "R7\nL9\nLerr\nR5\n",
            "{backend:?}"
        );
    }
}

#[test]
fn closure_linearity_adversarial_runs_on_all_backends() {
    // Regression guard for the closure-linearity arc (consuming HOFs + lifted-lambda
    // reclamation). Three adversarial shapes that a naive drop would corrupt:
    //   · closure_consume_lambda — `\x -> Box x` moves the element INTO the result, so
    //     the lambda must NOT drop it (else double-free vs. the Box). Sum 1..5 = 15.
    //   · closure_acc_return — `\x acc -> acc` returns the accumulator by alias; it must
    //     never be dropped inside the fold (the original witnessed-drop unsoundness).
    //     Result 0 (base); the discarded elements leak by the documented user-lambda gap.
    //   · closure_data_elem — heap `data` elements reclaimed through a closure via the
    //     GENERATED destructor (the non-Integer path). Sum 1..5 = 15.
    // The memory-safety (ASan/LSan) side lives in scripts/sanitize.sh; here we pin the
    // cross-backend RESULTS so a miscompile of the new ownership flow is caught.
    for (name, want) in [
        ("closure_consume_lambda.axi", "15\n"),
        ("closure_acc_return.axi", "0\n"),
        ("closure_data_elem.axi", "15\n"),
        // closure_mono_hof — a MONOMORPHIC HOF over a concrete `List Integer` (Rule-A
        // territory). Its elements go into a closure, so it must consume the list too;
        // otherwise the lifted lambda's element drop double-frees the caller's list. 15.
        ("closure_mono_hof.axi", "15\n"),
        // Adversarial-sweep survivors — heap-through-closure shapes that came back clean
        // and are pinned so a future reclamation change can't silently corrupt them:
        ("closure_foldl.axi", "15\n"),       // accumulator on the left
        ("closure_record_elem.axi", "15\n"), // records with a heap field
        ("closure_nested_list.axi", "15\n"), // List (List Integer)
        ("closure_alias_combiner.axi", "5\n"), // combiner returns one arg by alias
        ("closure_discard_combiner.axi", "0\n"), // combiner discards BOTH args
        ("closure_heaplist_combiner.axi", "15\n"), // combiner allocates a fresh list
    ] {
        for backend in [
            vec!["--backend", "interp"],
            vec!["--backend", "cranelift"],
            vec!["--release"],
        ] {
            let fx = fixture(name);
            let mut args = backend.clone();
            args.push(&fx);
            let out = axionc().args(&args).output().unwrap();
            assert!(
                out.status.success(),
                "{name} should run ({backend:?}): {}",
                String::from_utf8_lossy(&out.stderr)
            );
            assert_eq!(
                String::from_utf8_lossy(&out.stdout),
                want,
                "{name} {backend:?}"
            );
        }
    }
}

#[test]
fn accum_field_alias_is_corruption_free_on_all_backends() {
    // Regression (review finding #1): a heap accumulator projecting a field alias
    // (`items acc`) into the recursive value must NOT deep-drop `acc` — that would free
    // the escaped alias (UAF). The reclamation keeps a param only across FRESH-producing
    // ops; a `Field` may alias, so `acc` conservatively leaks (safe). Result 5.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("accum_field_alias.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "accum_field_alias should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "5\n", "{backend:?}");
    }
}

#[test]
fn integer_accumulator_runs_on_all_backends() {
    // Path-sensitive reclamation: a conditionally-escaping OWNED Integer accumulator
    // (returned in the base arm, used-then-dead in the recursive arm) is now dropped on
    // the path where it dies. Leak-free (sanitize.sh). countDown 8 (1) = 256 → 1.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("integer_accumulator.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "integer_accumulator should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "1\n", "{backend:?}");
    }
}

#[test]
fn integer_reclaim_runs_on_all_backends() {
    // Transient Integers (bignum) are reclaimed via `axion_bignum_free`: fromInt
    // producers, arithmetic intermediates, an Integer function result, a borrowed
    // Integer param, and a comparison — all freed (leak-free, see sanitize.sh). = 1.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("integer_reclaim.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "integer_reclaim should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "1\n", "{backend:?}");
    }
}

#[test]
fn record_update_reclaim_runs_on_all_backends() {
    // A by-copy record update's RESULT is reclaimed by a skip-destructor: the updated
    // heap slot (owned new value) is freed, the non-updated slot (aliases the base) is
    // skipped. Leak-free + no double-free (see scripts/sanitize.sh). interp == cranelift
    // == llvm, result 6.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("record_update_reclaim.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "record_update_reclaim should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "6\n", "{backend:?}");
    }
}

#[test]
fn borrow_returning_function_runs_on_all_backends() {
    // Regions/lifetimes: `grab w = inner w` RETURNS A BORROW of a parameter (an interior
    // heap pointer, not a fresh allocation). The lowering infers this and does not free the
    // borrowed result at the caller — the argument's owner (`main`) frees the whole `W`
    // once, reclaiming both `inner` and `other`. No leak, no double free (see sanitize.sh);
    // the drop-balance verifier confirms it clean. interp == cranelift == llvm, result 2.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("field_alias_return.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "field_alias_return should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "2\n", "{backend:?}");
    }
}

#[test]
fn grab_case_field_runs_on_all_backends() {
    // The CASE-extraction twin of `borrow_returning_function`: `getName r = case r of R a b -> a`
    // returns a heap field of its BORROWED argument BARE. `useBoth` calls it TWICE over the same
    // `r`, so before the grab-via-case fix each call-result was (wrongly) classified owned and
    // dropped → a verifier-blind double-free of the one field `a` on every native backend. The
    // pure-summary now sees the bare case-extracted-field return as an interior alias, so the call
    // is borrow-returning (no drop) and `main`'s deep-drop of the `R` frees `a` once. All three
    // backends agree "foofoo"; ASan + LSan clean (sanitize.sh).
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("grab_case_field.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "grab_case_field should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "foofoo\n",
            "{backend:?}"
        );
    }
}

#[test]
fn tuple_cond_return_reuse_runs_on_all_backends() {
    // R-5 tuple deep-copier (P3): `pickT c t = if c>0 then ("x","y") else t` returns its tuple
    // param WHOLE on one branch; `go` consumes both the returned alias AND `t`. Before the tuple
    // copier the reuse-gated copy couldn't fire (tuple had no CopyKind → silent fail-closed) → a
    // verifier-blind double-free. `gen_copiers` now emits `axion_copy_tuple$String$String`, so the
    // reused return is copied fresh; all three backends agree "pqpq", ASan + LSan clean.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("tuple_cond_return_reuse.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "tuple_cond_return_reuse should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "pqpq\n",
            "{backend:?}"
        );
    }
}

#[test]
fn nested_tuple_extract_escape_runs_on_all_backends() {
    // SOUNDNESS lock: a heap field of a NESTED-tuple scrutinee that escapes into the arm's heap
    // result (`useNT t = case t of (a,b) -> case a of (x,y) -> x`) previously lowered the outer
    // `drop t` as a full deep drop that freed the inner tuple `a`, then the nested `case a` read
    // freed `a` → a verifier-blind UAF (every native backend aborted). Tuple mono-keys now encode
    // arity (`tuple2$…`), so the nested key segments: the skip-destructor path spares the escaping
    // field and reclaims the siblings precisely. All three backends agree "p", ASan + LSan clean.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("nested_tuple_extract_escape.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "nested_tuple_extract_escape should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "p\n", "{backend:?}");
    }
}

#[test]
fn record_update_multi_field_runs_on_all_backends() {
    // Updating two non-adjacent heap fields yields a MULTI-ELEMENT skip set {0,2} — the
    // order-sensitive skip-destructor name must be sorted. Leak-free (sanitize.sh). = 2.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("record_update_multi.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "record_update_multi should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "2\n", "{backend:?}");
    }
}

#[test]
fn record_update_chain_runs_on_all_backends() {
    // A chain of by-copy updates: ownership of each heap field ends up split across the
    // chain, every list freed exactly once. Leak-free (sanitize.sh). = 5.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("record_update_chain.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "record_update_chain should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "5\n", "{backend:?}");
    }
}

#[test]
fn record_update_escape_runs_on_all_backends() {
    // An ESCAPING by-copy update result (embedded in a list) shares a heap field with its
    // base. Both would deep-drop it → double free (pre-fix, native). The fix hands the
    // shared field to the escaped result and skip-drops the base. Two cases: base dead
    // (=5) and base still read after the update (=3). Leak-free (sanitize.sh).
    for (fx_name, expect) in [
        ("record_update_escape.axi", "5\n"),
        ("record_update_escape_read.axi", "3\n"),
    ] {
        for backend in [
            vec!["--backend", "interp"],
            vec!["--backend", "cranelift"],
            vec!["--release"],
        ] {
            let fx = fixture(fx_name);
            let mut args = backend.clone();
            args.push(&fx);
            let out = axionc().args(&args).output().unwrap();
            assert!(
                out.status.success(),
                "{fx_name} should run ({backend:?}): {}",
                String::from_utf8_lossy(&out.stderr)
            );
            assert_eq!(
                String::from_utf8_lossy(&out.stdout),
                expect,
                "{fx_name} {backend:?}"
            );
        }
    }
}

#[test]
fn data_heap_field_runs_on_all_backends() {
    // A data type with a field whose type has heap elements (List String) deep-drops
    // those elements via the mono destructor (axion_drop_List$String) — leak-free.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("data_heap_field.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "data_heap_field should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "10\n", "{backend:?}");
    }
}

#[test]
fn user_operator_runs_on_all_backends() {
    // A user-defined symbolic operator (`(<+>) a b = …`) used infix (`a <+> b`)
    // lowers to a plain function call — like a backtick-infix — so all three backends
    // handle it identically. Exercises an infix chain (left-assoc), a second custom
    // operator (`|>`), and the operator as a first-class value (`applyOp (<+>) …`).
    // `main` = 70.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("user_operator.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "user_operator should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "70\n", "{backend:?}");
    }
}

#[test]
fn operator_with_dollar_runs_on_all_backends() {
    // An operator may contain `$` (the `<$>` functor-map family), while a bare `$` still
    // lexes as the application operator. `inc <$> (inc $ 40)` = inc (inc 40) = 42.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("operator_dollar.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "operator_dollar should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "42\n", "{backend:?}");
    }
}

#[test]
fn operator_fixity_runs_on_all_backends() {
    // `infixl 6 <+>` / `infixr 5 <>` declarations drive precedence + associativity in the
    // shared precedence climber: `1 <> 2 <+> 3` groups as `1 <> (2 <+> 3)` and
    // `10 <> 3 <> 2` as `10 <> (3 <> 2)` — result 5 (the default infixl-9 parse would give
    // 7). All three backends agree.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("operator_fixity.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "operator_fixity should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "5\n", "{backend:?}");
    }
}

#[test]
fn undefined_operator_is_rejected_ax0101() {
    // A symbolic operator with no definition is an unbound name — the scope check
    // reports AX0101 at compile time (not a runtime "name not found").
    let out = axionc()
        .args(["--check", &fixture("undefined_operator.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(text.contains("AX0101"), "expected AX0101, output: {text}");
    // …and so is an alphabetic backtick name (`` 7 `quot` 2 ``), while a builtin one (`` `mod` ``)
    // resolves
    let out = axionc()
        .args(["--check", &fixture("undefined_backtick.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(text.contains("name not found: 'quot'"), "{text}");
    assert_eq!(text.matches("AX0101").count(), 1, "{text}");
}

#[test]
fn user_view_function_auto_moves_and_runs_on_all_backends() {
    // A USER-defined view function (returns a suffix aliasing its list) is auto-detected
    // by the borrow analysis and its list is MOVED — so it doesn't double-free natively,
    // without any manual registration. Before the auto-move it aborted on
    // cranelift/llvm ("double free detected").
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("user_view.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "user view function should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "11\n", "{backend:?}");
    }
}

#[test]
fn integer_bignum_factorial_is_exact() {
    // §Listing 1.4: `Integer` is arbitrary-precision — `factorial 50` (65 digits)
    // overflows i64 but is exact with the bignum, on ALL three executors (interp,
    // cranelift, and llvm/--release each with their own runtime bignum). Bare
    // literals default into Integer by type.
    let expect = "30414093201713378043612608166064768844377641568960512000000000000\n";
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("integer_factorial.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "Integer factorial should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), expect, "{backend:?}");
    }
}

#[test]
fn integer_literal_exceeding_i64() {
    // §Listing 1.4: a literal larger than i64 (`12345678901234567890`) lexes as a
    // big literal and desugars to an arbitrary-precision Integer. Squared exactly on
    // all three executors.
    let expect = "152415787532388367501905199875019052100\n";
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("integer_big_literal.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "big literal should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), expect, "{backend:?}");
    }
}

#[test]
fn integer_is_first_class() {
    // Integration: `Integer` builtins as VALUES (`map fromInt`), a `List Integer`
    // through `map`/`foldr`, and the `Show Integer` instance (`show`, not the raw
    // `showInteger`). Sum of squares 1..10 = 385, on all three executors.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("integer_first_class.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "Integer first-class should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "385\n", "{backend:?}");
    }
}

#[test]
fn parmap_workers_compute_integer() {
    // Integration: session workers doing arbitrary-precision compute (`Integer`,
    // via the `fromInt` builtin) inside the native session state machine, collected
    // by parMap. 4 × factorial 20 = 9731608032706560000 (overflows i64, exact with
    // Integer). All three executors agree — regression guard for the SessGen builtin
    // support the stress test uncovered.
    let expect = "9731608032706560000\n";
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("session_parmap_integer.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "parMap+Integer should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), expect, "{backend:?}");
    }
}

#[test]
fn integer_bignum_divmod() {
    // §Listing 1.4: `div`/`mod` overloaded (Integral) over Int AND Integer, on all
    // three executors. Integer 10^30 /% 7 (arbitrary precision) + Int 100 /% 7 (the
    // Int `div` that did not exist before). Truncated.
    let expect = "142857142857142857142857142857\n1\n14\n2\n";
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("integer_divmod.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "Integer divmod should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), expect, "{backend:?}");
    }
}

#[test]
fn nested_polymorphic_container_deep_drops() {
    // poly-drop Phase 4: a `List (List Int)` (built by `map (range 1) …`) is dropped
    // at its concrete type so the inner lists are reclaimed (was a leak). This pins
    // the value (10) on interp + cranelift; scripts/sanitize.sh pins leak-freedom.
    for backend in [vec!["--backend", "interp"], vec!["--backend", "cranelift"]] {
        let fx = fixture("poly_nested_list.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "nested container should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "10\n", "{backend:?}");
    }
}

#[test]
fn typo_gets_a_machine_applicable_fix() {
    // Teaching diagnostics (§8): a mis-spelled name yields AX0101 with a "did you
    // mean" suggestion in text, and a machine-applicable `fixes` entry in JSON that
    // an editor can auto-apply.
    let check = axionc()
        .args(["--check", &fixture("typo_suggestion.axi")])
        .output()
        .unwrap();
    assert!(!check.status.success(), "typo should fail --check");
    let text = String::from_utf8_lossy(&check.stdout);
    assert!(text.contains("AX0101"), "expected AX0101, got: {text}");
    assert!(
        text.contains("did you mean `length`?"),
        "expected typo suggestion, got: {text}"
    );
    // JSON carries the fix (span + replacement) for editors to auto-apply.
    let json = axionc()
        .args(["--emit", "json", &fixture("typo_suggestion.axi")])
        .output()
        .unwrap();
    let j = String::from_utf8_lossy(&json.stdout);
    assert!(j.contains("\"fix\""), "expected a `fix` in JSON: {j}");
    assert!(
        j.contains("\"replacement\": \"length\""),
        "expected replacement=length in JSON: {j}"
    );
}

#[test]
fn level_ceiling_enforced_ax0500() {
    // §8 progressive disclosure: `{-# LEVEL Ln #-}` caps what a declaration may
    // WRITE. An L1 decl (`%1` / `Buffer`) under an L0 ceiling is AX0500…
    let bad = axionc()
        .args(["--check", &fixture("level_exceeded.axi")])
        .output()
        .unwrap();
    assert!(
        !bad.status.success(),
        "L1 decl under L0 ceiling should fail"
    );
    let text = String::from_utf8_lossy(&bad.stdout);
    assert!(text.contains("AX0500"), "expected AX0500, got: {text}");
    assert!(
        text.contains("L1"),
        "diagnostic should name the level, got: {text}"
    );

    // …but the same decl under an L1 ceiling is fine…
    let ok = axionc()
        .args(["--check", &fixture("level_ok.axi")])
        .output()
        .unwrap();
    assert!(ok.status.success(), "L1 decl under L1 ceiling should pass");

    // …and with no pragma there is no ceiling to enforce…
    let np = axionc()
        .args(["--check", &fixture("level_no_pragma.axi")])
        .output()
        .unwrap();
    assert!(np.status.success(), "no pragma => no ceiling");

    // …and CALLING a user function never raises the caller's level: the ceiling
    // governs what a decl writes, not what it calls (an L0 module may depend on a
    // higher-level library).
    let call = axionc()
        .args(["--check", &fixture("level_call_does_not_raise.axi")])
        .output()
        .unwrap();
    assert!(
        call.status.success(),
        "a plain call must not raise the level"
    );
}

#[test]
fn parser_recovers_at_declaration_boundaries() {
    // §8 resilience: a malformed declaration is reported (AX0100), but the parser
    // recovers at the next declaration boundary so a valid sibling is still analysed
    // — here `good`'s use of an unbound name surfaces AX0101. Before recovery the
    // syntax error would have aborted the whole parse and hidden it.
    let out = axionc()
        .args(["--check", &fixture("recover_partial.axi")])
        .output()
        .unwrap();
    assert!(
        !out.status.success(),
        "a file with errors should fail --check"
    );
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(
        text.contains("AX0100"),
        "expected the syntax error, got: {text}"
    );
    assert!(
        text.contains("AX0101"),
        "the valid sibling must still be analysed past the broken decl, got: {text}"
    );
}

#[test]
fn explain_covers_every_emitted_code() {
    // Every AXnnnn the compiler can emit has an `--explain` entry (§8); an unknown
    // code is rejected. (Regression guard for the newly-added 0202/0203/0411/0500/09xx.)
    for code in [
        "AX0001", "AX0002", "AX0101", "AX0202", "AX0203", "AX0204", "AX0411", "AX0500", "AX0900",
        "AX0901", "AX0916", "AX0917", "AX0918", "AX0920",
    ] {
        let out = axionc().args(["--explain", code]).output().unwrap();
        assert!(out.status.success(), "--explain {code} should succeed");
        assert!(
            !String::from_utf8_lossy(&out.stdout).trim().is_empty(),
            "--explain {code} should print text"
        );
    }
    let unknown = axionc().args(["--explain", "AX9999"]).output().unwrap();
    assert!(
        !unknown.status.success(),
        "--explain of unknown code should fail"
    );
}

#[test]
fn use_after_consume_is_rejected_ax0001() {
    let out = axionc()
        .args(["--check", &fixture("use_after_consume.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success(), "use-after-consume should fail");
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(text.contains("AX0001"), "expected AX0001, output: {text}");
}

#[test]
fn session_well_typed_protocols_are_accepted() {
    // §6: a `Send Int End` protocol (send+close) and a `Recv Int End`
    // (recv+close) follow the session type → accepted by `check_sessions`.
    for fx in ["session_ok.axi", "session_recv_ok.axi"] {
        let out = axionc().args(["--check", &fixture(fx)]).output().unwrap();
        assert!(
            out.status.success(),
            "{fx} should pass: {}",
            String::from_utf8_lossy(&out.stdout)
        );
    }
}

#[test]
fn session_wrong_operation_is_rejected_ax0300() {
    // does `recv` on an endpoint whose protocol is `Send …` → violates fidelity.
    let out = axionc()
        .args(["--check", &fixture("session_bad_op.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success(), "wrong session op should fail");
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(text.contains("AX0300"), "expected AX0300, output: {text}");
}

#[test]
fn session_incomplete_protocol_is_rejected_ax0301() {
    // sends but never `close`s → the endpoint does not complete the protocol.
    let out = axionc()
        .args(["--check", &fixture("session_incomplete.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success(), "incomplete protocol should fail");
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(text.contains("AX0301"), "expected AX0301, output: {text}");
}

#[test]
fn session_program_runs_concurrently() {
    // §11: a session program actually RUNS — the `bound` opens the nursery, the
    // cooperative scheduler forks the worker and does the ping-pong (21 → 42)
    // without deadlock, returning 42.
    let out = axionc()
        .arg(fixture("session_run_pingpong.axi"))
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "should run: {}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "42\n");
}

#[test]
fn parmap_matches_hand_unrolled_forkjoin() {
    // §9: `parMap worker (replicate 4 25)` is the structured-concurrency combinator
    // form of the hand-unrolled four-worker fork-join in `session_run_parfib.axi`.
    // Both compute 4 × fib 25 = 300100 on the cooperative interpreter.
    let parmap = axionc()
        .arg(fixture("session_run_parmap.axi"))
        .output()
        .unwrap();
    assert!(
        parmap.status.success(),
        "parMap should run: {}",
        String::from_utf8_lossy(&parmap.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&parmap.stdout), "300100\n");
    // it agrees with the repetitive version it replaces.
    let unrolled = axionc()
        .arg(fixture("session_run_parfib.axi"))
        .output()
        .unwrap();
    assert_eq!(
        String::from_utf8_lossy(&parmap.stdout),
        String::from_utf8_lossy(&unrolled.stdout),
        "parMap diverges from the hand-unrolled fork-join"
    );
}

#[test]
fn parmap_runs_natively_in_parallel() {
    // §9, native M:N: `parMap` lowers each worker to a defunctionalized state machine
    // (`worker$step`) driven by `axion_par_map`, which forks the workers onto the
    // thread pool. Under `--backend cranelift` it agrees with the interpreter (300100)
    // and the hand-unrolled `bound` fork-join — now the workers run on real threads.
    let native = axionc()
        .args(["--backend", "cranelift", &fixture("session_run_parmap.axi")])
        .output()
        .unwrap();
    assert!(
        native.status.success(),
        "parMap should run natively: {}",
        String::from_utf8_lossy(&native.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&native.stdout), "300100\n");
    let interp = axionc()
        .arg(fixture("session_run_parmap.axi"))
        .output()
        .unwrap();
    assert_eq!(
        String::from_utf8_lossy(&native.stdout),
        String::from_utf8_lossy(&interp.stdout),
        "parMap: native and interpreter diverge"
    );
}

#[test]
fn parmap_over_range_and_reduce_run() {
    // §9: parMap over a COMPUTED list of DISTINCT inputs (`range 15 22`), and an
    // inline `foldr` reduce over the replies (so `parMapReduce` needs no prelude
    // entry). Both run native (cranelift) in agreement with the interpreter.
    for (fx, expected) in [
        ("session_run_parmap_range.axi", "45381\n"), // sum of fib 15..22
        ("session_run_parmap_reduce.axi", "17711\n"), // max of fib 15..22 = fib 22
    ] {
        let native = axionc()
            .args(["--backend", "cranelift", &fixture(fx)])
            .output()
            .unwrap();
        assert!(
            native.status.success(),
            "{fx} should run: {}",
            String::from_utf8_lossy(&native.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&native.stdout), expected, "{fx}");
        let interp = axionc().arg(fixture(fx)).output().unwrap();
        assert_eq!(
            String::from_utf8_lossy(&interp.stdout),
            expected,
            "{fx}: interpreter diverges"
        );
    }
}

#[test]
fn parmap_heap_reply_computes_correctly() {
    // §9 LIMITATION (documented): a worker returning a heap payload (`List Int`)
    // computes the correct VALUE on every executor (45), but the inner reply lists
    // leak — parMap keys its result as the flat `axion_drop_List`. This test pins
    // the correctness; the leak is documented in the fixture header + docs §11b.
    for backend in [vec!["--backend", "cranelift"], vec!["--backend", "interp"]] {
        let mut args = backend.clone();
        let fx = fixture("session_run_parmap_heap.axi");
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "heap-reply parMap should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "45\n", "{backend:?}");
    }
}

#[test]
fn stateful_server_loop_runs() {
    // §6: a recursive `offer` server that threads accumulator state across the loop
    // (`server (acc + n) d3`) type-checks AND runs. `spawn (server 0)` seeds the
    // accumulator, each `Add` folds a value into it, `Total` returns the running sum
    // (10 + 20 = 30). Native (cranelift) agrees with the interpreter.
    let native = axionc()
        .args([
            "--backend",
            "cranelift",
            &fixture("session_stateful_server.axi"),
        ])
        .output()
        .unwrap();
    assert!(
        native.status.success(),
        "stateful server loop should run: {}",
        String::from_utf8_lossy(&native.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&native.stdout), "30\n");
    let interp = axionc()
        .arg(fixture("session_stateful_server.axi"))
        .output()
        .unwrap();
    assert_eq!(
        String::from_utf8_lossy(&interp.stdout),
        "30\n",
        "interpreter diverges from native on the stateful server loop"
    );
}

#[test]
fn session_pingpong_runs_natively() {
    // §11, Layer 2 (native sessions): the ping-pong compiles to a cooperative
    // state machine (`main$step`/`worker$step` over the `axion_sess_*` runtime) and
    // runs under `--backend cranelift`, agreeing with the interpreter (both → 42).
    // `spawn`/`send`/`recv`/`close` lowered to native; the only suspension point is
    // a `recv` on an empty channel (defunctionalized continuation).
    let native = axionc()
        .args([
            "--backend",
            "cranelift",
            &fixture("session_run_pingpong.axi"),
        ])
        .output()
        .unwrap();
    assert!(
        native.status.success(),
        "native session should run: {}",
        String::from_utf8_lossy(&native.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&native.stdout), "42\n");
    let interp = axionc()
        .arg(fixture("session_run_pingpong.axi"))
        .output()
        .unwrap();
    assert_eq!(
        String::from_utf8_lossy(&interp.stdout),
        String::from_utf8_lossy(&native.stdout),
        "native and interpreter diverge on the session ping-pong"
    );
}

#[test]
fn session_choice_and_cancel_run_natively() {
    // §6/§7, Layer 2a (native choice + cancellation): `select`/`case offer` and
    // `cancel` lower to native. `offer` is a label suspension that dispatches to
    // the matching branch (whose body may hold further `recv` suspensions); `cancel`
    // sends the `Closed` label (T5). Both agree with the interpreter under
    // `--backend cranelift`: session_run_offer → 7, session_run_cancel → 5.
    for (fx, expected) in [
        ("session_run_offer.axi", "7\n"),
        ("session_run_cancel.axi", "5\n"),
    ] {
        let native = axionc()
            .args(["--backend", "cranelift", &fixture(fx)])
            .output()
            .unwrap();
        assert!(
            native.status.success(),
            "{fx} native should run: {}",
            String::from_utf8_lossy(&native.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&native.stdout), expected, "{fx}");
        let interp = axionc().arg(fixture(fx)).output().unwrap();
        assert_eq!(
            String::from_utf8_lossy(&interp.stdout),
            String::from_utf8_lossy(&native.stdout),
            "{fx}: native and interpreter diverge"
        );
    }
}

#[test]
fn session_richer_shapes_run_natively() {
    // Broader coverage of the native session generator, agreeing with the interp:
    // - two concurrent children + TWO `recv` suspensions in `main` (the multi-
    //   suspension resume dispatch must save/restore `x` across the second recv) → 42;
    // - a 3-label external choice where the result observes the selected branch
    //   (`Fast`, the middle of three), proving a real 3-way tag dispatch → 2;
    // - a compute-heavy worker calling a native function (`fib n`) in value
    //   position — real work between channel ops → 6765;
    // - four compute-heavy workers whose `fib` calls run in PARALLEL on the --dev
    //   M:N scheduler (deterministic result, session types ⇒ no races) → 300100.
    for (fx, expected) in [
        ("session_run_twospawn.axi", "42\n"),
        ("session_run_choice3.axi", "2\n"),
        ("session_run_fib.axi", "6765\n"),
        ("session_run_parfib.axi", "300100\n"),
        ("session_run_fanin64.axi", "3520\n"),
        ("session_run_shadow.axi", "34\n"),
        ("session_run_twoep_loop.axi", "1003000\n"),
        ("session_run_name_reuse.axi", "1003075\n"),
    ] {
        let native = axionc()
            .args(["--backend", "cranelift", &fixture(fx)])
            .output()
            .unwrap();
        assert!(
            native.status.success(),
            "{fx} native should run: {}",
            String::from_utf8_lossy(&native.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&native.stdout), expected, "{fx}");
        let interp = axionc().arg(fixture(fx)).output().unwrap();
        assert_eq!(
            String::from_utf8_lossy(&interp.stdout),
            String::from_utf8_lossy(&native.stdout),
            "{fx}: native and interpreter diverge"
        );
    }
}

#[test]
fn recursive_session_server_loop_runs() {
    // §6 recursion (server loops): a worker with a RECURSIVE session type
    // `Rec (Offer (More (Recv Int (Send Int Loop))) (Closed End))` loops via a tail
    // call `worker d'` — the checker accepts it (the recursion continues the
    // protocol instead of reaching `close`, relaxing AX0301), and it runs in ALL
    // three executors: the interpreter re-enters the body as a tail call, and the
    // native backends lower the tail to a re-queue (status 2) that re-dispatches the
    // state machine at the loop head. Three rounds 10/20/30 → 11+21+31 = 63.
    let fx = fixture("session_run_server.axi");
    let check = axionc().args(["--check", &fx]).output().unwrap();
    assert!(
        check.status.success(),
        "recursive session should typecheck: {}",
        String::from_utf8_lossy(&check.stdout)
    );
    let interp = axionc().arg(&fx).output().unwrap();
    assert!(
        interp.status.success(),
        "server loop should run: {}",
        String::from_utf8_lossy(&interp.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&interp.stdout), "63\n");
    let native = axionc()
        .args(["--backend", "cranelift", &fx])
        .output()
        .unwrap();
    assert!(
        native.status.success(),
        "server loop should run natively: {}",
        String::from_utf8_lossy(&native.stderr)
    );
    assert_eq!(
        String::from_utf8_lossy(&native.stdout),
        "63\n",
        "native and interpreter diverge on the server loop"
    );
}

#[test]
fn recursive_session_wrong_state_is_rejected_ax0300() {
    // A recursive tail call must continue the protocol at the function's parameter
    // session state; recursing with an endpoint at the wrong state → AX0300.
    let out = axionc()
        .args(["--check", &fixture("session_rec_mismatch.axi")])
        .output()
        .unwrap();
    assert!(
        !out.status.success(),
        "recursion at the wrong state should fail"
    );
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(text.contains("AX0300"), "expected AX0300, output: {text}");
    // a task holding two endpoints: each tail-call argument is checked at its own position
    let out = axionc()
        .args(["--check", &fixture("session_twoep_mismatch.axi")])
        .output()
        .unwrap();
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(
        !out.status.success() && text.contains("AX0300") && text.contains("'d3'"),
        "the second endpoint at the wrong state should fail, output: {text}"
    );
}

#[test]
fn session_out_of_subset_fails_natively_not_silently() {
    // Graceful-failure contract: sessions bypass the native-candidacy filter, so a
    // session shape outside the native subset must be REJECTED by native codegen,
    // never silently miscompiled. Here the block value is a `case` expression: the
    // interpreter is correct (r=42 → 100), and `--backend cranelift` fails loudly.
    let fx = fixture("session_native_unsupported.axi");
    let interp = axionc().arg(&fx).output().unwrap();
    assert_eq!(
        String::from_utf8_lossy(&interp.stdout),
        "100\n",
        "interpreter should still run the out-of-subset session"
    );
    let native = axionc()
        .args(["--backend", "cranelift", &fx])
        .output()
        .unwrap();
    assert!(
        !native.status.success(),
        "out-of-subset session must fail natively, not miscompile"
    );
    assert!(
        String::from_utf8_lossy(&native.stderr).contains("outside the native subset"),
        "expected a clear 'outside the native subset' message, got: {}",
        String::from_utf8_lossy(&native.stderr)
    );
}

#[test]
fn session_offer_and_cancel_run() {
    // §6/§7: external choice (`offer`) and cancellation (`cancel` → `Closed`)
    // execute. One: `select Live` → the worker dispatches to the Live branch (→7).
    // Other: `cancel` → the worker receives `Closed` and takes the cancel branch (→5).
    for (fx, expected) in [
        ("session_run_offer.axi", "7\n"),
        ("session_run_cancel.axi", "5\n"),
    ] {
        let out = axionc().arg(fixture(fx)).output().unwrap();
        assert!(
            out.status.success(),
            "{fx} should run: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), expected, "{fx}");
    }
}

#[test]
fn session_choice_and_closed_exhaustiveness() {
    // §6/§9: internal choice (⊕) and the exhaustiveness of the `Closed` branch (T5).
    let ok = |fx: &str| {
        let out = axionc().args(["--check", &fixture(fx)]).output().unwrap();
        assert!(
            out.status.success(),
            "{fx} should pass: {}",
            String::from_utf8_lossy(&out.stdout)
        );
    };
    let reject = |fx: &str, code: &str| {
        let out = axionc().args(["--check", &fixture(fx)]).output().unwrap();
        assert!(!out.status.success(), "{fx} should fail");
        let text = String::from_utf8_lossy(&out.stdout);
        assert!(text.contains(code), "{fx}: expected {code}, output: {text}");
    };
    ok("session_select_ok.axi"); // select of a valid label (⊕)
    ok("session_offer_ok.axi"); // Offer with a Closed branch (T5)
    reject("session_select_bad.axi", "AX0300"); // nonexistent label
    reject("session_offer_no_closed.axi", "AX0303"); // Offer without Closed in the type (T5)
    reject("session_offer_incomplete.axi", "AX0304"); // case omits an Offer branch
    reject("session_spawn_capture.axi", "AX0305"); // spawn captures an endpoint (tree)
}

#[test]
fn bound_confined_nursery_is_accepted() {
    // §9: a `bound` that creates endpoints and consumes them in there (nothing
    // escapes) is accepted — tree topology, deadlock-free by construction.
    let out = axionc()
        .args(["--check", &fixture("bound_ok.axi")])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "confined nursery should pass: {}",
        String::from_utf8_lossy(&out.stdout)
    );
}

#[test]
fn bound_endpoint_escape_is_rejected_ax0302() {
    // returning an endpoint from the `bound` would break the acyclic topology → AX0302.
    let out = axionc()
        .args(["--check", &fixture("bound_escape.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success(), "endpoint escape should fail");
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(text.contains("AX0302"), "expected AX0302, output: {text}");
}

#[test]
fn linear_use_once_is_accepted() {
    let out = axionc()
        .args(["--check", &fixture("use_once_ok.axi")])
        .output()
        .unwrap();
    assert!(out.status.success(), "single use should pass");
}

#[test]
fn dropped_linear_is_rejected_ax0002() {
    let out = axionc()
        .args(["--check", &fixture("drop_linear.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(text.contains("AX0002"), "expected AX0002, output: {text}");
}

#[test]
fn listing_2_1_typechecks() {
    // 04 (Listing 2.1): record with a linear field + record update,
    // param Process %1 consumed once. No main -> --check only.
    let out = axionc()
        .args(["--check", &example("04_process_inplace.axi")])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "04 should compile; output: {}",
        String::from_utf8_lossy(&out.stdout)
    );
}

#[test]
fn records_construct_update_and_select() {
    let out = axionc().arg(fixture("record_run.axi")).output().unwrap();
    assert!(out.status.success());
    assert_eq!(String::from_utf8_lossy(&out.stdout), "99\n");
}

#[test]
fn heap_alias_into_two_records_is_rejected_ax0001() {
    // aliasing a heap value into two owned positions (`let x = …; a = W x; b = W x`)
    // is a contraction — deep-dropping both would double-free. Rejected at compile
    // time (AX0001), so native never runs it.
    let out = axionc()
        .args(["--check", &fixture("heap_alias_rejected.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(text.contains("AX0001"), "expected AX0001, output: {text}");
}

#[test]
fn linear_record_used_twice_is_rejected_ax0001() {
    let out = axionc()
        .args(["--check", &fixture("record_use_twice.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(text.contains("AX0001"), "expected AX0001, output: {text}");
}

#[test]
fn indirect_heap_duplication_is_rejected_ax0001() {
    // The parameter contraction check saw only parameters, so a heap value could be
    // laundered past it and double-freed natively: through a `let` ALIAS
    // (`let z = xs in T z z`) or a `case`-EXTRACTED field binder
    // (`Vc y ys -> T (Vc y ys) (Vc y ys)`). Both are now rejected at compile time.
    let out = axionc()
        .args(["--check", &fixture("heap_duplication_indirect.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(text.contains("AX0001"), "expected AX0001, output: {text}");
}

#[test]
fn heap_value_duplicated_by_ownership_is_rejected_ax0001() {
    // `mk xs = Two xs xs` moves a borrowed HEAP list into two owned fields
    // (contraction) — previously accepted, then double-freed natively. The
    // linearity checker now rejects duplicating a heap value by ownership.
    let out = axionc()
        .args(["--check", &fixture("heap_duplication.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(text.contains("AX0001"), "expected AX0001, output: {text}");
}

#[test]
fn droppable_linear_unused_is_accepted_by_autodrop() {
    // Buf is droppable: dropping it without consuming is OK (Auto-Drop injects free).
    let out = axionc()
        .args(["--check", &fixture("drop_ok.axi")])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "unconsumed droppable should be accepted; output: {}",
        String::from_utf8_lossy(&out.stdout)
    );
}

#[test]
fn autodrop_emits_injected_free() {
    let out = axionc()
        .args(["--emit", "drops", &fixture("drop_ok.axi")])
        .output()
        .unwrap();
    assert!(out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(
        text.contains("free(b)") && text.contains("Buf"),
        "expected an injected free for 'b : Buf', output: {text}"
    );
}

#[test]
fn borrowing_a_linear_twice_is_accepted() {
    // Reading (borrowing) a %1 twice is allowed — it is not a contraction.
    let out = axionc()
        .args(["--check", &fixture("borrow_twice_ok.axi")])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "two borrows should be accepted; output: {}",
        String::from_utf8_lossy(&out.stdout)
    );
}

#[test]
fn autodrop_death_point_is_the_last_read() {
    // free injected at the fine death point (after the last read), not at entry.
    let out = axionc()
        .args(["--emit", "drops", &fixture("borrow_twice_ok.axi")])
        .output()
        .unwrap();
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(
        text.contains("free(x)") && text.contains("dies after the last read"),
        "expected drop at the last read, output: {text}"
    );
}

#[test]
fn structural_drop_makes_record_must_use_ax0002() {
    // Sess contains an Ep %1 field → must-use by structural propagation → AX0002.
    let out = axionc()
        .args(["--check", &fixture("struct_mustuse.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(text.contains("AX0002"), "expected AX0002, output: {text}");
}

#[test]
fn let_bound_droppable_is_autodropped() {
    let out = axionc()
        .args(["--emit", "drops", &fixture("let_drop.axi")])
        .output()
        .unwrap();
    assert!(out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(
        text.contains("free(b2)"),
        "expected free(b2), output: {text}"
    );
}

#[test]
fn let_bound_must_use_is_rejected_ax0002() {
    let out = axionc()
        .args(["--check", &fixture("let_leak.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(
        text.contains("AX0002") && text.contains("s2"),
        "expected AX0002 on s2, output: {text}"
    );
}

#[test]
fn inplace_update_on_linear_base_reported() {
    // Listing 2.1: 'p { status = ... }' is the last live mention of 'p' (%1) →
    // in-place mutation (Linear Elision).
    let out = axionc()
        .args(["--emit", "inplace", &example("04_process_inplace.axi")])
        .output()
        .unwrap();
    assert!(out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(
        text.contains("'p' mutated in-place"),
        "expected in-place update of p, output: {text}"
    );
}

#[test]
fn arena_escape_is_rejected_ax0003() {
    // A value allocated in a sub-arena, returned from withSubArena → AX0003.
    let out = axionc()
        .args(["--check", &fixture("arena_escape.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(text.contains("AX0003"), "expected AX0003, output: {text}");
}

#[test]
fn arena_promote_is_accepted() {
    // 'promote parent node' moves the value to the parent arena → it does not escape.
    let out = axionc()
        .args(["--check", &fixture("arena_promote_ok.axi")])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "promote should be accepted; output: {}",
        String::from_utf8_lossy(&out.stdout)
    );
}

#[test]
fn arena_closure_capture_escape_is_rejected_ax0003() {
    // A closure that captures a sub-arena value and escapes → AX0003.
    let out = axionc()
        .args(["--check", &fixture("arena_capture.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(text.contains("AX0003"), "expected AX0003, output: {text}");
}

#[test]
fn arena_use_after_release_is_rejected_ax0005() {
    // A value allocated after a mark and used after arena_release → AX0005.
    let out = axionc()
        .args(["--check", &fixture("arena_mark_release.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(text.contains("AX0005"), "expected AX0005, output: {text}");
}

#[test]
fn arena_mark_used_before_release_is_accepted() {
    let out = axionc()
        .args(["--check", &fixture("arena_mark_ok.axi")])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "use before release should be accepted; output: {}",
        String::from_utf8_lossy(&out.stdout)
    );
}

#[test]
fn arena_reset_nll_point_reported() {
    // NLL reset: the sub-arena's reset is injected after the last live mention
    // ('node', at the promotion), not at the lexical end.
    let out = axionc()
        .args(["--emit", "arenas", &fixture("arena_promote_ok.axi")])
        .output()
        .unwrap();
    assert!(out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(
        text.contains("reset 'sub'") && text.contains("node"),
        "expected NLL reset of 'sub' after 'node', output: {text}"
    );
}

#[test]
fn use_after_move_is_rejected_ax0004() {
    // Reading a %1 after ownership has been moved (consumed) → AX0004.
    let out = axionc()
        .args(["--check", &fixture("use_after_move.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(text.contains("AX0004"), "expected AX0004, output: {text}");
}

#[test]
fn let_value_used_after_move_is_rejected_ax0004() {
    // A `let` (or `do`-block `let`) value handed to a `%1` heap parameter is moved: reading it
    // afterwards is AX0004 at `--check`, like a parameter (it used to surface only natively, as
    // AX0910). One report for the `do` block, one for `inLet`; `readFirst` reads before moving.
    let out = axionc()
        .args(["--check", &fixture("let_use_after_move.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    assert_eq!(text.matches("AX0004").count(), 2, "output: {text}");
    assert!(!text.contains("readFirst"), "output: {text}");
}

#[test]
fn type_mismatch_is_rejected_ax0200() {
    let out = axionc()
        .args(["--check", &fixture("type_mismatch.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(text.contains("AX0200"), "expected AX0200, output: {text}");
}

#[test]
fn inference_accepts_where_and_runs() {
    let out = axionc().arg(fixture("type_ok_poly.axi")).output().unwrap();
    assert!(
        out.status.success(),
        "output: {}",
        String::from_utf8_lossy(&out.stdout)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "55\n");
}

#[test]
fn writing_through_a_fractional_half_is_rejected_ax0006() {
    // Writing through a %0.5 half (passing it to a %1 parameter) → AX0006.
    let out = axionc()
        .args(["--check", &fixture("frac_write.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(text.contains("AX0006"), "expected AX0006, output: {text}");
}

#[test]
fn split_join_reads_and_recombines_and_runs() {
    // split → two %0.5 halves read/recombined by join; runs → 7.
    let out = axionc().arg(fixture("frac_join.axi")).output().unwrap();
    assert!(
        out.status.success(),
        "output: {}",
        String::from_utf8_lossy(&out.stdout)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "7\n");
}

#[test]
fn lambdas_run_higher_order_and_currying() {
    // higher-order functions + currying via chained lambdas → 42.
    let out = axionc().arg(fixture("lambda_hof.axi")).output().unwrap();
    assert!(
        out.status.success(),
        "output: {}",
        String::from_utf8_lossy(&out.stdout)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "42\n");
}

#[test]
fn cranelift_backend_jits_and_runs_fib() {
    // Native --dev backend: JIT-compiles the Int core and runs main :: Int → 6765.
    let out = axionc()
        .args(["--backend", "cranelift", &fixture("native_fib.axi")])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "output: {}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "6765\n");
}

#[test]
fn cranelift_backend_compiles_multiclause_and_where() {
    // fibFast: multi-clause with a literal pattern + where ('go' lifted) → 832040.
    let out = axionc()
        .args(["--backend", "cranelift", &fixture("native_fibfast.axi")])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "output: {}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "832040\n");
}

#[test]
fn cranelift_backend_runs_hello_with_string_io() {
    // 01_hello.axi native: string literal + putStrLn (axion_puts runtime).
    let out = axionc()
        .args(["--backend", "cranelift", &example("01_hello.axi")])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "Hello, Axion!\n");
}

#[test]
fn cranelift_backend_runs_fib_example_with_show() {
    // 02_fib.axi native: putStrLn (show (fibFast 30)) → 832040, same as interp.
    let out = axionc()
        .args(["--backend", "cranelift", &example("02_fib.axi")])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "832040\n");
}

#[test]
fn cranelift_backend_runs_records_on_the_heap() {
    // record_run.axi native: Point{x,y} on the heap (axion_alloc), update and selector.
    let out = axionc()
        .args(["--backend", "cranelift", &fixture("record_run.axi")])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "99\n");
}

#[test]
fn cranelift_backend_compiles_case_and_tuples() {
    // 'case' (chain of if) + tuples on the heap; native and interp agree (200).
    let native = axionc()
        .args(["--backend", "cranelift", &fixture("native_case.axi")])
        .output()
        .unwrap();
    assert!(
        native.status.success(),
        "{}",
        String::from_utf8_lossy(&native.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&native.stdout), "200\n");

    // the same program in the interpreter (main :: Int prints the result)
    let interp = axionc().arg(fixture("native_case.axi")).output().unwrap();
    assert_eq!(
        String::from_utf8_lossy(&interp.stdout),
        String::from_utf8_lossy(&native.stdout),
        "native and interpreter diverge"
    );
}

#[test]
fn cranelift_backend_compiles_closures() {
    // closures: lambda-lifting + capture (addN) + indirect call (apply).
    // main = apply (addN 10) 32 = 42; native and interp agree.
    let native = axionc()
        .args(["--backend", "cranelift", &fixture("native_closure.axi")])
        .output()
        .unwrap();
    assert!(
        native.status.success(),
        "{}",
        String::from_utf8_lossy(&native.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&native.stdout), "42\n");

    let interp = axionc()
        .arg(fixture("native_closure.axi"))
        .output()
        .unwrap();
    assert_eq!(
        String::from_utf8_lossy(&interp.stdout),
        String::from_utf8_lossy(&native.stdout),
        "native and interpreter diverge"
    );
}

#[test]
fn auto_drop_frees_local_heap_at_runtime() {
    // Real reclamation (Auto-Drop §2): each call to 'step' allocates a local
    // tuple and frees it → 300 allocs == 300 frees, constant memory, no GC.
    let out = axionc()
        .args(["--backend", "cranelift", &fixture("heap_loop.axi")])
        .env("AXION_HEAP_STATS", "1")
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "90300\n");
    let stats = String::from_utf8_lossy(&out.stderr);
    assert!(
        stats.contains("300 allocs, 300 frees"),
        "expected total reclamation, stats: {stats}"
    );

    // the same result in the interpreter (cross-check)
    let interp = axionc().arg(fixture("heap_loop.axi")).output().unwrap();
    assert_eq!(String::from_utf8_lossy(&interp.stdout), "90300\n");
}

#[test]
fn cross_function_reclamation_frees_moved_linear_object() {
    // 'make' allocates a Box and returns it; 'take' receives it by %1 and frees
    // it. The object crosses the boundary and is freed exactly once.
    let out = axionc()
        .args(["--backend", "cranelift", &fixture("linear_move.axi")])
        .env("AXION_HEAP_STATS", "1")
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "42\n");
    let stats = String::from_utf8_lossy(&out.stderr);
    assert!(
        stats.contains("1 allocs, 1 frees"),
        "expected cross-function reclamation (1==1), stats: {stats}"
    );
    // the %1 param is freed in the callee (a drop node in Core)
    let core = axionc()
        .args(["--emit", "core", &fixture("linear_move.axi")])
        .output()
        .unwrap();
    assert!(
        String::from_utf8_lossy(&core.stdout).contains("drop b"),
        "expected 'drop b' in the body of 'take'"
    );
}

#[test]
fn borrowed_arg_reclaimed_after_call() {
    // 'dist' only reads the record's fields (a pure borrow), so 'main' — which
    // allocates it — frees it AFTER the call, instead of giving it up for lost: 1==1.
    let out = axionc()
        .args(["--backend", "cranelift", &fixture("borrow_reclaim.axi")])
        .env("AXION_HEAP_STATS", "1")
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "7\n");
    let stats = String::from_utf8_lossy(&out.stderr);
    assert!(
        stats.contains("1 allocs, 1 frees"),
        "expected reclamation of the borrowed argument (1==1), stats: {stats}"
    );
    // the record's drop must come AFTER the call that borrows it (without owning clones)
    let core = axionc()
        .env("AXION_NO_OWNING_CLONES", "1")
        .args(["--emit", "core", &fixture("borrow_reclaim.axi")])
        .output()
        .unwrap();
    let core = String::from_utf8_lossy(&core.stdout);
    // look only inside the body of `main` (the injected prelude brings other
    // functions with `_tN` temporaries ahead in the dump).
    let main = &core[core.find("main  =").expect("main function in Core")..];
    let call = main.find("call dist").expect("call to dist");
    let drop = main.find("drop _t0").expect("drop of the record");
    assert!(
        drop > call,
        "the drop must come after the borrowed call:\n{main}"
    );
    // with them, the record dies at the call, so it goes to a copy of `dist` that owns it and
    // frees it there
    let core = axionc()
        .args(["--emit", "core", &fixture("borrow_reclaim.axi")])
        .output()
        .unwrap();
    let core = String::from_utf8_lossy(&core.stdout);
    let main = &core[core.find("main  =").expect("main function in Core")..];
    let main = &main[..main.find("\n\n").unwrap_or(main.len())];
    assert!(main.contains("call dist$own0 _t0"), "{main}");
    assert!(!main.contains("drop _t0"), "{main}");
    let clone = &core[core.find("dist$own0 ").expect("the owning clone")..];
    assert!(clone.contains("drop "), "{clone}");
}

#[test]
fn deep_drop_reclaims_nested_objects() {
    // Deep-drop (§2): nested objects (record-in-record and sum-type payload) are
    // reclaimed by generated destructors — allocs == frees, instead of leaking the
    // inner object (flat free).
    for (fx, expected, allocs) in [
        ("nested_drop.axi", "12\n", "2 allocs, 2 frees"),
        // `None` is an unboxed immediate (mixed type), so only `Some (P …)` and
        // the `P` record allocate — deep-drop still reclaims the nested `P`.
        ("sum_payload.axi", "15\n", "2 allocs, 2 frees"),
        // a linear recursive ADT consumed incrementally: the scrutinee is freed
        // shallowly (shell only) as the tail is transferred — 5 LC cells, 5 frees,
        // no double-free, no leak.
        ("linear_recursive_adt.axi", "15\n", "5 allocs, 5 frees"),
        // a generic container of HEAP elements (`List P`) dropped as a whole: the
        // monomorphized destructor `axion_drop_List$P` frees the 3 payloads too,
        // not just the spine — 3 Cons + 3 P = 6 allocs, 6 frees, no leak.
        ("poly_payload_drop.axi", "3\n", "6 allocs, 6 frees"),
        // TCO-compatible deep drop: borrow a scalar field + tail-recurse; the whole
        // list is reclaimed each step (12 objects over build 3/2/1), no leak, and
        // (see the separate assertion below) the tail call stays in tail position.
        ("poly_payload_tco.axi", "0\n", "12 allocs, 12 frees"),
        // payload-alias tracking: a heap sub-object (`inner y`) passed to a tail
        // call must be freed AFTER the call (bind-then-drop); whole list reclaimed.
        ("poly_payload_borrow_alias.axi", "3\n", "9 allocs, 9 frees"),
        // Phase B (generic-owning corner): a GENERIC function owns its `%1`
        // param (`head1 :: List a %1 -> Int`). The template cannot deep-drop
        // (its param's drop-type key is unresolvable), so it is monomorphized
        // per call site: `head1$P` drops `List P %1` via `axion_drop_List$P` —
        // 3 Cons + 3 P = 6 allocs, all freed.
        ("poly_payload_generic_drop.axi", "1\n", "6 allocs, 6 frees"),
        // Phase B, nested element type: `List (Maybe P)` → the spec
        // `head1$Maybe$P` and the doubly-specialized destructor
        // `axion_drop_List$Maybe$P` — 3 Cons + 3 Some + 3 P = 9 allocs, freed.
        (
            "poly_payload_generic_nested.axi",
            "1\n",
            "9 allocs, 9 frees",
        ),
        // Phase B, transitive: `wipe` calls the owning-generic `probe` over the
        // same var — the worklist pulls `probe$P` when `wipe$P` is materialized.
        (
            "poly_payload_generic_compose.axi",
            "1\n",
            "6 allocs, 6 frees",
        ),
        // F-2, per-field ownership: a `%1`-heap field extracted from a linear
        // record — the remainder reclaims the shell and non-extracted fields;
        // the extracted binder's Auto-Drop frees the moved-out payload.
        ("land_field_split_owned.axi", "3\n", "3 allocs, 3 frees"),
        // F-3, mixed transfers: `a :: Box %1` is extracted, `b :: Box` stays
        // with the record — the skip-variant destructor reclaims `b` + shell.
        ("land_field_mixed.axi", "3\n", "3 allocs, 3 frees"),
        // Non-`%1` poly-payload gap: inline remainder reclaims the non-escaped
        // head payload when the tail of a polymorphic list is transferred.
        ("poly_payload_gap.axi", "0\n", "6 allocs, 6 frees"),
        // Poly payload with a DEEP element type (`List Expr`): an extracted element
        // is reclaimed by its own destructor (resolved from `List$Expr`), not a flat
        // free that would leak the tree's children.
        ("poly_payload_deep.axi", "2\n", "6 allocs, 6 frees"),
        // A `where`-local accumulator borrows an owned `%1` list; the parent then
        // deep-drops the whole list after the call (the local was invisible to the
        // borrow analysis before, so nobody reclaimed it).
        ("where_owned_list.axi", "112\n", "12 allocs, 12 frees"),
        // Consume-inference: a monomorphic list-transformer that reuses heap
        // elements in its result gets its `List Box` param inferred `%1`, so it OWNS
        // and reclaims the spine (elements move into the result) instead of being a
        // borrow the caller double-frees.
        ("consume_monomorphic.axi", "6\n", "8 allocs, 8 frees"),
        // GENERIC list-transformers (`append`/`reverse`/`concat`) on `List Box`: a
        // var-carrying `%1` "pure-escape" param compiles natively as a generic
        // shell-freer (exempt from the owning-generic exclusion) — no double-free.
        ("generic_consume_box.axi", "6\n", "12 allocs, 12 frees"),
        // Multi-var owning params: `Tree a b %1` with two type vars specialized
        // to `Int` — the spec name uses a combined mangle `sumTree$Int$Int`.
        ("land_owned_multi.axi", "0\n", "3 allocs, 3 frees"),
        // Phase 4, Make-bound locals: a `List P` constructed via `let` — the
        // lowered MakeCon carries the mangled mono-key `List$P` from inference,
        // routing Auto-Drop to the monomorphized destructor.
        ("make_bound_drop.axi", "3\n", "6 allocs, 6 frees"),
        // Phase 4, Make-bound local drop: a `List P` built in a `let` that does
        // NOT escape the function — Auto-Drop alone must reclaim it.
        ("make_bound_drop_local.axi", "5\n", "4 allocs, 4 frees"),
        // Tuple-owned %1: a `%1` tuple param with heap elements — the generated
        // `axion_drop_tuple$Box$Box` destructor reclaims them.
        ("tuple_owned.axi", "4\n", "3 allocs, 3 frees"),
        // Tuple-discard %1: `case t of (a,b) -> a` returns the first element and
        // DISCARDS the second — the discarded heap element is reclaimed (not leaked),
        // freed alongside the tuple shell.
        ("tuple_discard_owned.axi", "7\n", "3 allocs, 3 frees"),
        // notion-2: a `%1` list of tuples mapped to the first element, discarding the
        // second — the tuple flows into an inner `case` and is made owned so that case
        // reclaims the discarded element + shell (mapFst). Every alloc reclaimed.
        ("tuple_elem_discard.axi", "2\n", "10 allocs, 10 frees"),
        // Whole-heap-param embed marked %1 (Rule A'): the caller MOVES the Box into `wrap`,
        // single owner, freed once through the tuple consumer (no borrow-alias double-free).
        ("embed_param_consume.axi", "12\n", "2 allocs, 2 frees"),
        // Borrowed-then-dead list element: `sumV` reads a heap record's scalar field
        // then discards the element and recurses — Auto-Drop drops each Box AFTER the
        // read (the non-deep `Inline` path), fixing a pre-existing UseAfterFree.
        ("list_elem_borrow_reclaim.axi", "7\n", "4 allocs, 4 frees"),
    ] {
        let out = axionc()
            .args(["--backend", "cranelift", &fixture(fx)])
            .env("AXION_HEAP_STATS", "1")
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{fx}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), expected, "{fx}");
        let stats = String::from_utf8_lossy(&out.stderr);
        assert!(
            stats.contains(allocs),
            "{fx}: expected '{allocs}' (deep-drop reclaims the nested one), stats: {stats}"
        );
    }
    // the recursive destructor appears in Core for the nested type
    let core = axionc()
        .args(["--emit", "core", &fixture("nested_drop.axi")])
        .output()
        .unwrap();
    assert!(
        String::from_utf8_lossy(&core.stdout).contains("axion_drop_Box"),
        "expected the generated destructor 'axion_drop_Box' in Core"
    );
    // Phase B: the monomorphized owning-generic spec and its specialized
    // destructor appear in Core; the generic template does not compile natively.
    let core = axionc()
        .args(["--emit", "core", &fixture("poly_payload_generic_drop.axi")])
        .output()
        .unwrap();
    let core = String::from_utf8_lossy(&core.stdout);
    assert!(
        core.contains("head1$P") && core.contains("axion_drop_List$P"),
        "expected the owning-generic spec 'head1$P' and 'axion_drop_List$P' in Core"
    );
    assert!(
        !core
            .lines()
            .any(|l| l.starts_with("head1 ") || l.starts_with("head1  =")),
        "the generic-owning template 'head1' must not be compiled natively"
    );
    // nested instantiation: `List (Maybe P)` → `head1$Maybe$P` + `List$Maybe$P`
    let core = axionc()
        .args([
            "--emit",
            "core",
            &fixture("poly_payload_generic_nested.axi"),
        ])
        .output()
        .unwrap();
    let core = String::from_utf8_lossy(&core.stdout);
    assert!(
        core.contains("head1$Maybe$P") && core.contains("axion_drop_List$Maybe$P"),
        "expected 'head1$Maybe$P' and 'axion_drop_List$Maybe$P' in Core"
    );
    // transitive: `wipe` pulls a `probe` clone at the type of the `Nil` it passes, whose element
    // no signature fixes (`Int`, as the `Nil` is built: `List$Int`), not `wipe`'s `P`.
    let core = axionc()
        .args([
            "--emit",
            "core",
            &fixture("poly_payload_generic_compose.axi"),
        ])
        .output()
        .unwrap();
    let core = String::from_utf8_lossy(&core.stdout);
    assert!(
        core.contains("wipe$P") && core.contains("call probe$Int"),
        "expected the transitive specs 'wipe$P' and 'probe$Int' in Core"
    );
}

#[test]
fn deep_drop_of_owned_scrutinee_is_skipped_when_result_aliases_payload() {
    // Regression: `case xs of Cons y ys -> inner y` returns a heap sub-object
    // BORROWED out of the owned scrutinee's payload. A deep drop (axion_drop_List$P)
    // would free that returned pointer → double-free. Auto-Drop must fall back to a
    // SHALLOW scrutinee free, so all three executors agree (no native double-free).
    let fx = "poly_payload_borrow_return.axi";
    let interp = axionc().arg(fixture(fx)).output().unwrap();
    assert_eq!(
        String::from_utf8_lossy(&interp.stdout),
        "3\n",
        "{fx} interp"
    );
    for backend in [["--backend", "cranelift"], ["--release", ""]] {
        let args: Vec<&str> = backend.iter().copied().filter(|s| !s.is_empty()).collect();
        let native = axionc().args(&args).arg(fixture(fx)).output().unwrap();
        assert!(
            native.status.success(),
            "{fx} {args:?} crashed (double-free regression): {}",
            String::from_utf8_lossy(&native.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&native.stdout),
            "3\n",
            "{fx} {args:?} diverges from interp (=3)"
        );
    }
    // the scrutinee drops must be SHALLOW (`drop xs`, no deep `: List$P` key), or
    // the native backend would deep-drop and double-free the returned sub-object.
    let core = axionc()
        .args(["--emit", "core", &fixture(fx)])
        .output()
        .unwrap();
    let core = String::from_utf8_lossy(&core.stdout);
    assert!(
        !core.contains("drop xs : List"),
        "expected SHALLOW scrutinee drops (no deep `drop xs : List$P`), got:\n{core}"
    );
}

#[test]
fn tco_preserved_when_deep_drop_precedes_a_tail_call() {
    // `loop xs = case xs of Cons y ys -> loop (build (a y - 1))`: the deep drop of
    // the owned scrutinee is placed AFTER the scalar borrow `a y` but BEFORE the
    // tail call, so the call stays in tail position. Regression guard against the
    // exit-placed drop that pushed the recursive call out of tail position.
    let core = axionc()
        .args(["--emit", "core", &fixture("poly_payload_tco.axi")])
        .output()
        .unwrap();
    let core = String::from_utf8_lossy(&core.stdout);
    // the recursive call must remain a bare tail `ret call loop …`, not bound to a
    // temp before a trailing drop (`let _d = call loop …; drop xs; ret _d`).
    assert!(
        core.contains("drop xs : List$P")
            && core
                .lines()
                .any(|l| l.trim_start().starts_with("ret call loop")),
        "expected the deep drop BEFORE a tail `ret call loop` (TCO preserved), got:\n{core}"
    );
    assert!(
        !core.contains("= call loop"),
        "the recursive call was bound to a temp (pushed out of tail position):\n{core}"
    );
}

#[test]
fn arena_runs_natively_with_bulk_reset() {
    // Arena (§3): 'withArena' creates the root, allocN bump-allocates 100 cells,
    // and the arena is reclaimed with a SINGLE reset (not 100 frees). The interpreter
    // does not run arenas (they are --check-only), so only the native path + stats
    // are checked.
    let out = axionc()
        .args(["--backend", "cranelift", &fixture("arena_run.axi")])
        .env("AXION_HEAP_STATS", "1")
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "100\n");
    let stats = String::from_utf8_lossy(&out.stderr);
    assert!(
        stats.contains("1 news, 1 resets, 100 cells"),
        "expected 100 cells and 1 bulk reset, stats: {stats}"
    );
}

#[test]
fn buffer_sum_runs_natively() {
    // U8 Buffer (§4/§5): newBuffer/bufIota/sumBytes/free. sum(0..99)=4950.
    let native = axionc()
        .args(["--backend", "cranelift", &fixture("buffer_sum.axi")])
        .output()
        .unwrap();
    assert!(
        native.status.success(),
        "{}",
        String::from_utf8_lossy(&native.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&native.stdout), "4950\n");
}

#[test]
fn array_sum_runs_natively() {
    // dense Array: newArray/setArray/getArray. [10,20,30,40,50] sum = 150.
    let native = axionc()
        .args(["--backend", "cranelift", &fixture("array_sum.axi")])
        .output()
        .unwrap();
    assert!(
        native.status.success(),
        "{}",
        String::from_utf8_lossy(&native.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&native.stdout), "150\n");
}

#[test]
fn tritvec_base243_roundtrip_reclaims_once() {
    // TritVec (spec §10.B): base-243 packed ternary array. `fillTrit` OWNS the vec
    // (setTritVec in-place), `sumTrit` BORROWS it (getTritVec read loop) — the same
    // threaded pattern as Array. Fill 99 trits with the repeating weight pattern
    // (i mod 3)-1 = -1,0,+1 (33 cycles → sum 0), proving pack→unpack is faithful
    // across byte boundaries. Native-only (like Array); leak-freedom is gated by
    // scripts/sanitize.sh (1 alloc == 1 free).
    for backend in [["--backend", "cranelift"], ["--release", ""]] {
        let args: Vec<&str> = backend.iter().copied().filter(|s| !s.is_empty()).collect();
        let out = axionc()
            .args(&args)
            .arg(fixture("tritvec_roundtrip.axi"))
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{args:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "0\n", "{args:?}");
    }
}

#[test]
fn single_scope_owned_resource_reclaims_once() {
    // Drop-insertion fix: an owned heap resource in a flat let-chain whose last uses
    // are read-only getters (getI8/lenI8) is reclaimed exactly once — the getters
    // were previously treated as *moving* the resource, leaking it unless threaded
    // through a helper. 5 (set) + -1 (weight 3) + 20 (len) = 24. Leak-freedom gated
    // by sanitize.sh; here we check the value on both native backends.
    for backend in [["--backend", "cranelift"], ["--release", ""]] {
        let args: Vec<&str> = backend.iter().copied().filter(|s| !s.is_empty()).collect();
        let out = axionc()
            .args(&args)
            .arg(fixture("single_scope_reclaim.axi"))
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{args:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "24\n", "{args:?}");
    }
}

#[test]
fn general_dense_array_primitives() {
    // Fused reductions on Array Int (arraySum/arrayDot), I8Array (i8Sum/i8Dot), and
    // the compact I32Array (new/set/get/len/i32Sum/i32Dot/i32MatVecSum) — closure-free
    // one-pass readers, owned/borrow linearity (reclaimed once; sanitize-gated).
    let cases = [
        ("array_reduce.axi", "330\n"),     // 45 + 285
        ("i8_reduce.axi", "-103\n"),       // -1*100 + -3
        ("i8_dot_i8.axi", "7\n"),          // fair int8×int8 dot: sum of squares over 0..9
        ("i32array_run.axi", "4950000\n"), // sum i*1000, 0..99 (int32 range)
        ("i32_reduce.axi", "346\n"),       // 285 + 61
    ];
    for (fx, want) in cases {
        for backend in [["--backend", "cranelift"], ["--release", ""]] {
            let args: Vec<&str> = backend.iter().copied().filter(|s| !s.is_empty()).collect();
            let out = axionc().args(&args).arg(fixture(fx)).output().unwrap();
            assert!(
                out.status.success(),
                "{fx} {args:?}: {}",
                String::from_utf8_lossy(&out.stderr)
            );
            assert_eq!(String::from_utf8_lossy(&out.stdout), want, "{fx} {args:?}");
        }
    }
}

#[test]
fn i8array_compact_signed_byte_array() {
    // I8Array (Phase B): compact 1-byte-per-element signed array. `i8array_run`
    // threads new/setI8/getI8/lenI8 (fillI8 owns, sumI8 borrows) — sum of (i-3)
    // over 0..99 = 4650, confirming signed storage; reclaimed once (sanitize gate).
    // `i8array_matvec` runs the int8 matvec (i8Iota weights, small activation) = -3.
    for (fx, want) in [
        ("i8array_run.axi", "4650\n"),
        ("i8array_matvec.axi", "-3\n"),
    ] {
        for backend in [["--backend", "cranelift"], ["--release", ""]] {
            let args: Vec<&str> = backend.iter().copied().filter(|s| !s.is_empty()).collect();
            let out = axionc().args(&args).arg(fixture(fx)).output().unwrap();
            assert!(
                out.status.success(),
                "{fx} {args:?}: {}",
                String::from_utf8_lossy(&out.stderr)
            );
            assert_eq!(String::from_utf8_lossy(&out.stdout), want, "{fx} {args:?}");
        }
    }
}

#[test]
fn tritvec_from_buffer_wraps_prepacked_bytes() {
    // tritVecFromBuffer (§10): wrap already-packed base-243 bytes from a Buffer into
    // a TritVec (the real weight-loading path). Borrows the buffer (freed explicitly),
    // produces an owned TritVec reclaimed once (sanitize-gated). bufIota bytes 0..4,
    // 25 trits; sum of all decoded weights = -5-4-3-4-3 = -19.
    for backend in [["--backend", "cranelift"], ["--release", ""]] {
        let args: Vec<&str> = backend.iter().copied().filter(|s| !s.is_empty()).collect();
        let out = axionc()
            .args(&args)
            .arg(fixture("tritvec_from_buffer.axi"))
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{args:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "-19\n", "{args:?}");
    }
}

#[test]
fn tritvec_matvec_streams_packed_weights() {
    // tritMatVecSum (§10): ternary matvec — M×K packed weights against a small
    // reused K-activation (streams only the packed weights). Borrows both; both
    // Auto-Dropped once (leak-freedom gated by sanitize.sh). N=10, K=4,
    // weight(i)=(i mod 3)-1, act(k)=k → sum_i weight(i)*act(i mod 4) = -3.
    for backend in [["--backend", "cranelift"], ["--release", ""]] {
        let args: Vec<&str> = backend.iter().copied().filter(|s| !s.is_empty()).collect();
        let out = axionc()
            .args(&args)
            .arg(fixture("tritvec_matvec.axi"))
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{args:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "-3\n", "{args:?}");
    }
}

#[test]
fn tritvec_bulk_builders_pack_and_reclaim() {
    // Bulk builders (§10): tritVecIota packs weight(i)=(i mod 3)-1 five trits/byte
    // in one native pass (no per-trit read-modify-write); arrayIota fills a[i]=i in
    // one pass. Both are fresh OWNED resources, Auto-Dropped once (leak-freedom
    // gated by sanitize.sh). `tritDot (tritVecIota 10) (arrayIota 10)` = -3.
    for backend in [["--backend", "cranelift"], ["--release", ""]] {
        let args: Vec<&str> = backend.iter().copied().filter(|s| !s.is_empty()).collect();
        let out = axionc()
            .args(&args)
            .arg(fixture("tritvec_iota.axi"))
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{args:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "-3\n", "{args:?}");
    }
}

#[test]
fn tritvec_fused_dot_borrows_both_and_reclaims() {
    // tritDot (§10): fused ternary dot product, sum_i weight(i)*acts[i], decoding
    // 5 trits/byte in one pass. Borrows both the packed TritVec and the activation
    // Array (both Auto-Dropped once — leak-freedom gated by sanitize.sh). 10 trits,
    // weight (i mod 3)-1, acts i → sum = -3. Agrees on both native backends.
    for backend in [["--backend", "cranelift"], ["--release", ""]] {
        let args: Vec<&str> = backend.iter().copied().filter(|s| !s.is_empty()).collect();
        let out = axionc()
            .args(&args)
            .arg(fixture("tritvec_dot.axi"))
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{args:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "-3\n", "{args:?}");
    }
}

#[test]
fn array_threaded_through_helpers_reclaims_once() {
    // An Array threaded through helper functions: `fill` owns+returns it, `sumArr`
    // BORROWS it (recursive read-only getArray loop). The fixpoint borrow analysis
    // + uniquify (let-shadowing) + single-var-case collapse (imperative-do) make it
    // reclaim exactly once — no double-free, no leak (ASan/LSan-gated separately).
    // Both the `let`-shadowing and `imperative do` forms must give 4950 on all
    // three backends (interp included, now that it has arrays + non-recursive `let`).
    for fx in ["array_thread_let.axi", "array_thread_do.axi"] {
        for backend in [["", ""], ["--backend", "cranelift"], ["--release", ""]] {
            let args: Vec<&str> = backend.iter().copied().filter(|s| !s.is_empty()).collect();
            let out = axionc().args(&args).arg(fixture(fx)).output().unwrap();
            assert!(
                out.status.success(),
                "{fx} {args:?}: {}",
                String::from_utf8_lossy(&out.stderr)
            );
            assert_eq!(
                String::from_utf8_lossy(&out.stdout),
                "4950\n",
                "{fx} {args:?}"
            );
        }
    }
}

#[test]
fn json_roundtrips_on_all_backends() {
    // The JSON flagship: a scannerless recursive-descent parser + serializer over a recursive
    // `Json` ADT with mixed heap fields (String/Float/List Json/object members). Parses a source
    // string and re-serializes it, then queries the parsed object (`field`, `hasKey` via `any`,
    // `numCount` via `filter` with a tuple-pattern lambda over the `(String, Json)` members); all
    // three backends must agree. ASan/LSan gated in scripts/sanitize.sh.
    let want =
        "{\"name\":\"ax\",\"ok\":true,\"xs\":[1,2,null],\"pi\":3.5}\n[1,2,null] missing has-ok 1\n";
    for backend in [["", ""], ["--backend", "cranelift"], ["--release", ""]] {
        let args: Vec<&str> = backend.iter().copied().filter(|s| !s.is_empty()).collect();
        let out = axionc()
            .args(&args)
            .arg(example("json.axi"))
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "json {args:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), want, "json {args:?}");
    }
}

#[test]
fn gauss_solver_runs_natively() {
    // The numeric flagship: Gaussian elimination with partial pivoting over Array Float, solving
    // a 3×3 system whose answer is (2, 3, -1). Prints the solution (honest f64 — the slight
    // deviations are real elimination rounding, bit-identical across all three backends) then a
    // residual self-check verdict `ok`. Runs on ALL THREE backends (arrays are now in the
    // interpreter too); ASan/LSan gated in scripts/sanitize.sh. All three must agree exactly.
    let want = "2\n3.0000000000000004\n-0.9999999999999999\nok\n";
    for backend in [["", ""], ["--backend", "cranelift"], ["--release", ""]] {
        let args: Vec<&str> = backend.iter().copied().filter(|s| !s.is_empty()).collect();
        let out = axionc()
            .args(&args)
            .arg(example("gauss.axi"))
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "gauss {args:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), want, "gauss {args:?}");
    }
}

#[test]
fn float_array_runs_natively() {
    // Array Float (dense f64 through the uniform i64 array ABI): element-polymorphic
    // newArray/getArray/setArray carry the f64 bit pattern. fillF owns+returns, dotF borrows;
    // dot([1,2,3,4],[1,2,3,4]) = 30. All three backends (interp included) must agree; ASan/LSan
    // gated separately in scripts/sanitize.sh.
    for backend in [["", ""], ["--backend", "cranelift"], ["--release", ""]] {
        let args: Vec<&str> = backend.iter().copied().filter(|s| !s.is_empty()).collect();
        let out = axionc()
            .args(&args)
            .arg(fixture("float_array_dot.axi"))
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "float_array_dot {args:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "30\n",
            "float_array_dot {args:?}"
        );
    }
}

#[test]
fn linear_buffer_inplace_runs_natively() {
    // %1 Buffer + in-place XOR (§5): the linear thread runs; encrypt consumes+returns.
    let out = axionc()
        .args(["--backend", "cranelift", &fixture("buffer_linear.axi")])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "126444\n");
}

#[test]
fn do_and_dollar_and_hex_sugar_runs() {
    // `imperative $ do xorInPlace buf 0x5A` desugars → xorInPlace buf 90 → 126444.
    let out = axionc()
        .args(["--backend", "cranelift", &fixture("do_sugar.axi")])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "126444\n");
}

#[test]
fn do_block_sequences_io_statements() {
    // `do { putStrLn a; putStrLn b }` runs the two statements in order. Tested on
    // the native backend — the interpreter uses a single-action IO model (it only
    // runs main's final action), it does not sequence (§ assumed limitation).
    let out = axionc()
        .args(["--backend", "cranelift", &fixture("do_io.axi")])
        .output()
        .unwrap();
    assert!(out.status.success());
    assert_eq!(String::from_utf8_lossy(&out.stdout), "one\ntwo\n");
}

#[test]
fn fizzbuzz_runs_l0() {
    // Listing 1.3 of the spec (L0): FizzBuzz with ranges `[1..15]`, composition `.`,
    // `mapM_`, guards and `mod`. A "day 1" example from the spec, running.
    let out = axionc().arg(example("03b_fizzbuzz.axi")).output().unwrap();
    assert!(
        out.status.success(),
        "FizzBuzz should run: {}",
        String::from_utf8_lossy(&out.stderr)
    );
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(
        text.starts_with("1\n2\nFizz\n4\nBuzz\nFizz\n") && text.contains("FizzBuzz"),
        "unexpected output:\n{text}"
    );
}

#[test]
fn list_syntax_and_ops_l0() {
    // §1 (L0): literals `[..]`, cons `:`, `map`, `range` — the `List` type comes
    // from the built-in prelude (no user `data`). Result 26.
    let out = axionc().arg(fixture("list_ops.axi")).output().unwrap();
    assert!(
        out.status.success(),
        "lists should run: {}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "26\n");
}

#[test]
fn parametric_data_types_work() {
    // §1 (L0): parametric sum types (`Maybe a`, `Either a b`) — the constructors
    // generalize over the type parameters. Runs in all three executors.
    let fx = fixture("parametric_data.axi");
    for args in [
        vec![fx.as_str()],
        vec!["--backend", "cranelift", fx.as_str()],
    ] {
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "{args:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "49\n", "{args:?}");
    }
}

#[test]
fn sum_type_case_matches_on_tag() {
    // Sum type (3 constructors) with a runtime tag; the case compares the tag and
    // destructures. val(Pos 7)+val Neg+val Zero = 6. Same in all three executors.
    let native = axionc()
        .args(["--backend", "cranelift", &fixture("sum_type.axi")])
        .output()
        .unwrap();
    assert!(
        native.status.success(),
        "{}",
        String::from_utf8_lossy(&native.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&native.stdout), "6\n");
    let interp = axionc().arg(fixture("sum_type.axi")).output().unwrap();
    assert_eq!(String::from_utf8_lossy(&interp.stdout), "6\n");
}

#[test]
fn ffi_calls_libc_via_dlsym() {
    // FFI: `foreign labs :: Int -> Int` calls libc's labs() (dlsym). Runs in all
    // three executors; labs(-42) = 42.
    let native = axionc()
        .args(["--backend", "cranelift", &fixture("ffi_labs.axi")])
        .output()
        .unwrap();
    assert!(
        native.status.success(),
        "{}",
        String::from_utf8_lossy(&native.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&native.stdout), "42\n");
    let interp = axionc().arg(fixture("ffi_labs.axi")).output().unwrap();
    assert_eq!(String::from_utf8_lossy(&interp.stdout), "42\n");
}

#[test]
fn constructor_pattern_in_case_destructures() {
    // `case p of Point a b -> a + b` (single-constructor type). interp and native
    // agree (7).
    let native = axionc()
        .args(["--backend", "cranelift", &fixture("con_pattern.axi")])
        .output()
        .unwrap();
    assert!(
        native.status.success(),
        "{}",
        String::from_utf8_lossy(&native.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&native.stdout), "7\n");
    let interp = axionc().arg(fixture("con_pattern.axi")).output().unwrap();
    assert_eq!(String::from_utf8_lossy(&interp.stdout), "7\n");
}

#[test]
fn fold_bytes_runs_with_operator_section() {
    // foldBytes (+) 0 buf: folds the closure over the bytes (indirect call per
    // byte at runtime). sum of bytes 0..99 = 4950.
    let out = axionc()
        .args(["--backend", "cranelift", &fixture("fold_bytes.axi")])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "4950\n");
}

#[test]
fn guards_compile_and_run() {
    // guards → chain of if; interp and native agree (0).
    let native = axionc()
        .args(["--backend", "cranelift", &fixture("guards.axi")])
        .output()
        .unwrap();
    assert!(
        native.status.success(),
        "{}",
        String::from_utf8_lossy(&native.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&native.stdout), "0\n");
    let interp = axionc().arg(fixture("guards.axi")).output().unwrap();
    assert_eq!(String::from_utf8_lossy(&interp.stdout), "0\n");
}

#[test]
fn linear_elision_updates_record_in_place() {
    // Linear Elision (§2): 'bump c = c { val = 99 }' with c :: Cell %1 mutates the
    // block (an `update!` node in Core) → only 1 allocation, not 2. Result 99.
    let core = axionc()
        .args(["--emit", "core", &fixture("inplace_update.axi")])
        .output()
        .unwrap();
    assert!(
        String::from_utf8_lossy(&core.stdout).contains("update!"),
        "expected the in-place `update!` node in Core"
    );
    let out = axionc()
        .args(["--backend", "cranelift", &fixture("inplace_update.axi")])
        .env("AXION_HEAP_STATS", "1")
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "99\n");
    let stats = String::from_utf8_lossy(&out.stderr);
    assert!(
        stats.contains("1 allocs"),
        "in-place should save the copy's allocation, stats: {stats}"
    );
}

#[test]
fn operator_section_is_a_first_class_value() {
    // `(+)` as a value (section) passed to a HOF: apply2 (+) 3 4 = 7.
    let out = axionc()
        .args(["--backend", "cranelift", &fixture("op_section.axi")])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "7\n");
}

#[test]
fn example_05_checksum_borrow_typechecks() {
    // Target program 5 (§5, borrow elision) compiles INTACT: foldBytes with the
    // `(+)` section, U8/U32, and the elision (checksum borrows, then encrypt
    // consumes — no AX0001). No main → --check only.
    let out = axionc()
        .args(["--check", &example("05_checksum_borrow.axi")])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "05 should compile: {}",
        String::from_utf8_lossy(&out.stdout)
    );
}

#[test]
fn example_03_linear_buffer_compiles_and_runs() {
    // Target program 3 (§5) runs INTACT: U8 %1 Buffer + imperative $ do +
    // withBuffer + \-lambda. main :: IO () (only allocates/xors/frees, no output).
    let out = axionc()
        .args(["--backend", "cranelift", &example("03_linear_buffer.axi")])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "03 should run: {}",
        String::from_utf8_lossy(&out.stderr)
    );
}

#[test]
fn linear_buffer_consumed_twice_is_rejected_ax0001() {
    // consuming the %1 Buffer twice (xorInPlace) → contraction → AX0001.
    let out = axionc()
        .args(["--check", &fixture("buffer_use_twice.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(text.contains("AX0001"), "expected AX0001, output: {text}");
}

#[test]
fn arena_escape_still_rejected_statically_ax0003() {
    // runtime reclamation does not waive the static escape analysis.
    let out = axionc()
        .args(["--check", &fixture("arena_escape.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success());
    assert!(String::from_utf8_lossy(&out.stdout).contains("AX0003"));
}

#[test]
fn auto_drop_inserts_drop_nodes_in_core() {
    // the local tuple of the 'case' is freed at the head of the arm (after destructuring).
    let out = axionc()
        .args(["--emit", "core", &fixture("native_case.axi")])
        .output()
        .unwrap();
    assert!(out.status.success());
    let ir = String::from_utf8_lossy(&out.stdout);
    assert!(
        ir.lines()
            .any(|l| l.trim_start().starts_with("drop _t") && l.contains(": tuple2$Int$Int")),
        "no drop node in Core:\n{ir}"
    );
}

#[test]
fn emit_core_dumps_anf_ir() {
    // the Core IR (ANF) of the closure: converts the lambda and the indirect application.
    let out = axionc()
        .args(["--emit", "core", &fixture("native_closure.axi")])
        .output()
        .unwrap();
    assert!(out.status.success());
    let ir = String::from_utf8_lossy(&out.stdout);
    // lifted function with a capture environment + indirect call + closure. The
    // lambda index (`lam$N`) is not pinned — the prelude also brings lambdas into
    // the dump; the capture of `n` is what identifies this one.
    assert!(
        ir.contains("[env n]"),
        "no lifted lambda with capture:\n{ir}"
    );
    assert!(ir.contains("callclo"), "no indirect call:\n{ir}");
    assert!(
        ir.contains("closure lam$"),
        "no closure construction:\n{ir}"
    );
    // ANF: call arguments are atoms named by `let`
    assert!(ir.contains("let "), "not in ANF:\n{ir}");
}

#[test]
fn emit_llvm_dumps_llvm_ir() {
    // the --release backend (§18) lowers the SAME Core to textual LLVM IR.
    // The IR is checked without invoking clang (which may not be on CI).
    let out = axionc()
        .args(["--emit", "llvm", &fixture("native_fib.axi")])
        .output()
        .unwrap();
    assert!(out.status.success());
    let ir = String::from_utf8_lossy(&out.stdout);
    assert!(
        ir.contains("define internal i64 @\"ax_fib\"(i64"),
        "no def of fib:\n{ir}"
    );
    assert!(ir.contains("call i64 @\"ax_fib\""), "no recursion:\n{ir}");
    assert!(ir.contains("phi i64"), "no phi from the if:\n{ir}");
    assert!(
        ir.contains("define i32 @main(i32 %argc, ptr %argv)") && ir.contains("@printf"),
        "no driver that prints:\n{ir}"
    );
}

#[test]
fn release_backend_compiles_and_runs_when_clang_present() {
    // if clang is available (AXION_CLANG or on PATH), --release compiles and runs, and
    // its output matches --dev's across all of Core (records, closures,
    // strings/IO, case, arenas, drops).
    let clang = std::env::var("AXION_CLANG").unwrap_or_else(|_| "clang".into());
    if std::process::Command::new(&clang)
        .arg("--version")
        .output()
        .is_err()
    {
        return; // no clang in this environment — the IR test above already covers it
    }
    let cases = [
        (fixture("native_fib.axi"), "6765\n"),
        (fixture("native_case.axi"), "200\n"), // case + tuples
        (fixture("native_closure.axi"), "42\n"), // closures
        (fixture("record_run.axi"), "99\n"),   // records on the heap
        (fixture("linear_move.axi"), "42\n"),  // Auto-Drop + free
        (fixture("arena_run.axi"), "100\n"),   // arenas
        (fixture("buffer_sum.axi"), "4950\n"), // U8 Buffer / §4
        (fixture("buffer_linear.axi"), "126444\n"), // %1 Buffer in-place / §5
        (fixture("inplace_update.axi"), "99\n"), // Linear Elision / §2
        (fixture("ffi_labs.axi"), "42\n"),     // FFI via dlsym / §18
        (example("01_hello.axi"), "Hello, Axion!\n"), // strings / IO
        (example("02_fib.axi"), "832040\n"),
        (fixture("mono_typeclass.axi"), "20\n"), // monomorphized typeclasses → native
        (fixture("mono_constrained.axi"), "3\n"), // `Eq a =>` specialized → native
        (fixture("mono_transitive.axi"), "2\n"), // transitive specialization (β-2)
        (fixture("typeclasses.axi"), "125\n"),   // full example (count + eq Shape)
        (fixture("native_io.axi"), "sum=6\n2\n4\n6\n"), // native IO: do + mapM_ + putStr
        (fixture("native_hof.axi"), "56\n"),     // first-class fns: filter/map/foldr + named
        (
            example("03b_fizzbuzz.axi"),
            "1\n2\nFizz\n4\nBuzz\nFizz\n7\n8\nFizz\nBuzz\n11\nFizz\n13\n14\nFizzBuzz\n",
        ), // partial compose + putStrLn as a value → native
        (example("06_typeclasses.axi"), "6\n"),  // monomorphized typeclasses (README example)
        (fixture("session_run_pingpong.axi"), "42\n"), // native sessions (§11): ping-pong
        (fixture("session_run_offer.axi"), "7\n"), // native choice (select/offer)
        (fixture("session_run_cancel.axi"), "5\n"), // native cancellation (cancel/T5)
        (fixture("session_run_twospawn.axi"), "42\n"), // two children + 2 recv suspensions
        (fixture("session_run_choice3.axi"), "2\n"), // 3-way choice dispatch
        (fixture("session_run_fib.axi"), "6765\n"), // compute-heavy worker (value-position call)
        (fixture("session_run_parfib.axi"), "300100\n"), // four compute-heavy workers
        (fixture("session_run_server.axi"), "63\n"), // recursive session (server loop)
        (fixture("session_run_fanin64.axi"), "3520\n"), // 64 workers, 64 recv suspensions
        (fixture("session_run_shadow.axi"), "34\n"), // a name bound again across suspensions
        (fixture("session_run_twoep_loop.axi"), "1003000\n"), // a loop holding two endpoints
        (fixture("session_run_name_reuse.axi"), "1003075\n"), // endpoint names reused
    ];
    for (path, expected) in cases {
        let out = axionc().args(["--release", &path]).output().unwrap();
        assert!(
            out.status.success(),
            "{path}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            expected,
            "--release diverged on {path}"
        );
    }
}

#[test]
fn native_runtime_is_leak_free_under_lsan() {
    // Axion's value proposition is memory safety without a GC. Compiles heap/arena/
    // borrow fixtures with the --release LLVM IR + AddressSanitizer +
    // LeakSanitizer and requires a clean run (0 corruption, 0 leaks). In particular
    // it covers the two closed leaks: the `withArena` closure (arena_run) and the
    // base of a copy-update (update_borrow). Needs clang.
    let clang = std::env::var("AXION_CLANG").unwrap_or_else(|_| "clang".into());
    if std::process::Command::new(&clang)
        .arg("--version")
        .output()
        .is_err()
    {
        return;
    }
    let dir = std::env::temp_dir().join(format!("axion-lsan-{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();

    for name in [
        "borrow_reclaim",
        "update_borrow",
        "arena_run",
        "heap_loop",
        "linear_move",
        "inplace_update",
        // deep-drop of a polymorphic container's recursive-heap elements
        "poly_payload_deep",
        // a where-local borrows an owned list; the parent reclaims it (leak-free)
        "where_owned_list",
        // consume-inferred %1 on a monomorphic list-transformer (element reuse)
        "consume_monomorphic",
        // conditionally-escaping owned heap param (headOr default) reclaimed in the
        // arm where it is dead — no leak, no double-free
        "cond_escape_reclaim",
        // generic container of heap elements (Lst Box) reclaims its ELEMENTS via the
        // monomorphic destructor (axion_drop_Lst$Box), not just the spine
        "poly_element_reclaim",
        // an owned %1 param a function never uses is dropped at entry, not leaked
        "unused_linear_param_reclaim",
        // String reclamation (§tc): tagged heap/literal strings freed via
        // axion_str_drop — literals (zero header) skipped, no double-free, no leak
        "string_reclaim",
        // nested-parametric derived Show allocates/reclaims its intermediate strings
        "derive_show_nested_param",
        // generic pure-escape append/reverse/concat on List Box (native shell-free)
        "generic_consume_box",
        // native sessions (§11): the scheduler's nursery arena reclaims every
        // task state at `axion_sess_run` exit — no leaks, no use-after-free.
        "session_run_pingpong",
        "session_run_offer",
        "session_run_cancel",
        "session_run_twospawn",
        "session_run_choice3",
        "session_run_fib",
        "session_run_parfib",
        "session_run_server",
        "session_run_fanin64",
        "session_run_shadow",
        "session_run_twoep_loop",
        "session_run_name_reuse",
    ] {
        // lower to LLVM IR
        let ll = dir.join(format!("{name}.ll"));
        let ir = axionc()
            .args(["--emit", "llvm", &fixture(&format!("{name}.axi"))])
            .output()
            .unwrap();
        assert!(ir.status.success(), "{name}: --emit llvm failed");
        std::fs::write(&ll, &ir.stdout).unwrap();
        // compile with ASan + LSan
        let exe = dir.join(format!("{name}.san"));
        // Link the Rust runtime staticlib (`axion-rt`, which now IS the whole runtime — the C is
        // fully ported and gone); `AXION_RT_LIB` is set by build.rs.
        // LeakSanitizer is Linux-only here (FreeBSD's ASan has none): elsewhere, ASan only.
        let lsan = cfg!(target_os = "linux");
        let cc = std::process::Command::new(&clang)
            .arg(if lsan {
                "-fsanitize=address,leak"
            } else {
                "-fsanitize=address"
            })
            .args(["-pthread", "-O1", "-w"])
            .arg(&ll)
            .arg(env!("AXION_RT_LIB"))
            .args(["-ldl", "-lm"])
            .arg("-o")
            .arg(&exe)
            .status()
            .unwrap();
        assert!(cc.success(), "{name}: clang+sanitizer failed");
        // run with leak detection on — it must exit clean
        let run = std::process::Command::new(&exe)
            .env(
                "ASAN_OPTIONS",
                if lsan {
                    "detect_leaks=1"
                } else {
                    "detect_leaks=0"
                },
            )
            .output()
            .unwrap();
        assert!(
            run.status.success(),
            "{name}: ASan/LSan reported an error:\n{}",
            String::from_utf8_lossy(&run.stderr)
        );
    }
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn ffi_calls_user_shared_library() {
    // FFI (§18) to `dlopen`: `foreign "lib.so" name :: …` loads the user's `.so`
    // and calls it in all three executors (interp, --dev, --release).
    // Needs clang to compile the `.so`.
    let clang = std::env::var("AXION_CLANG").unwrap_or_else(|_| "clang".into());
    if std::process::Command::new(&clang)
        .arg("--version")
        .output()
        .is_err()
    {
        return;
    }
    let dir = std::env::temp_dir().join(format!("axion-ffi-test-{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    let cfile = dir.join("mymath.c");
    let sofile = dir.join("libmymath.so");
    std::fs::write(
        &cfile,
        "#include <stdint.h>\n\
         int64_t axion_triple(int64_t x) { return x * 3; }\n\
         int64_t axion_add(int64_t a, int64_t b) { return a + b; }\n",
    )
    .unwrap();
    let ok = std::process::Command::new(&clang)
        .args(["-O2", "-shared", "-fPIC"])
        .arg(&cfile)
        .arg("-o")
        .arg(&sofile)
        .status()
        .unwrap()
        .success();
    assert!(ok, "clang did not compile the test .so");

    let axi = dir.join("prog.axi");
    std::fs::write(
        &axi,
        format!(
            "foreign \"{so}\" axion_triple :: Int -> Int\n\
             foreign \"{so}\" axion_add :: Int -> Int -> Int\n\
             main :: Int\n\
             main = axion_add (axion_triple 4) 5\n",
            so = sofile.display()
        ),
    )
    .unwrap();
    let path = axi.to_str().unwrap();

    for args in [
        vec![path],
        vec!["--backend", "cranelift", path],
        vec!["--release", path],
    ] {
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "{args:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "17\n",
            "FFI to the user's .so diverged on {args:?}"
        );
    }
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn emit_clif_dumps_cranelift_ir() {
    let out = axionc()
        .args(["--emit", "clif", &fixture("native_fib.axi")])
        .output()
        .unwrap();
    assert!(out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(
        text.contains("brif") && text.contains("call") && text.contains("-> i64"),
        "unexpected IR: {text}"
    );
}

#[test]
fn json_diagnostics_are_emitted() {
    let out = axionc()
        .args(["--emit", "json", &fixture("use_after_consume.axi")])
        .output()
        .unwrap();
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(
        text.contains("\"code\": \"AX0001\""),
        "unexpected JSON: {text}"
    );
}

#[test]
fn list_stdlib_functions() {
    // Prelude list library (step 1 → general purpose): length,
    // append, reverse, foldr, foldl, take, drop, filter, null, elem, sum.
    let out = axionc().arg(fixture("list_stdlib.axi")).output().unwrap();
    assert!(
        out.status.success(),
        "stdlib should run: {}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "414\n");
}

#[test]
fn user_defined_infix_operators() {
    // Step 2: `x `f` y` ≡ `f x y` for a named function. Runs in all three
    // executors (first order → native too): 100 `min` (7 `plus` 5) = 12.
    let interp = axionc().arg(fixture("user_infix.axi")).output().unwrap();
    assert!(
        interp.status.success(),
        "interp: {}",
        String::from_utf8_lossy(&interp.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&interp.stdout), "12\n");

    let dev = axionc()
        .args(["--backend", "cranelift", &fixture("user_infix.axi")])
        .output()
        .unwrap();
    assert!(
        dev.status.success(),
        "cranelift: {}",
        String::from_utf8_lossy(&dev.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&dev.stdout), "12\n");
}

#[test]
fn list_extra_concat_zip() {
    // stdlib step 3: ++ (concatenation), concat, zipWith, zip. Pure Axion over
    // List. 20 + 6 + 140 + 11 = 177.
    let out = axionc().arg(fixture("list_extra.axi")).output().unwrap();
    assert!(
        out.status.success(),
        "list_extra: {}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "177\n");
}

#[test]
fn concat_operator_agrees_natively() {
    // `++` on lists lowers to `append` (first order) → runs in all three executors.
    // sum ([1,2] ++ [3,4] ++ [10]) = 20 in interp and Cranelift.
    let interp = axionc().arg(fixture("plus_plus.axi")).output().unwrap();
    assert!(interp.status.success());
    assert_eq!(String::from_utf8_lossy(&interp.stdout), "20\n");
    let dev = axionc()
        .args(["--backend", "cranelift", &fixture("plus_plus.axi")])
        .output()
        .unwrap();
    assert!(
        dev.status.success(),
        "cranelift: {}",
        String::from_utf8_lossy(&dev.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&dev.stdout), "20\n");
}

#[test]
fn rich_strings_concat_unwords_unlines() {
    // Richer strings: ++, unwords, unlines, putStr (interp-level, as IO).
    let out = axionc().arg(fixture("rich_strings.axi")).output().unwrap();
    assert!(
        out.status.success(),
        "rich_strings: {}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(
        String::from_utf8_lossy(&out.stdout),
        "Hello Axion!\nline 1\nline 2\n"
    );
}

#[test]
fn typeclasses_dispatch_and_constraints() {
    // Typeclasses slice 1: class/instance + dynamic dispatch on the type-head of
    // the 1st argument, and constrained polymorphism `Eq a =>`. Two classes,
    // an instance that reuses methods from another, a generic function `count`.
    // 3 (count) + 10 + 12 (size) + 100 (eq via size) = 125.
    let out = axionc().arg(fixture("typeclasses.axi")).output().unwrap();
    assert!(
        out.status.success(),
        "typeclasses: {}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "125\n");
}

#[test]
fn generic_prelude_over_typeclasses() {
    // Hardening of slice 1: maxOr/minOr (Ord a =>) and nub (Eq a =>) in the
    // prelude, dispatching to the Eq Int / Ord Int instances. 9 + 1 + 4 = 14.
    let out = axionc()
        .arg(fixture("generic_stdlib.axi"))
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "generic_stdlib: {}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "14\n");
    // Native non-regression: the new generic functions (maxOr/nub) call methods
    // → they are interp-only and the native filter excludes them. The proof that
    // the native path still compiles is in the test release_backend_compiles_and_runs_*.
}

#[test]
fn typeclass_coherence_is_checked_statically() {
    // Slice 2a: class and instance coherence/completeness at compile time.
    let reject = |fx: &str, code: &str| {
        let out = axionc().args(["--check", &fixture(fx)]).output().unwrap();
        assert!(!out.status.success(), "{fx} should fail");
        let text = String::from_utf8_lossy(&out.stdout);
        assert!(text.contains(code), "{fx}: expected {code}, output: {text}");
    };
    reject("tc_unknown_class.axi", "AX0400"); // instance of an undeclared class
    reject("tc_missing_method.axi", "AX0401"); // missing class method
    reject("tc_extra_method.axi", "AX0402"); // method outside the class
    reject("tc_dup_instance.axi", "AX0403"); // duplicate instance (incoherence)
}

#[test]
fn first_class_functions_run_natively() {
    // Closing layer 1: higher-order functions (filter/map/foldr) with lambdas AND
    // named functions as values, via eta-expansion. Interp and --dev agree on 56
    // (--release is in the release_backend_* list).
    for args in [
        vec![fixture("native_hof.axi")],
        vec![
            "--backend".into(),
            "cranelift".into(),
            fixture("native_hof.axi"),
        ],
    ] {
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "{args:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "56\n", "{args:?}");
    }
}

#[test]
fn native_io_effects_run_on_interp_and_dev() {
    // 1st slice of the M:N road: native IO/effects. do-blocks sequence (each action's
    // output precedes the next), `mapM_` is a prelude function, `putStr` is runtime.
    // Interp and --dev agree (--release in the release_backend_* list).
    for args in [
        vec![fixture("native_io.axi")],
        vec![
            "--backend".into(),
            "cranelift".into(),
            fixture("native_io.axi"),
        ],
    ] {
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "{args:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "sum=6\n2\n4\n6\n",
            "{args:?}"
        );
    }
}

#[test]
fn monomorphized_typeclass_runs_on_all_backends() {
    // Slice 2b-ii: a method use over a concrete type is rewritten to a direct
    // call to the impl → compiles natively. Interp and --dev agree on 20
    // (--release is covered by release_backend_compiles_and_runs_*).
    let interp = axionc()
        .arg(fixture("mono_typeclass.axi"))
        .output()
        .unwrap();
    assert!(
        interp.status.success(),
        "interp: {}",
        String::from_utf8_lossy(&interp.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&interp.stdout), "20\n");

    let dev = axionc()
        .args(["--backend", "cranelift", &fixture("mono_typeclass.axi")])
        .output()
        .unwrap();
    assert!(
        dev.status.success(),
        "cranelift: {}",
        String::from_utf8_lossy(&dev.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&dev.stdout), "20\n");
}

#[test]
fn monomorphized_constrained_function_runs_on_all_backends() {
    // Slice 2b-β: `count :: Eq a =>` specialized per type at the call-site
    // (`count 2 [..]` → `count$Int`, `eq → eq$Int`, recursion → `count$Int`).
    // Interp and --dev agree on 3 (--release is in the release_backend_* list).
    for args in [
        vec![fixture("mono_constrained.axi")],
        vec![
            "--backend".into(),
            "cranelift".into(),
            fixture("mono_constrained.axi"),
        ],
    ] {
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "{args:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "3\n", "{args:?}");
    }
}

#[test]
fn transitively_monomorphized_constraints_run_on_all_backends() {
    // Slice 2b-β-2: `countNeq :: Eq a =>` calls `neq :: Eq a =>` (constrained) —
    // the specialization propagates transitively (countNeq$Int → neq$Int →
    // eq$Int). Interp and --dev agree on 2 (--release in the release_backend_* list).
    for args in [
        vec![fixture("mono_transitive.axi")],
        vec![
            "--backend".into(),
            "cranelift".into(),
            fixture("mono_transitive.axi"),
        ],
    ] {
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "{args:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "2\n", "{args:?}");
    }
}

#[test]
fn typeclass_constraints_are_checked_at_use_site() {
    // Slice 2b-i: static checking of constraints at the use site.
    let reject = |fx: &str, code: &str| {
        let out = axionc().args(["--check", &fixture(fx)]).output().unwrap();
        assert!(!out.status.success(), "{fx} should fail");
        let text = String::from_utf8_lossy(&out.stdout);
        assert!(text.contains(code), "{fx}: expected {code}, output: {text}");
    };
    reject("tc_no_instance.axi", "AX0404"); // method over a concrete type with no instance
    reject("tc_unconstrained_method.axi", "AX0405"); // polymorphic use without a constraint
    reject("tc_ambiguous_type.axi", "AX0406"); // a method at a type nothing fixes

    // Positive: with `Eq a =>` declared, it compiles and resolves to the instance (→ True).
    let out = axionc()
        .arg(fixture("tc_constraint_ok.axi"))
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "tc_constraint_ok: {}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), "true\n");
}

#[test]
fn float_arithmetic_agrees_across_backends() {
    // §4 (Float): `f64` carried as its bit-pattern in the i64 ABI; the distinct
    // operators `+. -. *. /.` bitcast i64↔f64. The interpreter uses real f64.
    // All three executors must agree.
    for (fx, expected) in [
        ("float_arith.axi", "7.5\n"),
        ("float_divsub.axi", "2\n"),
        // comparisons (`<.`) inside an `if`, and Int↔Float conversions
        // (`toFloat`/`truncate`): all three executors must agree.
        ("float_compare.axi", "1\n"),
        ("float_convert.axi", "3\n"),
    ] {
        let interp = axionc().arg(fixture(fx)).output().unwrap();
        assert!(
            interp.status.success(),
            "{fx} interp: {}",
            String::from_utf8_lossy(&interp.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&interp.stdout),
            expected,
            "{fx} interp"
        );

        let cranelift = axionc()
            .args(["--backend", "cranelift", &fixture(fx)])
            .output()
            .unwrap();
        assert!(
            cranelift.status.success(),
            "{fx} cranelift: {}",
            String::from_utf8_lossy(&cranelift.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&cranelift.stdout),
            expected,
            "{fx} cranelift"
        );

        let llvm = axionc().args(["--release", &fixture(fx)]).output().unwrap();
        assert!(
            llvm.status.success(),
            "{fx} llvm: {}",
            String::from_utf8_lossy(&llvm.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&llvm.stdout), expected, "{fx} llvm");
    }
}

#[test]
fn float_operators_do_not_apply_to_int() {
    // The distinct float operators are type-directed: `Int +. Int` must be
    // rejected by inference (Float and Int are distinct types).
    let out = axionc()
        .args(["--check", &fixture("float_type_mismatch.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success(), "expected a type error");
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(
        text.contains("Float") && text.contains("Int"),
        "expected a Float/Int mismatch, output: {text}"
    );
}

/// Runs `fx` on all three executors (interp, --backend cranelift, --release)
/// and asserts they all print `expected`.
fn agree_across_backends(fx: &str, expected: &str) {
    let interp = axionc().arg(fixture(fx)).output().unwrap();
    assert!(
        interp.status.success(),
        "{fx} interp: {}",
        String::from_utf8_lossy(&interp.stderr)
    );
    assert_eq!(
        String::from_utf8_lossy(&interp.stdout),
        expected,
        "{fx} interp"
    );
    let cl = axionc()
        .args(["--backend", "cranelift", &fixture(fx)])
        .output()
        .unwrap();
    assert!(
        cl.status.success(),
        "{fx} cranelift: {}",
        String::from_utf8_lossy(&cl.stderr)
    );
    assert_eq!(
        String::from_utf8_lossy(&cl.stdout),
        expected,
        "{fx} cranelift"
    );
    let llvm = axionc().args(["--release", &fixture(fx)]).output().unwrap();
    assert!(
        llvm.status.success(),
        "{fx} llvm: {}",
        String::from_utf8_lossy(&llvm.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&llvm.stdout), expected, "{fx} llvm");
}

/// Backend-codegen agreement: run `fx` on both NATIVE backends and assert their stdout is
/// identical. Both now register the SAME runtime (`axion-rt`) — the Cranelift `--dev` JIT via
/// `runtime_symbols()`, the LLVM `--release` path via the linked staticlib — so RUNTIME drift is
/// structurally impossible (the two hand-maintained runtimes that this guard was created for no
/// longer exist; docs/rust-runtime-port.md). What remains worth checking is that the two CODE
/// GENERATORS lower the same program to the same behavior. No hardcoded expected value.
fn native_agree(fx: &str) {
    let cl = axionc()
        .args(["--backend", "cranelift", &fixture(fx)])
        .output()
        .unwrap();
    assert!(
        cl.status.success(),
        "{fx} cranelift: {}",
        String::from_utf8_lossy(&cl.stderr)
    );
    let rel = axionc().args(["--release", &fixture(fx)]).output().unwrap();
    assert!(
        rel.status.success(),
        "{fx} release: {}",
        String::from_utf8_lossy(&rel.stderr)
    );
    let (a, b) = (
        String::from_utf8_lossy(&cl.stdout),
        String::from_utf8_lossy(&rel.stdout),
    );
    assert!(!a.trim().is_empty(), "{fx}: empty output");
    assert_eq!(
        a, b,
        "{fx}: RUNTIME DRIFT — --dev (Rust runtime) {a:?} != --release (C runtime) {b:?}"
    );
}

#[test]
fn runtime_backends_agree() {
    // Both native backends now execute ONE runtime (`axion-rt`), so the runtime-drift this test
    // was created to catch can no longer occur (the second, hand-maintained runtime is gone —
    // C→Rust port complete). Retained as a backend-CODEGEN agreement check: it exercises the
    // deterministic compute ops over broad/edge inputs (int reductions crossing the i8DotI8
    // int32-block boundary, the matvecs with wrapping K, the base-243 codec across byte
    // boundaries) and asserts the Cranelift and LLVM code generators lower them identically.
    for fx in [
        "drift_reductions.axi",
        "drift_matvec.axi",
        "drift_codec.axi",
    ] {
        native_agree(fx);
    }
}

#[test]
fn strict_let_binding_is_shared_not_re_evaluated() {
    // `let x = e in …` must evaluate `e` once (strict / call-by-value): the fixture
    // doubles through a shared binding, so it is O(n); re-evaluating per use would be
    // O(2^n) and hang the interpreter. 2^20 == 1048576 on all three backends.
    agree_across_backends("let_sharing.axi", "1048576\n");
}

#[test]
fn where_local_captures_enclosing_parameter() {
    // A `where`-local referencing an enclosing parameter is lambda-lifted with that
    // parameter threaded in (native) / closed over (interp). Regression: native used
    // to reject it ("variable 'm' not bound in the Core").
    agree_across_backends("where_capture.axi", "99\n");
}

#[test]
fn negative_numeric_literals_fold_across_backends() {
    // Prefix `-` before a numeric literal folds to a negative literal (`-7`, `-3.0`,
    // `-99999999999999999999`); a negative-INT pattern matches. Int/Float/big-Integer all.
    agree_across_backends(
        "neg_literals.axi",
        "-7\n10\n20\n30\n7\n-3\n-99999999999999999999\n",
    );
}

#[test]
fn scientific_and_leading_dot_float_literals() {
    // `1e9`, `2.0E10`, `1.5e-3`, `.5`, and `.5 +. .25` lex as floats; the exponent sign is
    // internal to the token, so it never collides with binary `-`.
    agree_across_backends(
        "float_forms.axi",
        "1000000000\n20000000000\n0.0015\n0.5\n0.75\n",
    );
}

#[test]
fn negative_literal_fold_is_non_breaking() {
    // The fold fires only in PREFIX position: `a - 3` stays subtraction (not `a (-3)`),
    // `f . g` stays compose, `[-1,-2,-3]` reads as negative elements.
    agree_across_backends("neg_nonbreaking.axi", "7\n11\n-6\n");
}

#[test]
fn do_let_binds_pure_values_in_a_do_block() {
    // `let x = e` as a do-statement (no `in`) binds for the rest of the block, interleaved with
    // effectful statements — desugars to `let x = e in <rest>`. Both parsers agree (3 backends).
    agree_across_backends("do_let.axi", "abab\nabab!\n97\n");
}

#[test]
fn parenthesized_blocks_close_at_the_bracket() {
    // Bracket-aware layout: a `)`/`]`/`}` closes an implicit `case`/`do`/`let` block opened inside
    // it, so a parenthesized block parses as a sub-expression (used to force a helper function).
    // Both parsers share `layout::layout`, so the `cst.rs` agreement gate covers both.
    agree_across_backends("layout_paren_case.axi", "4\n6\n10\n11\n12\n");
    agree_across_backends("layout_paren_case_multiline.axi", "1\n2\n3\n");
    agree_across_backends("layout_paren_let.axi", "11\n6\n");
    agree_across_backends("layout_paren_do.axi", "a\nb\n");
}

#[test]
fn explicit_semicolon_separates_block_items() {
    // `;` is a single-line block-item separator (layout turns it into a virtual VSemi): case
    // alternatives, do statements. (`;` directly after a do-`let` is the separate do-let gap.)
    agree_across_backends("layout_semi_case.axi", "z\no\nm\n1\n2\n3\n");
    agree_across_backends("layout_semi_do.axi", "a\nb\nc\nhello\n?\n");
}

#[test]
fn conditional_owned_temp_is_reclaimed_in_any_position() {
    // The #1 flagship gotcha: a heap-producing `if`/`case` NOT in tail position (consumed by a
    // print, a user fn, or producing a container) used to leak its owned temp (AX0911). Now
    // reclaimed on all three backends — verified leak-free by the sanitize LSan gate too.
    agree_across_backends("cond_owned_temp.axi", "ab\n2\n1\n");
}

#[test]
fn prelude_either_and_combinator_batch() {
    // Tier 1.2 prelude growth: Either utilities (fromLeft/fromRight delegate through
    // `either`, sound over heap payloads; lefts/rights/partitionEithers/mapLeft/mapRight),
    // `compare`, `swap`, list `isPrefixOf`/`isSuffixOf`. All three backends agree.
    agree_across_backends(
        "prelude_either_batch.axi",
        "7\n8\n99\nhi\n[1, 3]\n[2, 4]\n([1, 3], [2, 4])\nLeft 107\nRight 108\nLeft 7\nLT\nGT\n(2, 1)\ntrue\ntrue\n",
    );
}

#[test]
fn dropped_effect_where_warns() {
    // AX0920: an effectful value bound in `where` but never used drops its effect
    // silently. The compiler must warn (but still compile — it is a warning, not an
    // error), steering the effect into a strict `do`/`let` sequence.
    let out = axionc()
        .args(["--check", &fixture("dropped_effect_where.axi")])
        .output()
        .unwrap();
    let text = format!(
        "{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(text.contains("AX0920"), "expected AX0920, got: {text}");
    assert!(
        out.status.success(),
        "AX0920 is a warning and must not fail the build"
    );
}

#[test]
fn foreign_calls_are_effects_unless_pure() {
    // Every `foreign` import is effectful unless declared `foreign pure`: an unused `where`
    // binding calling one directly or through a wrapper warns AX0920; a pure one does not.
    // `foreign pure :: …` (no library, `::` next) imports a C function named `pure`.
    let out = axionc()
        .args(["--check", &fixture("ffi_effects.axi")])
        .output()
        .unwrap();
    let text = format!(
        "{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(out.status.success(), "warnings only: {text}");
    assert!(
        text.contains("binding `direct`"),
        "direct foreign call: {text}"
    );
    assert!(
        text.contains("binding `wrapped`"),
        "call through a wrapper: {text}"
    );
    assert!(
        !text.contains("binding `root`"),
        "a pure import must not warn: {text}"
    );
    assert_eq!(text.matches("AX0920").count(), 2, "{text}");
}

#[test]
fn emit_ffi_lists_imports_and_call_sites() {
    // `--emit ffi`: each import with symbol, library, per-argument ownership and effect
    // status, then each mention in user code with its enclosing function. A parameter that
    // shadows an import is not a site; the prelude's own runtime imports are not listed.
    let path = fixture("ffi_effects.axi");
    let out = axionc().args(["--emit", "ffi", &path]).output().unwrap();
    assert!(out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    for want in [
        "imports: 4 (2 pure, 1 never mentioned)",
        "  cputs = puts from libc.so.6 :: borrow String -> Int  effect  sites: 2",
        "  csqrt = sqrt from libm.so.6 :: Float -> Float  pure  sites: 1",
        "  pure = pure from (already loaded) :: Int -> Int  effect  sites: 0",
        "sites: 4",
        &format!("  {path}:11:13  in logLine  cputs (puts)  call"),
        &format!("  {path}:20:14  in main  cabs (labs)  passed as a value"),
        &format!("  {path}:22:14  in main.direct  cputs (puts)  call"),
    ] {
        assert!(text.contains(want), "missing {want:?} in:\n{text}");
    }
    assert!(!text.contains("ax_net_"), "prelude imports leaked:\n{text}");

    // Ownership wrappers are spelled out per argument.
    let aximv = axionc()
        .args(["--emit", "ffi", &example("aximv.axi")])
        .output()
        .unwrap();
    let text = String::from_utf8_lossy(&aximv.stdout);
    assert!(
        text.contains("sdlDestroyTexture = SDL_DestroyTexture from libSDL2.so :: own (Handle Tex) -> Int  effect"),
        "{text}"
    );
    assert!(
        text.contains(":: borrow (Handle Ren) -> borrow (Handle Surf) -> Handle Tex"),
        "{text}"
    );
}

#[test]
fn effects_run_per_occurrence() {
    // The effect model's guarantee: each occurrence of an effectful call runs the
    // effect — they are never coalesced (guarding against a future CSE) or dropped.
    // `tick + tick` references the effectful CAF twice, so the command runs twice and
    // the file gets two bytes on every backend.
    for (label, pre) in [
        ("interp", &[][..]),
        ("cranelift", &["--backend", "cranelift"][..]),
        ("llvm", &["--release"][..]),
    ] {
        let dir = std::env::temp_dir().join(format!("axion_eff_{label}_{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        let f = dir.join("count");
        let _ = std::fs::remove_file(&f);
        let out = axionc()
            .args(pre)
            .arg(fixture("effect_per_occurrence.axi"))
            .env("AXION_EFF_FILE", &f)
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{label}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        let bytes = std::fs::read(&f).unwrap_or_default();
        assert_eq!(
            bytes.len(),
            2,
            "{label}: an effect at two occurrences must run twice, got {bytes:?}"
        );
        let _ = std::fs::remove_dir_all(&dir);
    }
}

#[test]
fn where_bound_capability_lowers_natively() {
    // Regression (#4): a `where`-local calling a capability (`where s = getEnv …`) used
    // to capture the builtin name as a lifted parameter, leaving an unbound `getEnv` in
    // the native IR. All backends must agree ($AXION_WHERE_TEST → the value).
    for (label, pre) in [
        ("interp", &[][..]),
        ("cranelift", &["--backend", "cranelift"][..]),
        ("llvm", &["--release"][..]),
    ] {
        let out = axionc()
            .args(pre)
            .arg(fixture("where_capability.axi"))
            .env("AXION_WHERE_TEST", "hello")
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{label}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "hello", "{label}");
    }
}

#[test]
fn stdout_streams_before_exit_on_all_backends() {
    // The interpreter now streams stdout (not buffered-to-end), so output before an
    // `exitWith` survives — matching native. All backends: the line + exit code 4.
    for (label, pre) in [
        ("interp", &[][..]),
        ("cranelift", &["--backend", "cranelift"][..]),
        ("llvm", &["--release"][..]),
    ] {
        let out = axionc()
            .args(pre)
            .arg(fixture("stdout_before_exit.axi"))
            .output()
            .unwrap();
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "printed before exit\n",
            "{label} stdout"
        );
        assert_eq!(out.status.code(), Some(4), "{label} exit code");
    }
}

#[test]
fn stderr_output_and_nonzero_exit() {
    // §CLI: `ePutStrLn` writes to stderr; `die` writes to stderr and exits non-zero;
    // stdout stays empty. Consistent across all three backends.
    for (label, pre) in [
        ("interp", &[][..]),
        ("cranelift", &["--backend", "cranelift"][..]),
        ("llvm", &["--release"][..]),
    ] {
        let out = axionc()
            .args(pre)
            .arg(fixture("stderr_exit.axi"))
            .output()
            .unwrap();
        let err = String::from_utf8_lossy(&out.stderr);
        assert!(
            err.contains("diagnostic to stderr") && err.contains("fatal: boom"),
            "{label} stderr: {err}"
        );
        assert_eq!(out.status.code(), Some(1), "{label} exit code");
        assert!(out.stdout.is_empty(), "{label} stdout should be empty");
    }
}

#[test]
fn string_literal_case_patterns() {
    // `case s of "one" -> …; other -> …` desugars to an `if`-chain over strCmp; the
    // catch-all binds the scrutinee. 1 + 2*10 + 3*100 + 9*1000 = 9321.
    agree_across_backends("string_case.axi", "9321\n");
}

#[test]
fn str_prelude_helpers() {
    // trim / hasPrefix / hasSuffix / isDigit / readInt / dirName / baseName / && / ||.
    agree_across_backends(
        "str_helpers.axi",
        "2\ntrue\ntrue\ntrue\nJust 42\nNothing\na/b\nc\nfalse\ntrue\n",
    );
}

#[test]
fn string_case_without_catchall_is_rejected() {
    // AX0204: string patterns are never exhaustive without a catch-all.
    let out = axionc()
        .args(["--check", &fixture("string_case_no_catchall.axi")])
        .output()
        .unwrap();
    let text = format!(
        "{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(text.contains("AX0204"), "expected AX0204, got: {text}");
    assert!(!out.status.success(), "AX0204 is an error");
}

#[test]
fn or_pattern_misuse_is_rejected() {
    for (fx, code) in [
        ("or_pattern_binders_reject.axi", "AX0100"),
        ("or_pattern_binder_type_reject.axi", "AX0200"),
        ("or_pattern_param_reject.axi", "AX0100"),
        ("nested_string_pattern_reject.axi", "AX0204"),
    ] {
        for args in [vec!["--check"], vec!["--release"]] {
            let path = fixture(fx);
            let out = axionc().args(&args).arg(&path).output().unwrap();
            let text = format!(
                "{}{}",
                String::from_utf8_lossy(&out.stdout),
                String::from_utf8_lossy(&out.stderr)
            );
            assert!(
                text.contains(code) && !out.status.success() && !text.contains("panicked"),
                "{fx} {args:?}: expected {code}, got: {text}"
            );
        }
    }
}

#[test]
fn comparison_operators_le_and_ge() {
    // `<=`/`>=` are defined in the prelude via the `Ord` method `le` and reach it
    // through the user-operator→application desugaring, so they are polymorphic over
    // every `Ord` type (Int/Float/String and `deriving Ord`) and parse at precedence 4.
    agree_across_backends("compare_ops.axi", "6\n");
}

#[test]
fn nullary_toplevel_caf_is_called_by_reference() {
    // A bare reference to a nullary top-level binding is a zero-arg call, not a free
    // variable. Regression: native used to reject it ("variable 'x' not bound").
    agree_across_backends("toplevel_caf.axi", "42\n");
}

#[test]
fn rsa_modexp_round_trips_on_all_backends() {
    // Capstone: textbook RSA over arbitrary-precision Integer with the private key
    // derived in-language (extended-Euclid modular inverse). Jointly exercises strict
    // `let` sharing, `where`-capture of an enclosing param, nullary CAF references, a
    // param shadowing a same-named CAF, and bignum ×/div/mod/==. Decrypt∘encrypt = 42.
    agree_across_backends(
        "rsa_modexp.axi",
        "2753\n1000000016000000063\n648946405777194593\n42\n",
    );
}

#[test]
fn integer_literal_patterns_match_by_bignum() {
    // Num-polymorphic literal patterns at Integer (`fib 0`/`fib 1`, `case n of 0 ->`)
    // match by arbitrary-precision equality on all backends. Regression: native used
    // to compare the boxed pointer to an i64 (never matched → wrong result / infinite
    // recursion). fib 30 = 832040, classify 0 = 100, classify 21 = 42.
    agree_across_backends("integer_literal_pattern.axi", "832040\n100\n42\n");
}

#[test]
fn derived_show_parenthesizes_compound_arguments() {
    // Derived `Show` wraps a constructor-with-args in parens via the `showArg`
    // method, so nested terms are unambiguous. Regression: previously
    // `Node (Node Leaf 1 Leaf) …` printed as `Node Node Leaf 1 Leaf …`.
    agree_across_backends(
        "derive_show_nested.axi",
        "Node (Node Leaf 1 Leaf) 2 (Node Leaf 3 Leaf)\n",
    );
}

#[test]
fn derived_show_nested_parametric_instantiation_compiles_native() {
    // A derived method used at a NESTED parametric type (`show (Some (Some 3))` at
    // `Option (Option Int)`) monomorphizes natively: the outer spec
    // `show$Option$Option$Int` is seeded with the FULL element-type key (`Option$Int`,
    // not just the head `Option`), and the inner parametric method `showArg$Option$Int`
    // is materialized transitively. Regression: only the flat `show$Option$Int` was
    // seeded, so the outer spec was missing and `main` fell out of the native subset.
    agree_across_backends(
        "derive_show_nested_param.axi",
        "Some (Some 3)\nSome (Some (Some true))\n",
    );
}

#[test]
fn unused_linear_param_is_reclaimed() {
    // An owned `%1` parameter a function never uses is dropped at the function
    // entry (Auto-Drop), not leaked. Regression: the use-driven drop insertion had
    // no last-use to hang the drop on, so `consume xs = 0` left `xs` un-dropped —
    // a total leak (N allocs, 0 frees). Leak-freedom pinned by the LSan gate.
    agree_across_backends("unused_linear_param_reclaim.axi", "0\n");
}

#[test]
fn generic_container_reclaims_heap_elements() {
    // A `case` on a concrete `Lst Box` value reclaims the element and recursive-spine
    // field drops via the monomorphic destructor `axion_drop_Lst$Box` (resolved from
    // the scrutinee's concrete key), not the generic `axion_drop_Lst` that leaked the
    // `Box` payloads. `Lst Int` still does not deep-drop its scalars (no corruption).
    // Leak-freedom pinned by `native_runtime_is_leak_free_under_lsan`.
    agree_across_backends("poly_element_reclaim.axi", "1\n");
}

#[test]
fn refutable_and_constructor_clause_heads_compile_natively() {
    // A refutable single-clause head (`fromJust (Just x) = x`) and constructor patterns across
    // several clauses (`fj Nothing = 0; fj (Just x) = x`): natively each head is tested before
    // it is taken apart, the clauses in order (these used to be interpreter-only, after a silent
    // miscompile that always took clause 0).
    agree_across_backends("refutable_head.axi", "5\n");
    agree_across_backends("multiclause_con_head.axi", "5\n");
    // constructor, nested, tuple, literal and Bool heads; guards; a where-local; Bool `case`s
    agree_across_backends(
        "clause_heads.axi",
        "2\n-3\n12\n310\n123\n2130\n15\nbig circle,circle,square,rect,dot\n7\n",
    );
}

#[test]
fn a_getter_called_on_one_branch_compiles_natively() {
    // `pick b r = if b then getName r else "x"`: a getter's result (a field of the borrowed
    // argument) on one branch, an owned value on the other. The getter's result is copied on its
    // branch so every path returns an owned value; natively this used to be refused (AX0910) —
    // directly, through a wrapper getter, in a `case`, and for container and Integer fields.
    agree_across_backends(
        "getter_in_branch.axi",
        "abcx\nabcy\nabconeabc!\ninnerfresh\n427\nabc\n",
    );
}

#[test]
fn a_getter_borrows_its_argument_so_it_can_be_called_twice() {
    // a getter of a container field, a getter-in-a-branch and a getter over a generic field,
    // each called twice on one value (these used to be inferred as consuming it: AX0001)
    agree_across_backends("getter_reuse.axi", "innerinner\ninnerfresh\njj\ninner\n");
}

#[test]
fn a_call_no_clause_matches_fails_natively_as_in_the_interpreter() {
    // a partial function called outside its clauses, a guard that does not hold, a literal
    // chain with no catch-all: the same run-time error and exit status on every backend, after
    // the output printed so far
    let dir = std::env::temp_dir().join(format!("axion_nomatch_{}", std::process::id()));
    let _ = std::fs::create_dir_all(&dir);
    for (tag, src, msg) in [
        (
            "head",
            "first :: List Int -> Int\nfirst (Cons x _) = x\n\nmain :: IO ()\nmain = do\n  \
             putStrLn (showInt (first [7, 8]))\n  putStrLn (showInt (first []))\n",
            "axion: no clause of 'first' matched the arguments",
        ),
        (
            "guard",
            "sign :: Int -> Int\nsign n\n  | n > 0 = 1\n  | n < 0 = 0 - 1\n\nmain :: IO ()\n\
             main = do\n  putStrLn (showInt (sign 5))\n  putStrLn (showInt (sign 0))\n",
            "axion: no guard was true",
        ),
        (
            "literal",
            "name :: Int -> String\nname 0 = \"zero\"\nname 1 = \"one\"\n\nmain :: IO ()\n\
             main = do\n  putStrLn (name 1)\n  putStrLn (name 2)\n",
            "axion: no clause of 'name' matched the arguments",
        ),
    ] {
        let p = dir.join(format!("{tag}.axi"));
        std::fs::write(&p, src).unwrap();
        for backend in [&[][..], &["--backend", "cranelift"][..]] {
            let out = axionc().args(backend).arg(&p).output().unwrap();
            let stdout = String::from_utf8_lossy(&out.stdout);
            let stderr = String::from_utf8_lossy(&out.stderr);
            // exit status 1 on every backend (natively no abort signal)
            assert_eq!(
                out.status.code(),
                Some(1),
                "{tag} {backend:?}: {stdout}{stderr}"
            );
            assert!(stderr.contains(msg), "{tag} {backend:?}: {stderr}");
            assert_eq!(stdout.lines().count(), 1, "{tag} {backend:?}: {stdout}");
        }
    }
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn single_clause_head_pattern_destructures_natively() {
    // A single-clause function may destructure a `Con`/`Tuple` parameter in its
    // head (`label (Named s k) = …`); the field variables must be bound in native
    // Core. Regression: the multi-clause `if`-chain desugar bound only `Var` params,
    // so the fields were left unbound → "variable not bound" on cranelift/llvm.
    agree_across_backends("head_pattern_destructure.axi", "hi!\n42\n17\n");
}

#[test]
fn conditionally_escaping_owned_param_is_reclaimed() {
    // A `headOr`/`getOrElse`-shaped function returns its owned heap default in one
    // `case` arm (escapes) but leaves it dead in another, where the main
    // reclamation's branch-insensitive escape set never dropped it (a leak).
    // `reclaim_cond_escape` drops it in the arm where its name is absent — no leak,
    // no double-free. (Leak-freedom pinned by `native_runtime_is_leak_free_under_lsan`.)
    agree_across_backends("cond_escape_reclaim.axi", "1\n8\n");
}

#[test]
fn native_strings_are_reclaimed_not_leaked() {
    // Native strings carry a size-header (§tc): heap strings (show/strAppend, via
    // axion_alloc) have a nonzero header, static literals a zero header, so
    // `axion_str_drop` frees the former and skips the latter — every String
    // reclaimed once, no double-free of a literal's rodata. (Leak-freedom is pinned
    // by `native_runtime_is_leak_free_under_lsan`.)
    agree_across_backends(
        "string_reclaim.axi",
        "literal\nhi bob\n10000\nconst\nyes\nhi 5\nhi 4\nhi 3\nhi 2\nhi 1\n",
    );
}

#[test]
fn consume_inferred_returned_element_is_not_double_freed() {
    // A monomorphic `head`-like function returning an extracted heap element gets
    // its `List Box` param inferred `%1`, so the caller does not free the returned
    // element (which aliases the list). Regression: this double-freed on native
    // (SIGABRT) when the param was treated as a borrow. All backends agree on 5.
    agree_across_backends("consume_returns_element.axi", "5\n");
}

#[test]
fn where_local_aliasing_result_is_not_reclaimed() {
    // Safety: a `where`-local that returns an element of its borrowed argument must
    // NOT be treated as a pure borrow — otherwise the parent frees the list and the
    // returned element is double-freed. The heap result disqualifies it; all
    // backends must agree on 5 (native would abort on a double-free).
    agree_across_backends("where_alias_returns_element.axi", "5\n");
}

#[test]
fn stream_fusion_agrees_across_backends() {
    // `--fuse` rewrites `consume (range lo hi)` → `rangeFused lo hi step base`.
    // Regression: (a) the lifted step is a closure (env-first ABI) — without
    // this the Cranelift JIT reads the env as the first arg and returns
    // garbage; (b) the consumer's binder and continuation survive (the fused
    // call must not clobber the rest of the program); (c) `foldr` passes the
    // user's closure through instead of synthesizing `+`; (d) `null`'s nil
    // base is `True`, so an empty range reads `True`. All backends must agree
    // with the unfused result (804) under `--fuse`.
    let fx = fixture("fuse_consumers.axi");
    let variants: [(&str, &[&str]); 3] = [
        ("interp", &[]),
        ("cranelift", &["--backend", "cranelift"]),
        ("llvm", &["--release"]),
    ];
    for (label, extra) in variants {
        let out = axionc()
            .arg("--fuse")
            .args(extra)
            .arg(&fx)
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "--fuse {label}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "804\n",
            "--fuse {label}"
        );
    }
    // the Δ coherence guard must accept the fused Core (a pass that rewrites the
    // Core keeps the emitted drops in agreement with the front-end DropPoints).
    let out = axionc()
        .args([
            "--fuse",
            "--check-coherence",
            &fixture("fuse_consumers.axi"),
        ])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "--fuse --check-coherence: {}",
        String::from_utf8_lossy(&out.stderr)
    );
}

#[test]
fn drop_view_agrees_across_backends() {
    // Regression for the `drop` view aliasing: `drop n xs` returns cells
    // shared with `xs` (the `n < 1` arm returns `Cons y ys`, reusing the
    // input), but the caller used to free the input — `xs` is only case-read
    // in the lowered Core, so it was classified as a pure borrow — and the
    // result's destructor double-freed the shared suffix. The fix moves the
    // view argument at the call (like `append`'s second list, whose `ys`
    // param reaches a recursive call): the caller relinquishes the input,
    // the result's destructor reclaims the shared suffix, and the dropped
    // prefix leaks conservatively. All backends must agree on 180
    // (51 + 63 + 66); the Δ coherence guard must accept the moved argument.
    let fx = fixture("drop_view.axi");
    let variants: [(&str, &[&str]); 3] = [
        ("interp", &[]),
        ("cranelift", &["--backend", "cranelift"]),
        ("llvm", &["--release"]),
    ];
    for (label, extra) in variants {
        let out = axionc().args(extra).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{label}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "180\n", "{label}");
    }
    let out = axionc()
        .args(["--check-coherence", &fixture("drop_view.axi")])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "--check-coherence: {}",
        String::from_utf8_lossy(&out.stderr)
    );
}

#[test]
fn num_class_unifies_arithmetic_over_int_and_float() {
    // built-in `Num`: the plain operators `+ - *` work on Float (no `+.`),
    // resolved by inference and rewritten to the dotted form for the backends.
    agree_across_backends("num_float_plain.axi", "7.5\n");
    // a `Num a =>` function specializes to both Int (`sq$Int`) and Float
    // (`sq$Float`, with `*` → `*.`): sq 3.0 + sq 2.0 = 13.
    agree_across_backends("num_poly.axi", "13\n");
}

#[test]
fn float_math_builtins_agree_across_backends() {
    // sqrt/floor/abs (Float -> Float) via Cranelift IEEE instructions / LLVM
    // intrinsics. The irrational `sqrt 2.0` also checks that --release prints the
    // shortest round-tripping decimal (like interp/Cranelift), not lossy `%g`.
    agree_across_backends("float_sqrt.axi", "1.4142135623730951\n");
    // floor 3.7 + abs (0.0 - 5.5) = 3.0 + 5.5 = 8.5
    agree_across_backends("float_floor_abs.axi", "8.5\n");
}

#[test]
fn deriving_eq_and_ord_generate_structural_instances() {
    // `deriving (Eq)` / `deriving (Eq, Ord)` synthesize structural instances
    // (nested `case`), agreeing across interp/cranelift/llvm.
    // eq (Rect 2 3) (Rect 2 3) = True; eq (Circle 1) (Rect 0 0) = False → False.
    agree_across_backends("derive_eq.axi", "false\n");
    // le Red Blue = True; maxOr [..] = Blue; le Blue Blue = True → True.
    agree_across_backends("derive_ord.axi", "true\n");
}

#[test]
fn non_exhaustive_case_is_rejected_ax0202() {
    // a `case` on a data type must cover every constructor (or have a wildcard).
    let out = axionc()
        .args(["--check", &fixture("exhaustive_missing.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success(), "expected AX0202");
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(
        text.contains("AX0202") && text.contains("Blue"),
        "expected AX0202 naming Blue, output: {text}"
    );
    // the exhaustive version compiles.
    let ok = axionc()
        .args(["--check", &fixture("exhaustive_ok.axi")])
        .output()
        .unwrap();
    assert!(
        ok.status.success(),
        "exhaustive_ok should compile: {}",
        String::from_utf8_lossy(&ok.stdout)
    );
}

#[test]
fn redundant_pattern_after_catch_all_warns_ax0203() {
    // an arm after a wildcard is unreachable → AX0203 (a warning, still compiles).
    let out = axionc()
        .args(["--check", &fixture("exhaustive_redundant.axi")])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "AX0203 is a warning, should still compile"
    );
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(text.contains("AX0203"), "expected AX0203, output: {text}");
}

#[test]
fn nullary_enum_constructors_are_unboxed() {
    // an all-nullary `data` (a C-like enum) is represented by immediate tags —
    // no heap allocation. The result agrees across the three executors, and the
    // Cranelift heap counters prove zero allocations.
    agree_across_backends("enum_unboxed.axi", "1\n");
    let out = axionc()
        .args(["--backend", "cranelift", &fixture("enum_unboxed.axi")])
        .env("AXION_HEAP_STATS", "1")
        .output()
        .unwrap();
    let stats = String::from_utf8_lossy(&out.stderr);
    assert!(
        stats.contains("0 allocs"),
        "expected zero allocations for an enum program, got: {stats}"
    );
}

#[test]
fn nullary_constructors_of_mixed_types_are_unboxed() {
    // in a mixed sum type (some nullary, some with fields), the nullary
    // constructors are tagged immediates — no allocation — while the others stay
    // heap pointers. `Nothing` here never allocates; the low-bit-guarded free /
    // deep-drop keeps it memory-safe (see the sanitizer gate).
    agree_across_backends("mixed_unboxed.axi", "5\n");
    let out = axionc()
        .args(["--backend", "cranelift", &fixture("mixed_unboxed.axi")])
        .env("AXION_HEAP_STATS", "1")
        .output()
        .unwrap();
    let stats = String::from_utf8_lossy(&out.stderr);
    assert!(
        stats.contains("0 allocs"),
        "expected zero allocations (nullary immediates), got: {stats}"
    );
}

#[test]
fn string_and_list_concat_run_natively() {
    // `++` is type-directed: on String it resolves to native concatenation
    // (`strAppend`/axion_strcat), on lists it stays the prelude's `append`.
    // Both agree across interp/cranelift/llvm (String `++` used to SIGSEGV
    // natively).
    agree_across_backends("str_concat.axi", "n=42!\n");
    agree_across_backends("list_concat.axi", "10\n");
}

#[test]
fn deriving_show_renders_constructors_and_fields() {
    // `deriving (Show)` renders the constructor name then each field via `show`
    // (native string concat `strAppend`), agreeing across the three executors.
    agree_across_backends("derive_show_enum.axi", "Green\n");
    agree_across_backends("derive_show.axi", "Rect 2 3\n");
}

#[test]
fn trit_enum_is_a_prelude_ternary_sum_type() {
    // Trit (spec §10.A) is an ordinary N=3 sum type in the prelude: a
    // value-selecting `case` maps the three variants to their ternary weights
    // (-1/0/+1) and sums to 0, branchless, agreeing across the three executors.
    agree_across_backends("trit_enum.axi", "0\n");
}

#[test]
fn deriving_works_for_parametric_types() {
    // `deriving` on a parametric type generates constrained instances
    // (`instance Eq a => Eq (Maybe a)`); a use at a concrete element specializes
    // the impl (`show$Maybe$Color`, inner `show` → `show$Color`) and runs
    // natively, agreeing across the three executors — including nesting.
    agree_across_backends("derive_parametric.axi", "Some Green\n");
    agree_across_backends("derive_parametric_ord.axi", "true\n");
}

#[test]
fn main_bool_prints_natively() {
    // `main :: Bool` prints `true`/`false` on all three executors (the native
    // backends print an i64 0/1 by selecting the two string constants), matching
    // the interpreter — no `if … then 1 else 0` workaround needed.
    agree_across_backends("bool_true.axi", "true\n");
    agree_across_backends("bool_false.axi", "false\n");
}

#[test]
fn ord_class_unifies_comparisons_over_int_and_float() {
    // built-in `Ord`: the plain comparisons `== < >` work on Float (no `<.`),
    // resolved by inference and rewritten to the dotted form for the backends.
    agree_across_backends("ord_float_compare.axi", "1\n");
    // an `Ord a =>` function specializes to Float (`maxOf$Float`, `<` → `<.`):
    // maxOf 3.0 5.0 + maxOf 1.0 2.0 = 5.0 + 2.0 = 7.
    agree_across_backends("ord_poly.axi", "7\n");
    // the prelude's `Ord` (maxOr / le) now has a Float instance — le is defined
    // via `<`/`==`, which are unified: maxOr 0.0 [3.0,7.0,2.0] = 7.
    agree_across_backends("ord_prelude_float.axi", "7\n");
}

#[test]
fn num_arithmetic_does_not_mix_int_and_float() {
    // `Num` does not coerce: `Int + Float` stays a type error (no implicit
    // conversion — use `toFloat`/`truncate`).
    let out = axionc()
        .args(["--check", &fixture("num_mixed_mismatch.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success(), "expected a type error");
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(
        text.contains("Int") && text.contains("Float"),
        "expected an Int/Float mismatch, output: {text}"
    );
}

#[test]
fn connect_worker_to_worker_runs_on_all_backends() {
    // §9 worker↔worker: `connect prod cons` runs a producer + consumer on the two ends of ONE
    // channel — the producer sends 42 DIRECTLY to the consumer (peer-to-peer, not via `main`) — and
    // returns the consumer's result. Deadlock-free by construction; identical on all three backends.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = example("connect.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "connect should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "42\n", "{backend:?}");
    }
}

#[test]
fn pipe3_worker_chain_runs_on_all_backends() {
    // §9 worker↔worker CHAIN: `pipe3 prod relay cons` is the N=3 generalization of `connect` — a
    // producer sends 20 to a relay, which doubles it and sends 40 to a consumer, which returns it.
    // Data flows worker→worker→worker (the relay holds two endpoints); deadlock-free by construction
    // (linear chain, rank = position). Identical on interp, cranelift, and llvm.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = example("pipe3.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "pipe3 should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "40\n", "{backend:?}");
    }
}

#[test]
fn readkey_reads_raw_bytes_on_all_backends() {
    // readKey reads ONE raw byte per call (no Enter). On a pipe it degrades to a plain 1-byte read,
    // so feeding "xy" yields two keypresses; readkey_sanitize.axi echoes both → "xy". Identical on
    // interp, cranelift, and llvm; each returned key is a fresh heap String consumed by putStr.
    use std::io::Write;
    use std::process::Stdio;
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("readkey_sanitize.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let mut child = axionc()
            .args(&args)
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .spawn()
            .unwrap();
        child.stdin.take().unwrap().write_all(b"xy").unwrap();
        let out = child.wait_with_output().unwrap();
        assert!(
            out.status.success(),
            "readKey should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "xy", "{backend:?}");
    }
}

#[test]
fn readkeytimeout_reads_raw_bytes_on_all_backends() {
    // readKeyTimeout reads ONE raw byte per call, waiting up to N ms. On a pipe the bytes are
    // already available so a 1000 ms timeout returns at once; feeding "xy" yields two keypresses →
    // readkeytimeout_sanitize.axi echoes both → "xy". Identical on interp, cranelift, and llvm.
    use std::io::Write;
    use std::process::Stdio;
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("readkeytimeout_sanitize.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let mut child = axionc()
            .args(&args)
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .spawn()
            .unwrap();
        child.stdin.take().unwrap().write_all(b"xy").unwrap();
        let out = child.wait_with_output().unwrap();
        assert!(
            out.status.success(),
            "readKeyTimeout should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "xy", "{backend:?}");
    }
}

#[test]
fn chr_builds_bytes_on_all_backends() {
    // chr n = the byte n as a 1-char String (inverse of charAt), for building ANSI in-language.
    // chr_sanitize.axi prints "A" (65) then ESC (27) + "[2J"; assert the exact bytes on every backend.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("chr_sanitize.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "chr should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(out.stdout, b"A\x1b[2J", "{backend:?}");
    }
}

#[test]
fn char_hex_escape_lexes_on_all_backends() {
    // Regression: `'\xNN'` char literals. The lexer's char regex once rejected the 4-char `\xNN` escape,
    // so `'\x1b'` matched no token and the stray quotes sent the CST parser's lambda recovery into an
    // infinite loop (compiler hung). '\x1b'==27, '\x41'==65, '\x61'==97 — identical to the string `"\xNN"`.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("char_hex_escape.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "char_hex_escape should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(out.stdout, b"27 65 97", "{backend:?}");
    }
}

#[test]
fn malformed_lambda_errors_without_hanging() {
    // Regression: `(\x)` — a lambda with a parameter but no `->` — used to spin the CST recovery loop
    // forever (the real root of the `'\xZZ'`/`'\x1b'` hang). It must now FAIL to compile, promptly.
    let dir = std::env::temp_dir().join(format!("axfm_lamhang_{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    let f = dir.join("lam.axi");
    std::fs::write(&f, "main :: IO ()\nmain = putStr (\\x)\n").unwrap();
    let out = axionc().arg(&f).output().unwrap();
    assert!(
        !out.status.success(),
        "malformed lambda `(\\x)` must be a clean error, not hang"
    );
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn readdir_typed_classifies_on_all_backends() {
    // `readDirTyped path` → `<code><name>` per entry, code d(ir)/l(ive link)/b(roken link)/x(ec)/f(ile),
    // computed natively (readdir d_type + one metadata read, no `ls`/`stat` fork). Must be identical on
    // interp/cranelift/llvm (the oracle). Builds a known tree in a temp dir and asserts the sorted output.
    use std::os::unix::fs::PermissionsExt;
    let dir = std::env::temp_dir().join(format!("axfm_rdt_{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    // The entries live in `w/`; the `.axi` source lives in `dir` (NOT inside `w`), so reading `w`
    // sees exactly the five entries and not the source file itself.
    let w = dir.join("w");
    std::fs::create_dir_all(w.join("adir")).unwrap();
    std::fs::write(w.join("bfile.txt"), "").unwrap();
    let exe = w.join("cexec");
    std::fs::write(&exe, "#!/bin/sh\n").unwrap();
    std::fs::set_permissions(&exe, std::fs::Permissions::from_mode(0o755)).unwrap();
    std::os::unix::fs::symlink("bfile.txt", w.join("dlink")).unwrap();
    std::os::unix::fs::symlink("nonexistent", w.join("ebroken")).unwrap();
    let src = dir.join("rdt.axi");
    std::fs::write(
        &src,
        format!(
            "main :: IO ()\nmain = putStr (readDirTyped \"{}\")\n",
            w.display()
        ),
    )
    .unwrap();
    let fx = src.to_string_lossy().into_owned();
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "readDirTyped should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        // Output is NAME-sorted by the primitive: adir, bfile.txt, cexec, dlink, ebroken.
        let lines: Vec<&[u8]> = out.stdout.split(|&b| b == b'\n').collect();
        assert_eq!(
            lines,
            vec![
                &b"dadir"[..],
                &b"fbfile.txt"[..],
                &b"xcexec"[..],
                &b"ldlink"[..],
                &b"bebroken"[..],
            ],
            "{backend:?}"
        );
    }
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn local_shadowing_global_is_not_miscompiled() {
    // Regression (scope-unaware-lowering class, cf. the `eta_expand` name-collision bug): a
    // function-typed LOCAL parameter `f` shadows a top-level `f` of DIFFERENT arity and is
    // over-applied relative to the global's arity. The over-application split and `call_named`
    // must treat `f` as the local closure (indirect call), not the global `f` — otherwise native
    // calls the wrong function at the wrong arity (cranelift errored, llvm emitted garbage) while
    // the interpreter was correct, so only a 3-backend cross-check catches it. Must print 30 on all.
    let dir = std::env::temp_dir().join(format!("axfm_shadow_{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    let f = dir.join("shadow.axi");
    std::fs::write(
        &f,
        "f :: Int -> Int\n\
         f x = x + 100\n\
         use :: (Int -> Int -> Int) -> Int\n\
         use f = f 10 20\n\
         add :: Int -> Int -> Int\n\
         add a b = a + b\n\
         main :: IO ()\n\
         main = putStr (showInt (use add))\n",
    )
    .unwrap();
    let fx = f.to_string_lossy().into_owned();
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "local-shadowing program should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(out.stdout, b"30", "{backend:?}");
    }
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn local_shadowing_global_in_captures_is_not_miscompiled() {
    // Regression (scope-unaware capture-filtering, same class as above): a lambda / a `where`-local
    // CAPTURES an enclosing param `g` that shadows a top-level CAF `g = 99`. The capture filter must
    // keep `g` (it is a lexical local), and the lifted body must treat `g` as a param — not resolve
    // the global 99. Both `outer 5` must be 6, not 100. Native (cranelift + llvm) once gave 100 while
    // the interpreter gave 6, so only the 3-backend oracle cross-check catches it.
    let dir = std::env::temp_dir().join(format!("axfm_shadcap_{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    for (label, src) in [
        // lambda captures the shadowing param
        (
            "lam",
            "g :: Int\n\
             g = 99\n\
             outer :: Int -> Int\n\
             outer g = (\\y -> g + y) 1\n\
             main :: IO ()\n\
             main = putStr (showInt (outer 5))\n",
        ),
        // `where`-local captures the shadowing param
        (
            "where",
            "g :: Int\n\
             g = 99\n\
             outer :: Int -> Int\n\
             outer g = h\n  where h = g + 1\n\
             main :: IO ()\n\
             main = putStr (showInt (outer 5))\n",
        ),
    ] {
        let f = dir.join(format!("{label}.axi"));
        std::fs::write(&f, src).unwrap();
        let fx = f.to_string_lossy().into_owned();
        for backend in [
            vec!["--backend", "interp"],
            vec!["--backend", "cranelift"],
            vec!["--release"],
        ] {
            let mut args = backend.clone();
            args.push(&fx);
            let out = axionc().args(&args).output().unwrap();
            assert!(
                out.status.success(),
                "{label} shadow-capture should run ({backend:?}): {}",
                String::from_utf8_lossy(&out.stderr)
            );
            assert_eq!(out.stdout, b"6", "{label} {backend:?}");
        }
    }
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn prelude_view_name_as_param_stays_native() {
    // Regression (scope-unaware native-candidacy, found by the fuzzer's shadow generator): a
    // parameter named after a prelude VIEW function (`take`/`drop`/`lookup`) was counted by
    // `body_refs` as a reference to that non-native prelude function, so the enclosing fn — and
    // transitively `main` — was pruned from native lowering (codegen then failed: "'main' must be
    // a native function … with no parameters"). The param shadows the prelude name; all three
    // backends must run and agree (`fn0 take = take + 7; fn0 3` == 10).
    let dir = std::env::temp_dir().join(format!("axfm_viewparam_{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    for nm in ["take", "drop", "lookup"] {
        let f = dir.join(format!("{nm}.axi"));
        std::fs::write(
            &f,
            format!("fn0 :: Int -> Int\nfn0 {nm} = {nm} + 7\nmain :: IO ()\nmain = putStr (show (fn0 3))\n"),
        )
        .unwrap();
        let fx = f.to_string_lossy().into_owned();
        for backend in [
            vec!["--backend", "interp"],
            vec!["--backend", "cranelift"],
            vec!["--release"],
        ] {
            let mut args = backend.clone();
            args.push(&fx);
            let out = axionc().args(&args).output().unwrap();
            assert!(
                out.status.success(),
                "param named `{nm}` should stay native ({backend:?}): {}",
                String::from_utf8_lossy(&out.stderr)
            );
            assert_eq!(out.stdout, b"10", "{nm} {backend:?}");
        }
    }
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn cond_temp_reclaim_runs_on_all_backends() {
    // Regression for the conditional-owned-temp reclaimer fix: `strAppend "x" (if c then up s else
    // dn s)` — an all-heap-arm `if` TEMP consumed downstream — is reclaimed (was a leak → the fff
    // tail-position workaround). Prints "xHIHI" identically on interp, cranelift, and llvm.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("cond_temp_reclaim.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "cond_temp_reclaim should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "xHIHI", "{backend:?}");
    }
}

#[test]
fn shortcircuit_bool_ops_on_all_backends() {
    // `&&`/`||` are short-circuit (desugar to a lazy `if`): shortcircuit.axi guards a `100 div 0`
    // behind a false `&&` / true `||`, so the dead div never runs (strict would be a runtime
    // error), and checks the truth table. Prints "ok" identically on interp, cranelift, llvm.
    for backend in [
        vec!["--backend", "interp"],
        vec!["--backend", "cranelift"],
        vec!["--release"],
    ] {
        let fx = fixture("shortcircuit.axi");
        let mut args = backend.clone();
        args.push(&fx);
        let out = axionc().args(&args).output().unwrap();
        assert!(
            out.status.success(),
            "shortcircuit should run ({backend:?}): {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), "ok\n", "{backend:?}");
    }
}

/// Shapes the axmpv flagship hit (`axmpv_regressions.axi`): `div`/`mod` applied as functions and
/// truncated (C) `mod` semantics; a non-owned param passed to a closure from a `List` of callback
/// records; a user call's result returned on one branch only; an owned record updated by copy on
/// one branch. And a by-copy update whose base dies before its result
/// (`record_update_base_dies_first.axi`). Same answers on every backend.
#[test]
fn axmpv_regressions_agree_on_every_backend() {
    let cases = [
        (
            "axmpv_regressions.axi",
            "2,1,1 -2,-1,-1 -2,1,1 2,-1,-1\n1/6/x 2/3/x 1/3/x\nad\n7/2/y 9/2/z\n12 4\n0/1/kept 2 6\n",
        ),
        ("record_update_base_dies_first.axi", "9\n"),
        ("buffer_borrow_one_branch.axi", "1 9\n"),
        ("nested_mixed_cond.axi", "x d5x offx\n<neg><zero><one1><many>\n"),
        ("sharing_regressions.axi", "15 3 0\n7 10 18 21\n22 10 9\n"),
        ("closure_live_moves.axi", "4\n15\n23\n41\n"),
        (
            "bitwise.axi",
            "1193046\n18\n86\n6\n14\n-4\n2\n-9223372036854775808\n-6\n",
        ),
        ("bitwise_user_xor.axi", "yes\nno\n"),
        (
            "bits_complement_popcount.axi",
            "-1\n-6\n5\n0\n3\n1\n64\n1\n56\n4\n",
        ),
        ("bits_user_complement.axi", "99\n3\n"),
        ("bits_user_ops_prelude.axi", "n\ny\n2\n"),
        (
            "nested_borrowed_embed.axi",
            "1\n3\nn5<dot>\nn4<n5<dot>>\n2\nn88\n",
        ),
        ("view_arm_owned_scrutinee.axi", "3\n"),
        (
            "let_local_functions.axi",
            "13\n13\np:odd\nq:even\nzero,small,big\n36\n30\n47\n13\n11 12 \n9\n42\n",
        ),
        (
            "local_function_ownership.axi",
            "4\nx/x,y,.\nnone/.\nzerotgtg!\nzeroqrqr!\nzap,q,.\n",
        ),
        (
            "lambda_local_functions.axi",
            "36\n36\n18\n306\n101\nt1:a,t1:bb,t1:c,.\n<u2a>,<u2bb>,<u2c>,.\nv3,bb,v3,.\n2056\na<q>q<q>\n",
        ),
        (
            "tuple_accessors_borrow.axi",
            "bb,ccc,.\na!,bb!,ccc!,.\n6\nxy:4xy\n1\n7vw\n42\n9!\n",
        ),
        (
            "accessor_keeps_arg.axi",
            "5\n6\n18\nalpha\nalpha!\n2\nhi\nhi?\nq\nqzero\n",
        ),
        (
            "or_patterns.axi",
            "2\n17\nsmall\nother\nother\nab\nzz\nbo\nal\nanon\ncorner\nfar\n35\n77\n",
        ),
        (
            "nested_patterns_native.axi",
            "24\ntwo zeros\nzero first\nzero second\none 9\nother 3\nother 0\nab+cd\nsolo\nnone\ny=5\n4x\n-\ncircle sun\nbox\n?\nonly\n2\n104\n",
        ),
    ];
    for (name, want) in cases {
        let fx = fixture(name);
        for flags in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
            let out = axionc().args(&flags).arg(&fx).output().unwrap();
            assert!(
                out.status.success(),
                "{name} {flags:?}: {}",
                String::from_utf8_lossy(&out.stderr)
            );
            assert_eq!(
                String::from_utf8_lossy(&out.stdout),
                want,
                "{name} {flags:?}"
            );
        }
    }
}

/// A diagnostic inside an IMPORTED module names that module's file and line — it used to be
/// rendered against the importing file (`Main.axi:2:…` with a column past the end of the line).
#[test]
fn diagnostics_in_an_imported_module_name_its_own_file() {
    let dir = std::env::temp_dir().join(format!("axion_moddiag_{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    std::fs::write(
        dir.join("Lib.axi"),
        "-- a library\n\nok :: Int -> Int\nok n = n + 1\n\nbad :: Int -> Int\nbad n = n + \"x\"\n",
    )
    .unwrap();
    std::fs::write(
        dir.join("Main.axi"),
        "import Lib\nmain :: Int\nmain = ok 1\n",
    )
    .unwrap();
    let out = axionc()
        .args(["--check", dir.join("Main.axi").to_str().unwrap()])
        .output()
        .unwrap();
    let all = format!(
        "{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(
        !out.status.success(),
        "the type error must be reported:\n{all}"
    );
    assert!(
        all.contains("Lib.axi:7:") && all.contains("bad n = n + \"x\""),
        "the error must point into Lib.axi line 7, got:\n{all}"
    );
    let _ = std::fs::remove_dir_all(&dir);
}

/// A scalar `let` that consumes a linear handle (`let c = closeFd h + 1`) is not itself must-use
/// (`ffi_consumed_handle_scalar_let.axi`): it type-checks and runs natively (`close` returns 0).
#[test]
fn scalar_let_consuming_a_handle_is_not_must_use() {
    let fx = fixture("ffi_consumed_handle_scalar_let.axi");
    let chk = axionc().arg("--check").arg(&fx).output().unwrap();
    assert!(
        chk.status.success(),
        "{}{}",
        String::from_utf8_lossy(&chk.stdout),
        String::from_utf8_lossy(&chk.stderr)
    );
    for flags in [vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        assert_eq!(String::from_utf8_lossy(&out.stdout), "2\n", "{flags:?}");
    }
}

/// An `in` inside a bracket opened after a `let` (`let q = a + (borrow b as p in f p) in …`) belongs
/// to the bracketed construct, not to the outer `let` block (`layout_paren_in.axi`).
#[test]
fn in_inside_a_bracket_does_not_close_the_outer_let() {
    let fx = fixture("layout_paren_in.axi");
    for flags in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        assert_eq!(String::from_utf8_lossy(&out.stdout), "130 8\n", "{flags:?}");
    }
}

/// axmpv's last milestone (`axmpv_m7_regressions.axi`): a callee returning its argument whole called
/// in a let-bound arm with the argument reused after the join; a fresh String read by a foreign call
/// and returned on one path; a mixed conditional printed to stderr. Native backends only (the
/// interpreter refuses a String FFI argument by design).
#[test]
fn axmpv_m7_regressions_agree_natively() {
    let fx = fixture("axmpv_m7_regressions.axi");
    for flags in [vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc().args(&flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "7 4 12\n[][f42]\n12 3 12\n",
            "{flags:?}"
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stderr),
            "n=3\nnone\n",
            "{flags:?}"
        );
    }
}

#[test]
fn spec_rules_are_pinned() {
    // docs/spec.md is the normative ownership spec: every rule has an anchor and names fixtures
    // that exist, every rule the diagnostics cite (diag.rs `SPEC_RULES`) exists and mentions
    // the code that cites it, and a rendered error carries its rule.
    let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR"));
    let spec = std::fs::read_to_string(root.join("../docs/spec.md")).unwrap();
    let diag = std::fs::read_to_string(root.join("src/diag.rs")).unwrap();
    let mut sections: std::collections::BTreeMap<String, String> = Default::default();
    for part in spec.split("<a id=\"").skip(1) {
        let (id, body) = part.split_once('"').unwrap();
        let body = body.split("<a id=").next().unwrap();
        assert!(body.contains("Pinned by:"), "{id} names no fixture");
        // the fixtures are on the `Pinned by:` line (a section's introduction may follow it)
        let pinned = body.split("Pinned by:").nth(1).unwrap();
        let pinned = pinned.lines().next().unwrap_or("");
        for name in pinned.split('`').skip(1).step_by(2) {
            assert!(
                root.join("tests/fixtures").join(name).exists(),
                "{id} pins missing fixture {name}"
            );
        }
        sections.insert(id.to_string(), body.to_string());
    }
    let n = sections.len();
    for i in 1..=n {
        assert!(
            sections.contains_key(&format!("r{i}")),
            "rule numbers have a gap at R{i}"
        );
    }
    let table = diag.split("pub const SPEC_RULES").nth(1).unwrap();
    let table = table.split("];").next().unwrap();
    let mut cited = 0;
    for line in table.lines() {
        let quoted: Vec<&str> = line.split('"').skip(1).step_by(2).collect();
        if let [code, rule] = quoted[..] {
            let body = sections
                .get(&rule.to_lowercase())
                .unwrap_or_else(|| panic!("{code} cites {rule}, which docs/spec.md lacks"));
            assert!(body.contains(code), "{rule} does not mention {code}");
            cited += 1;
        }
    }
    assert!(cited >= 8, "SPEC_RULES table not found in diag.rs");
    let out = axionc()
        .arg(fixture("heap_duplication.axi"))
        .output()
        .unwrap();
    let text = String::from_utf8_lossy(&out.stdout) + String::from_utf8_lossy(&out.stderr);
    assert!(
        text.contains("AX0001") && text.contains("= rule: R5 (docs/spec.md#r5)"),
        "the AX0001 error should cite its rule:\n{text}"
    );
}

#[test]
fn refinements_prove_calls_and_drop_proven_checks() {
    // Refined calls proven from the caller's refinements, `if`/guard conditions, `let`s, a
    // refined result, and division by a positive constant; all three backends agree, and the
    // three array accesses the checker proved compile without their bounds check.
    agree_across_backends("refinements.axi", "3\n4\n10\n135\n11\n27\n");
    let out = axionc()
        .args(["--emit", "core", &fixture("refinements.axi")])
        .output()
        .unwrap();
    let core = String::from_utf8_lossy(&out.stdout);
    assert_eq!(core.matches("axion_array_get_nobc").count(), 2, "{core}");
    assert_eq!(core.matches("axion_array_set_nobc").count(), 1, "{core}");
    assert!(!core.contains("rtcall axion_array_get "), "{core}");
}

#[test]
fn unproven_refinements_are_errors() {
    let out = axionc().arg(fixture("refine_reject.axi")).output().unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout) + String::from_utf8_lossy(&out.stderr);
    assert_eq!(text.matches("error[AX0600]").count(), 6, "{text}");
    for line in [
        "noFacts a k = get a k",
        "offByOne a i",
        "wraps k = if k >= 0 then next (k + 1)",
        "floatFact y k",
        "wrongBranch k",
        "cannot prove the result refinement `0 <= r`",
    ] {
        assert!(text.contains(line), "missing `{line}`:\n{text}");
    }
}

#[test]
fn ill_formed_refinements_are_errors() {
    let out = axionc()
        .arg(fixture("refine_malformed.axi"))
        .output()
        .unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout) + String::from_utf8_lossy(&out.stderr);
    assert_eq!(text.matches("error[AX0601]").count(), 3, "{text}");
    assert_eq!(text.matches("error[AX0602]").count(), 1, "{text}");
    assert!(text.contains("only `Int` values can be refined"), "{text}");
    assert!(
        text.contains("`y` is not a parameter named in this signature"),
        "{text}"
    );
    assert!(text.contains("`n` is not an array parameter"), "{text}");
}

#[test]
fn simd_vectors_agree_across_backends() {
    // F64x2/F64x4/I64x2/I64x4: operators, lanes, sums, min/max, fma, sqrt, range-checked
    // loads/stores, vectors as parameters/results/loop state and through `if`/`case` joins.
    agree_across_backends(
        "simd.axi",
        "9\n3\n8\n10\n94\n25\n2480\n2.5\n9\n9006029\n7\n",
    );
    // a load/store checks its lane range once; the element accesses after it are unchecked
    let out = axionc()
        .args(["--emit", "core", &fixture("simd.axi")])
        .output()
        .unwrap();
    let core = String::from_utf8_lossy(&out.stdout);
    assert_eq!(
        core.matches("rtcall axion_array_range").count(),
        4,
        "{core}"
    );
    assert_eq!(core.matches("axion_array_get_nobc").count(), 12, "{core}");
    assert_eq!(core.matches("axion_array_set_nobc").count(), 4, "{core}");
    // --release keeps them in vector registers
    let ir = axionc()
        .args(["--emit", "llvm", &fixture("simd.axi")])
        .output()
        .unwrap();
    let ir = String::from_utf8_lossy(&ir.stdout);
    assert!(
        ir.contains(
            "define internal <4 x double> @\"ax_axpy\"(i64 %arg0, <4 x double> %arg1, <4 x double> %arg2)"
        ),
        "{ir}"
    );
    assert!(ir.contains("fmul <4 x double>"), "{ir}");
}

#[test]
fn simd_out_of_range_aborts_on_every_backend() {
    for args in [vec![], vec!["--backend", "cranelift"], vec!["--release"]] {
        let out = axionc()
            .args(&args)
            .arg(fixture("simd_oob.axi"))
            .output()
            .unwrap();
        assert!(!out.status.success(), "{args:?}");
        let err = String::from_utf8_lossy(&out.stderr);
        assert!(
            err.contains("array bounds — index 6 out of range [0, 6)"),
            "{args:?}: {err}"
        );
    }
}

#[test]
fn simd_vector_in_a_tuple_is_rejected_natively() {
    let interp = axionc().arg(fixture("simd_reject.axi")).output().unwrap();
    assert!(interp.status.success());
    assert_eq!(String::from_utf8_lossy(&interp.stdout), "5\n");
    for b in [["--backend", "cranelift"], ["--release", "--release"]] {
        let out = axionc()
            .args(&b[..if b[0] == b[1] { 1 } else { 2 }])
            .arg(fixture("simd_reject.axi"))
            .output()
            .unwrap();
        assert!(!out.status.success());
        let err = String::from_utf8_lossy(&out.stderr);
        assert!(
            err.contains("error[AX0915]") && err.contains("pair v = (v, 1)"),
            "{err}"
        );
    }
}

#[test]
fn total_functions_are_proven_and_run() {
    // counting loops, structural and lexicographic recursion, mutual recursion, String scans,
    // guarded divisions and array accesses, prelude higher-order functions: all proven total
    agree_across_backends("total.axi", "180\n21\n3\n20\nsame\n");
}

#[test]
fn contracts_are_proven_or_checked_at_run_time() {
    // every contract holds: the same output everywhere, nothing aborts
    agree_across_backends(
        "contracts.axi",
        "70\n3\n7\n17\n43\n144\n500500\n10\n298\n42\n",
    );
    // which obligations are proven, and which the program checks
    let out = axionc()
        .args(["--emit", "contracts", &fixture("contracts.axi")])
        .output()
        .unwrap();
    let text = String::from_utf8_lossy(&out.stdout);
    for want in [
        "9:27  `withdraw` ensures `0 <= result && result <= balance`  proven",
        "25:39  `sumTo` ensures `result >= acc`  checked at run time",
        "52:22  `at` requires `0 <= i && i < (len a)`  proven",
        "54:22  `at` requires `0 <= i && i < (len a)`  checked at run time",
        "57:33  `withdraw` used as a value (its whole contract)  checked at run time",
        "61:81  `at` requires `0 <= i && i < (len a)`  proven",
        "62:33  `scale` requires `n >= 0`  checked at run time",
        "15 obligation(s): 9 proven, 6 checked at run time",
    ] {
        assert!(text.contains(want), "missing `{want}`:\n{text}");
    }
}

#[test]
fn a_contract_violated_at_run_time_stops_the_program() {
    let msg = "axion: contract violated: `withdraw` requires `0 <= amount && amount <= balance` \
               (balance = 10, amount = 13), called from `main`";
    for backend in [&[][..], &["--backend", "cranelift"][..], &["--release"][..]] {
        let out = axionc()
            .args(backend)
            .arg(fixture("contracts_fail.axi"))
            .output()
            .unwrap();
        assert!(!out.status.success(), "{backend:?}");
        assert_eq!(String::from_utf8_lossy(&out.stdout), "7\n", "{backend:?}");
        let all = String::from_utf8_lossy(&out.stdout) + String::from_utf8_lossy(&out.stderr);
        assert!(all.contains(msg), "{backend:?}: {all}");
    }
}

#[test]
fn malformed_contracts_are_refused() {
    let out = axionc()
        .arg(fixture("contracts_reject.axi"))
        .output()
        .unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout) + String::from_utf8_lossy(&out.stderr);
    for (code, what) in [
        (
            "AX0603",
            "expected `requires` or `ensures` after the function name",
        ),
        ("AX0603", "this predicate does not parse"),
        (
            "AX0603",
            "`nosuch` is not a top-level function of this module",
        ),
        (
            "AX0603",
            "`nosig` needs a type signature to have a contract",
        ),
        ("AX0603", "`twice` has more than one contract"),
        ("AX0601", "`y` is not a parameter named in this signature"),
        ("AX0601", "only `Int` values can be refined"),
    ] {
        assert!(
            text.contains(&format!("error[{code}]")) && text.contains(what),
            "missing {code} `{what}`:\n{text}"
        );
    }
}

#[test]
fn parallel_loops_give_the_sequential_result() {
    // matrix-vector product, uneven kernels, named kernels, a total function, a kernel calling a
    // function passed in, nested parFor, Bool elements: the same on every backend…
    let want = "59.5\n1834634\n4495500\n873250\n4499950\n334\n";
    agree_across_backends("parfor.axi", want);
    // …and with any number of threads
    for threads in ["1", "3"] {
        let out = axionc()
            .arg("--release")
            .arg(fixture("parfor.axi"))
            .env("AXION_PAR_THREADS", threads)
            .output()
            .unwrap();
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            want,
            "{threads} threads"
        );
    }
}

#[test]
fn parallel_loop_kernels_with_effects_are_refused() {
    let out = axionc().arg(fixture("parfor_reject.axi")).output().unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout) + String::from_utf8_lossy(&out.stderr);
    for (code, what) in [
        ("AX0800", "it uses `putStrLn`, which has effects"),
        (
            "AX0800",
            "it uses `viaLogged` → `logged` → `putStrLn`, which has effects",
        ),
        ("AX0800", "it uses `noisy` → `logged` → `putStrLn`"),
        ("AX0800", "`setArray` writes `cap` in place"),
        ("AX0800", "it uses `exitWith`, which has effects"),
        (
            "AX0801",
            "`parFor` must be applied to its array and its kernel",
        ),
    ] {
        assert!(
            text.contains(&format!("error[{code}]")) && text.contains(what),
            "missing {code} `{what}`:\n{text}"
        );
    }
    // the capture-writing kernel is also AX0001: the lambda runs per element, consuming `cap`
    // each time
    assert!(
        text.contains("error[AX0001]: linear resource 'cap' consumed"),
        "{text}"
    );
    assert_eq!(text.matches("error[").count(), 7, "{text}");
}

#[test]
fn an_array_is_used_once_after_it_is_written() {
    // every backend refuses these up front (natively they used to reach the verifier, and the
    // interpreter ran them with the two results aliasing)
    let out = axionc()
        .arg(fixture("array_linear_reject.axi"))
        .output()
        .unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout) + String::from_utf8_lossy(&out.stderr);
    assert_eq!(
        text.matches("error[AX0001]: heap value 'cap' consumed 2 times")
            .count(),
        2,
        "{text}"
    );
    assert!(
        text.contains("error[AX0004]: use of 'cap' after ownership was moved"),
        "{text}"
    );
    // threading the array through `let`s that rebind its name is fine
    agree_across_backends("array_thread_let.axi", "4950\n");
}

#[test]
fn a_program_function_shadows_a_builtin_of_the_same_name() {
    // natively the built-in used to win (`fromInt` called the bignum one and printed a pointer)
    agree_across_backends("shadow_builtin.axi", "41\n105\n30\n6\n20\n15\n");
}

#[test]
fn a_closure_writing_an_array_it_captured_is_not_compiled() {
    // A lambda that runs more than once and writes, in place, an array it captured would free what
    // the closure still holds, once per run: a double free natively. The linear checker refuses it
    // on every backend (the interpreter too), however the lambda runs (a `let`-bound function
    // called twice, `map` specialized for the lambda) and however the write is reached
    // (`setArray` on the capture, or a helper that owns its argument); the drop verifier would
    // refuse it natively as well. A lambda that only reads the array compiles.
    let dir = std::env::temp_dir().join(format!("axion_capwrite_{}", std::process::id()));
    let _ = std::fs::create_dir_all(&dir);
    let head = "sumL :: List Int -> Int\nsumL xs = case xs of\n  Nil -> 0\n  \
                Cons y rest -> y + sumL rest\n\
                bump :: Array Int -> Int -> Array Int\nbump a i = setArray a 0 i\n\
                main :: IO ()\nmain = do\n  let cap = newArray 10 0\n  ";
    for (tag, body, refused) in [
        (
            "let",
            "let f = \\i -> getArray (setArray cap 0 i) 0\n  putStrLn (showInt (f 1 + f 2))",
            true,
        ),
        (
            "map",
            "putStrLn (showInt (sumL (map (\\i -> getArray (setArray cap 0 i) 0) [1, 2])))",
            true,
        ),
        (
            "helper",
            "let f = \\i -> getArray (bump cap i) 0\n  putStrLn (showInt (f 1 + f 2))",
            true,
        ),
        (
            "map-helper",
            "putStrLn (showInt (sumL (map (\\i -> getArray (bump cap i) 0) [1, 2])))",
            true,
        ),
        (
            "alias",
            "putStrLn (showInt (sumL (map (\\i -> let c = cap in getArray (setArray c 0 i) 0) \
             [1, 2])))",
            true,
        ),
        (
            "read",
            "putStrLn (showInt (sumL (map (\\i -> getArray cap 0 + i) [1, 2])))",
            false,
        ),
    ] {
        let p = dir.join(format!("{tag}.axi"));
        std::fs::write(&p, format!("{head}{body}\n")).unwrap();
        for backend in [&[][..], &["--backend", "cranelift"][..]] {
            let out = axionc().args(backend).arg(&p).output().unwrap();
            let text = String::from_utf8_lossy(&out.stdout) + String::from_utf8_lossy(&out.stderr);
            if refused {
                assert!(
                    !out.status.success() && text.contains("error[AX0001]: heap value 'cap'"),
                    "{tag} {backend:?}: {text}"
                );
                // through `map`, said at the lambda (not at `map`'s specialized clone)
                if tag.starts_with("map") {
                    assert!(
                        text.contains("given away by a lambda that may run more than once")
                            && !text.contains("'_cap"),
                        "{tag} {backend:?}: {text}"
                    );
                }
            } else {
                assert!(out.status.success(), "{tag} {backend:?}: {text}");
            }
        }
    }
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn total_matches_emit_coverage_certificates() {
    // one Lean `AxionCover.check` example per accepted match (metatheory/cover-trace.sh re-checks
    // them with Lean): the three-constructor `classify` splits once, one leaf per constructor;
    // `describe`'s literals are skipped to its wildcard
    let out = axionc()
        .args(["--emit", "cover-certs", &fixture("total_cover.axi")])
        .output()
        .unwrap();
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(
        text.lines().any(|l| l.contains(
            "[[1, 2, 0]] [[(.con 0 0 [.any])], [(.con 0 1 [.any, .any])], [(.con 0 2 [])]] \
             (.split 0 [(.skip .leaf), (.skip (.skip .leaf)), .leaf])"
        )),
        "{text}"
    );
    assert!(
        text.contains("[[(.lit 0)], [(.lit 1)], [.any]] (.skip .leaf) = true := by rfl"),
        "{text}"
    );
    // a match that does not cover has no certificate, and is refused
    let out = axionc().arg(fixture("total_reject.axi")).output().unwrap();
    let text = String::from_utf8_lossy(&out.stdout) + String::from_utf8_lossy(&out.stderr);
    assert!(text.contains("error[AX0701]"), "{text}");
    agree_across_backends("total_cover.axi", "3\n10\nzeroonemany\n17\n10\n");
}

#[test]
fn totality_arithmetic_is_in_the_refinement_certificates() {
    // total.axi has no refinements of its own: every certificate here is totality's (a decrease,
    // a divisor, an index in range), re-checked with Lean by metatheory/refine-trace.sh
    let out = axionc()
        .args(["--emit", "refine-certs", &fixture("total.axi")])
        .output()
        .unwrap();
    let text = String::from_utf8_lossy(&out.stdout);
    let n = text
        .lines()
        .filter(|l| l.starts_with("example : AxionRefine.check ["))
        .count();
    assert!(n >= 20, "{text}");
}

#[test]
fn total_functions_emit_size_change_certificates() {
    // one Lean `AxionSct.check` example per accepted recursive group (metatheory/sct-trace.sh
    // re-checks them all with Lean); a rejected group has none
    let out = axionc()
        .args(["--emit", "sct-certs", &fixture("total.axi")])
        .output()
        .unwrap();
    let text = String::from_utf8_lossy(&out.stdout);
    let n = text
        .lines()
        .filter(|l| l.starts_with("example : AxionSct.check [") && l.ends_with("= true := by rfl"))
        .count();
    assert!(n >= 10, "{text}");
    // `ack`'s lexicographic group: both of its call graphs are in its certificate
    assert!(text.contains("⟨0, 0, false⟩, ⟨1, 1, true⟩"), "{text}");
}

#[test]
fn functions_that_are_not_total_are_refused() {
    let out = axionc().arg(fixture("total_reject.axi")).output().unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout) + String::from_utf8_lossy(&out.stderr);
    for (code, what) in [
        (
            "AX0700",
            "`spin` is declared total, but cannot show that the recursion",
        ),
        ("AX0700", "`upTo` is declared total"),
        (
            "AX0701",
            "`firstJust` is declared total, but this pattern match",
        ),
        ("AX0701", "`sign` is declared total, but its clauses"),
        ("AX0702", "`quit` is declared total, but it calls `die`"),
        ("AX0702", "`useSpin` is declared total, but it calls `spin`"),
        (
            "AX0701",
            "`half` is declared total, but the divisor `b` may be zero",
        ),
        ("AX0701", "`sel` is declared total, but its clauses"),
        (
            "AX0700",
            "`selfApply` is used as a value inside its own recursion",
        ),
        ("AX0701", "`floatGuard` is declared total"),
        ("AX0700", "`floatLoop` is declared total"),
    ] {
        assert!(
            text.contains(&format!("error[{code}]")) && text.contains(what),
            "missing {code} `{what}`:\n{text}"
        );
    }
    assert_eq!(text.matches("error[AX070").count(), 11, "{text}");
}

/// The native session generator is linear in a task's suspension count: each resume region holds
/// only the code up to the next suspension (it re-emitted every later region inside every earlier
/// one, and saved and loaded every local at each: a 40-worker fan-in made 367k lines of IR and 60
/// workers did not compile). 64 workers now make ~3.8k lines; the bound leaves room for small
/// changes, not for a return of the quadratic growth (~150k lines at 64).
#[test]
fn session_step_code_is_linear_in_suspensions() {
    let ir = axionc()
        .args(["--emit", "llvm", &fixture("session_run_fanin64.axi")])
        .output()
        .unwrap();
    assert!(ir.status.success(), "--emit llvm failed");
    let lines = String::from_utf8_lossy(&ir.stdout).lines().count();
    assert!(
        lines < 8000,
        "64-worker fan-in: {lines} lines of LLVM IR (expected < 8000)"
    );
}

/// The session checker follows every branch of an `if` or a `case` on data in the session spine
/// (it stopped tracking at the first one, so a protocol error inside a branch, as in every server
/// loop's body, was accepted): a wrong operation and a wrong recursion state are AX0300, an
/// endpoint a branch leaves open is AX0301; branches that follow their protocols compile and run.
#[test]
fn session_errors_inside_branches_are_reported() {
    let out = axionc()
        .args(["--check", &fixture("session_branch_errors.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success(), "the branch errors must be refused");
    let text = String::from_utf8_lossy(&out.stdout);
    for (code, line) in [("AX0300", ":13:"), ("AX0301", ":18:"), ("AX0300", ":29:")] {
        assert!(
            text.lines()
                .zip(text.lines().skip(1))
                .any(|(a, b)| a.contains(code) && b.contains(line)),
            "expected {code} at line {line}, output: {text}"
        );
    }
    for flags in [&[][..], &["--backend", "cranelift"], &["--release"]] {
        let ok = axionc()
            .args(flags)
            .arg(fixture("session_branch_ok.axi"))
            .output()
            .unwrap();
        assert!(
            ok.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&ok.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&ok.stdout), "ok\n", "{flags:?}");
    }
}

/// A closure over a function that captures nothing is a constant cell in the program's data, not a
/// heap cell made at every use: the fixture's 100 000 levels of `apply (F down)` used to allocate a
/// closure and an `F` box at each level (200 030 allocations); now only the boxes (100 020), all
/// freed, and every executor prints the same.
#[test]
fn closures_capturing_nothing_are_not_allocated() {
    let fx = fixture("closure_static.axi");
    let want = "9\n42\n12\n6\n10\n42\n42\n100000\n";
    for flags in [&[][..], &["--release"]] {
        let out = axionc().args(flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), want, "{flags:?}");
    }
    let out = axionc()
        .args(["--backend", "cranelift"])
        .arg(&fx)
        .env("AXION_HEAP_STATS", "1")
        .output()
        .unwrap();
    assert_eq!(String::from_utf8_lossy(&out.stdout), want);
    let err = String::from_utf8_lossy(&out.stderr);
    let nums: Vec<u64> = err
        .split_whitespace()
        .filter_map(|w| w.parse().ok())
        .collect();
    let (allocs, frees) = (nums[0], nums[1]);
    assert_eq!(allocs, frees, "every allocation freed: {err}");
    assert!(allocs < 110_000, "a closure cell per level again? {err}");
}

/// An endpoint used again after a session step consumed it is refused (AX0300, at the second use),
/// whether its name was reused (`d <- send d 1` then `send d` twice) or not (`d2` sent on twice):
/// the checker forgot a consumed endpoint, so a second use was silently accepted.
#[test]
fn an_endpoint_used_after_it_was_consumed_is_refused() {
    let out = axionc()
        .args(["--check", &fixture("session_reuse_errors.axi")])
        .output()
        .unwrap();
    assert!(!out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    for (name, line) in [("'d'", ":8:"), ("'d2'", ":16:")] {
        assert!(
            text.lines()
                .zip(text.lines().skip(1))
                .any(|(a, b)| a.contains("AX0300")
                    && a.contains(name)
                    && a.contains("already consumed")
                    && b.contains(line)),
            "expected AX0300 for {name} at line {line}: {text}"
        );
    }
}

/// A heap field read from a borrowed parameter and built into a new value (`Cons v (xs s)`, a
/// rebuilt record, `s { xs = Cons v (xs s) }`, a tuple, a nested read) is copied, so the new value
/// owns its parts while the caller keeps and frees the original — it was shared, and freed twice
/// (found porting rwl). Every executor agrees; with the copy off the drop verifier refuses it.
#[test]
fn a_borrowed_field_built_into_a_new_value_is_copied() {
    let fx = fixture("record_field_embed.axi");
    let want = "16 26 36\n6\n46 51 4\n6 7\n";
    for flags in [&[][..], &["--backend", "cranelift"], &["--release"]] {
        let out = axionc().args(flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), want, "{flags:?}");
    }
    let out = axionc()
        .args(["--emit", "verify"])
        .arg(&fx)
        .env("AXION_NO_ALIAS_COPY", "1")
        .output()
        .unwrap();
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(
        text.matches("EmbeddedBorrow").count() >= 4,
        "the verifier must refuse the uncopied shapes: {text}"
    );
}

/// A record bound by `let`, updated on one path and returned whole on another (the step of every
/// state machine: `if … then wm { focus = w } else wm`), was refused natively (AX0910 Unbalanced;
/// found porting rwl): on the update's path the record now frees what the update does not share.
/// Also an update built by a call that only reads the record (`zoom`), and an update handed on to
/// another function while an `Int` read out of the record is in use (`closed`). Every executor
/// agrees, and the fixture compiles natively (no AX0910).
#[test]
fn a_record_updated_on_one_path_and_returned_on_another_is_native() {
    let fx = fixture("record_cond_update.axi");
    let want = "1221 1220\n321 420 331 821\n1231\n317 310\n612 311\n322 320\n121 120\n320\n";
    for flags in [&[][..], &["--backend", "cranelift"], &["--release"]] {
        let out = axionc().args(flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), want, "{flags:?}");
    }
    let out = axionc()
        .args(["--backend", "cranelift", "--check"])
        .arg(&fx)
        .output()
        .unwrap();
    let all = format!(
        "{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(
        out.status.success() && !all.contains("AX0910"),
        "must compile natively: {all}"
    );
}

/// A heap field read from what a `case` on a borrowed list brought out, built into a new value
/// (`Cons c rest -> Just (C { name = name c })`), shared the element's String with the list the
/// caller still frees: a double free the drop verifier missed (it tracked field reads of borrowed
/// parameters only; found porting rwl). Now copied; with the copy off the verifier refuses it.
#[test]
fn a_field_of_a_borrowed_element_built_into_a_new_value_is_copied() {
    let fx = fixture("binder_field_embed.axi");
    let want = "132244\n8 42 4 448326\n";
    for flags in [&[][..], &["--backend", "cranelift"], &["--release"]] {
        let out = axionc().args(flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), want, "{flags:?}");
    }
    let out = axionc()
        .args(["--emit", "verify"])
        .arg(&fx)
        .env("AXION_NO_ALIAS_COPY", "1")
        .output()
        .unwrap();
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(
        text.matches("EmbeddedBorrow").count() >= 3,
        "the verifier must refuse the uncopied reads: {text}"
    );
}

/// A heap field of a record the function OWNS, handed to a function that consumes it while the
/// record is still used whole (returned, passed on, in a tuple, a field of a field): the field is
/// copied where it is consumed. It was freed under the record handed back, and the drop verifier
/// accepted it (found porting rwl's overview). Every executor agrees; with the copy off the
/// verifier refuses every shape.
#[test]
fn a_field_of_an_owned_record_kept_whole_is_copied_where_consumed() {
    let fx = fixture("field_consume_kept_whole.axi");
    let want = "4\n4 10 3\nc1c3 c4 9\n5\n";
    for flags in [&[][..], &["--backend", "cranelift"], &["--release"]] {
        let out = axionc().args(flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), want, "{flags:?}");
    }
    let out = axionc()
        .args(["--emit", "verify"])
        .arg(&fx)
        .env("AXION_NO_ALIAS_COPY", "1")
        .output()
        .unwrap();
    let text = String::from_utf8_lossy(&out.stdout);
    for f in ["overview", "check", "passOn", "withCount", "deep", "local"] {
        assert!(
            text.lines()
                .any(|l| l.starts_with("DropOfAlias") && l.contains(&format!("in `{f}`"))),
            "the verifier must refuse the uncopied read in {f}: {text}"
        );
    }
}

/// A record read only for its fields (`name m ++ show (tags m)`): its heap fields move out of it
/// together and it frees its shell once, after the last read is hoisted next to the first —
/// refused natively before (the shell, and the fields read first, freed at the last read).
#[test]
fn several_fields_read_out_of_a_dying_record_move_out_together() {
    let fx = fixture("field_group_moveout.axi");
    let want = "one[1, 2]\ntwo[3]\n5s27\np7\nleft\nright\n";
    for flags in [&[][..], &["--backend", "cranelift"], &["--release"]] {
        let out = axionc().args(flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), want, "{flags:?}");
    }
    let core = axionc().args(["--emit", "core"]).arg(&fx).output().unwrap();
    let text = String::from_utf8_lossy(&core.stdout);
    for d in [
        "drop m : Mon skip{0 1 3}",
        "drop m2 : Mon skip{0 1}",
        "drop m : Mon skip{0 3}",
    ] {
        assert!(text.contains(d), "missing `{d}`:\n{text}");
    }
}

/// An owned value handed out by one branch of a let-bound conditional and replaced by a fresh
/// one on the other (a default for an empty list), and a record whose every heap field is set
/// anew from such conditionals reading a scalar field of it — refused natively before for any
/// type but String and Integer (AX0910; found porting rwl's config reader). Every executor
/// agrees, and the fixture compiles natively.
#[test]
fn a_default_for_an_owned_value_in_a_conditional_is_native() {
    let fx = fixture("cond_default.axi");
    let want = "34 9\n341 91\n12 9 7\n21 23 6 7\n";
    for flags in [&[][..], &["--backend", "cranelift"], &["--release"]] {
        let out = axionc().args(flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), want, "{flags:?}");
    }
    let out = axionc()
        .args(["--backend", "cranelift", "--check"])
        .arg(&fx)
        .output()
        .unwrap();
    let all = format!(
        "{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(
        out.status.success() && !all.contains("AX0910"),
        "must compile natively: {all}"
    );
}

/// A record's heap field handed to a function that consumes it (`w { cs = change w (cs w) }`,
/// `change w (cs w)`), the record owned or borrowed; an update bound by `let` and handed on with
/// no other heap field to share; a list element's heap field returned on one path and a fresh
/// value on another — all refused natively before (AX0910; found porting rwl). Every executor
/// agrees, and the fixture compiles natively.
#[test]
fn a_record_field_handed_to_a_consuming_call_is_native() {
    let fx = fixture("record_field_consume.axi");
    let want = "302910 302010\n392010 302019\n302010 4\n302010 8\n302910 302910 302010\n1107 5\n";
    for flags in [&[][..], &["--backend", "cranelift"], &["--release"]] {
        let out = axionc().args(flags).arg(&fx).output().unwrap();
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(String::from_utf8_lossy(&out.stdout), want, "{flags:?}");
    }
    let out = axionc()
        .args(["--backend", "cranelift", "--check"])
        .arg(&fx)
        .output()
        .unwrap();
    let all = format!(
        "{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(
        out.status.success() && !all.contains("AX0910"),
        "must compile natively: {all}"
    );
}
