//! Deep recursion on every executor: a deep non-tail recursion returns its result, and a runaway
//! one ends with `axion: stack exhausted (recursion too deep)` and status 1 — never a signal or a
//! silent exit (docs/deep-recursion-plan.md). The interpreter grows its stack on the heap up to a
//! budget (`AXION_STACK_LIMIT`, small here); natively, a function that can recurse without bound
//! continues on a new stack segment when its stack runs low (`axion_rt::segstack`), within the
//! same budget, and the guard (`axion_rt::stack_guard`) catches what overflows anyway.
#![allow(clippy::unwrap_used, clippy::expect_used)]

use std::process::Command;

const MSG: &str = "axion: stack exhausted (recursion too deep)";

fn write(name: &str, src: &str) -> std::path::PathBuf {
    let dir = std::env::temp_dir().join(format!("axion_deep_{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    let p = dir.join(name);
    std::fs::write(&p, src).unwrap();
    p
}

fn run(flags: &[&str], file: &std::path::Path) -> std::process::Output {
    Command::new(env!("CARGO_BIN_EXE_axionc"))
        .args(flags)
        .arg(file)
        .env("AXION_STACK_LIMIT", (512u64 << 20).to_string())
        .output()
        .unwrap()
}

#[test]
fn deep_non_tail_recursion_returns_on_every_executor() {
    // a list built by non-tail recursion, 200 000 deep: past the interpreter's old fixed stack
    let f = write(
        "deep_build.axi",
        "build :: Int -> List Int\n\
         build n = if n == 0 then Nil else Cons (mod (n * 7) 1000) (build (n - 1))\n\n\
         main :: IO ()\n\
         main = putStrLn (showInt (length (build 200000)))\n",
    );
    for flags in [&[][..], &["--backend", "cranelift"], &["--release"]] {
        let out = run(flags, &f);
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "200000\n",
            "{flags:?}"
        );
    }
}

#[test]
fn runaway_recursion_ends_cleanly_on_every_executor() {
    // never returns: each executor must stop with the message and status 1
    let f = write(
        "runaway.axi",
        "build :: Int -> List Int\n\
         build n = Cons (mod n 1000) (build (n + 1))\n\n\
         main :: IO ()\n\
         main = putStrLn (showInt (length (build 0)))\n",
    );
    for flags in [&[][..], &["--backend", "cranelift"], &["--release"]] {
        let out = run(flags, &f);
        let err = String::from_utf8_lossy(&out.stderr);
        assert_eq!(out.status.code(), Some(1), "{flags:?}: {err}");
        assert!(err.contains(MSG), "{flags:?}: {err}");
    }
    // a standalone binary too: it starts from C `main`, with no Rust overflow handler
    let exe = f.with_extension("bin");
    let built = run(&["--release", "-o", exe.to_str().unwrap()], &f);
    assert!(built.status.success(), "{built:?}");
    let out = Command::new(&exe).output().unwrap();
    let err = String::from_utf8_lossy(&out.stderr);
    assert_eq!(out.status.code(), Some(1), "standalone: {err}");
    assert!(err.contains(MSG), "standalone: {err}");
}

#[test]
fn a_deeply_nested_program_does_not_overflow_the_compiler() {
    // the compiler's passes recurse along the program: 3 000 nested `1 + (…)` overflowed its
    // 8 MiB main-thread stack (an abort, no message; from about 2 500 in a release build, and
    // `examples/axmpv/CoreTest.axi` in a debug one). It now runs on a 1 GiB stack (`main.rs`).
    let n = 3000;
    let f = write(
        "deep_nesting.axi",
        &format!(
            "main :: IO ()\nmain = putStrLn (showInt ({}0{}))\n",
            "1 + (".repeat(n),
            ")".repeat(n)
        ),
    );
    let out = run(&[], &f);
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert_eq!(String::from_utf8_lossy(&out.stdout), format!("{n}\n"));
}

#[test]
fn a_long_program_compiles_in_about_linear_time() {
    // a 3 000-statement `do` block and a chain of 3 000 `let`s: the compiler's passes copied
    // their scope (or re-walked the rest of the block) at every statement, so these took minutes
    // and gigabytes (2 000 statements: 55 s natively; 8 000: killed for lack of memory). Each now
    // compiles in about a second; the limit is generous, for slow machines and debug builds.
    let n = 3000;
    let mut src = String::from("main :: IO ()\nmain = do\n");
    for i in 0..n {
        src.push_str(&format!("  let s{i} = showInt {i}\n  putStrLn s{i}\n"));
    }
    let block = write("long_do.axi", &src);
    let mut src = String::from("f :: Int -> Int\nf x0 =\n");
    for i in 1..n {
        src.push_str(&format!("  let x{i} = x{} + 1 in\n", i - 1));
    }
    src.push_str(&format!(
        "  x{}\n\nmain :: IO ()\nmain = putStrLn (showInt (f 1))\n",
        n - 1
    ));
    let chain = write("long_let.axi", &src);
    // a chain of 4 000 `<-?` binds, each a two-arm `case` inside the last: passes that walked
    // or copied the rest of the chain at every bind made it quadratic in time and memory (the
    // verifier's state, drop insertion's free variables and per-binder questions, the linearity
    // check's scope, copyreuse's paths, the owning-clone search, Cranelift variables; 4 000 binds
    // took 17 s and 1.3 GB, now 1.6 s and 120 MB; the limit leaves room for a loaded machine)
    let m = 4000;
    let mut src = String::from(
        "step :: Int -> Maybe Int\nstep x = if x > 100000000 then Nothing else Just (x + 1)\n\n\
         f :: Int -> Maybe Int\nf x0 = do\n",
    );
    for i in 1..=m {
        src.push_str(&format!("  x{i} <-? step x{}\n", i - 1));
    }
    src.push_str(&format!(
        "  Just x{m}\n\nmain :: IO ()\nmain = case f 0 of\n  Nothing -> putStrLn \"none\"\n  \
         Just v -> putStrLn (showInt v)\n"
    ));
    let binds = write("long_binds.axi", &src);
    for (f, last) in [
        (&block, format!("{}\n", n - 1)),
        (&chain, format!("{n}\n")),
        (&binds, format!("{m}\n")),
    ] {
        let t = std::time::Instant::now();
        let out = run(&["--backend", "cranelift"], f);
        let secs = t.elapsed().as_secs_f64();
        assert!(
            out.status.success(),
            "{}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert!(String::from_utf8_lossy(&out.stdout).ends_with(&last));
        assert!(secs < 60.0, "{} took {secs:.1}s to compile", f.display());
    }
}

#[test]
fn a_list_destructor_frees_its_spine_in_a_loop() {
    // the generated destructor frees the cell, then drops the tail by a tail call (a loop
    // after LLVM), so freeing a list takes no stack per element
    let f = write(
        "drop_loop.axi",
        "build :: Int -> List Int -> List Int\n\
         build n acc = if n == 0 then acc else build (n - 1) (Cons n acc)\n\n\
         total :: List Int -> Int -> Int\n\
         total xs acc = case xs of\n  Nil -> acc\n  Cons y ys -> total ys (acc + y)\n\n\
         main :: Int\n\
         main = total (build 2000000 Nil) 0\n",
    );
    let core = run(&["--emit", "core"], &f);
    let text = String::from_utf8_lossy(&core.stdout);
    let body: String = text
        .lines()
        .skip_while(|l| !l.starts_with("axion_drop_List"))
        .skip(1)
        .take_while(|l| l.starts_with(' '))
        .collect::<Vec<_>>()
        .join("\n");
    assert!(
        body.contains("ret call axion_drop_List"),
        "the tail is not dropped by a tail call:\n{body}"
    );
    let free = body.find("rtcall axion_free _p").expect("frees the cell");
    let tail = body.find("ret call axion_drop_List").unwrap();
    assert!(
        free < tail,
        "the cell must be freed before the tail call:\n{body}"
    );
    // native backends only: the interpreter frees a value this long recursively itself
    for flags in [&["--backend", "cranelift"][..], &["--release"]] {
        let out = run(flags, &f);
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "2000001000000\n",
            "{flags:?}"
        );
    }
}

#[test]
fn native_recursion_continues_on_new_stack_segments() {
    // two functions recursing into each other, 6 000 000 deep: at least 90 MB of stack natively, past
    // the 64 MiB that a stack meets a segment boundary within (`axion_rt::segstack`)
    let f = write(
        "segments.axi",
        "evens :: Int -> List Int\n\
         evens n = if n == 0 then Nil else Cons n (odds (n - 1))\n\n\
         odds :: Int -> List Int\n\
         odds n = if n == 0 then Nil else Cons 0 (evens (n - 1))\n\n\
         main :: IO ()\n\
         main = putStrLn (showInt (length (evens 6000000)))\n",
    );
    for flags in [&["--backend", "cranelift"][..], &["--release"]] {
        let out = run(flags, &f);
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "6000000\n",
            "{flags:?}"
        );
        // the recursion did leave its first stack: with no segment allowed, it stops cleanly
        let out = Command::new(env!("CARGO_BIN_EXE_axionc"))
            .args(flags)
            .arg(&f)
            .env("AXION_STACK_LIMIT", "1")
            .output()
            .unwrap();
        let err = String::from_utf8_lossy(&out.stderr);
        assert_eq!(out.status.code(), Some(1), "{flags:?}: {err}");
        assert!(err.contains(MSG), "{flags:?}: {err}");
    }
}

