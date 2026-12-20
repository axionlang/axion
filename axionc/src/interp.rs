//! Tree-walking interpreter for the L0/L1 subset — the "run" of the walking
//! skeleton (§17). It is the embryo of the `--dev` fast-path; the native backend
//! (Cranelift/LLVM) is the target of later phases.
#![allow(clippy::pedantic)]

use crate::ast::*;
use crate::fxhash::{HashMap, HashSet};
use std::cell::RefCell;
use std::rc::Rc;

/// An FFI import's argument C types and result C type (§18), shared by its partial applications.
/// An FFI import as the interpreter calls it, shared by every partial application (kept behind
/// one `Rc` so `Value` stays small: the interpreter's frames hold `Value`s).
#[derive(Debug)]
struct ForeignSig {
    /// the C symbol dlsym resolves (an alias binds an uppercase C name)
    sym: String,
    arity: usize,
    /// false for signatures the interpreter cannot call faithfully (§18 #4)
    interp_safe: bool,
    /// the C types of the arguments and the result (narrow ints are truncated + extended)
    cargs: Vec<crate::ast::CTy>,
    cret: crate::ast::CTy,
}

type Env = Rc<Scope>;

struct Scope {
    vars: RefCell<HashMap<String, Value>>,
    parent: Option<Env>,
}

/// Table of top-level functions and constructors, resolved by name at runtime.
pub struct Program {
    funcs: HashMap<String, Rc<Func>>,
    cons: HashMap<String, Vec<String>>, // constructor → field names (in order)
    selectors: HashSet<String>,         // field names usable as selectors
    // FFI: Axión name → (dlsym C symbol, arity, interp-safe). `interp_safe` (§18 #4) is false for
    // float/pointer/arity>3 signatures the interp cannot execute faithfully — those are native-only.
    foreigns: HashMap<String, std::rc::Rc<ForeignSig>>,
    methods: HashSet<String>, // typeclass method names (dynamic dispatch)
    con_type: HashMap<String, String>, // constructor → data type name (for dispatch)
}

#[derive(Clone)]
enum Value {
    Int(i64),
    /// Arbitrary-precision `Integer` (§ Listing 1.4) — no overflow, at a runtime cost.
    Integer(crate::bigint::BigInt),
    Float(f64),
    /// A `String`: its bytes, as natively — not necessarily UTF-8 (`chr 200`, a cut through a
    /// multi-byte character, a byte read from a file or the keyboard), so `strLen`, `charAt`,
    /// `substr`, `chr` and every I/O primitive agree with the native backends byte for byte.
    Str(Vec<u8>),
    Bool(bool),
    #[allow(dead_code)] // `()` — still handled in the matches (main :: (), etc.)
    Unit,
    /// Legacy IO-output value. No longer constructed — `putStr`/`putStrLn` now write to
    /// the [`OUT`] sink immediately — but kept so the exhaustive matches (`render_main`,
    /// `type_name`, `RtType`) stay stable.
    #[allow(dead_code)]
    Io(String),
    Closure {
        def: Rc<Func>,
        env: Env,
        args: Vec<Value>,
    },
    Builtin {
        name: &'static str,
        args: Vec<Value>,
    },
    /// A tuple (e.g. the result of `split`).
    Tuple(Vec<Value>),
    /// A record: constructor + fields (in construction order). The fields are shared: values
    /// never change (an update builds a new record), and copying them on every clone of the
    /// value made a list built by recursion quadratic in time and memory.
    Record {
        con: String,
        fields: Rc<[(String, Value)]>,
    },
    /// A constructor not yet applied (arity = number of fields).
    Ctor {
        name: String,
        field_names: Vec<String>,
        args: Vec<Value>,
    },
    /// A field selector (`pid`, `status`, …), arity 1.
    Selector {
        field: String,
    },
    /// An FFI import (§18) not yet applied (Int ABI; resolved by dlsym). `interp_safe` is false for
    /// signatures the interpreter cannot call faithfully (float/pointer args, arity > 3) — those
    /// are native-only and refused explicitly at the call site (§18 #4).
    Foreign {
        sig: std::rc::Rc<ForeignSig>,
        args: Vec<Value>,
    },
    /// A dense linear `Array` (§A). `Rc<RefCell<…>>` models the native in-place semantics:
    /// `setArray` mutates and returns the SAME handle, so threading the array linearly sees the
    /// updates (O(1) per set, like the native backend — not an O(n) copy). Elements are `Value`s
    /// (so `Array Float` holds `Value::Float`, `Array Int` holds `Value::Int`), unlike the native
    /// i64-bit-pattern representation. The linear type system forbids aliasing, so the shared `Rc`
    /// is never observed as a stale copy by a valid program.
    Array(Rc<RefCell<Vec<Value>>>),
    /// A SIMD vector of `Float` lanes (`F64x2`/`F64x4`, `simd.rs`).
    VecF(Vec<f64>),
    /// A SIMD vector of `Int` lanes (`I64x2`/`I64x4`).
    VecI(Vec<i64>),
    /// A session endpoint (§6): the id of its buffer in the scheduler (§11).
    Endpoint(usize),
    /// An unresolved typeclass method: on receiving the 1st argument, it dispatches
    /// by that argument's type head to the instance implementation.
    Method {
        name: String,
    },
}

pub type RunError = String;

fn empty_env() -> Env {
    Rc::new(Scope {
        vars: RefCell::new(HashMap::default()),
        parent: None,
    })
}

fn child_env(parent: &Env) -> Env {
    Rc::new(Scope {
        vars: RefCell::new(HashMap::default()),
        parent: Some(parent.clone()),
    })
}

/// The scope in the chain that binds `name`, and the bound value — the scope is
/// returned too so a forced thunk can be written back into its slot (memoization).
fn lookup_scope(env: &Env, name: &str) -> Option<(Env, Value)> {
    let mut cur = Some(env.clone());
    while let Some(e) = cur {
        if let Some(v) = e.vars.borrow().get(name) {
            return Some((e.clone(), v.clone()));
        }
        cur = e.parent.clone();
    }
    None
}

/// Builds the top-level table (functions, constructors, selectors) of the module.
fn build_program(module: &Module) -> Program {
    let mut funcs = HashMap::default();
    for f in &module.funcs {
        funcs.insert(f.name.clone(), Rc::new(f.clone()));
    }
    let mut cons = HashMap::default();
    let mut selectors = HashSet::default();
    let mut con_type = HashMap::default();
    for d in &module.datas {
        for c in &d.cons {
            con_type.insert(c.name.clone(), d.name.clone());
            // positional fields get synthetic names "_0", "_1", …
            let names: Vec<String> = c
                .fields
                .iter()
                .enumerate()
                .map(|(i, f)| {
                    if f.name.is_empty() {
                        format!("_{i}")
                    } else {
                        f.name.clone()
                    }
                })
                .collect();
            for f in &c.fields {
                if !f.name.is_empty() {
                    selectors.insert(f.name.clone());
                }
            }
            cons.insert(c.name.clone(), names);
        }
    }
    let foreigns = module
        .foreigns
        .iter()
        .map(|f| {
            (f.name.clone(), {
                let (args, cret) = f.ffi_kinds();
                std::rc::Rc::new(ForeignSig {
                    sym: f.c_symbol(),
                    arity: f.sig.param_mults().len(),
                    interp_safe: f.interp_safe(),
                    cargs: args.into_iter().map(|(_, t)| t).collect(),
                    cret,
                })
            })
        })
        .collect();
    // method names of all classes (what triggers dynamic dispatch)
    let methods = module
        .classes
        .iter()
        .flat_map(|c| c.methods.iter().map(|(m, _)| m.clone()))
        .collect();
    Program {
        funcs,
        cons,
        selectors,
        methods,
        con_type,
        foreigns,
    }
}

/// A `String` value from Rust text.
fn vstr(s: impl Into<String>) -> Value {
    Value::Str(s.into().into_bytes())
}

/// A `String`'s bytes as an OS string (a path, an environment variable, a command line): bytes
/// pass through unchanged, as natively.
fn os(b: &[u8]) -> &std::ffi::OsStr {
    #[cfg(unix)]
    {
        std::os::unix::ffi::OsStrExt::from_bytes(b)
    }
    #[cfg(not(unix))]
    {
        std::ffi::OsStr::new(std::str::from_utf8(b).unwrap_or(""))
    }
}

/// An OS string's bytes (a file name, an environment value), unchanged.
fn os_bytes(s: &std::ffi::OsStr) -> Vec<u8> {
    #[cfg(unix)]
    {
        std::os::unix::ffi::OsStrExt::as_bytes(s).to_vec()
    }
    #[cfg(not(unix))]
    {
        s.to_string_lossy().into_owned().into_bytes()
    }
}

/// A `String`'s bytes as text, for a message (invalid UTF-8 shown as U+FFFD).
fn txt(b: &[u8]) -> std::borrow::Cow<'_, str> {
    String::from_utf8_lossy(b)
}

thread_local! {
    /// The interpreter's stdout sink. `None` = STREAM: write immediately to the real
    /// stdout (matching the native backends, so output produced before an `exitWith` is
    /// not lost). `Some(buf)` = CAPTURE: accumulate into `buf` (the browser playground's
    /// `run_capture`). `putStr`/`putStrLn` route through [`emit`]; they no longer thread
    /// output through `Value::Io`, so ordering follows strict evaluation order.
    static OUT: std::cell::RefCell<Option<Vec<u8>>> = const { std::cell::RefCell::new(None) };
}

/// Write `s` (bytes, as natively) to stdout: append to the capture buffer, or stream it immediately.
fn emit(s: &[u8]) {
    OUT.with(|o| {
        let mut o = o.borrow_mut();
        match o.as_mut() {
            Some(buf) => buf.extend_from_slice(s),
            None => {
                use std::io::Write;
                let mut out = std::io::stdout().lock();
                let _ = out.write_all(s);
                let _ = out.flush();
            }
        }
    });
}

/// Compiles the module into a `Program`, runs `main`, and RETURNS the program's output
/// as a string (rather than printing it) — output is collected via the CAPTURE sink, so
/// capturing is exact. Used by the browser playground; [`run`] is the streaming wrapper.
#[cfg_attr(not(feature = "wasm"), allow(dead_code))]
pub fn run_capture(module: &Module) -> Result<String, RunError> {
    // FFI (§18): loads the user's libraries into the global symbol space, so
    // `call_foreign`'s `dlsym(RTLD_DEFAULT)` finds them. No FFI in a wasm build.
    #[cfg(feature = "native")]
    crate::ffi::load_libs_lenient(&module.foreign_libs_interp());
    let prog = build_program(module);
    let main = prog
        .funcs
        .get("main")
        .ok_or_else(|| "there is no 'main' to run".to_string())?
        .clone();
    let base = empty_env();
    // CAPTURE mode: `putStr`/`putStrLn` accumulate into the sink during evaluation.
    OUT.with(|o| *o.borrow_mut() = Some(Vec::new()));
    let v = run_func(&prog, &main, &base, Vec::new());
    let captured = OUT.with(|o| o.borrow_mut().take().unwrap_or_default());
    let v = v?;
    Ok(String::from_utf8_lossy(&captured).into_owned() + &render_main(v)?)
}

/// The trailing rendering of `main`'s result: nothing for `IO ()`; the value for a
/// `main :: Int`/`Bool`/… (like the native backend, so the paths agree).
fn render_main(v: Value) -> Result<String, RunError> {
    match v {
        Value::Io(s) => Ok(s), // no longer produced, but harmless
        Value::Unit => Ok(String::new()),
        Value::Int(n) => Ok(format!("{n}\n")),
        Value::Integer(n) => Ok(format!("{n}\n")),
        Value::Float(f) => Ok(format!("{f}\n")),
        Value::Bool(b) => Ok(format!("{b}\n")),
        other => Err(format!(
            "'main' should be an IO action (or Int), was {}",
            type_name(&other)
        )),
    }
}

/// Compiles the module into a `Program` and runs `main`, STREAMING its output (the
/// default `None` sink writes each `putStr` immediately), then prints a non-IO result.
pub fn run(module: &Module) -> Result<(), RunError> {
    #[cfg(feature = "native")]
    crate::ffi::load_libs_lenient(&module.foreign_libs_interp());
    let prog = build_program(module);
    let main = prog
        .funcs
        .get("main")
        .ok_or_else(|| "there is no 'main' to run".to_string())?
        .clone();
    let v = run_func(&prog, &main, &empty_env(), Vec::new())?;
    print!("{}", render_main(v)?);
    Ok(())
}

fn type_name(v: &Value) -> &'static str {
    match v {
        Value::Int(_) => "Int",
        Value::Integer(_) => "Integer",
        Value::Float(_) => "Float",
        Value::Str(_) => "String",
        Value::Bool(_) => "Bool",
        Value::Unit => "()",
        Value::Io(_) => "IO",
        Value::Tuple(_) => "tuple",
        Value::Record { .. } => "record",
        Value::Array(_) => "Array",
        Value::VecF(_) | Value::VecI(_) => "SIMD vector",
        Value::Endpoint(_) => "endpoint",
        Value::Closure { .. }
        | Value::Builtin { .. }
        | Value::Ctor { .. }
        | Value::Selector { .. }
        | Value::Method { .. }
        | Value::Foreign { .. } => "function",
    }
}

/// Type head of a value, to dispatch a typeclass method. Records
/// map to the name of their data type (`Some 42` → "Maybe").
fn value_type_head(prog: &Program, v: &Value) -> Option<String> {
    match v {
        Value::Int(_) => Some("Int".into()),
        Value::Float(_) => Some("Float".into()),
        Value::Bool(_) => Some("Bool".into()),
        Value::Str(_) => Some("String".into()),
        Value::Record { con, .. } => prog.con_type.get(con).cloned(),
        _ => None,
    }
}

fn builtin_arity(name: &str) -> usize {
    if let Some(b) = crate::simd::builtin(name) {
        return crate::simd::arity(b);
    }
    match name {
        "substr" | "setArray" | "readDirListing" | "pokeU32" | "pokeU8" | "pokeU16" | "pokeU64"
        | "pokeF64" => 3,
        "join" | "strAppend" | "strJoin" | "divInteger" | "modInteger" | "charAt" | "strCmp"
        | "writeFile" | "renameFile" | "execCapture" | "execStatus" | "netConnect" | "netSend"
        | "newArray" | "getArray" | "arrayDot" | "peekU8" | "peekU16" | "peekU32" | "peekU64"
        | "peekF64" | "bufPtrN" | "fileRead" | "xorInPlace" | "parFor" | "peekAddrU8"
        | "peekAddrU16" | "peekAddrU32" | "peekAddrI32" | "peekAddrU64" => 2,
        "pokeAddrU8" | "pokeAddrU16" | "pokeAddrU32" | "pokeAddrU64" => 3,
        "netSendBuf" => 4,
        "netPoll" | "netRecvBuf" | "netSendFd" | "fdMap" | "mapReadU8" | "mapReadU32"
        | "mapResize" | "fdRead" => 2,
        "mapWriteU32" | "fdMapAt" => 3,
        "mapFill32" => 4,
        "mapCopy" => 5,
        _ => 1,
    }
}

fn clause_arity(def: &Func) -> usize {
    def.clauses.first().map(|c| c.pats.len()).unwrap_or(0)
}

/// Read a little-endian unsigned `width`-byte word from a Buffer (modelled as a `Value::Array`
/// of per-byte `Int`s), bounds-checked. Returns the value as `Int` (a full u64 wraps to i64,
/// matching the native `u64 as i64`).
fn buf_peek(buf: &Value, off: &Value, width: usize) -> Result<Value, String> {
    let (Value::Array(a), Value::Int(o)) = (buf, off) else {
        return Err("buffer peek: expected a Buffer and an Int offset".into());
    };
    let v = a.borrow();
    let o =
        usize::try_from(*o).map_err(|_| "axion: buffer bounds — negative offset".to_string())?;
    if o + width > v.len() {
        return Err(format!(
            "axion: buffer bounds — index {o} out of range [0, {})",
            v.len()
        ));
    }
    let mut acc: u64 = 0;
    for i in 0..width {
        let byte = match v.get(o + i) {
            Some(Value::Int(x)) => (*x as u8) as u64,
            _ => 0,
        };
        acc |= byte << (8 * i);
    }
    Ok(Value::Int(acc as i64))
}

/// Write `val` as a little-endian `width`-byte word into a Buffer, bounds-checked; returns 0.
fn buf_poke(buf: &Value, off: &Value, val: i64, width: usize) -> Result<Value, String> {
    let (Value::Array(a), Value::Int(o)) = (buf, off) else {
        return Err("buffer poke: expected a Buffer and an Int offset".into());
    };
    let n = a.borrow().len();
    let o =
        usize::try_from(*o).map_err(|_| "axion: buffer bounds — negative offset".to_string())?;
    if o + width > n {
        return Err(format!(
            "axion: buffer bounds — index {o} out of range [0, {n})"
        ));
    }
    let uv = val as u64;
    let mut m = a.borrow_mut();
    for i in 0..width {
        m[o + i] = Value::Int(((uv >> (8 * i)) & 0xFF) as i64);
    }
    Ok(Value::Int(0))
}

/// Read one line from stdin (trailing newline stripped, "" at EOF). When `hide` is set
/// this is the echo-off passphrase read; a terminal has its echo disabled for the read
/// via `stty` (a no-op on a pipe, so tests that feed stdin still work). Shared by the
/// interpreter and — to avoid a second copy — the Cranelift runtime (`codegen.rs`).
pub fn read_stdin_line(hide: bool) -> Vec<u8> {
    use std::io::BufRead;
    // Best-effort echo-off around the read; restored no matter how we return.
    struct EchoGuard(bool);
    impl EchoGuard {
        fn on() -> EchoGuard {
            // stderr is silenced so the "not a tty" complaint on a pipe stays invisible.
            let ok = std::process::Command::new("stty")
                .arg("-echo")
                .stderr(std::process::Stdio::null())
                .status()
                .map(|s| s.success())
                .unwrap_or(false);
            EchoGuard(ok)
        }
    }
    impl Drop for EchoGuard {
        fn drop(&mut self) {
            if self.0 {
                let _ = std::process::Command::new("stty")
                    .arg("echo")
                    .stderr(std::process::Stdio::null())
                    .status();
                eprintln!();
            }
        }
    }
    let _guard = hide.then(EchoGuard::on);
    let mut s = Vec::new();
    match std::io::stdin().lock().read_until(b'\n', &mut s) {
        Ok(0) | Err(_) => Vec::new(),
        Ok(_) => {
            while s.ends_with(b"\n") || s.ends_with(b"\r") {
                s.pop();
            }
            s
        }
    }
}

