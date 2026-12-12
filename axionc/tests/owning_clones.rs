//! Owning clones (`core::specialize_owning_calls`): a call whose argument dies at it goes to a
//! copy of the callee that owns the parameter and frees it as it reads it; whatever the verifier
//! refuses is undone (`core::undo_refused_owning_calls`).
#![allow(clippy::unwrap_used, clippy::expect_used)]

use std::process::Command;

fn axionc() -> Command {
    Command::new(env!("CARGO_BIN_EXE_axionc"))
}

fn fixture(name: &str) -> String {
    format!("{}/tests/fixtures/{name}", env!("CARGO_MANIFEST_DIR"))
}

fn core_of(name: &str, env: &[(&str, &str)]) -> String {
    let out = axionc()
        .envs(env.iter().copied())
        .args(["--emit", "core", &fixture(name)])
        .output()
        .unwrap();
    String::from_utf8_lossy(&out.stdout).into_owned()
}

/// The body of function `name` in a `--emit core` dump.
fn body(core: &str, name: &str) -> String {
    let head = format!("{name} ");
    let lines: Vec<&str> = core
        .lines()
        .skip_while(|l| !l.starts_with(&head))
        .take_while(|l| !l.is_empty())
        .collect();
    assert!(!lines.is_empty(), "no `{name}` in:\n{core}");
    lines.join("\n")
}

#[test]
fn a_list_read_where_it_dies_is_freed_as_it_is_read() {
    let core = core_of("owning_clone_list.axi", &[]);
    let rounds = body(&core, "rounds");
    assert!(rounds.contains("call incr$own0 "), "{rounds}");
    assert!(rounds.contains("call total$own0 "), "{rounds}");
    assert!(
        !rounds.contains("drop "),
        "the caller frees nothing:\n{rounds}"
    );
    // each clone frees the cell it takes apart and hands the rest to itself
    for f in ["incr$own0", "total$own0"] {
        let b = body(&core, f);
        assert!(b.contains("drop xs"), "{b}");
        assert!(b.contains(&format!("call {f} ys")), "{b}");
    }
    for flags in [&["--backend", "cranelift"][..], &["--release"], &[]] {
        let out = axionc()
            .args(flags)
            .arg(fixture("owning_clone_list.axi"))
            .env("AXION_HEAP_STATS", "1")
            .output()
            .unwrap();
        assert!(out.status.success(), "{flags:?}: {out:?}");
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "15045000\n",
            "{flags:?}"
        );
        let err = String::from_utf8_lossy(&out.stderr);
        if flags == ["--backend", "cranelift"] {
            assert!(err.contains("60000 allocs, 60000 frees"), "{err}");
        }
    }
    // without them: the old shape, the caller frees after the call
    let off = core_of("owning_clone_list.axi", &[("AXION_NO_OWNING_CLONES", "1")]);
    assert!(!off.contains("$own"), "{off}");
    assert!(body(&off, "rounds").contains("drop "), "{off}");
}

#[test]
fn a_clone_the_verifier_refuses_is_undone() {
    // kept, the owning copy of `step` leaks on the path that hands the list on whole
    let kept = axionc()
        .env("AXION_OWNING_KEEP_REFUSED", "1")
        .args(["--emit", "verify", &fixture("owning_clone_refused.axi")])
        .output()
        .unwrap();
    let kept = String::from_utf8_lossy(&kept.stdout);
    assert!(kept.contains("Leak: `steps` in `step$own0`"), "{kept}");
    // so it is undone: nothing calls a copy of `step`, and the program verifies clean
    let core = core_of("owning_clone_refused.axi", &[]);
    assert!(!core.contains("step$own"), "{core}");
    let verify = axionc()
        .args(["--emit", "verify", &fixture("owning_clone_refused.axi")])
        .output()
        .unwrap();
    let verify = String::from_utf8_lossy(&verify.stdout);
    assert!(
        verify.contains("ok: no corruption findings (0 leak"),
        "{verify}"
    );
    for flags in [&["--backend", "cranelift"][..], &["--release"]] {
        let out = axionc()
            .args(flags)
            .arg(fixture("owning_clone_refused.axi"))
            .output()
            .unwrap();
        assert_eq!(String::from_utf8_lossy(&out.stdout), "30\n", "{flags:?}");
    }
}

#[test]
fn heap_fields_moved_out_of_an_owned_tuple_are_freed_on_every_path() {
    // a tuple entry's `val` consumed on one branch only (a `%1` list, and an owning copy of a
    // borrowing lookup), and a `Both (a, a)` tuple field taken out of an owned value: each
    // leaked before, round after round
    for flags in [&["--backend", "cranelift"][..], &["--release"], &[]] {
        let out = axionc()
            .args(flags)
            .arg(fixture("tuple_field_moved_out.axi"))
            .env("AXION_HEAP_STATS", "1")
            .output()
            .unwrap();
        assert!(out.status.success(), "{flags:?}: {out:?}");
        assert_eq!(String::from_utf8_lossy(&out.stdout), "15350\n", "{flags:?}");
        let err = String::from_utf8_lossy(&out.stderr);
        if flags == ["--backend", "cranelift"] {
            assert!(err.contains("3901 allocs, 3901 frees"), "{err}");
        }
    }
    let core = core_of("tuple_field_moved_out.axi", &[]);
    assert!(core.contains("lookupLent$own1"), "{core}");
}

#[test]
fn a_nested_tuple_clone_skips_the_slot_it_hands_on() {
    // the owning copy of the nested tuple `==` hands `a1`/`b1` (fields of `x`/`y`) to an owning
    // `==` on one path: both tuples' drops skip that slot, and the other path frees the fields.
    // The outer tuple's drop placement used to rebuild the inner one without its skip, so `y`
    // was freed deep after `b1` had gone (a double free, refused once the verifier saw it)
    let core = core_of("tuple_eq_ord.axi", &[]);
    let b = body(&core, "eq$(Int,(Int,String))$own0_1");
    assert!(b.contains("call eq$(Int,String)$own0_1 a1 b1"), "{b}");
    assert!(
        b.contains("drop y : tuple2$Int$tuple2$Int$String skip{1}"),
        "{b}"
    );
    assert!(b.contains("drop b1 : tuple2$Int$String"), "{b}");
    let verify = axionc()
        .env("AXION_OWNING_KEEP_REFUSED", "1")
        .args(["--emit", "verify", &fixture("tuple_eq_ord.axi")])
        .output()
        .unwrap();
    let verify = String::from_utf8_lossy(&verify.stdout);
    assert!(verify.contains("ok: no corruption findings"), "{verify}");
    let out = axionc()
        .args(["--backend", "cranelift"])
        .arg(fixture("tuple_eq_ord.axi"))
        .env("AXION_HEAP_STATS", "1")
        .output()
        .unwrap();
    assert!(out.status.success(), "{out:?}");
    let err = String::from_utf8_lossy(&out.stderr);
    assert!(err.contains("173 allocs, 173 frees"), "{err}");
}