#[test]
fn recursion_through_a_closure_continues_on_new_stack_segments() {
    // `down` reaches itself only through the function kept in an `F`: a call through a closure is
    // an edge to every function a closure is made of (`core::stack_components`), so the cycle
    // down -> apply -> lam -> down checks its stack like a cycle of direct calls. 2 000 000 deep is
    // past a 64 MiB segment on both backends.
    let f = write(
        "closure_segments.axi",
        "data F = F (Int -> List Int)\n\n\
         apply :: F -> Int -> List Int\n\
         apply f n = case f of\n  F k -> k n\n\n\
         down :: Int -> List Int\n\
         down n = if n == 0 then Nil else Cons n (apply (F down) (n - 1))\n\n\
         main :: IO ()\n\
         main = putStrLn (showInt (length (down 2000000)))\n",
    );
    for flags in [&["--backend", "cranelift"][..], &["--release"]] {
        let out = run(flags, &f);
        assert!(
            out.status.success(),
            "{flags:?}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert_eq!(
            String::from_utf8_lossy(&out.stdout),
            "2000000\n",
            "{flags:?}"
        );
        // it did leave its first stack: with no segment allowed, it stops cleanly
        let out = Command::new(env!("CARGO_BIN_EXE_axionc"))
            .args(flags)
            .arg(&f)
            .env("AXION_STACK_LIMIT", "1")
            .output()
            .unwrap();
        let err = String::from_utf8_lossy(&out.stderr);
        assert_eq!(out.status.code(), Some(1), "{flags:?}: {err}");
        assert!(err.contains(MSG), "{flags:?}: {err}");
    }
}