/// Set once a key read finds stdin ended (EOF, or the terminal gone); `stdinClosed` reads it.
static STDIN_EOF: std::sync::atomic::AtomicBool = std::sync::atomic::AtomicBool::new(false);

/// Read ONE keypress in raw mode — a single byte, no Enter — as a 1-char String (`""` at EOF).
/// On a tty, `stty raw -echo` disables line-buffering + echo for the read and is restored via
/// `stty sane` (a no-op on a pipe, so a scripted `printf 'jkq' | …` still works); the raw byte is
/// read either way. Mirrors the native `read_key_impl` (axion-rt). Powers the TUI `readKey`.
pub fn read_key() -> Vec<u8> {
    use std::io::Read;
    struct RawGuard(bool);
    impl RawGuard {
        fn on() -> RawGuard {
            let ok = std::process::Command::new("stty")
                .args(["raw", "-echo"])
                .stderr(std::process::Stdio::null())
                .status()
                .map(|s| s.success())
                .unwrap_or(false);
            RawGuard(ok)
        }
    }
    impl Drop for RawGuard {
        fn drop(&mut self) {
            if self.0 {
                let _ = std::process::Command::new("stty")
                    .arg("sane")
                    .stderr(std::process::Stdio::null())
                    .status();
            }
        }
    }
    let _guard = RawGuard::on();
    let mut b = [0u8; 1];
    match std::io::stdin().lock().read(&mut b) {
        Ok(1) => b.to_vec(),
        _ => {
            STDIN_EOF.store(true, std::sync::atomic::Ordering::Relaxed);
            Vec::new() // EOF or error
        }
    }
}

/// Mirror of the native `read_key_timeout_impl`: one raw keypress, or `""` if none arrives within
/// `ms` milliseconds (also `""` at EOF, after the same wait). Rather than `libc::poll` (axionc has no libc dep), the
/// interpreter uses `stty -icanon min 0 time <deciseconds>` so a single `read` returns 0 bytes on
/// timeout; `stty sane` restores the tty. `time` is deciseconds (100 ms granularity) — `ms` rounds
/// UP so a nonzero timeout never truncates to 0. A negative `ms` blocks (defers to `read_key`). On
/// a pipe `stty` is a no-op, so the read returns available bytes or `""` at EOF, matching native.
pub fn read_key_timeout(ms: i64) -> Vec<u8> {
    use std::io::Read;
    if ms < 0 {
        return read_key();
    }
    // VTIME is a u8 (deciseconds); round ms up so e.g. 25 ms → 1 ds, and clamp to [0, 255].
    let decis = if ms == 0 {
        0
    } else {
        ((ms + 99) / 100).clamp(1, 255)
    };
    struct RawGuard(bool);
    impl RawGuard {
        fn on(time: i64) -> RawGuard {
            let ok = std::process::Command::new("stty")
                .args(["-icanon", "-echo", "min", "0", "time", &time.to_string()])
                .stderr(std::process::Stdio::null())
                .status()
                .map(|s| s.success())
                .unwrap_or(false);
            RawGuard(ok)
        }
    }
    impl Drop for RawGuard {
        fn drop(&mut self) {
            if self.0 {
                let _ = std::process::Command::new("stty")
                    .arg("sane")
                    .stderr(std::process::Stdio::null())
                    .status();
            }
        }
    }
    let start = std::time::Instant::now();
    let guard = RawGuard::on(decis);
    let mut b = [0u8; 1];
    let r = std::io::stdin().lock().read(&mut b);
    // With the tty in `min 0 time N`, 0 bytes is a timeout. Without it (`stty` failed: a pipe, a
    // file, or a terminal that hung up), 0 bytes is the end of input, and so is any read error.
    let ended = match r {
        Ok(1) => return b.to_vec(),
        Ok(_) => !guard.0,
        Err(_) => true,
    };
    if ended {
        // input is gone for good: flag it and still take the full timeout, so a loop waiting only
        // for keys idles instead of spinning (as the native runtime does)
        STDIN_EOF.store(true, std::sync::atomic::Ordering::Relaxed);
        let left = std::time::Duration::from_millis(ms as u64).saturating_sub(start.elapsed());
        std::thread::sleep(left);
    }
    Vec::new() // timeout or EOF
}

/// Run a program with an explicit argv (`joined`, elements separated by '\n', argv[0]
/// first) and `input` fed on its stdin — NO shell, so nothing is word-split or
/// injection-prone and a secret can reach the child over the pipe. Returns the child's
/// captured stdout and exit code (`("", -1)` if it can't be spawned). Shared by the
/// interpreter and the Cranelift runtime (`codegen.rs`), matching the C `axion_exec_*`.
pub fn run_exec(joined: &[u8], input: &[u8], want_stdout: bool) -> (Vec<u8>, i64) {
    use std::io::Write;
    use std::process::{Command, Stdio};
    let mut parts = joined.split(|&b| b == b'\n').map(os);
    let prog = match parts.next() {
        Some(p) if !p.is_empty() => p,
        _ => return (Vec::new(), -1),
    };
    let mut cmd = Command::new(prog);
    // Only give the child a stdin PIPE when we actually have bytes to feed it. With no
    // input, INHERIT the terminal instead — otherwise a child that needs the tty (e.g.
    // `gpg`'s pinentry passphrase prompt) fails with "Inappropriate ioctl for device".
    cmd.args(parts).stdin(if input.is_empty() {
        Stdio::inherit()
    } else {
        Stdio::piped()
    });
    cmd.stdout(if want_stdout {
        Stdio::piped()
    } else {
        Stdio::inherit()
    });
    let mut child = match cmd.spawn() {
        Ok(c) => c,
        Err(_) => return (Vec::new(), -1),
    };
    if let Some(mut si) = child.stdin.take() {
        let _ = si.write_all(input); // dropped here → the child sees EOF
    }
    match child.wait_with_output() {
        Ok(o) => {
            let code = o.status.code().unwrap_or(-1) as i64;
            let out = if want_stdout { o.stdout } else { Vec::new() };
            (out, code)
        }
        Err(_) => (Vec::new(), -1),
    }
}

/// Evaluates `e`. Every recursion of the evaluator passes through here, so this is where it
/// moves onto a fresh heap-allocated stack segment when the current one runs low: the depth of a
/// program's recursion is bounded by memory, as in the native build, not by the thread's stack.
fn eval(prog: &Program, env: &Env, e: &Expr) -> Result<Value, RunError> {
    #[cfg(not(target_arch = "wasm32"))]
    {
        // room left that one evaluation step needs before reaching the next `eval`
        const RED_ZONE: usize = 1 << 20;
        const SEGMENT: usize = 64 << 20;
        if stacker::remaining_stack().is_some_and(|r| r < RED_ZONE) {
            return grown(SEGMENT, || eval_step(prog, env, e));
        }
        eval_step(prog, env, e)
    }
    #[cfg(target_arch = "wasm32")]
    {
        // The stack sits first in linear memory and grows down towards address 0, so the address
        // of a local is the room left. Past the red zone the program stops with the native
        // message instead of trapping out of the playground.
        const RED_ZONE: usize = 1 << 20;
        let here = 0u8;
        if std::ptr::addr_of!(here) as usize <= RED_ZONE {
            return Err("stack exhausted (recursion too deep)".into());
        }
        eval_step(prog, env, e)
    }
}

/// The most stack the interpreter's recursion may use, thread stack and heap segments together:
/// a quarter of the machine's memory (the values the recursion builds need room too), or
/// `AXION_STACK_LIMIT` bytes (the tests use a small one). Past it the program ends as a native one
/// does when its stack runs out (`axion: stack exhausted …`, status 1), rather than being killed
/// when memory runs out.
#[cfg(not(target_arch = "wasm32"))]
pub fn stack_budget() -> usize {
    use std::sync::OnceLock;
    static BUDGET: OnceLock<usize> = OnceLock::new();
    *BUDGET.get_or_init(|| {
        if let Some(n) = std::env::var("AXION_STACK_LIMIT")
            .ok()
            .and_then(|v| v.parse::<usize>().ok())
        {
            return n;
        }
        #[cfg(feature = "native")]
        if let Some(m) = axion_rt::stack_guard::physical_memory() {
            return m / 4;
        }
        usize::MAX
    })
}

/// The stack of the thread the interpreter runs on: the budget, up to 2 GiB (lazily committed:
/// only the pages a deep recursion touches cost memory). Past it, heap segments (`grown`) take the
/// rest of the budget.
#[cfg(not(target_arch = "wasm32"))]
pub fn thread_stack_size() -> usize {
    stack_budget().clamp(16 << 20, 2 << 30)
}

/// Runs `f` on a new heap stack segment of `size` bytes, if the thread's stack and the segments in
/// use stay within [`stack_budget`]; else the program ends with `axion: stack exhausted …`.
#[cfg(not(target_arch = "wasm32"))]
fn grown<R>(size: usize, f: impl FnOnce() -> R) -> R {
    use std::cell::Cell;
    thread_local! {
        static IN_USE: Cell<usize> = const { Cell::new(0) };
    }
    let used = IN_USE.with(Cell::get) + size;
    if thread_stack_size() + used > stack_budget() {
        eprintln!("axion: stack exhausted (recursion too deep)");
        std::process::exit(1);
    }
    IN_USE.with(|u| u.set(used));
    let r = stacker::grow(size, f);
    IN_USE.with(|u| u.set(u.get() - size));
    r
}

fn eval_step(prog: &Program, env: &Env, e: &Expr) -> Result<Value, RunError> {
    match e {
        Expr::Int(n, _) => Ok(Value::Int(*n)),
        Expr::Float(f, _) => Ok(Value::Float(*f)),
        Expr::Str(s, _) => Ok(vstr(s.clone())),
        Expr::Con(name, _) => match name.as_str() {
            "True" => Ok(Value::Bool(true)),
            "False" => Ok(Value::Bool(false)),
            "()" => Ok(Value::Unit),
            // `data` constructor (nullary already builds the record; else a Ctor)
            _ => resolve_var(prog, env, name),
        },
        Expr::Var(name, _) => resolve_var(prog, env, name),
        Expr::App(..) => eval_app(prog, env, e),
        Expr::BinOp(..) => eval_binop_expr(prog, env, e),
        Expr::If(c, t, el, _) => match eval(prog, env, c)? {
            Value::Bool(true) => eval(prog, env, t),
            Value::Bool(false) => eval(prog, env, el),
            other => Err(format!(
                "'if' condition should be Bool, was {}",
                type_name(&other)
            )),
        },
        Expr::Tuple(..) => eval_tuple(prog, env, e),
        Expr::Let(..) => eval_let(prog, env, e),
        Expr::Case(..) => eval_case(prog, env, e),
        Expr::RecordCon(..) => eval_record_con(prog, env, e),
        Expr::RecordUpd(..) => eval_record_upd(prog, env, e),
        // a lambda becomes a one-clause closure, capturing the current
        // env — reusing all the function-application machinery.
        Expr::Lam(..) => eval_lam(env, e),
    }
}

/// The applications that are not calls: `bound`, `parMap`, `connect` and `pipe3` run a scheduler.
/// Out of `eval_app`, whose frame every call of a deep recursion has.
#[inline(never)]
fn eval_special_form(prog: &Program, env: &Env, e: &Expr) -> Option<Result<Value, RunError>> {
    // `bound <body>` (§9/§11): opens the nursery and runs the scheduler
    // cooperative session scheduler instead of normal evaluation.
    if let (Some("bound"), args) = app_head(e) {
        if let Some(body) = args.last() {
            return Some(run_session(prog, body, env));
        }
    }
    // `parMap w xs` (§9): structured fork-join with its own nursery. Runs the
    // scheduler over one worker task per input and drains the replies into a list.
    if let (Some("parMap"), args) = app_head(e) {
        if args.len() == 2 {
            return Some(run_par_map(prog, env, args[0], args[1]));
        }
    }
    // `connect prod cons` (§9): worker↔worker — a producer and consumer on the two ends of
    // ONE channel (peer-to-peer, not via a parent); returns the consumer's result.
    if let (Some("connect"), args) = app_head(e) {
        if args.len() == 2 {
            return Some(run_connect(prog, env, args[0], args[1]));
        }
    }
    // `pipe3 s1 s2 s3` (§9): worker↔worker CHAIN — producer→relay→consumer over two channels
    // (data flows worker→worker→worker, not via a parent); returns the consumer's result.
    if let (Some("pipe3"), args) = app_head(e) {
        if args.len() == 3 {
            return Some(run_pipe3(prog, env, args[0], args[1], args[2]));
        }
    }
    None
}

/// `eval_step` for `App`, out of line: its locals would otherwise be in every evaluation's frame,
/// and a deep recursion has one per level.
#[inline(never)]
fn eval_app(prog: &Program, env: &Env, e: &Expr) -> Result<Value, RunError> {
    match e {
        Expr::App(f, x, _) => {
            // the combinators that run a scheduler instead of an application
            if let Some(r) = eval_special_form(prog, env, e) {
                return r;
            }
            let callee = eval(prog, env, f)?;
            let arg = eval(prog, env, x)?;
            apply(prog, callee, arg)
        }
        _ => unreachable!("eval_app on another expression"),
    }
}

/// `eval_step` for `BinOp`, out of line: its locals would otherwise be in every evaluation's frame,
/// and a deep recursion has one per level.
#[inline(never)]
fn eval_binop_expr(prog: &Program, env: &Env, e: &Expr) -> Result<Value, RunError> {
    match e {
        Expr::BinOp(op, l, r, _) => {
            let a = eval(prog, env, l)?;
            let b = eval(prog, env, r)?;
            match op.as_str() {
                // polymorphic `++`: strings concatenate; lists (or anything
                // else) delegate to the prelude's `append` — a single definition.
                // `++#str` is the String use resolved by inference (native path); `++#poly` one at
                // a type variable (no native lowering).
                "++" | "++#str" | "++#poly" => match (a, b) {
                    (Value::Str(mut x), Value::Str(y)) => {
                        x.extend_from_slice(&y);
                        Ok(Value::Str(x))
                    }
                    (a, b) => {
                        let f = resolve_var(prog, env, "append")?;
                        apply(prog, apply(prog, f, a)?, b)
                    }
                },
                // String comparisons (§text): byte-lexicographic, resolved by
                // inference from `== < >` when the operands are String.
                "==#str" | "<#str" | ">#str" => match (a, b) {
                    (Value::Str(x), Value::Str(y)) => {
                        let c = x.cmp(&y);
                        Ok(Value::Bool(match op.as_str() {
                            "==#str" => c == std::cmp::Ordering::Equal,
                            "<#str" => c == std::cmp::Ordering::Less,
                            _ => c == std::cmp::Ordering::Greater,
                        }))
                    }
                    _ => Err("String comparison on non-strings".to_string()),
                },
                o if is_builtin_op(o) => eval_binop(o, a, b),
                // operador infixo de utilizador (§8): `x `f` y` ≡ `f x y`.
                _ => {
                    let f = resolve_var(prog, env, op)?;
                    apply(prog, apply(prog, f, a)?, b)
                }
            }
        }
        _ => unreachable!("eval_binop_expr on another expression"),
    }
}

/// `eval_step` for `Tuple`, out of line: its locals would otherwise be in every evaluation's frame,
/// and a deep recursion has one per level.
#[inline(never)]
fn eval_tuple(prog: &Program, env: &Env, e: &Expr) -> Result<Value, RunError> {
    match e {
        Expr::Tuple(es, _) => {
            let mut vals = Vec::with_capacity(es.len());
            for e in es {
                vals.push(eval(prog, env, e)?);
            }
            Ok(Value::Tuple(vals))
        }
        _ => unreachable!("eval_tuple on another expression"),
    }
}

/// `eval_step` for `Let`, out of line: its locals would otherwise be in every evaluation's frame,
/// and a deep recursion has one per level.
#[inline(never)]
fn eval_let(prog: &Program, env: &Env, e: &Expr) -> Result<Value, RunError> {
    match e {
        Expr::Let(binds, body, _) => {
            let child = child_env(env);
            // Function bindings (arity > 0) are recursive closures capturing `child`, so they can
            // self- and mutually-recurse (and later bindings / the body can call them).
            for b in binds {
                if b.clauses.first().is_some_and(|c| !c.pats.is_empty()) {
                    child.vars.borrow_mut().insert(
                        b.name.clone(),
                        Value::Closure {
                            def: Rc::new(b.clone()),
                            env: child.clone(),
                            args: Vec::new(),
                        },
                    );
                }
            }
            // Value bindings (arity 0) are NON-recursive — ANF semantics, matching the native
            // `uniquify` pass ("the rhs is evaluated BEFORE `x` is bound"). Evaluate each RHS, in
            // source order, BEFORE inserting its name, so a SHADOWING `let x = f x` resolves the `x`
            // in its RHS to the OUTER binding, not itself — binding first (the old letrec behaviour)
            // infinite-loops on the common `let a = step a …` threading idiom. Axión is STRICT, so
            // forcing eagerly here also runs an unused effectful `let _ = writeFile …`, in order.
            for b in binds {
                if b.clauses.first().is_some_and(|c| c.pats.is_empty()) {
                    let v = eval_body(prog, &child, &b.clauses[0].body)?;
                    child.vars.borrow_mut().insert(b.name.clone(), v);
                }
            }
            eval(prog, &child, body)
        }
        _ => unreachable!("eval_let on another expression"),
    }
}

/// `eval_step` for `Case`, out of line: its locals would otherwise be in every evaluation's frame,
/// and a deep recursion has one per level.
#[inline(never)]
fn eval_case(prog: &Program, env: &Env, e: &Expr) -> Result<Value, RunError> {
    match e {
        Expr::Case(scrut, arms, _) => {
            // A `do` desugars to `case action of _ -> rest`: evaluating the scrutinee
            // performs its effects (stdout emitted to the sink in order) BEFORE the arm.
            let v = eval(prog, env, scrut)?;
            for (pat, body) in arms {
                let child = child_env(env);
                if match_pat(pat, &v, &child) {
                    return eval(prog, &child, body);
                }
            }
            Err("no 'case' arm matched".to_string())
        }
        _ => unreachable!("eval_case on another expression"),
    }
}

/// `eval_step` for `RecordCon`, out of line: its locals would otherwise be in every evaluation's frame,
/// and a deep recursion has one per level.
#[inline(never)]
fn eval_record_con(prog: &Program, env: &Env, e: &Expr) -> Result<Value, RunError> {
    match e {
        Expr::RecordCon(con, fields, _) => {
            let mut vals = Vec::with_capacity(fields.len());
            for (name, e) in fields {
                vals.push((name.clone(), eval(prog, env, e)?));
            }
            Ok(Value::Record {
                con: con.clone(),
                fields: vals.into(),
            })
        }
        _ => unreachable!("eval_record_con on another expression"),
    }
}

/// `eval_step` for `RecordUpd`, out of line: its locals would otherwise be in every evaluation's frame,
/// and a deep recursion has one per level.
#[inline(never)]
fn eval_record_upd(prog: &Program, env: &Env, e: &Expr) -> Result<Value, RunError> {
    match e {
        Expr::RecordUpd(base, updates, _) => {
            let base = eval(prog, env, base)?;
            let Value::Record { con, fields } = base else {
                return Err(format!(
                    "record update over a {} (not a record)",
                    type_name(&base)
                ));
            };
            // a new record: the old one may be shared, so its fields are copied (once)
            let mut fields_mut = fields.to_vec();
            for (name, e) in updates {
                let v = eval(prog, env, e)?;
                match fields_mut.iter_mut().find(|(f, _)| f == name) {
                    Some(slot) => slot.1 = v,
                    None => fields_mut.push((name.clone(), v)),
                }
            }
            Ok(Value::Record {
                con,
                fields: fields_mut.into(),
            })
        }
        _ => unreachable!("eval_record_upd on another expression"),
    }
}

/// `eval_step` for `Lam`, out of line: its locals would otherwise be in every evaluation's frame,
/// and a deep recursion has one per level.
#[inline(never)]
fn eval_lam(env: &Env, e: &Expr) -> Result<Value, RunError> {
    match e {
        Expr::Lam(pats, body, sp) => Ok(Value::Closure {
            def: Rc::new(Func {
                name: "<lambda>".to_string(),
                sig: None,
                constraints: Vec::new(),
                clauses: vec![Clause {
                    pats: pats.clone(),
                    body: Body::Plain((**body).clone()),
                    wher: Vec::new(),
                    span: *sp,
                }],
                span: *sp,
            }),
            env: env.clone(),
            args: Vec::new(),
        }),
        _ => unreachable!("eval_lam on another expression"),
    }
}

fn resolve_var(prog: &Program, env: &Env, name: &str) -> Result<Value, RunError> {
    if let Some((scope, v)) = lookup_scope(env, name) {
        // A `let`/`where` binding with no parameters is a thunk: it is stored as a
        // nullary closure, so a naive re-lookup re-runs its body every time it is
        // referenced (turning shared work into repeated work — e.g. `let h = f x in
        // h * h` evaluates `f x` twice, which is exponential over recursion). Axión
        // is strict, so force such a thunk once and cache the value in its slot;
        // native compiles `let` to a single shared value, so this also keeps the
        // interpreter in agreement with the native backends.
        if matches!(&v, Value::Closure { def, .. } if clause_arity(def) == 0) {
            let forced = force(prog, v)?;
            scope
                .vars
                .borrow_mut()
                .insert(name.to_string(), forced.clone());
            return Ok(forced);
        }
        return force(prog, v);
    }
    if let Some(def) = prog.funcs.get(name) {
        let v = Value::Closure {
            def: def.clone(),
            env: empty_env(),
            args: Vec::new(),
        };
        return force(prog, v);
    }
    if let Some(field_names) = prog.cons.get(name) {
        let v = Value::Ctor {
            name: name.to_string(),
            field_names: field_names.clone(),
            args: Vec::new(),
        };
        return force(prog, v);
    }
    if prog.selectors.contains(name) {
        return Ok(Value::Selector {
            field: name.to_string(),
        });
    }
    if prog.methods.contains(name) {
        return Ok(Value::Method {
            name: name.to_string(),
        });
    }
    if let Some(sig) = prog.foreigns.get(name) {
        // a C function of no arguments (`rand :: I32`): each mention is a call
        if sig.arity == 0 {
            return run_foreign(sig, &[]);
        }
        return Ok(Value::Foreign {
            sig: sig.clone(),
            args: Vec::new(),
        });
    }
    if let Some(n) = crate::simd::static_name(name) {
        return Ok(Value::Builtin {
            name: n,
            args: Vec::new(),
        });
    }
    match name {
        "otherwise" => Ok(Value::Bool(true)),
        "putStrLn" => Ok(Value::Builtin {
            name: "putStrLn",
            args: Vec::new(),
        }),
        "putStr" => Ok(Value::Builtin {
            name: "putStr",
            args: Vec::new(),
        }),
        "ePutStrLn" => Ok(Value::Builtin {
            name: "ePutStrLn",
            args: Vec::new(),
        }),
        "ePutStr" => Ok(Value::Builtin {
            name: "ePutStr",
            args: Vec::new(),
        }),
        "showInt" => Ok(Value::Builtin {
            name: "showInt",
            args: Vec::new(),
        }),
        "showFloat" => Ok(Value::Builtin {
            name: "showFloat",
            args: Vec::new(),
        }),
        "fromInt" => Ok(Value::Builtin {
            name: "fromInt",
            args: Vec::new(),
        }),
        "bignumFromStr" => Ok(Value::Builtin {
            name: "bignumFromStr",
            args: Vec::new(),
        }),
        "showInteger" => Ok(Value::Builtin {
            name: "showInteger",
            args: Vec::new(),
        }),
        "divInteger" => Ok(Value::Builtin {
            name: "divInteger",
            args: Vec::new(),
        }),
        "modInteger" => Ok(Value::Builtin {
            name: "modInteger",
            args: Vec::new(),
        }),
        "strAppend" => Ok(Value::Builtin {
            name: "strAppend",
            args: Vec::new(),
        }),
        "strJoin" => Ok(Value::Builtin {
            name: "strJoin",
            args: Vec::new(),
        }),
        "strLen" => Ok(Value::Builtin {
            name: "strLen",
            args: Vec::new(),
        }),
        "charAt" => Ok(Value::Builtin {
            name: "charAt",
            args: Vec::new(),
        }),
        "pokeU32" => Ok(Value::Builtin {
            name: "pokeU32",
            args: Vec::new(),
        }),
        "newBuffer" => Ok(Value::Builtin {
            name: "newBuffer",
            args: Vec::new(),
        }),
        "bufPtr" => Ok(Value::Builtin {
            name: "bufPtr",
            args: Vec::new(),
        }),
        // `free` consumes a Buffer; in the interp the byte-array model is Rc-reclaimed, so this is a
        // no-op returning 0 (it exists so a `borrow` scope, which desugars through `free`, runs here).
        "free" => Ok(Value::Builtin {
            name: "free",
            args: Vec::new(),
        }),
        "bufPtrN" => Ok(Value::Builtin {
            name: "bufPtrN",
            args: Vec::new(),
        }),
        "peekU8" => Ok(Value::Builtin {
            name: "peekU8",
            args: Vec::new(),
        }),
        "peekU16" => Ok(Value::Builtin {
            name: "peekU16",
            args: Vec::new(),
        }),
        "peekU32" => Ok(Value::Builtin {
            name: "peekU32",
            args: Vec::new(),
        }),
        "peekU64" => Ok(Value::Builtin {
            name: "peekU64",
            args: Vec::new(),
        }),
        "peekF64" => Ok(Value::Builtin {
            name: "peekF64",
            args: Vec::new(),
        }),
        "peekAddrU8" => Ok(Value::Builtin {
            name: "peekAddrU8",
            args: Vec::new(),
        }),
        "peekAddrU16" => Ok(Value::Builtin {
            name: "peekAddrU16",
            args: Vec::new(),
        }),
        "peekAddrU32" => Ok(Value::Builtin {
            name: "peekAddrU32",
            args: Vec::new(),
        }),
        "peekAddrI32" => Ok(Value::Builtin {
            name: "peekAddrI32",
            args: Vec::new(),
        }),
        "peekAddrU64" => Ok(Value::Builtin {
            name: "peekAddrU64",
            args: Vec::new(),
        }),
        "pokeAddrU8" => Ok(Value::Builtin {
            name: "pokeAddrU8",
            args: Vec::new(),
        }),
        "pokeAddrU16" => Ok(Value::Builtin {
            name: "pokeAddrU16",
            args: Vec::new(),
        }),
        "pokeAddrU32" => Ok(Value::Builtin {
            name: "pokeAddrU32",
            args: Vec::new(),
        }),
        "pokeAddrU64" => Ok(Value::Builtin {
            name: "pokeAddrU64",
            args: Vec::new(),
        }),
        "pokeU8" => Ok(Value::Builtin {
            name: "pokeU8",
            args: Vec::new(),
        }),
        "pokeU16" => Ok(Value::Builtin {
            name: "pokeU16",
            args: Vec::new(),
        }),
        "pokeU64" => Ok(Value::Builtin {
            name: "pokeU64",
            args: Vec::new(),
        }),
        "pokeF64" => Ok(Value::Builtin {
            name: "pokeF64",
            args: Vec::new(),
        }),
        "strCmp" => Ok(Value::Builtin {
            name: "strCmp",
            args: Vec::new(),
        }),
        "getEnv" => Ok(Value::Builtin {
            name: "getEnv",
            args: Vec::new(),
        }),
        "runCapture" => Ok(Value::Builtin {
            name: "runCapture",
            args: Vec::new(),
        }),
        "runStatus" => Ok(Value::Builtin {
            name: "runStatus",
            args: Vec::new(),
        }),
        "readFile" => Ok(Value::Builtin {
            name: "readFile",
            args: Vec::new(),
        }),
        "writeFile" => Ok(Value::Builtin {
            name: "writeFile",
            args: Vec::new(),
        }),
        "fileExists" => Ok(Value::Builtin {
            name: "fileExists",
            args: Vec::new(),
        }),
        "makeDir" => Ok(Value::Builtin {
            name: "makeDir",
            args: Vec::new(),
        }),
        "removeFile" => Ok(Value::Builtin {
            name: "removeFile",
            args: Vec::new(),
        }),
        "renameFile" => Ok(Value::Builtin {
            name: "renameFile",
            args: Vec::new(),
        }),
        "readDir" => Ok(Value::Builtin {
            name: "readDir",
            args: Vec::new(),
        }),
        "readDirListing" => Ok(Value::Builtin {
            name: "readDirListing",
            args: Vec::new(),
        }),
        "readDirTyped" => Ok(Value::Builtin {
            name: "readDirTyped",
            args: Vec::new(),
        }),
        "randHex" => Ok(Value::Builtin {
            name: "randHex",
            args: Vec::new(),
        }),
        "execCapture" => Ok(Value::Builtin {
            name: "execCapture",
            args: Vec::new(),
        }),
        "execStatus" => Ok(Value::Builtin {
            name: "execStatus",
            args: Vec::new(),
        }),
        "readLine" => Ok(Value::Builtin {
            name: "readLine",
            args: Vec::new(),
        }),
        "readSecret" => Ok(Value::Builtin {
            name: "readSecret",
            args: Vec::new(),
        }),
        "readKey" => Ok(Value::Builtin {
            name: "readKey",
            args: Vec::new(),
        }),
        "readKeyTimeout" => Ok(Value::Builtin {
            name: "readKeyTimeout",
            args: Vec::new(),
        }),
        "resized" => Ok(Value::Builtin {
            name: "resized",
            args: Vec::new(),
        }),
        "stdinClosed" => Ok(Value::Builtin {
            name: "stdinClosed",
            args: Vec::new(),
        }),
        "chr" => Ok(Value::Builtin {
            name: "chr",
            args: Vec::new(),
        }),
        "exitWith" => Ok(Value::Builtin {
            name: "exitWith",
            args: Vec::new(),
        }),
        "getArgs" => Ok(Value::Builtin {
            name: "getArgs",
            args: Vec::new(),
        }),
        "getArg" => Ok(Value::Builtin {
            name: "getArg",
            args: Vec::new(),
        }),
        "substr" => Ok(Value::Builtin {
            name: "substr",
            args: Vec::new(),
        }),
        "toFloat" => Ok(Value::Builtin {
            name: "toFloat",
            args: Vec::new(),
        }),
        "truncate" => Ok(Value::Builtin {
            name: "truncate",
            args: Vec::new(),
        }),
        "sqrt" => Ok(Value::Builtin {
            name: "sqrt",
            args: Vec::new(),
        }),
        "floor" => Ok(Value::Builtin {
            name: "floor",
            args: Vec::new(),
        }),
        "abs" => Ok(Value::Builtin {
            name: "abs",
            args: Vec::new(),
        }),
        "split" => Ok(Value::Builtin {
            name: "split",
            args: Vec::new(),
        }),
        // the imperative block (§5) is identity: `imperative e` = e.
        "imperative" => Ok(Value::Builtin {
            name: "imperative",
            args: Vec::new(),
        }),
        // FFI Ptr casts (§18): identity on the underlying i64 handle.
        // `nullPtr` is the null opaque handle (C NULL) — the constant 0, not a function.
        "nullPtr" => Ok(Value::Int(0)),
        "intToPtr" => Ok(Value::Builtin {
            name: "intToPtr",
            args: Vec::new(),
        }),
        "ptrToInt" => Ok(Value::Builtin {
            name: "ptrToInt",
            args: Vec::new(),
        }),
        "handleAddr" => Ok(Value::Builtin {
            name: "handleAddr",
            args: Vec::new(),
        }),
        // dense linear Array (§A): native-parity get/set/new + iota/sum/dot. Elements are `Value`s.
        "newArray" => Ok(Value::Builtin {
            name: "newArray",
            args: Vec::new(),
        }),
        "getArray" => Ok(Value::Builtin {
            name: "getArray",
            args: Vec::new(),
        }),
        "setArray" => Ok(Value::Builtin {
            name: "setArray",
            args: Vec::new(),
        }),
        "contractFailed" => Ok(Value::Builtin {
            name: "contractFailed",
            args: Vec::new(),
        }),
        "parFor" => Ok(Value::Builtin {
            name: "parFor",
            args: Vec::new(),
        }),
        "lenArray" => Ok(Value::Builtin {
            name: "lenArray",
            args: Vec::new(),
        }),
        "arrayIota" => Ok(Value::Builtin {
            name: "arrayIota",
            args: Vec::new(),
        }),
        "arraySum" => Ok(Value::Builtin {
            name: "arraySum",
            args: Vec::new(),
        }),
        "arrayDot" => Ok(Value::Builtin {
            name: "arrayDot",
            args: Vec::new(),
        }),
        "join" => Ok(Value::Builtin {
            name: "join",
            args: Vec::new(),
        }),
        // typed async-socket ops (docs/async-sockets.md) — Sock/Listener are i64 fds at runtime.
        "netConnect" => Ok(Value::Builtin {
            name: "netConnect",
            args: Vec::new(),
        }),
        "netListen" => Ok(Value::Builtin {
            name: "netListen",
            args: Vec::new(),
        }),
        "netAccept" => Ok(Value::Builtin {
            name: "netAccept",
            args: Vec::new(),
        }),
        "netRecv" => Ok(Value::Builtin {
            name: "netRecv",
            args: Vec::new(),
        }),
        "netSend" => Ok(Value::Builtin {
            name: "netSend",
            args: Vec::new(),
        }),
        "netClose" => Ok(Value::Builtin {
            name: "netClose",
            args: Vec::new(),
        }),
        "netCloseL" => Ok(Value::Builtin {
            name: "netCloseL",
            args: Vec::new(),
        }),
        "netSendBuf" => Ok(Value::Builtin {
            name: "netSendBuf",
            args: Vec::new(),
        }),
        n if WIRE_BUILTINS.contains(&n) => Ok(Value::Builtin {
            name: WIRE_BUILTINS
                .iter()
                .find(|w| **w == n)
                .copied()
                .unwrap_or("fdNum"),
            args: Vec::new(),
        }),
        "fileOpenRaw" => Ok(Value::Builtin {
            name: "fileOpenRaw",
            args: Vec::new(),
        }),
        "fileErrno" => Ok(Value::Builtin {
            name: "fileErrno",
            args: Vec::new(),
        }),
        "fileSize" => Ok(Value::Builtin {
            name: "fileSize",
            args: Vec::new(),
        }),
        "fileRead" => Ok(Value::Builtin {
            name: "fileRead",
            args: Vec::new(),
        }),
        "fileClose" => Ok(Value::Builtin {
            name: "fileClose",
            args: Vec::new(),
        }),
        "bufLen" => Ok(Value::Builtin {
            name: "bufLen",
            args: Vec::new(),
        }),
        "sumBytes" => Ok(Value::Builtin {
            name: "sumBytes",
            args: Vec::new(),
        }),
        "bufIota" => Ok(Value::Builtin {
            name: "bufIota",
            args: Vec::new(),
        }),
        "xorInPlace" => Ok(Value::Builtin {
            name: "xorInPlace",
            args: Vec::new(),
        }),
        _ => Err(format!("name not found at runtime: '{name}'")),
    }
}