#[test]
fn only_unbounded_recursion_checks_its_stack() {
    let f = write(
        "checked.axi",
        "fib :: Int -> Int\n\
         fib n = if n < 2 then n else fib (n - 1) + fib (n - 2)\n\n\
         loop :: Int -> Int -> Int\n\
         loop n acc = if n == 0 then acc else loop (n - 1) (acc + n)\n\n\
         twice :: Int -> Int\n\
         twice x = x * 2\n\n\
         main :: Int\n\
         main = twice (fib 20 + loop 10 0)\n",
    );
    let out = run(&["--release", "--emit", "llvm"], &f);
    let ir = String::from_utf8_lossy(&out.stdout);
    let body = |name: &str| -> String {
        ir.lines()
            .skip_while(|l| !l.starts_with(&format!("define internal i64 @\"ax_{name}\"")))
            .take_while(|l| *l != "}")
            .collect::<Vec<_>>()
            .join("\n")
    };
    assert!(
        body("fib").contains("@axion_stack_grow1"),
        "{}",
        body("fib")
    );
    // every other level: `fib` calls its unchecked twin, which calls `fib`
    let twin = body("fib$nochk");
    assert!(
        body("fib").contains("@\"ax_fib$nochk\"("),
        "{}",
        body("fib")
    );
    assert!(twin.contains("call i64 @\"ax_fib\"("), "{twin}");
    assert!(!twin.contains("axion_stack_grow"), "{twin}");
    // a loop and a function that does not recurse keep their stack, unchecked
    assert!(
        !body("loop").contains("axion_stack_grow"),
        "{}",
        body("loop")
    );
    assert!(
        !body("twice").contains("axion_stack_grow"),
        "{}",
        body("twice")
    );
    assert!(
        !body("main").contains("axion_stack_grow"),
        "{}",
        body("main")
    );
}