/// Forces CAFs (arity-0 functions, like `main`, and nullary constructors)
/// evaluating the body / building the record.
fn force(prog: &Program, v: Value) -> Result<Value, RunError> {
    match v {
        Value::Closure { def, env, args } if args.len() >= clause_arity(&def) => {
            run_func(prog, &def, &env, args)
        }
        Value::Ctor {
            name,
            field_names,
            args,
        } if args.len() >= field_names.len() => Ok(build_record(name, field_names, args)),
        other => Ok(other),
    }
}

fn build_record(con: String, field_names: Vec<String>, args: Vec<Value>) -> Value {
    Value::Record {
        con,
        fields: field_names.into_iter().zip(args).collect(),
    }
}

fn apply(prog: &Program, callee: Value, arg: Value) -> Result<Value, RunError> {
    match callee {
        Value::Closure { def, env, mut args } => {
            args.push(arg);
            if args.len() >= clause_arity(&def) {
                run_func(prog, &def, &env, args)
            } else {
                Ok(Value::Closure { def, env, args })
            }
        }
        // anything else a value can be applied as, out of line: a deep recursion has an `apply`
        // frame per level, and only a closure call recurses
        other => apply_other(prog, other, arg),
    }
}

/// Calls the C function `sig` with `args` (all of them), or refuses one the interpreter cannot
/// call faithfully.
fn run_foreign(sig: &ForeignSig, args: &[Value]) -> Result<Value, RunError> {
    let name = &sig.sym;
    // §18 #4 — no silent divergence: the interpreter executes ONLY the FFI subset it can
    // call with full fidelity (all-scalar Int/Bool args + result, arity ≤ 3). A float or
    // pointer signature, or arity > 3, is native-only — refuse explicitly instead of
    // running a degraded approximation (lost buffer write-back, wrong float ABI).
    if !sig.interp_safe {
        return Err(format!(
            "FFI call to '{name}' is native-only: the interpreter cannot faithfully \
             execute float or pointer (String/Buffer/Ptr) arguments/results, or arity \
             beyond 3, without diverging from the compiled backends. Run it with \
             `--backend cranelift` or `--backend llvm` (`--release`)."
        ));
    }
    #[cfg(feature = "native")]
    {
        call_foreign(name, args, sig)
    }
    #[cfg(not(feature = "native"))]
    {
        let _ = args;
        Err(format!(
            "foreign function '{name}' is not available in the browser"
        ))
    }
}

/// `apply` for a callee that is not a closure: a built-in, constructor, selector, C function or
/// class method.
#[inline(never)]
fn apply_other(prog: &Program, callee: Value, arg: Value) -> Result<Value, RunError> {
    match callee {
        Value::Builtin { name, mut args } => {
            args.push(arg);
            if name == "parFor" && args.len() == 2 {
                run_par_for(prog, args)
            } else if args.len() >= builtin_arity(name) {
                run_builtin(name, args)
            } else {
                Ok(Value::Builtin { name, args })
            }
        }
        Value::Ctor {
            name,
            field_names,
            mut args,
        } => {
            args.push(arg);
            if args.len() >= field_names.len() {
                Ok(build_record(name, field_names, args))
            } else {
                Ok(Value::Ctor {
                    name,
                    field_names,
                    args,
                })
            }
        }
        Value::Selector { field } => match arg {
            Value::Record { fields, .. } => fields
                .iter()
                .find(|(f, _)| *f == field)
                .map(|(_, v)| v.clone())
                .ok_or_else(|| format!("record without the field '{field}'")),
            other => Err(format!(
                "selector '.{field}' applied to a {} (not a record)",
                type_name(&other)
            )),
        },
        Value::Foreign { sig, mut args } => {
            args.push(arg);
            if args.len() >= sig.arity {
                run_foreign(&sig, &args)
            } else {
                Ok(Value::Foreign { sig, args })
            }
        }
        // Typeclass method: dispatches by the 1st argument's type head to
        // the instance implementation (`eq` over an Int → `eq$Int`), and applies.
        Value::Method { name } => {
            let head = value_type_head(prog, &arg).ok_or_else(|| {
                format!("no instance for method '{name}' over a {}", type_name(&arg))
            })?;
            let impl_fn = crate::ast::method_impl_name(&name, &head);
            let def = prog
                .funcs
                .get(&impl_fn)
                .ok_or_else(|| format!("no instance of method '{name}' for type {head}"))?;
            let callee = force(
                prog,
                Value::Closure {
                    def: def.clone(),
                    env: empty_env(),
                    args: Vec::new(),
                },
            )?;
            apply(prog, callee, arg)
        }
        other => Err(format!(
            "tried to apply something that is not a function: {}",
            type_name(&other)
        )),
    }
}

/// `fileOpenRaw` off-FFI: the raw fd of the opened file, or `-errno`.
#[cfg(unix)]
fn file_open(path: &std::ffi::OsStr) -> i64 {
    use std::os::fd::IntoRawFd;
    match std::fs::File::open(path) {
        Ok(f) => i64::from(f.into_raw_fd()),
        Err(e) => -i64::from(e.raw_os_error().unwrap_or(libc_eio())),
    }
}
#[cfg(not(unix))]
fn file_open(_path: &std::ffi::OsStr) -> i64 {
    -i64::from(libc_eio())
}

const fn libc_eio() -> i32 {
    5 // EIO
}

/// Borrow fd `f` as a `File` without taking ownership of it (the program closes it).
#[cfg(unix)]
#[allow(unsafe_code)]
fn with_fd<R>(f: i64, k: impl FnOnce(&mut std::fs::File) -> R) -> R {
    use std::os::fd::FromRawFd;
    // SAFETY: `f` is an fd this program opened with `fileOpenRaw` and has not closed (the checker
    // enforces close-exactly-once); ManuallyDrop keeps it open.
    let mut file = std::mem::ManuallyDrop::new(unsafe { std::fs::File::from_raw_fd(f as i32) });
    k(&mut file)
}

/// `fileSize` off-FFI (same contract as `axion_file_size`).
#[cfg(unix)]
fn file_size(f: i64) -> i64 {
    if f < 0 {
        return f;
    }
    with_fd(f, |file| match file.metadata() {
        Ok(m) if m.is_file() => m.len() as i64,
        Ok(m) if m.is_dir() => -21, // EISDIR
        Ok(_) => -22,               // EINVAL
        Err(e) => -i64::from(e.raw_os_error().unwrap_or(libc_eio())),
    })
}
#[cfg(not(unix))]
fn file_size(f: i64) -> i64 {
    f.min(-i64::from(libc_eio()))
}

/// `fileRead` off-FFI: the next (at most `n`) bytes; empty at end of file or on an error.
#[cfg(unix)]
fn file_read(f: i64, n: i64) -> Vec<u8> {
    use std::io::Read;
    if f < 0 || n <= 0 {
        return Vec::new();
    }
    let mut buf = vec![0u8; n as usize];
    let got = with_fd(f, |file| loop {
        match file.read(&mut buf) {
            Ok(k) => break k,
            Err(e) if e.kind() == std::io::ErrorKind::Interrupted => {}
            Err(_) => break 0,
        }
    });
    buf.truncate(got);
    buf
}
#[cfg(not(unix))]
fn file_read(_f: i64, _n: i64) -> Vec<u8> {
    Vec::new()
}

/// `fileClose` off-FFI: closes an open fd (a failed open has nothing to close).
#[cfg(unix)]
#[allow(unsafe_code)]
fn file_close(f: i64) {
    use std::os::fd::FromRawFd;
    if f >= 0 {
        // SAFETY: as in `with_fd`; this is the one close of the fd.
        drop(unsafe { std::fs::File::from_raw_fd(f as i32) });
    }
}
#[cfg(not(unix))]
fn file_close(_f: i64) {}

/// The unix-socket, fd, poll and mapping built-ins (`axion_rt::wire`). The interpreter calls the
/// same runtime functions the native code does: an `Fd` is the descriptor, a `Mapping` the
/// address of its runtime block.
const WIRE_BUILTINS: &[&str] = &[
    "unixListen",
    "unixConnect",
    "sockFd",
    "listenerFd",
    "netPoll",
    "netRecvBuf",
    "netTakeFd",
    "netSendFd",
    "fdNum",
    "fdClose",
    "fdFromBuffer",
    "fdMap",
    "mapLen",
    "mapAddr",
    "mapReadU8",
    "mapReadU32",
    "mapResize",
    "mapUnmap",
    "fdMemfd",
    "fdDup",
    "fdOpen",
    "fdMapAt",
    "fdRead",
    "mapWriteU32",
    "mapFill32",
    "mapCopy",
];

/// Bytes `[off, off + w)` of mapping `m` are in range (and writable, when `write`): else the
/// error the native code stops with.
#[cfg(feature = "native")]
fn map_range(name: &str, m: i64, off: i64, w: i64, write: bool) -> Result<(), RunError> {
    let len = rt1(axion_rt::ax_map_len, m);
    if off < 0 || w > len || off > len - w {
        return Err(format!(
            "axion: {name} bounds — index {off} out of range [0, {})",
            len.max(0)
        ));
    }
    if write && rt1(axion_rt::ax_map_writable, m) == 0 {
        return Err(format!("axion: {name}: the mapping is read-only"));
    }
    Ok(())
}

#[cfg(not(feature = "native"))]
fn wire_builtin(name: &str, _args: &[Value]) -> Result<Value, RunError> {
    Err(format!("{name}: sockets require the 'native' feature"))
}

/// A runtime `ax_map_*` call. Its argument is a `Mapping` value (the block `fdMap` made), used
/// linearly as the checker requires, exactly as the native code passes it (or the `Fd` and length
/// `fdMap` itself takes); bounds are checked by the callee or before the call.
#[cfg(feature = "native")]
#[allow(unsafe_code)]
fn rt1(f: unsafe extern "C" fn(i64) -> i64, a: i64) -> i64 {
    // SAFETY: see above — `a` is a live Mapping block
    unsafe { f(a) }
}

#[cfg(feature = "native")]
#[allow(unsafe_code)]
fn rt2(f: unsafe extern "C" fn(i64, i64) -> i64, a: i64, b: i64) -> i64 {
    // SAFETY: see `rt1` — `a` is a live Mapping block (or the `Fd` `fdMap` maps)
    unsafe { f(a, b) }
}

#[cfg(feature = "native")]
#[allow(unsafe_code)]
fn rt3(f: unsafe extern "C" fn(i64, i64, i64) -> i64, a: i64, b: i64, c: i64) -> i64 {
    // SAFETY: see `rt1` — `a` is a live Mapping block and the range was checked (`map_range`)
    unsafe { f(a, b, c) }
}

#[cfg(feature = "native")]
#[allow(unsafe_code)]
fn rt4(f: unsafe extern "C" fn(i64, i64, i64, i64) -> i64, a: i64, b: i64, c: i64, d: i64) -> i64 {
    // SAFETY: as `rt3`
    unsafe { f(a, b, c, d) }
}

#[cfg(feature = "native")]
#[allow(unsafe_code)]
fn rt5(f: unsafe extern "C" fn(i64, i64, i64, i64, i64) -> i64, a: [i64; 5]) -> i64 {
    // SAFETY: as `rt3` — both Mapping blocks are live and both ranges were checked
    unsafe { f(a[0], a[1], a[2], a[3], a[4]) }
}

#[cfg(feature = "native")]
fn wire_builtin(name: &str, args: &[Value]) -> Result<Value, RunError> {
    use axion_rt::wire;
    let bytes = |a: &Rc<RefCell<Vec<Value>>>| -> Vec<u8> {
        a.borrow()
            .iter()
            .map(|v| match v {
                Value::Int(b) => (*b & 0xFF) as u8,
                _ => 0,
            })
            .collect()
    };
    let buffer = |v: Vec<u8>| {
        Value::Array(Rc::new(RefCell::new(
            v.into_iter().map(|b| Value::Int(i64::from(b))).collect(),
        )))
    };
    Ok(match (name, args) {
        ("unixListen", [Value::Str(p)]) => Value::Int(wire::unix_listen(p)),
        ("unixConnect", [Value::Str(p)]) => Value::Int(wire::unix_connect(p)),
        ("sockFd" | "listenerFd" | "fdNum", [Value::Int(f)]) => Value::Int(*f),
        ("netPoll", [list, Value::Int(t)]) => {
            let fds: Vec<i64> = list_to_vec(list)?
                .into_iter()
                .map(|v| match v {
                    Value::Int(f) => f,
                    _ => -1,
                })
                .collect();
            vec_to_list(wire::poll(&fds, *t).into_iter().map(Value::Int).collect())
        }
        ("netRecvBuf", [Value::Int(f), Value::Int(n)]) => {
            let mut v = Vec::new();
            wire::recv(*f, *n, &mut v);
            buffer(v)
        }
        ("netSendBuf", [Value::Int(f), Value::Array(a), Value::Int(off), Value::Int(len)]) => {
            let b = bytes(a);
            let n = b.len() as i64;
            if *off < 0 || *len < 0 || *off > n || *len > n - off {
                return Err(format!(
                    "axion: netSendBuf bounds — index {} out of range [0, {})",
                    off.saturating_add(*len),
                    n + 1
                ));
            }
            Value::Int(wire::send(*f, &b[*off as usize..(*off + *len) as usize]))
        }
        ("netTakeFd", [Value::Int(s)]) => Value::Int(wire::take_fd(*s)),
        ("netSendFd", [Value::Int(s), Value::Int(f)]) => {
            wire::queue_fd(*s, *f);
            Value::Int(0)
        }
        ("fdClose", [Value::Int(f)]) => {
            wire::close(*f);
            Value::Unit
        }
        ("fdFromBuffer", [Value::Array(a)]) => Value::Int(wire::memfd(&bytes(a))),
        ("fdMap", [Value::Int(f), Value::Int(n)]) => Value::Int(rt2(axion_rt::ax_map_fd, *f, *n)),
        ("mapLen", [Value::Int(m)]) => Value::Int(rt1(axion_rt::ax_map_len, *m)),
        ("mapAddr", [Value::Int(m)]) => Value::Int(rt1(axion_rt::ax_map_addr, *m)),
        ("mapReadU8" | "mapReadU32", [Value::Int(m), Value::Int(off)]) => {
            let w = if name == "mapReadU8" { 1 } else { 4 };
            let len = rt1(axion_rt::ax_map_len, *m);
            if *off < 0 || w > len || *off > len - w {
                return Err(format!(
                    "axion: {name} bounds — index {off} out of range [0, {})",
                    len.max(0)
                ));
            }
            let read = if w == 1 {
                axion_rt::ax_map_read_u8
            } else {
                axion_rt::ax_map_read_u32
            };
            Value::Int(rt2(read, *m, *off))
        }
        ("mapResize", [Value::Int(m), Value::Int(n)]) => {
            Value::Int(rt2(axion_rt::ax_map_resize, *m, *n))
        }
        ("mapUnmap", [Value::Int(m)]) => {
            rt1(axion_rt::ax_map_unmap, *m);
            Value::Unit
        }
        ("fdMemfd", [Value::Int(n)]) => Value::Int(wire::memfd_rw(*n)),
        ("fdDup", [Value::Int(f)]) => Value::Int(wire::dup(*f)),
        ("fdOpen", [Value::Str(p)]) => Value::Int(wire::open_dev(p)),
        ("fdMapAt", [Value::Int(f), Value::Int(n), Value::Int(o)]) => {
            Value::Int(rt3(axion_rt::ax_map_fd_at, *f, *n, *o))
        }
        ("fdRead", [Value::Int(f), Value::Int(n)]) => {
            let mut v = Vec::new();
            wire::read(*f, *n, &mut v);
            buffer(v)
        }
        ("mapWriteU32", [Value::Int(m), Value::Int(off), Value::Int(v)]) => {
            map_range(name, *m, *off, 4, true)?;
            Value::Int(rt3(axion_rt::ax_map_write_u32, *m, *off, *v))
        }
        ("mapFill32", [Value::Int(m), Value::Int(off), Value::Int(k), Value::Int(v)]) => {
            if *k > 0 {
                map_range(name, *m, *off, k.saturating_mul(4), true)?;
            }
            Value::Int(rt4(axion_rt::ax_map_fill32, *m, *off, *k, *v))
        }
        (
            "mapCopy",
            [Value::Int(d), Value::Int(doff), Value::Int(src), Value::Int(soff), Value::Int(n)],
        ) => {
            if *n > 0 {
                map_range(name, *src, *soff, *n, false)?;
                map_range(name, *d, *doff, *n, true)?;
            }
            Value::Int(rt5(axion_rt::ax_map_copy, [*d, *doff, *src, *soff, *n]))
        }
        _ => return Err(format!("{name}: bad arguments")),
    })
}

/// Maps a typed async-socket builtin (docs/async-sockets.md) to the underlying libc socket op
/// implemented in `net_call_foreign`. `Sock`/`Listener` are i64 fds, so the mapping is a rename.
fn net_alias(name: &str) -> Option<&'static str> {
    Some(match name {
        "netConnect" => "ax_net_connect",
        "netListen" => "ax_net_listen",
        "netAccept" => "ax_net_accept",
        "netRecv" => "ax_net_recv",
        "netSend" => "ax_net_send",
        "netClose" | "netCloseL" => "ax_net_close",
        _ => return None,
    })
}

/// Networking FFI fallback — uses POSIX socket APIs directly (the interpreter
/// binary links against libc). These replicate `axion_rt.c` networking functions.
/// Struct layouts and constants come from `libc` (they differ per OS: e.g. FreeBSD's
/// `addrinfo` puts `ai_canonname` before `ai_addr`, and its sockaddrs carry a length byte).
#[cfg(feature = "native")]
#[allow(unsafe_code)]
fn net_call_foreign(name: &str, args: &[Value]) -> Option<Value> {
    fn get_str(v: &Value) -> Option<&[u8]> {
        match v {
            Value::Str(s) => Some(s),
            _ => None,
        }
    }
    fn get_int(v: &Value) -> Option<i64> {
        match v {
            Value::Int(n) => Some(*n),
            _ => None,
        }
    }
    // Suppress SIGPIPE on a send to a closed peer (Linux/BSD flag; macOS has no MSG_NOSIGNAL).
    #[cfg(not(any(target_os = "macos", target_os = "ios")))]
    const SEND_FLAGS: libc::c_int = libc::MSG_NOSIGNAL;
    #[cfg(any(target_os = "macos", target_os = "ios"))]
    const SEND_FLAGS: libc::c_int = 0;
    // SAFETY: POSIX socket API calls — well-known functions with stable ABIs.
    unsafe {
        match name {
            "ax_net_connect" => {
                let host = get_str(&args[0])?;
                let port = get_int(&args[1])?;
                let cstr = std::ffi::CString::new(host).ok()?;
                let mut hints: libc::addrinfo = std::mem::zeroed();
                hints.ai_family = libc::AF_INET;
                hints.ai_socktype = libc::SOCK_STREAM;
                let mut res: *mut libc::addrinfo = std::ptr::null_mut();
                if libc::getaddrinfo(cstr.as_ptr(), std::ptr::null(), &hints, &mut res) != 0
                    || res.is_null()
                {
                    return Some(Value::Int(-1));
                }
                let mut fd = -1i32;
                let mut rp = res;
                while !rp.is_null() {
                    let ai = &*rp;
                    fd = libc::socket(ai.ai_family, ai.ai_socktype, ai.ai_protocol);
                    if fd >= 0 {
                        // patch the port into the resolved sockaddr (getaddrinfo left it 0).
                        let sa = ai.ai_addr as *mut libc::sockaddr_in;
                        (*sa).sin_port = (port as u16).to_be();
                        if libc::connect(fd, ai.ai_addr, ai.ai_addrlen) == 0 {
                            break;
                        }
                        libc::close(fd);
                        fd = -1;
                    }
                    rp = ai.ai_next;
                }
                libc::freeaddrinfo(res);
                Some(Value::Int(fd as i64))
            }
            "ax_net_listen" => {
                let port = get_int(&args[0])?;
                let fd = libc::socket(libc::AF_INET, libc::SOCK_STREAM, 0);
                if fd < 0 {
                    return Some(Value::Int(-1));
                }
                let opt: libc::c_int = 1;
                libc::setsockopt(
                    fd,
                    libc::SOL_SOCKET,
                    libc::SO_REUSEADDR,
                    std::ptr::addr_of!(opt).cast(),
                    std::mem::size_of::<libc::c_int>() as libc::socklen_t,
                );
                let mut addr: libc::sockaddr_in = std::mem::zeroed();
                #[cfg(any(
                    target_os = "freebsd",
                    target_os = "openbsd",
                    target_os = "netbsd",
                    target_os = "dragonfly",
                    target_os = "macos",
                    target_os = "ios"
                ))]
                {
                    addr.sin_len = std::mem::size_of::<libc::sockaddr_in>() as u8;
                }
                addr.sin_family = libc::AF_INET as libc::sa_family_t;
                addr.sin_port = (port as u16).to_be();
                addr.sin_addr.s_addr = libc::INADDR_ANY;
                if libc::bind(
                    fd,
                    std::ptr::addr_of!(addr).cast(),
                    std::mem::size_of::<libc::sockaddr_in>() as libc::socklen_t,
                ) < 0
                {
                    libc::close(fd);
                    return Some(Value::Int(-1));
                }
                if libc::listen(fd, 128) < 0 {
                    libc::close(fd);
                    return Some(Value::Int(-1));
                }
                Some(Value::Int(fd as i64))
            }
            "ax_net_accept" => {
                let fd = get_int(&args[0])? as i32;
                Some(Value::Int(
                    libc::accept(fd, std::ptr::null_mut(), std::ptr::null_mut()) as i64,
                ))
            }
            "ax_net_send" => {
                let fd = get_int(&args[0])? as i32;
                let data = get_str(&args[1])?;
                if axion_rt::wire::ANY_OUTGOING.load(std::sync::atomic::Ordering::Acquire) {
                    // fds queued by `netSendFd` go out with it
                    return Some(Value::Int(axion_rt::wire::send(i64::from(fd), data)));
                }
                let n = libc::send(fd, data.as_ptr().cast(), data.len(), SEND_FLAGS);
                Some(Value::Int(n as i64))
            }
            "ax_net_recv" => {
                let fd = get_int(&args[0])?;
                // (through `wire::recv`, so the fds that come with the bytes are kept for
                // `netTakeFd`, as natively)
                let mut buf = Vec::new();
                axion_rt::wire::recv(fd, 4095, &mut buf);
                Some(Value::Str(
                    buf.into_iter().filter(|&b| b != b'\r').collect(),
                ))
            }
            "ax_net_close" => {
                let fd = get_int(&args[0])? as i32;
                axion_rt::wire::forget(i64::from(fd));
                libc::close(fd);
                Some(Value::Int(0))
            }
            _ => None,
        }
    }
}

/// What `bufPtr`/`bufPtrN` give in the interpreter, whose buffers have no C address: a
/// non-canonical x86-64 address (no real pointer is one), so arithmetic on it (`p + 4`, `p - p`)
/// works as natively while a C call handed anything within 4 GiB of it is refused — C would
/// otherwise write through a null or wild pointer and crash the interpreter.
const INTERP_BUF_PTR: i64 = 0x7ab0_0000_0000_0000;

#[cfg(feature = "native")]
fn is_interp_buf_ptr(n: i64) -> bool {
    n.wrapping_sub(INTERP_BUF_PTR) as u64 <= u32::MAX as u64
        || INTERP_BUF_PTR.wrapping_sub(n) as u64 <= u32::MAX as u64
}

// FFI (§18): resolves the C symbol via dlsym and calls it with the Int ABI (i64).
#[cfg(feature = "native")]
#[allow(unsafe_code)]
fn call_foreign(name: &str, args: &[Value], sig: &ForeignSig) -> Result<Value, RunError> {
    // A buffer's address (the interpreter's buffers have none): C is not called, so it cannot
    // read or write through a pointer to nothing; the call fails as C reports a failure (-1, as
    // `bind`/`open`/`clock_gettime` do with a bad pointer), so a program that checks it goes on
    // without what it asked (axwl's hotplug socket), and stderr says why, once per function.
    if args
        .iter()
        .any(|v| matches!(v, Value::Int(n) if is_interp_buf_ptr(*n)))
    {
        thread_local! {
            static WARNED: std::cell::RefCell<std::collections::BTreeSet<String>> =
                const { std::cell::RefCell::new(std::collections::BTreeSet::new()) };
        }
        if WARNED.with(|w| w.borrow_mut().insert(name.to_string())) {
            eprintln!(
                "axion: FFI '{name}' was handed a buffer's address (bufPtr/bufPtrN), which the \
                 interpreter's buffers do not have: not called, it fails (-1). Run it with \
                 `--backend cranelift` or `--backend llvm` (`--release`) for C to see the buffer."
            );
        }
        return Ok(match sig.cret {
            crate::ast::CTy::Void => Value::Unit,
            t => Value::Int(t.extend(-1)),
        });
    }
    let cname = std::ffi::CString::new(name).map_err(|_| "invalid FFI name".to_string())?;
    // SAFETY: `dlsym` with RTLD_DEFAULT searches the process symbol table;
    // the result is either a valid function pointer or NULL. (`RTLD_DEFAULT` is OS-specific:
    // null on glibc, `-2` on FreeBSD — a null handle there searches only the caller's object.)
    let p = unsafe { libc::dlsym(libc::RTLD_DEFAULT, cname.as_ptr()) };
    if p.is_null() {
        // fallback: networking functions (in axion_rt.c) are not linked into the
        // axionc binary; use local implementations that call libc sockets directly.
        if let Some(val) = net_call_foreign(name, args) {
            return Ok(val);
        }
        let why = crate::ffi::load_errors();
        return Err(if why.is_empty() {
            format!("FFI symbol not found: '{name}'")
        } else {
            format!("FFI symbol not found: '{name}' ({why})")
        });
    }
    let mut a = [0i64; 3];
    let mut _strings: Vec<std::ffi::CString> = Vec::new();
    for (i, v) in args.iter().enumerate() {
        a[i] = match v {
            // a narrow C integer goes in truncated and extended to the register, as the backends pass it
            Value::Int(n) => sig.cargs.get(i).map_or(*n, |t| t.extend(*n)),
            Value::Str(s) => {
                let cs = std::ffi::CString::new(s.clone())
                    .map_err(|_| format!("FFI '{name}': string argument contains null byte"))?;
                let ptr = cs.as_ptr() as i64;
                _strings.push(cs);
                ptr
            }
            other => {
                return Err(format!(
                    "FFI '{name}': non-Int/String argument ({})",
                    type_name(other)
                ))
            }
        };
    }
    type P = *mut std::ffi::c_void;
    // SAFETY: `p` is a valid function pointer returned by `dlsym`; the
    // transmute selects the correct ABI arity (0–3) based on the argument
    // count, which matches the user-declared foreign signature.
    let r = unsafe {
        match args.len() {
            0 => std::mem::transmute::<P, extern "C" fn() -> i64>(p)(),
            1 => std::mem::transmute::<P, extern "C" fn(i64) -> i64>(p)(a[0]),
            2 => std::mem::transmute::<P, extern "C" fn(i64, i64) -> i64>(p)(a[0], a[1]),
            3 => std::mem::transmute::<P, extern "C" fn(i64, i64, i64) -> i64>(p)(a[0], a[1], a[2]),
            n => {
                return Err(format!(
                    "FFI '{name}': arity {n} not supported in the interp (up to 3)"
                ))
            }
        }
    };
    Ok(match sig.cret {
        crate::ast::CTy::Void => Value::Unit,
        t => Value::Int(t.extend(r)),
    })
}

fn run_func(
    prog: &Program,
    def: &Rc<Func>,
    captured: &Env,
    args: Vec<Value>,
) -> Result<Value, RunError> {
    for clause in &def.clauses {
        let child = child_env(captured);
        if match_pats(&clause.pats, &args, &child) {
            bind_funcs(&clause.wher, &child);
            return eval_body(prog, &child, &clause.body);
        }
    }
    Err(format!("no clause of '{}' matched the arguments", def.name))
}

fn eval_body(prog: &Program, env: &Env, body: &Body) -> Result<Value, RunError> {
    match body {
        Body::Plain(e) => eval(prog, env, e),
        Body::Guarded(arms) => {
            for (guard, res) in arms {
                match eval(prog, env, guard)? {
                    Value::Bool(true) => return eval(prog, env, res),
                    _ => continue,
                }
            }
            Err("no guard was true".to_string())
        }
    }
}

/// Inserts local functions (`where`/`let`) into the env, capturing that same env
/// (for recursion and mutual recursion).
// out of line: `run_func`, which calls it, has a frame per level of a deep recursion
#[inline(never)]
fn bind_funcs(funcs: &[Func], env: &Env) {
    for f in funcs {
        env.vars.borrow_mut().insert(
            f.name.clone(),
            Value::Closure {
                def: Rc::new(f.clone()),
                env: env.clone(),
                args: Vec::new(),
            },
        );
    }
}

// out of line: `run_func`, which calls it, has a frame per level of a deep recursion
#[inline(never)]
fn match_pats(pats: &[Pat], args: &[Value], env: &Env) -> bool {
    if pats.len() > args.len() {
        return false;
    }
    pats.iter().zip(args).all(|(p, v)| match_pat(p, v, env))
}

fn match_pat(pat: &Pat, v: &Value, env: &Env) -> bool {
    match pat {
        Pat::Wild(_) => true,
        Pat::Var(name, _) => {
            env.vars.borrow_mut().insert(name.clone(), v.clone());
            true
        }
        // A literal pattern matches an `Int` directly, or an `Integer` by bignum
        // comparison (Num-polymorphic literal patterns, e.g. `factorial 0 = 1`).
        Pat::Int(n, _) => match v {
            Value::Int(m) => m == n,
            Value::Integer(big) => {
                big.cmp(&crate::bigint::BigInt::from_i64(*n)) == std::cmp::Ordering::Equal
            }
            _ => false,
        },
        Pat::Con(name, subpats, _) => match v {
            Value::Unit => name == "()",
            Value::Bool(b) => (name == "True" && *b) || (name == "False" && !*b),
            // constructor: matches if the name matches and binds sub-patterns to fields
            Value::Record { con, fields } => {
                con == name
                    && subpats.len() <= fields.len()
                    && subpats
                        .iter()
                        .zip(fields.iter())
                        .all(|(p, (_, fv))| match_pat(p, fv, env))
            }
            _ => false,
        },
        Pat::Tuple(ps, _) => match v {
            Value::Tuple(vs) if vs.len() == ps.len() => {
                ps.iter().zip(vs).all(|(p, v)| match_pat(p, v, env))
            }
            _ => false,
        },
        // Normally desugared to `==` before we run; handled for robustness.
        Pat::Str(s, _) => matches!(v, Value::Str(t) if t == s.as_bytes()),
    }
}

/// The BUILT-IN infix operators (`Int` arithmetic/comparison). Anything
/// not here is a user infix operator — a named function
/// aplicada a dois argumentos (`x `f` y` ≡ `f x y`). O conjunto tem de coincidir
/// with that of the native backends (`core::is_builtin_op`) so the three agree.
fn is_builtin_op(op: &str) -> bool {
    matches!(
        op,
        "+" | "-"
            | "*"
            | "div"
            | "mod"
            | "div#I"
            | "mod#I"
            | "=="
            | "<"
            | ">"
            | "+."
            | "-."
            | "*."
            | "/."
            | "<."
            | ">."
            | "==."
            | "+#I"
            | "-#I"
            | "*#I"
            | "==#I"
            | "<#I"
            | ">#I"
    ) || crate::core::is_bitwise_op(op)
        || crate::simd::binop(op).is_some()
}

/// A lane-wise binary SIMD operation (`simd::float_lane` / `int_lane`: the backends' semantics).
fn simd_bin(op: crate::simd::VOp, a: &Value, b: &Value) -> Result<Value, RunError> {
    match (a, b) {
        (Value::VecF(x), Value::VecF(y)) => Ok(Value::VecF(
            x.iter()
                .zip(y)
                .map(|(p, q)| crate::simd::float_lane(op, *p, *q))
                .collect(),
        )),
        (Value::VecI(x), Value::VecI(y)) => Ok(Value::VecI(
            x.iter()
                .zip(y)
                .map(|(p, q)| crate::simd::int_lane(op, *p, *q))
                .collect(),
        )),
        _ => Err(format!(
            "SIMD {}: expected two vectors of one type",
            op.name()
        )),
    }
}

/// A SIMD built-in function (`simd.rs`).
fn simd_apply(b: crate::simd::Builtin, args: &[Value]) -> Result<Value, RunError> {
    use crate::simd::{Builtin, VOp};
    let ty = crate::simd::builtin_ty(b);
    let n = ty.n();
    let lane = |v: &Value| -> Result<Value, RunError> {
        match (v, ty.float) {
            (Value::Float(f), true) => Ok(Value::Float(*f)),
            (Value::Int(i), false) => Ok(Value::Int(*i)),
            _ => Err(format!("{}: a lane must be {}", ty.name(), ty.elem())),
        }
    };
    let make = |ls: Vec<Value>| -> Value {
        if ty.float {
            Value::VecF(
                ls.iter()
                    .map(|v| if let Value::Float(f) = v { *f } else { 0.0 })
                    .collect(),
            )
        } else {
            Value::VecI(
                ls.iter()
                    .map(|v| if let Value::Int(i) = v { *i } else { 0 })
                    .collect(),
            )
        }
    };
    let lanes = |v: &Value| -> Result<Vec<Value>, RunError> {
        match v {
            Value::VecF(x) => Ok(x.iter().map(|f| Value::Float(*f)).collect()),
            Value::VecI(x) => Ok(x.iter().map(|i| Value::Int(*i)).collect()),
            _ => Err(format!("{}: expected a vector", ty.name())),
        }
    };
    let range = |a: &Rc<RefCell<Vec<Value>>>, i: i64| -> Result<usize, RunError> {
        let len = a.borrow().len() as i64;
        match crate::simd::range_fault(i, n as i64, len) {
            Some(bad) => Err(format!(
                "axion: array bounds — index {bad} out of range [0, {len})"
            )),
            None => Ok(i as usize),
        }
    };
    match (b, args) {
        (Builtin::Op(VOp::Make, _), ls) => Ok(make(ls.iter().map(lane).collect::<Result<_, _>>()?)),
        (Builtin::Op(VOp::Splat, _), [x]) => Ok(make(vec![lane(x)?; n])),
        (Builtin::Op(VOp::Lane, _), [v, Value::Int(i)]) => {
            let ls = lanes(v)?;
            usize::try_from(*i)
                .ok()
                .and_then(|k| ls.get(k).cloned())
                .ok_or_else(|| crate::simd::lane_oob_message(*i, n))
        }
        (Builtin::Op(VOp::Sum, _), [v]) => match v {
            Value::VecF(x) => Ok(Value::Float(x[1..].iter().fold(x[0], |acc, y| acc + y))),
            Value::VecI(x) => Ok(Value::Int(
                x[1..].iter().fold(x[0], |acc, y| acc.wrapping_add(*y)),
            )),
            _ => Err(format!("{}: expected a vector", ty.name())),
        },
        (Builtin::Op(VOp::Fma, _), [Value::VecF(a), Value::VecF(b), Value::VecF(c)]) => Ok(
            Value::VecF((0..n).map(|k| a[k].mul_add(b[k], c[k])).collect()),
        ),
        (Builtin::Op(VOp::Sqrt, _), [Value::VecF(a)]) => {
            Ok(Value::VecF(a.iter().map(|x| x.sqrt()).collect()))
        }
        (Builtin::Op(op, _), [x, y]) => simd_bin(op, x, y),
        (Builtin::Load(_), [Value::Array(a), Value::Int(i)]) => {
            let i = range(a, *i)?;
            let v = a.borrow();
            Ok(make(
                v[i..i + n].iter().map(lane).collect::<Result<_, _>>()?,
            ))
        }
        (Builtin::Store(_), [Value::Array(a), Value::Int(i), v]) => {
            let i = range(a, *i)?;
            let ls = lanes(v)?;
            a.borrow_mut()[i..i + n].clone_from_slice(&ls);
            Ok(Value::Array(a.clone()))
        }
        _ => Err(format!("{}: bad arguments", ty.name())),
    }
}

fn eval_binop(op: &str, a: Value, b: Value) -> Result<Value, RunError> {
    if let Some((vop, _)) = crate::simd::binop(op) {
        return simd_bin(vop, &a, &b);
    }
    use Value::*;
    match (op, a, b) {
        // Int is fixed-width (§ Listing 1.4): arithmetic wraps,
        // a total semantics that avoids overflow panics.
        ("+", Int(x), Int(y)) => Ok(Int(x.wrapping_add(y))),
        ("-", Int(x), Int(y)) => Ok(Int(x.wrapping_sub(y))),
        ("*", Int(x), Int(y)) => Ok(Int(x.wrapping_mul(y))),
        // `mod` (Integral): the remainder of the truncated `div` — the sign of the dividend, as
        // native `srem` and `Integer`'s `divmod` (so `a == (a `div` b) * b + a `mod` b`).
        ("mod", Int(x), Int(y)) if y != 0 => Ok(Int(x.wrapping_rem(y))),
        ("mod", Int(_), Int(_)) => Err("axion: division by zero".to_string()),
        // `div` (Integral): truncated toward zero, matching native sdiv.
        ("div", Int(x), Int(y)) if y != 0 => Ok(Int(x.wrapping_div(y))),
        ("div", Int(_), Int(_)) => Err("axion: division by zero".to_string()),
        // bitwise (`Data.Bits`): a shift amount is taken mod 64, as natively (`wrapping_sh*`
        // masks it; `shiftR` is arithmetic)
        (".&.", Int(x), Int(y)) => Ok(Int(x & y)),
        (".|.", Int(x), Int(y)) => Ok(Int(x | y)),
        ("xor", Int(x), Int(y)) => Ok(Int(x ^ y)),
        ("shiftL", Int(x), Int(y)) => Ok(Int(x.wrapping_shl(y as u32))),
        ("shiftR", Int(x), Int(y)) => Ok(Int(x.wrapping_shr(y as u32))),
        ("==", Int(x), Int(y)) => Ok(Bool(x == y)),
        ("<", Int(x), Int(y)) => Ok(Bool(x < y)),
        (">", Int(x), Int(y)) => Ok(Bool(x > y)),
        // Integer (§ Listing 1.4): arbitrary precision, no wrap. The `#I` operators
        // are inference's resolution of `+ - * == < >` over `Integer` (like Float's
        // `+.`), so the native backends can lower them to the bignum runtime.
        ("+#I", Integer(x), Integer(y)) => Ok(Integer(x.add(&y))),
        ("-#I", Integer(x), Integer(y)) => Ok(Integer(x.sub(&y))),
        ("*#I", Integer(x), Integer(y)) => Ok(Integer(x.mul(&y))),
        ("==#I", Integer(x), Integer(y)) => Ok(Bool(x.cmp(&y) == std::cmp::Ordering::Equal)),
        ("<#I", Integer(x), Integer(y)) => Ok(Bool(x.cmp(&y) == std::cmp::Ordering::Less)),
        (">#I", Integer(x), Integer(y)) => Ok(Bool(x.cmp(&y) == std::cmp::Ordering::Greater)),
        ("div#I", Integer(x), Integer(y)) => x
            .divmod(&y)
            .map(|(q, _)| Integer(q))
            .ok_or_else(|| "div by zero".to_string()),
        ("mod#I", Integer(x), Integer(y)) => x
            .divmod(&y)
            .map(|(_, r)| Integer(r))
            .ok_or_else(|| "mod by zero".to_string()),
        // float arithmetic (§4): `+. -. *. /.`
        ("+.", Float(x), Float(y)) => Ok(Float(x + y)),
        ("-.", Float(x), Float(y)) => Ok(Float(x - y)),
        ("*.", Float(x), Float(y)) => Ok(Float(x * y)),
        ("/.", Float(x), Float(y)) => Ok(Float(x / y)),
        // float comparisons (§4): `<. >. ==.` → Bool
        ("==.", Float(x), Float(y)) => Ok(Bool(x == y)),
        ("<.", Float(x), Float(y)) => Ok(Bool(x < y)),
        (">.", Float(x), Float(y)) => Ok(Bool(x > y)),
        (op, x, y) => Err(format!(
            "operator '{op}' does not apply to {} and {}",
            type_name(&x),
            type_name(&y)
        )),
    }
}

/// `parFor a k` (`docs/parallel.md`): every slot `i` of `a` becomes `k i a[i]`. Natively the
/// slots are split among threads; here they run in index order. The kernel has no effects and
/// cannot see the array (the checker refuses both), so the order makes no difference.
fn run_par_for(prog: &Program, mut args: Vec<Value>) -> Result<Value, RunError> {
    let (Some(k), Some(Value::Array(a))) = (args.pop(), args.pop()) else {
        return Err("parFor: expected an Array and a function".into());
    };
    let n = a.borrow().len();
    for i in 0..n {
        let x = a.borrow()[i].clone();
        let f = apply(prog, k.clone(), Value::Int(i as i64))?;
        let y = apply(prog, f, x)?;
        a.borrow_mut()[i] = y;
    }
    Ok(Value::Array(a))
}

fn run_builtin(name: &str, args: Vec<Value>) -> Result<Value, RunError> {
    if let Some(b) = crate::simd::builtin(name) {
        return simd_apply(b, &args);
    }
    // Async-socket ops (docs/async-sockets.md) delegate to the libc socket impls (`net_call_foreign`)
    // — Sock/Listener are i64 fds. `netClose`/`netCloseL` return `()` (the fd is consumed).
    if WIRE_BUILTINS.contains(&name) || name == "netSendBuf" {
        return wire_builtin(name, &args);
    }
    if let Some(ax) = net_alias(name) {
        #[cfg(feature = "native")]
        {
            let r = net_call_foreign(ax, &args)
                .ok_or_else(|| format!("{name}: socket operation failed"))?;
            return Ok(if name == "netClose" || name == "netCloseL" {
                Value::Unit
            } else {
                r
            });
        }
        #[cfg(not(feature = "native"))]
        {
            let _ = ax;
            return Err(format!("{name}: sockets require the 'native' feature"));
        }
    }
    match (name, args.as_slice()) {
        // stdout writes go to the sink immediately (streamed or captured) and return
        // `()`; output ordering follows strict evaluation order, matching native.
        ("putStrLn", [Value::Str(s)]) => {
            let mut line = s.clone();
            line.push(b'\n');
            emit(&line);
            Ok(Value::Unit)
        }
        ("putStr", [Value::Str(s)]) => {
            emit(s);
            Ok(Value::Unit)
        }
        ("ePutStrLn", [Value::Str(s)]) => {
            use std::io::Write;
            let mut e = std::io::stderr().lock();
            let _ = e.write_all(s);
            let _ = e.write_all(b"\n");
            Ok(Value::Unit)
        }
        ("ePutStr", [Value::Str(s)]) => {
            use std::io::Write;
            let _ = std::io::stderr().lock().write_all(s);
            Ok(Value::Unit)
        }
        ("showInt", [Value::Int(n)]) => Ok(vstr(n.to_string())),
        ("showFloat", [Value::Float(f)]) => Ok(vstr(f.to_string())),
        // Integer (§ Listing 1.4): construct from an Int, show, convert back.
        ("fromInt", [Value::Int(n)]) => Ok(Value::Integer(crate::bigint::BigInt::from_i64(*n))),
        ("bignumFromStr", [Value::Str(s)]) => {
            Ok(Value::Integer(crate::bigint::BigInt::from_str(&txt(s))))
        }
        ("showInteger", [Value::Integer(n)]) => Ok(vstr(n.to_string())),
        ("divInteger", [Value::Integer(a), Value::Integer(b)]) => a
            .divmod(b)
            .map(|(q, _)| Value::Integer(q))
            .ok_or_else(|| "divInteger: divide by zero".to_string()),
        ("modInteger", [Value::Integer(a), Value::Integer(b)]) => a
            .divmod(b)
            .map(|(_, r)| Value::Integer(r))
            .ok_or_else(|| "modInteger: divide by zero".to_string()),
        ("strAppend", [Value::Str(x), Value::Str(y)]) => Ok(Value::Str([x.as_slice(), y].concat())),
        ("strJoin", [Value::Str(sep), xs]) => {
            let mut parts = Vec::new();
            for v in list_to_vec(xs)? {
                match v {
                    Value::Str(s) => parts.push(s),
                    other => {
                        return Err(format!(
                            "strJoin: expected a String, got {}",
                            type_name(&other)
                        ))
                    }
                }
            }
            Ok(Value::Str(parts.join(sep.as_slice())))
        }
        // char-level string primitives (§text). Byte-oriented, to agree with the
        // native (C/Rust) runtime exactly; ASCII in practice.
        ("strLen", [Value::Str(s)]) => Ok(Value::Int(s.len() as i64)),
        // OS capability layer (§pass): effectful primitives for CLI work. These
        // mirror axion_rt.c so the interpreter agrees with the native backends.
        ("getEnv", [Value::Str(name)]) => Ok(Value::Str(
            std::env::var_os(os(name))
                .map(|v| os_bytes(&v))
                .unwrap_or_default(),
        )),
        ("runCapture", [Value::Str(cmd)]) => {
            use std::process::Stdio;
            // Inherit stdin + stderr (match the C runtime's `popen(cmd, "r")`), so a captured
            // pipeline can read the program's own stdin — `runCapture "cat"` drains it to EOF
            // (pass's `insert -m`). `.output()` gives the child a closed stdin, which diverges.
            let out = std::process::Command::new("sh")
                .arg("-c")
                .arg(os(cmd))
                .stdin(Stdio::inherit())
                .stderr(Stdio::inherit())
                .stdout(Stdio::piped())
                .spawn()
                .and_then(|c| c.wait_with_output());
            Ok(Value::Str(out.map(|o| o.stdout).unwrap_or_default()))
        }
        ("runStatus", [Value::Str(cmd)]) => {
            let code = std::process::Command::new("sh")
                .arg("-c")
                .arg(os(cmd))
                .status()
                .ok()
                .and_then(|s| s.code())
                .map_or(-1, i64::from);
            Ok(Value::Int(code))
        }
        // files: a `File` is the fd, or -errno for a failed open (as natively)
        ("fileOpenRaw", [Value::Str(path)]) => Ok(Value::Int(file_open(os(path)))),
        ("fileErrno", [Value::Int(f)]) => Ok(Value::Int(if *f < 0 { -f } else { 0 })),
        ("fileSize", [Value::Int(f)]) => Ok(Value::Int(file_size(*f))),
        ("fileRead", [Value::Int(f), Value::Int(n)]) => Ok(Value::Array(Rc::new(RefCell::new(
            file_read(*f, *n)
                .into_iter()
                .map(|b| Value::Int(i64::from(b)))
                .collect(),
        )))),
        ("fileClose", [Value::Int(f)]) => {
            file_close(*f);
            Ok(Value::Unit)
        }
        ("bufLen", [Value::Array(a)]) => Ok(Value::Int(a.borrow().len() as i64)),
        // bufIota: byte i := i & 0xFF; xorInPlace: every byte ^= key (low byte). In place, the
        // same buffer returned (the runtime's `axion_buf_iota`/`axion_buf_xor`).
        ("bufIota", [Value::Array(a)]) => {
            for (i, v) in a.borrow_mut().iter_mut().enumerate() {
                *v = Value::Int((i & 0xFF) as i64);
            }
            Ok(Value::Array(a.clone()))
        }
        ("xorInPlace", [Value::Array(a), Value::Int(k)]) => {
            for v in a.borrow_mut().iter_mut() {
                if let Value::Int(b) = v {
                    *b = (*b ^ (k & 0xFF)) & 0xFF;
                }
            }
            Ok(Value::Array(a.clone()))
        }
        ("sumBytes", [Value::Array(a)]) => Ok(Value::Int(
            a.borrow()
                .iter()
                .map(|v| match v {
                    Value::Int(b) => b & 0xFF,
                    _ => 0,
                })
                .sum(),
        )),
        ("readFile", [Value::Str(path)]) => {
            Ok(Value::Str(std::fs::read(os(path)).unwrap_or_default()))
        }
        ("writeFile", [Value::Str(path), Value::Str(content)]) => {
            use std::io::Write;
            let mut opts = std::fs::OpenOptions::new();
            opts.write(true).create(true).truncate(true);
            owner_only(&mut opts);
            let r = opts.open(os(path)).and_then(|mut f| f.write_all(content));
            Ok(Value::Int(if r.is_ok() { 0 } else { -1 }))
        }
        ("fileExists", [Value::Str(path)]) => Ok(Value::Int(i64::from(
            std::path::Path::new(os(path)).exists(),
        ))),
        ("makeDir", [Value::Str(path)]) => Ok(Value::Int(
            i64::from(std::fs::create_dir_all(os(path)).is_ok()) - 1,
        )),
        ("removeFile", [Value::Str(path)]) => Ok(Value::Int(
            i64::from(std::fs::remove_file(os(path)).is_ok()) - 1,
        )),
        ("renameFile", [Value::Str(from), Value::Str(to)]) => Ok(Value::Int(
            i64::from(std::fs::rename(os(from), os(to)).is_ok()) - 1,
        )),
        ("readDir", [Value::Str(path)]) => Ok(Value::Str(match std::fs::read_dir(os(path)) {
            Ok(rd) => rd
                .filter_map(|e| e.ok())
                .map(|e| os_bytes(&e.file_name()))
                .collect::<Vec<_>>()
                .join(&b'\n'),
            Err(_) => Vec::new(),
        })),
        // Mirrors axion_readdir_typed EXACTLY (oracle agreement): `<code><name>` per entry sorted by
        // NAME, code = d/l/b/x/f via file_type + a metadata read; symlinks classified before dir/exec.
        ("readDirTyped", [Value::Str(path)]) => Ok(Value::Str(match std::fs::read_dir(os(path)) {
            Ok(rd) => {
                let mut ents: Vec<(Vec<u8>, u8)> = rd
                    .filter_map(|e| e.ok())
                    .map(|e| {
                        let code = match e.file_type() {
                            Ok(ft) if ft.is_symlink() => {
                                if std::fs::metadata(e.path()).is_ok() {
                                    b'l'
                                } else {
                                    b'b'
                                }
                            }
                            Ok(ft) if ft.is_dir() => b'd',
                            _ => match e.metadata() {
                                Ok(m) if is_executable(&m) => b'x',
                                _ => b'f',
                            },
                        };
                        (os_bytes(&e.file_name()), code)
                    })
                    .collect();
                // Case-INSENSITIVE name order (ASCII fold) + raw tiebreak — matches
                // `axion_readdir_typed` in axion-rt EXACTLY (oracle agreement) and yazi's default.
                ents.sort_by(|a, b| {
                    a.0.to_ascii_lowercase()
                        .cmp(&b.0.to_ascii_lowercase())
                        .then_with(|| a.0.cmp(&b.0))
                });
                ents.iter()
                    .map(|(n, c)| [&[*c][..], n].concat())
                    .collect::<Vec<_>>()
                    .join(&b'\n')
            }
            Err(_) => Vec::new(),
        })),
        // Mirrors axion_readdir_listing EXACTLY (oracle agreement): sorted case-insensitively, dirs-first
        // stable partition, `hidden`/`fq` filter, then "<raw>\n\n<codes>" (raw names with `/` on dirs,
        // then the matching type codes, same order). "\n\n" is the section separator (empty/error → it).
        ("readDirListing", [Value::Str(cwd), Value::Int(hidden), Value::Str(fq)]) => {
            Ok(Value::Str(match std::fs::read_dir(os(cwd)) {
                Ok(rd) => {
                    let mut ents: Vec<(Vec<u8>, u8)> = rd
                        .filter_map(|e| e.ok())
                        .map(|e| {
                            let code = match e.file_type() {
                                Ok(ft) if ft.is_symlink() => {
                                    if std::fs::metadata(e.path()).is_ok() {
                                        b'l'
                                    } else {
                                        b'b'
                                    }
                                }
                                Ok(ft) if ft.is_dir() => b'd',
                                _ => match e.metadata() {
                                    Ok(m) if is_executable(&m) => b'x',
                                    _ => b'f',
                                },
                            };
                            (os_bytes(&e.file_name()), code)
                        })
                        .collect();
                    ents.sort_by(|a, b| {
                        a.0.to_ascii_lowercase()
                            .cmp(&b.0.to_ascii_lowercase())
                            .then_with(|| a.0.cmp(&b.0))
                    });
                    let fql = fq.to_ascii_lowercase();
                    let kept = |n: &[u8]| -> bool {
                        if *hidden != 1 && n.starts_with(b".") {
                            return false;
                        }
                        fql.is_empty()
                            || n.to_ascii_lowercase()
                                .windows(fql.len())
                                .any(|w| w == fql.as_slice())
                    };
                    let mut raw: Vec<Vec<u8>> = Vec::new();
                    let mut codes: Vec<Vec<u8>> = Vec::new();
                    for want_dir in [true, false] {
                        for (n, c) in &ents {
                            if ((*c == b'd') != want_dir) || !kept(n) {
                                continue;
                            }
                            raw.push(if *c == b'd' {
                                [n.as_slice(), b"/"].concat()
                            } else {
                                n.clone()
                            });
                            codes.push(vec![*c]);
                        }
                    }
                    [raw.join(&b'\n'), b"\n\n".to_vec(), codes.join(&b'\n')].concat()
                }
                Err(_) => b"\n\n".to_vec(),
            }))
        }
        ("randHex", [Value::Int(n)]) => {
            use std::io::Read;
            if *n <= 0 {
                return Ok(Value::Str(Vec::new()));
            }
            let mut bytes = vec![0u8; *n as usize];
            let s = std::fs::File::open("/dev/urandom")
                .and_then(|mut f| f.read_exact(&mut bytes))
                .map(|()| bytes.iter().map(|b| format!("{b:02x}")).collect::<String>())
                .unwrap_or_default();
            Ok(vstr(s))
        }
        ("execCapture", [Value::Str(argv), Value::Str(input)]) => {
            Ok(Value::Str(run_exec(argv, input, true).0))
        }
        ("execStatus", [Value::Str(argv), Value::Str(input)]) => {
            Ok(Value::Int(run_exec(argv, input, false).1))
        }
        ("readLine", [Value::Int(_)]) => Ok(Value::Str(read_stdin_line(false))),
        ("readSecret", [Value::Int(_)]) => Ok(Value::Str(read_stdin_line(true))),
        ("readKey", [Value::Int(_)]) => Ok(Value::Str(read_key())),
        ("readKeyTimeout", [Value::Int(ms)]) => Ok(Value::Str(read_key_timeout(*ms))),
        // `resized _`: the SIGWINCH flag. The interpreter (dev backend) has no signal handler — it
        // always reports "no resize" (0); the SIGWINCH-driven instant resize is a native-runtime
        // feature. Resize-poll is never exercised headlessly, so the backends still agree in tests.
        ("resized", [Value::Int(_)]) => Ok(Value::Int(0)),
        // `stdinClosed _`: 1 once a key read found stdin ended (see `read_key_timeout`)
        ("stdinClosed", [Value::Int(_)]) => Ok(Value::Int(i64::from(
            STDIN_EOF.load(std::sync::atomic::Ordering::Relaxed),
        ))),
        // `chr n`: the byte n (its low 8 bits) as a 1-byte String, the inverse of charAt, as natively.
        ("chr", [Value::Int(n)]) => Ok(Value::Str(vec![*n as u8])),
        // NOTE: the interpreter accumulates stdout as `Io` and prints it only when the
        // program ends, so any stdout produced BEFORE `exitWith` is lost here (the native
        // backends stream, so they print it). Write pre-exit output to stderr (`ePutStr*`,
        // as `die` does) to stay consistent across backends.
        ("exitWith", [Value::Int(code)]) => std::process::exit(*code as i32),
        ("getArgs", [Value::Int(_)]) => Ok(Value::Str(
            crate::PROG_ARGS
                .get()
                .map(|v| v.join("\n").into_bytes())
                .unwrap_or_default(),
        )),
        ("getArg", [Value::Int(i)]) => Ok(Value::Str(
            crate::PROG_ARGS
                .get()
                .and_then(|v| usize::try_from(*i).ok().and_then(|i| v.get(i)))
                .map(|a| a.clone().into_bytes())
                .unwrap_or_default(),
        )),
        ("strCmp", [Value::Str(x), Value::Str(y)]) => Ok(Value::Int(match x.cmp(y) {
            std::cmp::Ordering::Less => -1,
            std::cmp::Ordering::Equal => 0,
            std::cmp::Ordering::Greater => 1,
        })),
        // Buffer peek/poke (§4): a Buffer is modelled as a `Value::Array` of per-byte `Int`s
        // (mirroring the native header+bytes layout), little-endian like the runtime. `bufPtr`
        // has no meaning off-FFI (interp does no C write-back), so it returns 0.
        ("newBuffer", [Value::Int(n)]) => {
            let len = (*n).max(0) as usize;
            Ok(Value::Array(Rc::new(RefCell::new(vec![
                Value::Int(0);
                len
            ]))))
        }
        ("bufPtr", [Value::Array(_)]) => Ok(Value::Int(INTERP_BUF_PTR)),
        ("free", [Value::Array(_)]) => Ok(Value::Int(0)),
        // bufPtrN mirrors the native bounds check (the buffer must hold >= minLen bytes); the
        // pointer itself is a stand-in (`INTERP_BUF_PTR`): fine in arithmetic, refused by a C call.
        ("bufPtrN", [Value::Array(a), Value::Int(min_len)]) => {
            let n = a.borrow().len() as i64;
            if n < *min_len {
                return Err(format!(
                    "axion: buffer too small for FFI — {n} bytes, need {min_len} (bufPtrN)"
                ));
            }
            Ok(Value::Int(INTERP_BUF_PTR))
        }
        // raw C memory (§18) is native-only: the interpreter's buffers have no C address
        // (`bufPtrN` is 0 here), so a read or write through one cannot mean what it means natively
        (
            "peekAddrU8" | "peekAddrU16" | "peekAddrU32" | "peekAddrI32" | "peekAddrU64"
            | "pokeAddrU8" | "pokeAddrU16" | "pokeAddrU32" | "pokeAddrU64",
            _,
        ) => Err(format!(
            "'{name}' reads or writes raw C memory and is native-only. Run it with `--backend \
             cranelift` or `--backend llvm` (`--release`)."
        )),
        ("peekU8", [b, o]) => buf_peek(b, o, 1),
        ("peekU16", [b, o]) => buf_peek(b, o, 2),
        ("peekU32", [b, o]) => buf_peek(b, o, 4),
        ("peekU64", [b, o]) => buf_peek(b, o, 8),
        ("peekF64", [b, o]) => {
            let bits = match buf_peek(b, o, 8)? {
                Value::Int(x) => x,
                _ => 0,
            };
            Ok(Value::Float(f64::from_bits(bits as u64)))
        }
        ("pokeU8", [b, o, Value::Int(v)]) => buf_poke(b, o, *v, 1),
        ("pokeU16", [b, o, Value::Int(v)]) => buf_poke(b, o, *v, 2),
        ("pokeU32", [b, o, Value::Int(v)]) => buf_poke(b, o, *v, 4),
        ("pokeU64", [b, o, Value::Int(v)]) => buf_poke(b, o, *v, 8),
        ("pokeF64", [b, o, Value::Float(v)]) => buf_poke(b, o, v.to_bits() as i64, 8),
        ("charAt", [Value::Int(i), Value::Str(b)]) => {
            Ok(Value::Int(if *i < 0 || *i as usize >= b.len() {
                -1
            } else {
                i64::from(b[*i as usize])
            }))
        }
        ("substr", [Value::Int(start), Value::Int(len), Value::Str(b)]) => {
            let start = (*start).clamp(0, b.len() as i64) as usize;
            let avail = b.len() - start;
            let take = if *len < 0 {
                0
            } else {
                (*len as usize).min(avail)
            };
            Ok(Value::Str(b[start..start + take].to_vec()))
        }
        // split divides into a pair of shared-read halves (they share the
        // value); join recombines — trivial semantics in the interpreter.
        ("split", [v]) => Ok(Value::Tuple(vec![v.clone(), v.clone()])),
        ("join", [a, _b]) => Ok(a.clone()),
        // conversions (§4): toFloat :: Int -> Float, truncate :: Float -> Int.
        ("toFloat", [Value::Int(n)]) => Ok(Value::Float(*n as f64)),
        ("truncate", [Value::Float(f)]) => Ok(Value::Int(*f as i64)),
        // unary Float math (§4): sqrt / floor / abs :: Float -> Float.
        ("sqrt", [Value::Float(f)]) => Ok(Value::Float(f.sqrt())),
        ("floor", [Value::Float(f)]) => Ok(Value::Float(f.floor())),
        ("abs", [Value::Float(f)]) => Ok(Value::Float(f.abs())),
        // dense linear Array (§A). In-place via Rc<RefCell>: setArray mutates + returns the same
        // handle. Bounds-checked like the native backend (OOB → the same message, as a runtime error
        // — bounded-safe, no UB). `n < 0` clamps to 0 (matches axion_array_new).
        ("newArray", [Value::Int(n), init]) => {
            let len = (*n).max(0) as usize;
            Ok(Value::Array(Rc::new(RefCell::new(vec![init.clone(); len]))))
        }
        ("getArray", [Value::Array(a), Value::Int(i)]) => {
            let v = a.borrow();
            match usize::try_from(*i).ok().and_then(|i| v.get(i)) {
                Some(x) => Ok(x.clone()),
                None => Err(format!(
                    "axion: array bounds — index {i} out of range [0, {})",
                    v.len()
                )),
            }
        }
        ("setArray", [Value::Array(a), Value::Int(i), val]) => {
            let n = a.borrow().len();
            match usize::try_from(*i).ok().filter(|&i| i < n) {
                Some(i) => {
                    a.borrow_mut()[i] = val.clone();
                    Ok(Value::Array(a.clone())) // same handle (linear in-place update)
                }
                None => Err(format!(
                    "axion: array bounds — index {i} out of range [0, {n})"
                )),
            }
        }
        ("imperative", [v]) => Ok(v.clone()),
        // a contract checked at run time failed: a run-time error, like a bounds failure
        ("contractFailed", [Value::Str(msg)]) => Err(txt(msg).into_owned()),
        ("intToPtr", [v]) | ("ptrToInt", [v]) | ("handleAddr", [v]) => Ok(v.clone()),
        ("lenArray", [Value::Array(a)]) => Ok(Value::Int(a.borrow().len() as i64)),
        ("arrayIota", [Value::Int(n)]) => {
            let len = (*n).max(0);
            Ok(Value::Array(Rc::new(RefCell::new(
                (0..len).map(Value::Int).collect(),
            ))))
        }
        ("arraySum", [Value::Array(a)]) => {
            let mut s = 0i64;
            for e in a.borrow().iter() {
                if let Value::Int(x) = e {
                    s += x;
                }
            }
            Ok(Value::Int(s))
        }
        ("arrayDot", [Value::Array(a), Value::Array(b)]) => {
            let (a, b) = (a.borrow(), b.borrow());
            let mut s = 0i64;
            for (x, y) in a.iter().zip(b.iter()) {
                if let (Value::Int(x), Value::Int(y)) = (x, y) {
                    s += x * y;
                }
            }
            Ok(Value::Int(s))
        }
        (name, _) => Err(format!("builtin '{name}' received invalid arguments")),
    }
}

/// Runtime type of a value — used by the preservation property tests.
#[cfg(test)]
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(crate) enum RtType {
    Int,
    Float,
    Bool,
    Str,
    Unit,
    Io,
    Record,
    Fun,
}

/// Evaluates the top-level definition `name` (arity 0) and returns the runtime type
/// of the value. Entry point for the progress/preservation property tests.
#[cfg(test)]
pub(crate) fn eval_binding(module: &Module, name: &str) -> Result<RtType, RunError> {
    let prog = build_program(module);
    let def = prog
        .funcs
        .get(name)
        .ok_or_else(|| format!("no definition '{name}'"))?
        .clone();
    let v = run_func(&prog, &def, &empty_env(), Vec::new())?;
    Ok(match v {
        Value::Int(_) | Value::Integer(_) => RtType::Int,
        Value::Float(_) => RtType::Float,
        Value::Bool(_) => RtType::Bool,
        Value::Str(_) => RtType::Str,
        Value::Unit => RtType::Unit,
        Value::Io(_) => RtType::Io,
        Value::Record { .. }
        | Value::Tuple(_)
        | Value::Array(_)
        | Value::VecF(_)
        | Value::VecI(_) => RtType::Record,
        Value::Closure { .. }
        | Value::Builtin { .. }
        | Value::Ctor { .. }
        | Value::Selector { .. }
        | Value::Method { .. }
        | Value::Foreign { .. }
        | Value::Endpoint(_) => RtType::Fun,
    })
}

// --- session runtime: cooperative scheduler (§11) ---
//
// Gives EXECUTION to `bound`/`spawn`/channel programs. Follows §11: tasks
// are "defunctionalized continuations" — and the continuation of a `do` is, quite
// literally, the remaining `Expr` (the chain of `case` the desugar produces).
// A single-thread cooperative scheduler runs each task until it blocks on a
// `recv` on an empty channel (the only suspension point, §11), then switches. No
// threads nor `Send` — the `Value`s (Rc) always stay on a single thread. The
// absence of deadlock is guaranteed by types (AX0302); the scheduler only executes.

/// Head name and arguments of an application `f a b …` (to recognize the ops).
fn app_head(e: &Expr) -> (Option<&str>, Vec<&Expr>) {
    let mut args = Vec::new();
    let mut cur = e;
    while let Expr::App(f, a, _) = cur {
        args.push(a.as_ref());
        cur = f;
    }
    args.reverse();
    match cur {
        Expr::Var(n, _) | Expr::Con(n, _) => (Some(n.as_str()), args),
        _ => (None, args),
    }
}

fn is_session_op(name: &str) -> bool {
    matches!(
        name,
        "newChannel" | "spawn" | "send" | "recv" | "close" | "select" | "offer" | "cancel"
    )
}

struct Sched {
    /// input buffer of each endpoint (messages waiting to be received
    /// by this endpoint's owner); sending on `e` pushes to the peer's buffer.
    bufs: Vec<std::collections::VecDeque<Value>>,
    peer: Vec<usize>,
}

impl Sched {
    fn new_channel(&mut self) -> (usize, usize) {
        let a = self.bufs.len();
        self.bufs.push(std::collections::VecDeque::new());
        let b = self.bufs.len();
        self.bufs.push(std::collections::VecDeque::new());
        self.peer.push(b);
        self.peer.push(a);
        (a, b)
    }
    fn send(&mut self, ep: usize, v: Value) {
        let p = self.peer[ep];
        self.bufs[p].push_back(v);
    }
    fn recv(&mut self, ep: usize) -> Option<Value> {
        self.bufs[ep].pop_front()
    }
}

struct Task {
    cont: Expr, // the remaining `do`-body (chain of `case`)
    env: Env,
}

enum StepOut {
    Went(Task),    // advanced (a non-blocking operation); keep running
    Blocked(Task), // recv on an empty buffer → suspend and switch tasks
    Done(Value),   // the task finished with this value
}

fn ep_id(v: &Value) -> Result<usize, RunError> {
    match v {
        Value::Endpoint(id) => Ok(*id),
        other => Err(format!("expected an endpoint, got {}", type_name(other))),
    }
}

/// Executes a recognized channel operation (`head args`) in the given env. Returns
/// `Some(value)` (the operation's result) or `None` if it blocks (recv on an empty
/// buffer). `spawn`s append child tasks to `spawned`.
fn perform_op(
    prog: &Program,
    sched: &mut Sched,
    spawned: &mut Vec<Task>,
    env: &Env,
    head: &str,
    args: &[&Expr],
) -> Result<Option<Value>, RunError> {
    Ok(match head {
        "newChannel" => {
            let (a, b) = sched.new_channel();
            Some(Value::Tuple(vec![Value::Endpoint(a), Value::Endpoint(b)]))
        }
        "spawn" => {
            let f = eval(prog, env, args[0])?;
            let (c, d) = sched.new_channel();
            spawned.push(fork_child(f, Value::Endpoint(d))?);
            Some(Value::Endpoint(c))
        }
        "send" => {
            let ep = ep_id(&eval(prog, env, args[0])?)?;
            let v = eval(prog, env, args[1])?;
            sched.send(ep, v);
            Some(Value::Endpoint(ep))
        }
        "select" => {
            let label = match args[0] {
                Expr::Con(l, _) | Expr::Var(l, _) => l.clone(),
                _ => return Err("select: invalid label".into()),
            };
            let ep = ep_id(&eval(prog, env, args[1])?)?;
            sched.send(ep, vstr(label));
            Some(Value::Endpoint(ep))
        }
        "close" => {
            eval(prog, env, args[0])?; // consumes the endpoint
            Some(Value::Unit)
        }
        "cancel" => {
            // §7: discards the endpoint and warns the peer with `Closed` (the label
            // the peer's `offer` receives as the cancellation branch — T5).
            let ep = ep_id(&eval(prog, env, args[0])?)?;
            sched.send(ep, vstr("Closed"));
            Some(Value::Unit)
        }
        "offer" => return Err("`offer` must be the scrutinee of a `case`".into()),
        "recv" => {
            let ep = ep_id(&eval(prog, env, args[0])?)?;
            // empty buffer → `None` (blocks); otherwise the pair (value, endpoint)
            sched
                .recv(ep)
                .map(|v| Value::Tuple(vec![v, Value::Endpoint(ep)]))
        }
        _ => unreachable!("unknown session op: {head}"),
    })
}

/// If `e` is an applied session operation, returns `(head, args)`.
fn as_session_op(e: &Expr) -> Option<(&str, Vec<&Expr>)> {
    let (head, args) = app_head(e);
    head.filter(|h| is_session_op(h)).map(|h| (h, args))
}

/// A scheduler step over a task: handles a session op at the head (whether
/// a `case` scrutinee or the tail of the `do`), or evaluates normally.
fn step(
    prog: &Program,
    sched: &mut Sched,
    task: Task,
    spawned: &mut Vec<Task>,
) -> Result<StepOut, RunError> {
    // `case offer c of { L1 e1 -> N1 ; … }` (&): receives the label and dispatches to
    // the corresponding branch. `offer` is the only op with a multi-arm scrutinee.
    if let Expr::Case(scrut, arms, _) = &task.cont {
        if let (Some("offer"), oargs) = app_head(scrut) {
            let ep = ep_id(&eval(prog, &task.env, oargs[0])?)?;
            let label = match sched.recv(ep) {
                None => return Ok(StepOut::Blocked(task)), // label not arrived yet
                Some(Value::Str(l)) => txt(&l).into_owned(),
                Some(other) => {
                    return Err(format!(
                        "offer: expected a label, got {}",
                        type_name(&other)
                    ))
                }
            };
            // tagged value carrying the advanced endpoint: `L (Endpoint c)`.
            let tagged = Value::Record {
                con: label.clone(),
                fields: Rc::new([("_0".to_string(), Value::Endpoint(ep))]),
            };
            for (pat, body) in arms {
                let child = child_env(&task.env);
                if match_pat(pat, &tagged, &child) {
                    return Ok(StepOut::Went(Task {
                        cont: body.clone(),
                        env: child,
                    }));
                }
            }
            return Err(format!("offer: no branch handles the label '{label}'"));
        }
    }
    // a branch of the session spine (`if n == 0 then do … close d else loop (n - 1) acc d`):
    // evaluate the condition, then continue with the chosen arm, which may itself run session
    // ops. The native session lowering has the same rule (`SessGen::gen_cont`).
    if let Expr::If(c, t, el, _) = &task.cont {
        let chosen = match eval(prog, &task.env, c)? {
            Value::Bool(b) => {
                if b {
                    t
                } else {
                    el
                }
            }
            other => return Err(format!("if: expected a Bool, got {}", type_name(&other))),
        };
        return Ok(StepOut::Went(Task {
            cont: chosen.as_ref().clone(),
            env: task.env,
        }));
    }
    // `case <op> of pat -> rest` → runs, binds `pat`, continues with `rest`.
    if let Expr::Case(scrut, arms, _) = &task.cont {
        if arms.len() == 1 {
            if let Some((head, args)) = as_session_op(scrut) {
                let (pat, rest) = &arms[0];
                return Ok(
                    match perform_op(prog, sched, spawned, &task.env, head, &args)? {
                        Some(val) => {
                            let child = child_env(&task.env);
                            match_pat(pat, &val, &child);
                            StepOut::Went(Task {
                                cont: rest.clone(),
                                env: child,
                            })
                        }
                        None => StepOut::Blocked(task),
                    },
                );
            }
        }
    }
    // `let x = v` / `x <- v` / a plain statement `v; rest` between session ops, where `v` is an
    // ordinary value (no session op): evaluate it, bind it, continue (`SessGen::gen_local`).
    if let Expr::Let(binds, body, _) = &task.cont {
        if let [b] = binds.as_slice() {
            if let [c] = b.clauses.as_slice() {
                if c.pats.is_empty() {
                    let child = child_env(&task.env);
                    let v = eval_body(prog, &task.env, &c.body)?;
                    child.vars.borrow_mut().insert(b.name.clone(), v);
                    return Ok(StepOut::Went(Task {
                        cont: body.as_ref().clone(),
                        env: child,
                    }));
                }
            }
        }
    }
    // `case v of …` on an ordinary value (a `let`-like bind, or a match on data), whose arms may
    // run session ops: evaluate it, then continue with the first arm that matches.
    if let Expr::Case(scrut, arms, _) = &task.cont {
        if as_session_op(scrut).is_none() {
            let v = eval(prog, &task.env, scrut)?;
            for (pat, rest) in arms {
                let child = child_env(&task.env);
                if match_pat(pat, &v, &child) {
                    return Ok(StepOut::Went(Task {
                        cont: rest.clone(),
                        env: child,
                    }));
                }
            }
            return Err("case: no arm matches".into());
        }
    }
    // session op as the tail of the `do` (e.g. final `close c`) → it is the block's value.
    if let Some((head, args)) = as_session_op(&task.cont) {
        return Ok(
            match perform_op(prog, sched, spawned, &task.env, head, &args)? {
                Some(val) => StepOut::Done(val),
                None => StepOut::Blocked(task),
            },
        );
    }
    // recursive session tail call `f d` (§6, server loop): re-enter `f`'s body
    // with the endpoint bound, as a tail call (reuse the task, no new spawn). This
    // is what closes a recursive session protocol — the task loops instead of
    // reaching `close`.
    if let Expr::App(f, arg, _) = &task.cont {
        let av = eval(prog, &task.env, arg)?;
        if matches!(av, Value::Endpoint(_)) {
            let fv = eval(prog, &task.env, f)?;
            // the endpoint is the last argument; the callee may already carry
            // accumulator args (`server (acc + n) d`) — accept any closure that the
            // endpoint completes to full arity.
            if let Value::Closure { def, args, .. } = &fv {
                let arity = def.clauses.first().map_or(0, |c| c.pats.len());
                if args.len() + 1 == arity {
                    let child = fork_child(fv, av)?;
                    return Ok(StepOut::Went(child));
                }
            }
        }
    }
    // leaf without a session op → evaluates normally
    Ok(StepOut::Done(eval(prog, &task.env, &task.cont)?))
}

/// Builds the child task for `spawn f`: applies the closure `f` to the endpoint,
/// but instead of running it to the end, returns its body as a continuation. The
/// endpoint is the FINAL argument; a worker spawned as `spawn (f a…)` (a stateful
/// server loop) arrives here partially applied, so its already-bound leading args
/// (accumulator state) are bound to the leading patterns and the endpoint to the last.
fn fork_child(f: Value, arg: Value) -> Result<Task, RunError> {
    match f {
        Value::Closure { def, env, mut args } => {
            let clause = def.clauses.first().ok_or("spawn: closure with no clause")?;
            args.push(arg); // the endpoint completes the worker's argument list
            if args.len() != clause.pats.len() {
                return Err(format!(
                    "spawn: worker takes {} argument(s), got {}",
                    clause.pats.len(),
                    args.len()
                ));
            }
            let child = child_env(&env);
            for (p, a) in clause.pats.iter().zip(args.iter()) {
                match_pat(p, a, &child);
            }
            match &clause.body {
                Body::Plain(b) => Ok(Task {
                    cont: b.clone(),
                    env: child,
                }),
                _ => Err("spawn: guarded body not supported".into()),
            }
        }
        other => Err(format!(
            "spawn expects a function, got {}",
            type_name(&other)
        )),
    }
}

/// Like `fork_child` but seeds TWO endpoint arguments — for a `pipe3` relay stage
/// `\up down -> …` that recvs from upstream on `up` and sends downstream on `down`.
fn fork_child2(f: Value, up: Value, down: Value) -> Result<Task, RunError> {
    match f {
        Value::Closure { def, env, mut args } => {
            let clause = def.clauses.first().ok_or("pipe3: closure with no clause")?;
            args.push(up);
            args.push(down);
            if args.len() != clause.pats.len() {
                return Err(format!(
                    "pipe3: relay takes {} argument(s), got {}",
                    clause.pats.len(),
                    args.len()
                ));
            }
            let child = child_env(&env);
            for (p, a) in clause.pats.iter().zip(args.iter()) {
                match_pat(p, a, &child);
            }
            match &clause.body {
                Body::Plain(b) => Ok(Task {
                    cont: b.clone(),
                    env: child,
                }),
                _ => Err("pipe3: guarded body not supported".into()),
            }
        }
        other => Err(format!(
            "pipe3 expects a function, got {}",
            type_name(&other)
        )),
    }
}

/// The cooperative scheduler: runs the root task (of the `bound`) and its children until
/// the root finishes. Round-robin; a sweep with no progress and live tasks is
/// deadlock (should not happen — the types guarantee it, AX0302).
fn run_session(prog: &Program, body: &Expr, env: &Env) -> Result<Value, RunError> {
    let mut sched = Sched {
        bufs: Vec::new(),
        peer: Vec::new(),
    };
    let mut tasks: Vec<Option<Task>> = vec![Some(Task {
        cont: body.clone(),
        env: child_env(env),
    })];
    let mut budget: u64 = 5_000_000;
    // the root's value, once it has finished; the nursery ends when every task has (as natively)
    let mut root: Option<Value> = None;
    loop {
        if let Some(v) = root.take() {
            if tasks.iter().all(Option::is_none) {
                return Ok(v);
            }
            root = Some(v);
        }
        let mut progressed = false;
        let n = tasks.len();
        for i in 0..n {
            loop {
                budget -= 1;
                if budget == 0 {
                    return Err("session scheduler: no progress (limit)".into());
                }
                let Some(task) = tasks[i].take() else { break };
                let mut spawned = Vec::new();
                let out = step(prog, &mut sched, task, &mut spawned);
                for t in spawned {
                    tasks.push(Some(t));
                }
                match out? {
                    StepOut::Went(t) => {
                        tasks[i] = Some(t);
                        progressed = true;
                    }
                    StepOut::Blocked(t) => {
                        tasks[i] = Some(t);
                        break;
                    }
                    StepOut::Done(v) => {
                        progressed = true;
                        if i == 0 {
                            root = Some(v); // the `bound` value, once the children finish too
                        }
                        break;
                    }
                }
            }
        }
        if !progressed {
            if let Some(v) = root.take() {
                if tasks.iter().all(Option::is_none) {
                    return Ok(v);
                }
            }
            return Err(
                "deadlock in the scheduler (should not happen — types guarantee it)".into(),
            );
        }
    }
}

/// Unfolds a `List` value (`Nil`/`Cons`) into a vector of its elements.
fn list_to_vec(v: &Value) -> Result<Vec<Value>, RunError> {
    let mut out = Vec::new();
    let mut cur = v.clone();
    loop {
        match cur {
            Value::Record { con, fields } if con == "Nil" && fields.is_empty() => return Ok(out),
            Value::Record { con, fields } if con == "Cons" && fields.len() == 2 => {
                // fields are the positional [head ("_0"), tail ("_1")].
                let mut vals = fields.iter().map(|(_, v)| v.clone());
                match (vals.next(), vals.next()) {
                    (Some(head), Some(tail)) => {
                        out.push(head);
                        cur = tail;
                    }
                    _ => return Err("parMap: malformed Cons cell".into()),
                }
            }
            other => {
                return Err(format!(
                    "parMap: expected a List, got {}",
                    type_name(&other)
                ))
            }
        }
    }
}

/// Folds a vector of values back into a `List` value (`Cons`-chain ending in `Nil`).
fn vec_to_list(xs: Vec<Value>) -> Value {
    let mut acc = Value::Record {
        con: "Nil".to_string(),
        fields: Rc::new([]),
    };
    for x in xs.into_iter().rev() {
        acc = Value::Record {
            con: "Cons".to_string(),
            fields: Rc::new([("_0".to_string(), x), ("_1".to_string(), acc)]),
        };
    }
    acc
}

/// `parMap w xs` (§9): a self-contained nursery. For each input it opens a channel,
/// forks the worker on the child end, and preloads the input into the child's queue;
/// then runs every worker to completion and drains each reply (sent back on the
/// parent end) into the result list, in input order. No `bound` is required — the
/// endpoints never leave this scheduler.
fn run_par_map(
    prog: &Program,
    env: &Env,
    worker_expr: &Expr,
    xs_expr: &Expr,
) -> Result<Value, RunError> {
    let worker = eval(prog, env, worker_expr)?;
    let inputs = list_to_vec(&eval(prog, env, xs_expr)?)?;
    let mut sched = Sched {
        bufs: Vec::new(),
        peer: Vec::new(),
    };
    let mut tasks: Vec<Option<Task>> = Vec::new();
    let mut parent_eps = Vec::with_capacity(inputs.len());
    for inp in inputs {
        let (parent, child) = sched.new_channel();
        // `send parent` pushes to the peer (child) queue — the worker's first `recv`.
        sched.send(parent, inp);
        tasks.push(Some(fork_child(worker.clone(), Value::Endpoint(child))?));
        parent_eps.push(parent);
    }
    run_tasks_to_completion(prog, &mut sched, &mut tasks)?;
    let mut results = Vec::with_capacity(parent_eps.len());
    for ep in parent_eps {
        match sched.recv(ep) {
            Some(v) => results.push(v),
            None => return Err("parMap: a worker finished without sending a result".into()),
        }
    }
    Ok(vec_to_list(results))
}

/// Worker↔worker `connect prod cons` (§9): run a PRODUCER and a CONSUMER on the two ends of ONE
/// channel — the producer sends directly to the consumer (peer-to-peer, not via a parent) — and
/// return the CONSUMER's result (its tail value). Deadlock-free by construction (2-node chain).
fn run_connect(
    prog: &Program,
    env: &Env,
    prod_expr: &Expr,
    cons_expr: &Expr,
) -> Result<Value, RunError> {
    let prod = eval(prog, env, prod_expr)?;
    let cons = eval(prog, env, cons_expr)?;
    let mut sched = Sched {
        bufs: Vec::new(),
        peer: Vec::new(),
    };
    let (a, b) = sched.new_channel(); // a ↔ b: producer sends on `a`, consumer recvs on `b`
    const CONS: usize = 1;
    let mut tasks: Vec<Option<Task>> = vec![
        Some(fork_child(prod, Value::Endpoint(a))?),
        Some(fork_child(cons, Value::Endpoint(b))?),
    ];
    let mut result: Option<Value> = None;
    let mut budget: u64 = 5_000_000;
    loop {
        let mut progressed = false;
        let mut live = false;
        let n = tasks.len();
        for i in 0..n {
            loop {
                budget -= 1;
                if budget == 0 {
                    return Err("connect scheduler: no progress (limit)".into());
                }
                let Some(task) = tasks[i].take() else { break };
                let mut spawned = Vec::new();
                let out = step(prog, &mut sched, task, &mut spawned);
                for t in spawned {
                    tasks.push(Some(t));
                }
                match out? {
                    StepOut::Went(t) => {
                        tasks[i] = Some(t);
                        progressed = true;
                    }
                    StepOut::Blocked(t) => {
                        tasks[i] = Some(t);
                        live = true;
                        break;
                    }
                    StepOut::Done(v) => {
                        progressed = true;
                        if i == CONS {
                            result = Some(v);
                        }
                        break;
                    }
                }
            }
        }
        if !live {
            return result.ok_or_else(|| "connect: consumer finished without a result".into());
        }
        if !progressed {
            return Err("deadlock in the connect scheduler (types guarantee it cannot)".into());
        }
    }
}

/// Worker↔worker chain `pipe3 s1 s2 s3`: PRODUCER → RELAY → CONSUMER wired by two channels
/// (`c1`: s1→s2, `c2`: s2→s3). The relay `s2` holds two endpoints (recv-from-`s1`, send-to-`s3`).
/// Runs all three to quiescence; returns the consumer's finished value. Deadlock-free by
/// construction (a linear 3-node chain; the round-robin cannot stall unless the types are violated).
fn run_pipe3(
    prog: &Program,
    env: &Env,
    s1_expr: &Expr,
    s2_expr: &Expr,
    s3_expr: &Expr,
) -> Result<Value, RunError> {
    let s1 = eval(prog, env, s1_expr)?;
    let s2 = eval(prog, env, s2_expr)?;
    let s3 = eval(prog, env, s3_expr)?;
    let mut sched = Sched {
        bufs: Vec::new(),
        peer: Vec::new(),
    };
    let (a1, b1) = sched.new_channel(); // s1 sends on a1, s2 recvs on b1
    let (a2, b2) = sched.new_channel(); // s2 sends on a2, s3 recvs on b2
    const CONS: usize = 2;
    let mut tasks: Vec<Option<Task>> = vec![
        Some(fork_child(s1, Value::Endpoint(a1))?),
        Some(fork_child2(s2, Value::Endpoint(b1), Value::Endpoint(a2))?),
        Some(fork_child(s3, Value::Endpoint(b2))?),
    ];
    let mut result: Option<Value> = None;
    let mut budget: u64 = 5_000_000;
    loop {
        let mut progressed = false;
        let mut live = false;
        let n = tasks.len();
        for i in 0..n {
            loop {
                budget -= 1;
                if budget == 0 {
                    return Err("pipe3 scheduler: no progress (limit)".into());
                }
                let Some(task) = tasks[i].take() else { break };
                let mut spawned = Vec::new();
                let out = step(prog, &mut sched, task, &mut spawned);
                for t in spawned {
                    tasks.push(Some(t));
                }
                match out? {
                    StepOut::Went(t) => {
                        tasks[i] = Some(t);
                        progressed = true;
                    }
                    StepOut::Blocked(t) => {
                        tasks[i] = Some(t);
                        live = true;
                        break;
                    }
                    StepOut::Done(v) => {
                        progressed = true;
                        if i == CONS {
                            result = Some(v);
                        }
                        break;
                    }
                }
            }
        }
        if !live {
            return result.ok_or_else(|| "pipe3: consumer finished without a result".into());
        }
        if !progressed {
            return Err("deadlock in the pipe3 scheduler (types guarantee it cannot)".into());
        }
    }
}

/// Cooperative scheduler variant for `parMap`: runs *all* sibling tasks (there is no
/// distinguished root) until each has finished. Mirrors `run_session`'s round-robin.
fn run_tasks_to_completion(
    prog: &Program,
    sched: &mut Sched,
    tasks: &mut Vec<Option<Task>>,
) -> Result<(), RunError> {
    let mut budget: u64 = 5_000_000;
    loop {
        let mut progressed = false;
        let mut live = false;
        let n = tasks.len();
        for i in 0..n {
            loop {
                budget -= 1;
                if budget == 0 {
                    return Err("parMap scheduler: no progress (limit)".into());
                }
                let Some(task) = tasks[i].take() else { break };
                let mut spawned = Vec::new();
                let out = step(prog, sched, task, &mut spawned);
                for t in spawned {
                    tasks.push(Some(t));
                }
                match out? {
                    StepOut::Went(t) => {
                        tasks[i] = Some(t);
                        progressed = true;
                    }
                    StepOut::Blocked(t) => {
                        tasks[i] = Some(t);
                        live = true;
                        break;
                    }
                    StepOut::Done(_) => {
                        progressed = true;
                        break; // finished → drop the task (its reply sits in the queue)
                    }
                }
            }
        }
        if !live {
            return Ok(());
        }
        if !progressed {
            return Err(
                "deadlock in the parMap scheduler (should not happen — types guarantee it)".into(),
            );
        }
    }
}

/// `writeFile` creates files readable by their owner only (mode 0600), like the native runtime.
/// Off Unix (the wasm playground has no file system) the options are left as they are.
fn owner_only(opts: &mut std::fs::OpenOptions) {
    #[cfg(unix)]
    {
        use std::os::unix::fs::OpenOptionsExt;
        opts.mode(0o600);
    }
    #[cfg(not(unix))]
    let _ = opts;
}

/// Whether any execute bit is set (the `x` type code of `readDirTyped` / `readDirListing`).
fn is_executable(m: &std::fs::Metadata) -> bool {
    #[cfg(unix)]
    {
        use std::os::unix::fs::PermissionsExt;
        m.permissions().mode() & 0o111 != 0
    }
    #[cfg(not(unix))]
    {
        let _ = m;
        false
    }
}
