//! `--release` backend (§18): lowers the **same Axion Core IR** (see `core.rs`)
//! to **textual LLVM IR** and compiles with `clang -O2 -flto`, linking the
//! **Rust runtime staticlib** (`axion-rt` — the former `axion_rt.c`, fully ported
//! to Rust; see docs/rust-runtime-port.md). Unlike `inkwell`/`llvm-sys`,
//! it adds no build dependencies to `axionc` (builds with pure `cargo`);
//! `clang` is only a runtime dependency (`AXION_CLANG`, or on PATH — e.g. via nix).
//!
//! Covers the same subset as `--dev`/Cranelift: Int core, `if`, calls
//! (recursion), `let`, **records/tuples** on the heap, **strings/IO**, **`case`**,
//! **closures** (env + indirect call), **arenas** (§3) and the Auto-Drop
//! `drop`s. All values are `i64` (Int, pointers, tokens).

use crate::ast;
use crate::ast::Span;
use crate::core::{
    self, is_bool, is_float, is_int, result_type, Atom, CPat, CoreFn, Op, RecordInfo, Rhs, Term,
};
use crate::fxhash::HashMap;
use crate::fxhash::HashSet;
/// Size of an arena `Cell` (bytes), equal to the runtime.
const CELL_SIZE: i64 = 16;

/// The native runtime, now entirely Rust (`axion-rt`), built by `build.rs` and linked into the
/// `--release` executable. The C runtime (`axion_rt.c`) has been fully ported and removed
/// (docs/rust-runtime-port.md, Stages 1–4). `RT_DECLS` below still declares the symbols in the
/// emitted IR; they resolve to this staticlib at link.
const RUNTIME_RT_A: &[u8] = include_bytes!(env!("AXION_RT_LIB"));

/// Runtime declarations (the `axion-rt` functions, with a uniform i64 ABI).
const RT_DECLS: &str = "\
declare void @axion_puts(i64)
declare void @axion_put(i64)
declare void @axion_eput(i64)
declare void @axion_eputs(i64)
declare i64 @axion_show_int(i64)
declare i64 @axion_show_float(i64)
declare i64 @axion_strcat(i64, i64)
declare i64 @axion_str_join(i64, i64)
declare i64 @axion_str_len(i64)
declare i64 @axion_str_at(i64, i64)
declare i64 @axion_poke_u32(i64, i64, i64)
declare i64 @axion_poke_u8(i64, i64, i64)
declare i64 @axion_poke_u16(i64, i64, i64)
declare i64 @axion_poke_u64(i64, i64, i64)
declare i64 @axion_poke_f64(i64, i64, i64)
declare i64 @axion_peek_u8(i64, i64)
declare i64 @axion_peek_u16(i64, i64)
declare i64 @axion_peek_u32(i64, i64)
declare i64 @axion_peek_u64(i64, i64)
declare i64 @axion_peek_f64(i64, i64)
declare i64 @axion_peek_addr_u8(i64, i64)
declare i64 @axion_peek_addr_u16(i64, i64)
declare i64 @axion_peek_addr_u32(i64, i64)
declare i64 @axion_peek_addr_i32(i64, i64)
declare i64 @axion_peek_addr_u64(i64, i64)
declare i64 @axion_poke_addr_u8(i64, i64, i64)
declare i64 @axion_poke_addr_u16(i64, i64, i64)
declare i64 @axion_poke_addr_u32(i64, i64, i64)
declare i64 @axion_poke_addr_u64(i64, i64, i64)
declare i64 @axion_buf_ptr(i64)
declare i64 @axion_buf_ptr_n(i64, i64)
declare i64 @axion_buf_copy(i64)
declare i64 @axion_str_cmp(i64, i64)
declare i64 @axion_substr(i64, i64, i64)
declare i64 @axion_getenv(i64)
declare i64 @axion_run(i64)
declare i64 @axion_system(i64)
declare i64 @axion_read_file(i64)
declare i64 @axion_file_open(i64)
declare i64 @axion_file_errno(i64)
declare i64 @axion_file_size(i64)
declare i64 @axion_file_read(i64, i64)
declare i64 @axion_file_close(i64)
declare i64 @axion_buf_len(i64)
declare i64 @axion_write_file(i64, i64)
declare i64 @axion_file_exists(i64)
declare i64 @axion_mkdir_p(i64)
declare i64 @axion_unlink(i64)
declare i64 @axion_rename(i64, i64)
declare i64 @axion_readdir(i64)
declare i64 @axion_readdir_typed(i64)
declare i64 @axion_readdir_listing(i64, i64, i64)
declare i64 @axion_exec_capture(i64, i64)
declare i64 @axion_exec_status(i64, i64)
declare i64 @axion_read_line(i64)
declare i64 @axion_read_secret(i64)
declare i64 @axion_read_key(i64)
declare i64 @axion_read_key_timeout(i64)
declare i64 @axion_resized(i64)
declare i64 @axion_stdin_closed(i64)
declare i64 @axion_chr(i64)
declare i64 @axion_str_from_cstr(i64)
declare i64 @axion_rand_hex(i64)
declare i64 @axion_exit(i64)
declare void @axion_set_args(i64, i64)
declare i64 @axion_getargs(i64)
declare i64 @axion_getarg(i64)
declare i64 @axion_bignum_from_i64(i64)
declare i64 @axion_bignum_from_str(i64)
declare i64 @axion_bignum_add(i64, i64)
declare i64 @axion_bignum_copy(i64)
declare i64 @axion_block_copy(i64)
declare i64 @axion_bignum_sub(i64, i64)
declare i64 @axion_bignum_mul(i64, i64)
declare i64 @axion_bignum_div(i64, i64)
declare i64 @axion_bignum_mod(i64, i64)
declare i64 @axion_bignum_eq(i64, i64)
declare i64 @axion_bignum_lt(i64, i64)
declare i64 @axion_bignum_gt(i64, i64)
declare i64 @axion_bignum_to_string(i64)
declare i64 @axion_alloc(i64)
declare void @axion_free(i64)
declare void @axion_str_drop(i64)
declare void @axion_closure_drop(i64)
declare i64 @axion_closure_copy(i64)
declare void @axion_bignum_free(i64)
declare i64 @axion_arena_new()
declare i64 @axion_arena_alloc(i64, i64)
declare void @axion_arena_reset(i64)
declare i64 @axion_arena_mark(i64)
declare void @axion_arena_release(i64)
declare i64 @axion_arena_promote(i64, i64, i64)
declare i64 @axion_fold_bytes(i64, i64, i64)
declare i64 @axion_array_new(i64, i64)
declare i64 @axion_array_get(i64, i64)
declare i64 @axion_array_set(i64, i64, i64)
declare i64 @axion_array_range(i64, i64, i64)
declare void @axion_lane_oob(i64, i64)
declare void @axion_div_zero()
declare i64 @axion_array_len(i64)
declare void @axion_array_free(i64)
declare void @axion_array_oob(i64, i64)
declare i64 @axion_tritvec_new(i64, i64)
declare i64 @axion_tritvec_get(i64, i64)
declare i64 @axion_tritvec_set(i64, i64, i64)
declare i64 @axion_tritvec_len(i64)
declare i64 @axion_tritvec_dot(i64, i64)
declare i64 @axion_tritvec_matvec_sum(i64, i64, i64)
declare i64 @axion_tritvec_from_buffer(i64, i64)
declare i64 @axion_tritvec_iota(i64)
declare i64 @axion_array_iota(i64)
declare i64 @axion_i8_new(i64, i64)
declare i64 @axion_i8_iota(i64)
declare i64 @axion_i8_get(i64, i64)
declare i64 @axion_i8_set(i64, i64, i64)
declare i64 @axion_i8_len(i64)
declare i64 @axion_i8_matvec_sum(i64, i64, i64)
declare i64 @axion_i8_sum(i64)
declare i64 @axion_i8_dot(i64, i64)
declare i64 @axion_i8_dot_i8(i64, i64)
declare i64 @axion_array_sum(i64)
declare i64 @axion_par_for(i64, i64)
declare i64 @axion_contract_fail(i64)
declare i64 @axion_array_dot(i64, i64)
declare i64 @axion_i32_new(i64, i64)
declare i64 @axion_i32_iota(i64)
declare i64 @axion_i32_get(i64, i64)
declare i64 @axion_i32_set(i64, i64, i64)
declare i64 @axion_i32_len(i64)
declare i64 @axion_i32_sum(i64)
declare i64 @axion_i32_dot(i64, i64)
declare i64 @axion_i32_matvec_sum(i64, i64, i64)
declare i64 @axion_buf_new(i64)
declare i64 @axion_buf_iota(i64)
declare i64 @axion_buf_xor(i64, i64)
declare i64 @axion_buf_sum(i64)
declare i64 @axion_buf_free(i64)
declare i64 @axion_sess_new()
declare i64 @axion_sess_channel(i64)
declare void @axion_sess_send(i64, i64, i64)
declare i64 @axion_sess_pending(i64, i64)
declare i64 @axion_sess_recv(i64, i64)
declare i64 @axion_sess_alloc(i64, i64)
declare void @axion_sess_spawn(i64, i64, i64)
declare i64 @axion_sess_run(i64, i64, i64)
declare i64 @axion_sess_run_par(i64, i64, i64)
declare i64 @axion_par_map(i64, i64, i64, i64)
declare i64 @axion_connect(i64, i64, i64, i64, i64, i64)
declare i64 @axion_pipe3(i64, i64, i64, i64, i64, i64, i64, i64, i64, i64)
declare void @axion_sess_park_fd(i64, i64, i64)
declare i64 @ax_net_connect(i64, i64)
declare i64 @ax_net_listen(i64)
declare i64 @ax_net_accept(i64)
declare i64 @ax_net_send(i64, i64)
declare i64 @ax_net_send_buf(i64, i64, i64, i64)
declare i64 @ax_net_recv(i64)
declare i64 @ax_net_close(i64)
declare i64 @ax_net_wouldblock()
declare i64 @ax_net_set_nonblocking(i64)
declare i64 @ax_unix_listen(i64)
declare i64 @ax_unix_connect(i64)
declare i64 @ax_fd_num(i64)
declare i64 @ax_net_poll(i64, i64)
declare i64 @ax_net_recv_str(i64)
declare i64 @ax_net_recv_buf(i64, i64)
declare i64 @ax_net_take_fd(i64)
declare i64 @ax_net_send_fd(i64, i64)
declare i64 @ax_fd_from_buffer(i64)
declare i64 @ax_fd_close(i64)
declare i64 @ax_map_fd(i64, i64)
declare i64 @ax_map_len(i64)
declare i64 @ax_map_addr(i64)
declare i64 @ax_map_read_u8(i64, i64)
declare i64 @ax_map_read_u32(i64, i64)
declare i64 @ax_map_resize(i64, i64)
declare i64 @ax_map_unmap(i64)
declare i64 @ax_fd_memfd(i64)
declare i64 @ax_fd_dup(i64)
declare i64 @ax_fd_open(i64)
declare i64 @ax_map_fd_at(i64, i64, i64)
declare i64 @ax_fd_read(i64, i64)
declare i64 @ax_map_write_u32(i64, i64, i64)
declare i64 @ax_map_fill32(i64, i64, i64, i64)
declare i64 @ax_map_copy(i64, i64, i64, i64, i64)
declare i32 @printf(ptr, ...)
declare i64 @axion_run_main(i64)
declare ptr @llvm.stacksave.p0()
declare i1 @llvm.expect.i1(i1, i1)
declare i64 @axion_stack_grow0(i64)
declare i64 @axion_stack_grow1(i64, i64)
declare i64 @axion_stack_grow2(i64, i64, i64)
declare i64 @axion_stack_grow3(i64, i64, i64, i64)
declare i64 @axion_stack_grow4(i64, i64, i64, i64, i64)
declare i64 @axion_stack_grow5(i64, i64, i64, i64, i64, i64)
declare i64 @axion_stack_grow6(i64, i64, i64, i64, i64, i64, i64)
declare i64 @axion_stack_grow7(i64, i64, i64, i64, i64, i64, i64, i64)
declare i64 @axion_stack_grow8(i64, i64, i64, i64, i64, i64, i64, i64, i64)
declare void @axion_print_float(double)
declare double @llvm.sqrt.f64(double)
declare double @llvm.floor.f64(double)
declare double @llvm.fabs.f64(double)
declare i64 @llvm.fptosi.sat.i64.f64(double)
";

/// `true` if `main :: Int` (the driver prints); otherwise `:: IO ()` (already printed).
fn main_returns_int(module: &ast::Module, entry: &str) -> bool {
    module
        .funcs
        .iter()
        .find(|f| f.name == entry)
        .and_then(|f| f.sig.as_ref())
        .map(|s| is_int(result_type(s)))
        .unwrap_or(false)
}

/// `true` if `main :: Float` — the driver reinterprets the i64 ABI value as a
/// double and prints it (`%g`).
fn main_returns_float(module: &ast::Module, entry: &str) -> bool {
    module
        .funcs
        .iter()
        .find(|f| f.name == entry)
        .and_then(|f| f.sig.as_ref())
        .map(|s| is_float(result_type(s)))
        .unwrap_or(false)
}

/// `true` if `main :: Bool` — the driver prints `true`/`false` (like the
/// interpreter) by selecting between two string constants.
fn main_returns_bool(module: &ast::Module, entry: &str) -> bool {
    module
        .funcs
        .iter()
        .find(|f| f.name == entry)
        .and_then(|f| f.sig.as_ref())
        .map(|s| is_bool(result_type(s)))
        .unwrap_or(false)
}

/// TBAA for the dense Array `[i64 len][elems…]`: the length slot and the element slots get disjoint
/// types. An element store can never touch offset 0 (its index is bounds-checked, or proven in range),
/// so this is a fact, not an assumption — and it lets LLVM keep `len` in a register across the element
/// stores of a read-modify-write loop instead of reloading it every iteration. Accesses without a tag
/// (the runtime's own writes) still conservatively alias both.
const TBAA_ARRAY_LEN: &str = "!3";
const TBAA_ARRAY_ELEM: &str = "!4";
const TBAA_METADATA: &str = "\n!0 = !{!\"axion.array.tbaa\"}\n\
    !1 = !{!\"array.len\", !0, i64 0}\n\
    !2 = !{!\"array.elem\", !0, i64 0}\n\
    !3 = !{!1, !1, i64 0}\n\
    !4 = !{!2, !2, i64 0}\n";

/// Emits the LLVM IR module (text) from the Core (`--emit llvm`). The
/// stream-fusion pass runs inside `core::lower`; `build_and_run` passes its
/// `--fuse` flag through, so the emitted IR matches what the JIT runs.
#[allow(clippy::too_many_arguments)]
pub fn emit_ir(module: &ast::Module, fns: Vec<CoreFn>) -> Result<String, String> {
    crate::phase_mark("(before LLVM emission)");
    let r = emit_ir_inner(module, fns);
    crate::phase_mark("LLVM IR emission");
    r
}

fn emit_ir_inner(module: &ast::Module, fns: Vec<CoreFn>) -> Result<String, String> {
    let sigs = crate::simd::analyze(&fns, "main").map_err(|(m, _)| format!("AX0915: {m}"))?;
    // the functions that check their stack, each with an unchecked twin (`core::with_stack_twins`)
    let (fns, stack_checked) = core::with_stack_twins(fns, |f| {
        !sigs.contains_key(&f.name) && f.params.len() <= axion_rt::segstack::MAX_ARGS
    });
    let records = RecordInfo::build(module);
    // type keys with a generated destructor `axion_drop_<key>` — includes the
    // monomorphized ones (`List$P`), whose key is not a `needs_deep_drop` type.
    let drop_keys: HashSet<String> = fns
        .iter()
        .filter_map(|f| f.name.strip_prefix("axion_drop_").map(String::from))
        .collect();
    let main_int = main_returns_int(module, "main");
    let main_float = main_returns_float(module, "main");
    let main_bool = main_returns_bool(module, "main");

    // pre-pass: interns the string literals
    let mut strings: HashMap<String, usize> = HashMap::default();
    for f in &fns {
        collect_strings(&f.body, &mut strings);
    }

    let mut out = String::from("; Axion --release (LLVM IR)\n");
    out.push_str(RT_DECLS);
    if !sigs.is_empty() {
        // the vector intrinsics the SIMD operations use
        for t in crate::simd::TYPES.iter().filter(|t| t.float) {
            let (v, n) = (t.llvm(), t.lanes);
            out.push_str(&format!(
                "declare {v} @llvm.fma.v{n}f64({v}, {v}, {v})\ndeclare {v} @llvm.sqrt.v{n}f64({v})\n"
            ));
        }
    }
    // declarations of the FFI imports (§18): `declare <ret> @name(<arg tys>)`, where a `Float`
    // arg/result is `double` (FP register, SysV ABI) and everything else is `i64`.
    let mut ffi: HashMap<String, FfiSig> = HashMap::default();
    for f in &fns {
        collect_ffi(&f.body, &mut ffi);
    }
    let mut ffi_sorted: Vec<(&String, &FfiSig)> = ffi.iter().collect();
    ffi_sorted.sort();
    for (name, (arg_tys, ret)) in ffi_sorted {
        // a runtime symbol called directly (`ax_net_accept` in examples/echo.axi) is already
        // declared above: a second `declare` is an IR error
        if RT_DECLS.contains(&format!("@{name}(")) {
            continue;
        }
        let params = arg_tys
            .iter()
            .map(|&t| c_param(t))
            .collect::<Vec<_>>()
            .join(", ");
        let ret = c_ret(*ret);
        out.push_str(&format!("declare {ret} @{name}({params})\n"));
    }
    if nowrap_audit() {
        out.push_str(
            "declare {i64, i1} @llvm.sadd.with.overflow.i64(i64, i64)\n\
             declare {i64, i1} @llvm.ssub.with.overflow.i64(i64, i64)\n\
             declare {i64, i1} @llvm.smul.with.overflow.i64(i64, i64)\n\
             declare void @llvm.trap()\n",
        );
    }
    out.push_str("@.fmt = private unnamed_addr constant [5 x i8] c\"%ld\\0A\\00\"\n");
    if main_bool {
        out.push_str("@.sfmt = private unnamed_addr constant [4 x i8] c\"%s\\0A\\00\"\n");
        out.push_str("@.true = private unnamed_addr constant [5 x i8] c\"true\\00\"\n");
        out.push_str("@.false = private unnamed_addr constant [6 x i8] c\"false\\00\"\n");
    }
    // a closure over a function that captures nothing is one constant cell per function, with a
    // ZERO size-header as a string literal has, so `axion_closure_drop` / `_copy` leave it alone
    // (making a cell at every `F down` or `map f` was an allocation and a free each time)
    let mut static_clos: std::collections::BTreeSet<String> = std::collections::BTreeSet::new();
    for f in &fns {
        collect_static_closures(&f.body, &mut static_clos);
    }
    for func in &static_clos {
        out.push_str(&format!(
            "@\"axclo${func}\" = private unnamed_addr constant [4 x i64] [i64 0, i64 ptrtoint (ptr @\"ax_{func}\" to i64), i64 0, i64 0], align 8\n"
        ));
    }
    // string globals
    let mut sorted: Vec<(&String, &usize)> = strings.iter().collect();
    sorted.sort_by_key(|(_, i)| **i);
    for (s, i) in sorted {
        let bytes = encode_cstr(s);
        let n = s.len() + 1;
        // `{ i64, [n x i8] }`: a ZERO size-header (mirrors `axion_alloc`'s header),
        // then the NUL-terminated bytes. The String VALUE points at the bytes
        // (past the header), so `axion_str_drop` reads a 0 header and skips the
        // static literal, while heap strings (nonzero header) are freed.
        out.push_str(&format!(
            "@.str{i} = private unnamed_addr constant {{ i64, [{n} x i8] }} {{ i64 0, [{n} x i8] c\"{bytes}\" }}\n"
        ));
    }
    out.push('\n');

    // function → parameter count, so a direct call with a mismatched arity fails
    // LOUDLY (a residual over-application the lowering split didn't catch) instead of
    // emitting a malformed `call` that silently returns garbage.
    let fn_arity: HashMap<String, usize> = fns
        .iter()
        .map(|f| (f.name.clone(), f.params.len()))
        .collect();
    let nowrap: HashSet<(Span, String)> = module.nowrap_ops.iter().cloned().collect();
    for f in &fns {
        out.push_str(&emit_fn(
            f,
            &records,
            &strings,
            &drop_keys,
            &fn_arity,
            &sigs,
            &nowrap,
            stack_checked.contains(&f.name),
        )?);
        out.push('\n');
    }

    // driver: runs `ax_main` on a large-stack thread (deep recursion safety),
    // then prints the Int, or nothing if it is IO ().
    out.push_str("define i32 @main(i32 %argc, ptr %argv) {\nentry:\n");
    // §pass: hand the process argv to the runtime so `getArgs` can read it.
    out.push_str("  %ac = sext i32 %argc to i64\n");
    out.push_str("  %av = ptrtoint ptr %argv to i64\n");
    out.push_str("  call void @axion_set_args(i64 %ac, i64 %av)\n");
    out.push_str("  %fp = ptrtoint ptr @\"ax_main\" to i64\n");
    out.push_str("  %r = call i64 @axion_run_main(i64 %fp)\n");
    if main_int {
        out.push_str("  call i32 (ptr, ...) @printf(ptr @.fmt, i64 %r)\n");
    } else if main_float {
        // reinterpret the i64 ABI value as a double; the runtime prints the
        // shortest round-tripping decimal (matching interp/Cranelift).
        out.push_str("  %rf = bitcast i64 %r to double\n");
        out.push_str("  call void @axion_print_float(double %rf)\n");
    } else if main_bool {
        // i64 0/1 → select "true"/"false" and print (like the interpreter).
        out.push_str("  %b = icmp ne i64 %r, 0\n");
        out.push_str("  %s = select i1 %b, ptr @.true, ptr @.false\n");
        out.push_str("  call i32 (ptr, ...) @printf(ptr @.sfmt, ptr %s)\n");
    }
    out.push_str("  ret i32 0\n}\n");
    out.push_str(TBAA_METADATA);
    out.push_str("attributes #0 = { sanitize_address }\n");
    Ok(out)
}

/// Resolve a bare FFI soname (`libSDL2.so`) to an absolute path by searching `LIBRARY_PATH`
/// (and the common nix-wrapper `NIX_LDFLAGS` `-L` dirs), so the `-o` link can bake an rpath and
/// the binary runs without `LD_LIBRARY_PATH`. Then the platform's package-library dir, which the
/// system linker does NOT search by default off Linux (FreeBSD `pkg` installs to `/usr/local/lib`,
/// Homebrew to `/opt/homebrew/lib`). `None` if not found (caller falls back to `-l:`).
fn resolve_soname(soname: &str) -> Option<std::path::PathBuf> {
    let lp = std::env::var("LIBRARY_PATH").unwrap_or_default();
    let nix = std::env::var("NIX_LDFLAGS").unwrap_or_default();
    let nix_dirs = nix.split_whitespace().filter_map(|t| t.strip_prefix("-L"));
    let pkg_dirs: &[&str] = if cfg!(any(
        target_os = "freebsd",
        target_os = "openbsd",
        target_os = "netbsd",
        target_os = "dragonfly"
    )) {
        &["/usr/local/lib"]
    } else if cfg!(target_os = "macos") {
        &["/opt/homebrew/lib", "/usr/local/lib"]
    } else {
        &[]
    };
    lp.split(':')
        .filter(|d| !d.is_empty())
        .chain(nix_dirs)
        .chain(pkg_dirs.iter().copied())
        .map(|d| std::path::Path::new(d).join(soname))
        .find(|p| p.exists())
}

/// Compiles the Core with `clang -O2 -flto` (+ C runtime). With `out = None` the binary
/// goes to a temp file and is run immediately (the default `--release` behaviour); with
/// `out = Some(path)` it is written there as a standalone executable and NOT run.
#[allow(clippy::too_many_arguments)]
pub fn build_and_run(
    module: &ast::Module,
    entry: &str,
    fns: Vec<CoreFn>,
    out: Option<&std::path::Path>,
) -> Result<(), String> {
    if !fns.iter().any(|f| f.name == entry && f.params.is_empty()) {
        return Err(format!(
            "'{entry}' must be a native function with no parameters"
        ));
    }
    let ir = emit_ir(module, fns)?;

    let dir = std::env::temp_dir();
    let pid = std::process::id();
    let ll = dir.join(format!("axion-{pid}.ll"));
    let rta = dir.join(format!("axion-{pid}-rt.a"));
    // `-o PATH`: linked to a temporary file beside PATH and renamed over it only once the link
    // succeeded, so a failed build leaves an existing PATH as it was (the linker removes its output
    // on failure, which had deleted an installed binary)
    let exe = match out {
        Some(p) => {
            let name = p
                .file_name()
                .map_or_else(|| "out".into(), |n| n.to_string_lossy().into_owned());
            p.with_file_name(format!(".{name}.axion-{pid}.tmp"))
        }
        None => dir.join(format!("axion-{pid}.out")),
    };
    std::fs::write(&ll, ir).map_err(|e| e.to_string())?;
    std::fs::write(&rta, RUNTIME_RT_A).map_err(|e| e.to_string())?;

    let clang = std::env::var("AXION_CLANG").unwrap_or_else(|_| "clang".into());
    let mut cmd = std::process::Command::new(&clang);
    // Compile the program IR and link the Rust runtime staticlib (`axion-rt`, which now IS the whole
    // runtime) after the IR that references it, plus the system libs its std needs. `-pthread`: the
    // session scheduler runs tasks on std::threads.
    // The target CPU: the host's by default, so vector code (`simd.rs`) uses the machine's
    // vector width and its FMA unit instead of a libm call per lane. `AXION_MARCH=x86-64` (any
    // clang `-march`) builds a binary for other machines. No floating-point semantics change: the
    // IR carries no fast-math flags, so nothing is contracted or reassociated either way.
    let march = std::env::var("AXION_MARCH").unwrap_or_else(|_| "native".into());
    cmd.args(["-O2", "-flto", "-w", "-pthread"])
        .arg(format!("-march={march}"));
    // Intel's JCC erratum (Skylake to Coffee Lake): after its microcode fix, a jump that crosses or
    // ends on a 32-byte boundary is much slower, so a hot loop's speed depended on where the linker
    // happened to place it (`fib` swung 250 ↔ 298 ms with an unrelated change of runtime size). Pad
    // so no branch straddles a boundary; harmless elsewhere (a few bytes of code).
    if cfg!(target_arch = "x86_64") {
        cmd.arg("-mbranches-within-32B-boundaries");
    }
    cmd.arg(&ll)
        .arg(&rta)
        .arg("-ldl")
        .arg("-lm")
        .arg("-o")
        .arg(&exe);
    // FFI (§18): link the user's libraries. A lib given by PATH is linked directly and its
    // directory recorded in rpath (the loader finds it at runtime). A lib given by bare SONAME
    // (`libSDL2.so`, no directory) is linked with `-l:<soname>` so the linker searches
    // LIBRARY_PATH / -L for that exact file — a bare filename passed positionally would be read as
    // a literal path and fail. (Runtime resolution of a soname is via LD_LIBRARY_PATH, as for the
    // cranelift/dlopen path.)
    for lib in module.foreign_libs() {
        // glibc core sonames off glibc: already covered by the default C-runtime link (-lc/-lm).
        if crate::ffi::is_system_c_runtime(&lib) {
            continue;
        }
        let path = std::path::Path::new(&lib);
        if let Some(dir) = path.parent().filter(|d| !d.as_os_str().is_empty()) {
            let dir = std::fs::canonicalize(dir).unwrap_or_else(|_| dir.to_path_buf());
            cmd.arg(format!("-Wl,-rpath,{}", dir.display()));
            cmd.arg(&lib);
        } else if let Some(p) = resolve_soname(&lib) {
            // bare soname found on LIBRARY_PATH: link the resolved file and bake its directory into
            // the rpath, so the built binary runs WITHOUT LD_LIBRARY_PATH (self-contained).
            if let Some(dir) = p.parent() {
                let dir = std::fs::canonicalize(dir).unwrap_or_else(|_| dir.to_path_buf());
                cmd.arg(format!("-Wl,-rpath,{}", dir.display()));
            }
            cmd.arg(&p);
        } else {
            // not on LIBRARY_PATH: let the linker's own search resolve `-l:<soname>` (runtime then
            // needs LD_LIBRARY_PATH).
            cmd.arg(format!("-l:{lib}"));
        }
    }
    let status = cmd
        .status()
        .map_err(|e| format!("could not invoke '{clang}' ({e}); set AXION_CLANG or use nix"))?;
    drop(std::fs::remove_file(&ll));
    drop(std::fs::remove_file(&rta));
    if !status.success() {
        if out.is_some() {
            drop(std::fs::remove_file(&exe));
        }
        return Err("clang failed to compile the LLVM IR".into());
    }
    // `-o <path>`: built a standalone executable — do not run it.
    if let Some(p) = out {
        return std::fs::rename(&exe, p).map_err(|e| {
            drop(std::fs::remove_file(&exe));
            format!("could not write '{}': {e}", p.display())
        });
    }
    // Forward the program's argv (from `axionc … -- <args>`) to the compiled binary
    // so its `getArgs` sees them (§pass).
    let mut run_cmd = std::process::Command::new(&exe);
    if let Some(prog_args) = crate::PROG_ARGS.get() {
        run_cmd.args(prog_args);
    }
    let run = run_cmd.status();
    drop(std::fs::remove_file(&exe));
    match run {
        Ok(s) if s.success() => Ok(()),
        // Propagate the program's own exit code transparently — a non-zero exit is the
        // program's result (e.g. `exitWith`/`die`), not a build error.
        Ok(s) => std::process::exit(s.code().unwrap_or(1)),
        Err(e) => Err(e.to_string()),
    }
}

// --- string interning ---

/// The lambdas made into closures with no captures anywhere in `t` (see the static cells).
fn collect_static_closures(t: &Term, out: &mut std::collections::BTreeSet<String>) {
    fn rhs(r: &Rhs, out: &mut std::collections::BTreeSet<String>) {
        match r {
            Rhs::Op(Op::MakeClosure { func, captures, .. }) if captures.is_empty() => {
                out.insert(func.clone());
            }
            Rhs::Op(_) => {}
            Rhs::If(_, a, b) => {
                collect_static_closures(a, out);
                collect_static_closures(b, out);
            }
            Rhs::Case(_, arms) => arms
                .iter()
                .for_each(|(_, b)| collect_static_closures(b, out)),
        }
    }
    match t {
        Term::Let(_, r, _, body) => {
            rhs(r, out);
            collect_static_closures(body, out);
        }
        Term::Drop(_, _, _, _, body) => collect_static_closures(body, out),
        Term::Ret(r, _) => rhs(r, out),
    }
}

fn collect_strings(t: &Term, out: &mut HashMap<String, usize>) {
    let mut atom = |a: &Atom, out: &mut HashMap<String, usize>| {
        if let Atom::Str(s) = a {
            let n = out.len();
            out.entry(s.clone()).or_insert(n);
        }
    };
    match t {
        Term::Let(_, rhs, _, body) => {
            collect_rhs(rhs, out, &mut atom);
            collect_strings(body, out);
        }
        Term::Drop(_, _, _, _, body) => collect_strings(body, out),
        Term::Ret(rhs, _) => collect_rhs(rhs, out, &mut atom),
    }
}

fn collect_rhs(
    rhs: &Rhs,
    out: &mut HashMap<String, usize>,
    atom: &mut impl FnMut(&Atom, &mut HashMap<String, usize>),
) {
    match rhs {
        Rhs::Op(op) => op_atoms(op).iter().for_each(|a| atom(a, out)),
        Rhs::If(c, t, e) => {
            atom(c, out);
            collect_strings(t, out);
            collect_strings(e, out);
        }
        Rhs::Case(s, arms) => {
            atom(s, out);
            arms.iter().for_each(|(_, b)| collect_strings(b, out));
        }
    }
}

/// The atoms that appear in an `Op` (for string interning).
fn op_atoms(op: &Op) -> Vec<&Atom> {
    match op {
        Op::Atom(a)
        | Op::Field { rec: a, .. }
        | Op::PutStrLn(a)
        | Op::PutStr(a)
        | Op::ShowInt(a) => {
            vec![a]
        }
        Op::LoadRaw(a, _) => vec![a],
        Op::StoreRaw(p, _, v) => vec![p, v],
        Op::FuncAddr(_) => vec![],
        Op::Prim(_, a, b) | Op::PrimF(_, a, b) | Op::Promote(a, b) => vec![a, b],
        Op::IntToFloat(a) | Op::FloatToInt(a) | Op::FloatUnary(_, a) => vec![a],
        Op::CallDirect(_, xs, _)
        | Op::MakeTuple(xs)
        | Op::MakeCon { args: xs, .. }
        | Op::Vec(_, _, xs) => xs.iter().collect(),
        Op::CallClosure(c, xs, _) => std::iter::once(c).chain(xs).collect(),
        Op::MakeClosure { captures, .. } => captures.iter().collect(),
        Op::MakeRecord { fields, .. } => fields.iter().map(|(_, a)| a).collect(),
        Op::UpdateRecord { base, fields, .. } => std::iter::once(base)
            .chain(fields.iter().map(|(_, a)| a))
            .collect(),
        Op::WithArena { parent, clos } => parent.iter().chain(std::iter::once(clos)).collect(),
        Op::ArenaAlloc(a) | Op::ArenaMark(a) | Op::ArenaRelease(a) => vec![a],
        Op::RtCall { args, .. } | Op::Ffi { args, .. } => args.iter().collect(),
        Op::ArrayNew { len, init, .. } => vec![len, init],
        Op::Unsupported(_) => vec![],
    }
}

/// An FFI import's C signature: the per-arg C types and the result's.
type FfiSig = (Vec<crate::ast::CTy>, crate::ast::CTy);

/// The LLVM type of a C integer/float/void at the FFI boundary (§18).
fn c_ty_ir(t: crate::ast::CTy) -> &'static str {
    use crate::ast::CTy;
    match t {
        CTy::F64 => "double",
        CTy::I8 | CTy::U8 => "i8",
        CTy::I16 | CTy::U16 => "i16",
        CTy::I32 | CTy::U32 => "i32",
        CTy::I64 | CTy::CStr => "i64",
        CTy::Void => "void",
    }
}

/// The extension attribute the C ABI wants on a narrow integer (`signext`/`zeroext`), or "".
fn c_ext(t: crate::ast::CTy) -> &'static str {
    if t.narrow_bits().is_none() {
        ""
    } else if t.is_signed() {
        " signext"
    } else {
        " zeroext"
    }
}

fn c_param(t: crate::ast::CTy) -> String {
    format!("{}{}", c_ty_ir(t), c_ext(t))
}

fn c_ret(t: crate::ast::CTy) -> String {
    let e = c_ext(t);
    if e.is_empty() {
        c_ty_ir(t).to_string()
    } else {
        format!("{} {}", e.trim(), c_ty_ir(t))
    }
}

/// Collects the used FFI imports (C symbol → its C signature), to declare them in the IR with
/// the correct mixed i64/double/narrow-int/void signature. Keyed by C symbol; an aliased symbol
/// is expected to be used at one consistent C signature (last occurrence wins).
fn collect_ffi(t: &Term, out: &mut HashMap<String, FfiSig>) {
    fn rhs(r: &Rhs, out: &mut HashMap<String, FfiSig>) {
        match r {
            Rhs::Op(Op::Ffi {
                name,
                arg_kinds,
                ret,
                ..
            }) => {
                out.insert(
                    name.clone(),
                    (arg_kinds.iter().map(|k| k.ty).collect(), *ret),
                );
            }
            Rhs::Op(_) => {}
            Rhs::If(_, t, e) => {
                collect_ffi(t, out);
                collect_ffi(e, out);
            }
            Rhs::Case(_, arms) => arms.iter().for_each(|(_, b)| collect_ffi(b, out)),
        }
    }
    match t {
        Term::Let(_, r, _, b) => {
            rhs(r, out);
            collect_ffi(b, out);
        }
        Term::Drop(_, _, _, _, b) => collect_ffi(b, out),
        Term::Ret(r, _) => rhs(r, out),
    }
}

/// Encodes a string to LLVM's `c"…"` format (unsafe bytes → `\XX`).
fn encode_cstr(s: &str) -> String {
    let mut out = String::new();
    for &b in s.as_bytes() {
        if b.is_ascii_graphic() && b != b'"' && b != b'\\' {
            out.push(b as char);
        } else {
            out.push_str(&format!("\\{b:02X}"));
        }
    }
    out.push_str("\\00");
    out
}

// --- emitting a function ---

#[allow(clippy::too_many_arguments)]
fn emit_fn(
    f: &CoreFn,
    records: &RecordInfo,
    strings: &HashMap<String, usize>,
    drop_keys: &HashSet<String>,
    fn_arity: &HashMap<String, usize>,
    sigs: &crate::simd::Sigs,
    nowrap: &HashSet<(Span, String)>,
    stack_checked: bool,
) -> Result<String, String> {
    let mut e = Emit {
        nowrap,
        span: (0, 0),
        out: String::new(),
        ssa: 0,
        blk: 0,
        cur_block: "entry".into(),
        scope: HashMap::default(),
        records,
        strings,
        drop_keys,
        fn_arity,
        sigs,
        vt: HashMap::default(),
        stk: None,
        pending: false,
        tail: true,
    };
    let mine = sigs.get(&f.name);
    let mut params: Vec<String> = Vec::new();
    if f.is_closure {
        params.push("i64 %env".into());
    }
    for (i, p) in f.params.iter().enumerate() {
        let name = format!("%arg{i}");
        e.scope.insert(p.clone(), name.clone());
        match mine.and_then(|m| m.params[i]) {
            Some(t) => {
                params.push(format!("{} {name}", t.llvm()));
                e.vt.insert(name, t);
            }
            None => params.push(format!("i64 {name}")),
        }
    }
    let ret_ty = mine.and_then(|m| m.ret);
    // `#0` = `sanitize_address`: clang instruments only the functions that carry it, and IR
    // compiled from a `.ll` file has no frontend to add it — without it an ASan build checked no
    // load or store of generated code (only the runtime's `free`/`memcpy` interceptors and LSan
    // saw anything). Inert unless the ASan pass runs.
    // `internal`, as C's `static`: every program function is reached only from this module
    // (direct calls, and function pointers taken here and handed to the runtime), so nothing
    // outside needs its symbol. That lets LLVM see every call site: it propagates constant and
    // range facts into a function (`outer 0 4000` makes its counter non-negative, so a
    // `mod 1000000` becomes an unsigned remainder), specializes and inlines more freely, and
    // drops what nothing calls.
    let header = format!(
        "define internal {} @\"ax_{}\"({}) #0 {{\nentry:\n",
        ret_ty.map_or("i64".to_string(), |t| t.llvm()),
        f.name,
        params.join(", ")
    );
    // A function that can recurse without bound checks its stack (`core::with_stack_twins`)
    // before the first operation on each path that is not pure (`core::op_is_pure`): within
    // `segstack::RED` of a segment boundary, it calls itself again on a fresh segment instead.
    let nargs = params.len();
    if stack_checked
        && ret_ty.is_none()
        && nargs <= axion_rt::segstack::MAX_ARGS
        && params.iter().all(|p| p.starts_with("i64 "))
    {
        let args: String = params.iter().flat_map(|p| [", ", p.as_str()]).collect();
        e.stk = Some(format!(
            "call i64 @axion_stack_grow{nargs}(i64 ptrtoint (ptr @\"ax_{}\" to i64){args})",
            f.name
        ));
        e.pending = true;
    }
    // loads the captures from env[(i+3)*8] (after `fn_ptr`, `dtor` and `copier`)
    if f.is_closure {
        for (i, cap) in f.captures.iter().enumerate() {
            let v = e.load("%env", (i as i32 + 3) * 8);
            e.scope.insert(cap.clone(), v);
        }
    }
    let ret = e.term(&f.body)?;
    let ret = match ret_ty {
        Some(t) => format!("{} {}", t.llvm(), e.as_vec(&ret)),
        None => format!("i64 {ret}"),
    };
    Ok(format!("{header}{}  ret {ret}\n}}\n", e.out))
}

/// `AXION_CHECK_NOWRAP=1`: the operations `refine` proved safe for `nsw` / unsigned division are
/// emitted with a run-time check of that fact instead (a trap when it fails), to audit the proofs
/// over a corpus or a fuzz run.
fn nowrap_audit() -> bool {
    static ON: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    *ON.get_or_init(|| std::env::var_os("AXION_CHECK_NOWRAP").is_some())
}

/// State of emitting a function.
struct Emit<'a> {
    out: String,
    ssa: u32,
    blk: u32,
    cur_block: String,
    /// the stack check's slow path, `call @axion_stack_grow<N>(this function, its arguments)`,
    /// for a function that checks its stack
    stk: Option<String>,
    /// the check is still to come on the path being emitted: nothing but pure operations so far
    pending: bool,
    /// the term being emitted is in tail position: only the function's `ret` follows it
    tail: bool,
    scope: HashMap<String, String>,
    records: &'a RecordInfo,
    strings: &'a HashMap<String, usize>,
    drop_keys: &'a HashSet<String>,
    fn_arity: &'a HashMap<String, usize>,
    /// the program's SIMD vector values (`simd::analyze`)
    sigs: &'a crate::simd::Sigs,
    /// the SSA values that are vectors, with their type (every other value is an `i64`)
    vt: HashMap<String, crate::simd::VTy>,
    /// the operator applications `refine` proved safe for `nsw` / unsigned division, by
    /// (span, operator) (`ast::Module::nowrap_ops`)
    nowrap: &'a HashSet<(Span, String)>,
    /// the span of the `let`/`ret` being emitted
    span: Span,
}

impl Emit<'_> {
    /// A value used where a vector is expected: itself, or `zeroinitializer` for the `0` a path
    /// that never returns (an abort) yields.
    fn as_vec(&self, v: &str) -> String {
        if self.vt.contains_key(v) {
            v.to_string()
        } else {
            "zeroinitializer".to_string()
        }
    }
    /// `phi` joining two branch results, typed by whichever of them is a vector.
    fn phi(&mut self, tv: &str, tb: &str, ev: &str, eb: &str) -> String {
        let r = self.val();
        match self.vt.get(tv).or_else(|| self.vt.get(ev)).copied() {
            Some(t) => {
                let (a, b) = (self.as_vec(tv), self.as_vec(ev));
                self.ins(&format!(
                    "{r} = phi {} [ {a}, %{tb} ], [ {b}, %{eb} ]",
                    t.llvm()
                ));
                self.vt.insert(r.clone(), t);
            }
            None => self.ins(&format!("{r} = phi i64 [ {tv}, %{tb} ], [ {ev}, %{eb} ]")),
        }
        r
    }
    /// A float lane (an `i64` bit pattern) as a `double`.
    fn as_double(&mut self, x: &str) -> String {
        let d = self.val();
        self.ins(&format!("{d} = bitcast i64 {x} to double"));
        d
    }
    /// A SIMD operation (`simd::VOp`) over vector type `t`.
    fn vec_op(
        &mut self,
        op: crate::simd::VOp,
        t: crate::simd::VTy,
        args: &[Atom],
    ) -> Result<String, String> {
        use crate::simd::VOp;
        let vs = self.atoms(args)?;
        let ty = t.llvm();
        let lane = if t.float { "double" } else { "i64" };
        let r = self.val();
        match op {
            VOp::Make | VOp::Splat => {
                let lanes: &[String] = if op == VOp::Make { &vs } else { &vs[..1] };
                let mut cur = "poison".to_string();
                for (k, x) in lanes.iter().enumerate() {
                    let x = if t.float {
                        self.as_double(x)
                    } else {
                        x.clone()
                    };
                    let nv = self.val();
                    self.ins(&format!(
                        "{nv} = insertelement {ty} {cur}, {lane} {x}, i64 {k}"
                    ));
                    cur = nv;
                }
                if op == VOp::Splat {
                    self.ins(&format!(
                        "{r} = shufflevector {ty} {cur}, {ty} poison, <{} x i32> zeroinitializer",
                        t.lanes
                    ));
                } else {
                    self.ins(&format!("{r} = bitcast {ty} {cur} to {ty}"));
                }
            }
            VOp::Add | VOp::Sub | VOp::Mul | VOp::Div => {
                let ins = match (op, t.float) {
                    (VOp::Add, true) => "fadd",
                    (VOp::Sub, true) => "fsub",
                    (VOp::Mul, true) => "fmul",
                    (VOp::Div, true) => "fdiv",
                    (VOp::Add, false) => "add",
                    (VOp::Sub, false) => "sub",
                    (VOp::Mul, false) => "mul",
                    _ => return Err("integer vector division".into()),
                };
                self.ins(&format!("{r} = {ins} {ty} {}, {}", vs[0], vs[1]));
            }
            VOp::Min | VOp::Max => {
                let c = self.val();
                let pred = match (op, t.float) {
                    (VOp::Min, true) => "fcmp olt",
                    (VOp::Max, true) => "fcmp ogt",
                    (VOp::Min, false) => "icmp slt",
                    _ => "icmp sgt",
                };
                self.ins(&format!("{c} = {pred} {ty} {}, {}", vs[0], vs[1]));
                self.ins(&format!(
                    "{r} = select <{} x i1> {c}, {ty} {}, {ty} {}",
                    t.lanes, vs[0], vs[1]
                ));
            }
            VOp::Fma => self.ins(&format!(
                "{r} = call {ty} @llvm.fma.v{}f64({ty} {}, {ty} {}, {ty} {})",
                t.lanes, vs[0], vs[1], vs[2]
            )),
            VOp::Sqrt => self.ins(&format!(
                "{r} = call {ty} @llvm.sqrt.v{}f64({ty} {})",
                t.lanes, vs[0]
            )),
            VOp::Lane => {
                let n = i64::from(t.lanes);
                let constant = matches!(args[1], Atom::Int(k) if (0..n).contains(&k));
                if !constant {
                    let bad = self.val();
                    self.ins(&format!("{bad} = icmp uge i64 {}, {n}", vs[1]));
                    let (lf, lo) = (self.label("loob"), self.label("lok"));
                    self.ins(&format!("br i1 {bad}, label %{lf}, label %{lo}"));
                    self.block(&lf);
                    self.ins(&format!(
                        "call void @axion_lane_oob(i64 {}, i64 {n})",
                        vs[1]
                    ));
                    self.ins("unreachable");
                    self.block(&lo);
                }
                let x = self.val();
                self.ins(&format!(
                    "{x} = extractelement {ty} {}, i64 {}",
                    vs[0], vs[1]
                ));
                if t.float {
                    self.ins(&format!("{r} = bitcast double {x} to i64"));
                } else {
                    return Ok(x);
                }
                return Ok(r);
            }
            VOp::Sum => {
                let mut acc = String::new();
                for k in 0..t.lanes {
                    let x = self.val();
                    self.ins(&format!("{x} = extractelement {ty} {}, i64 {k}", vs[0]));
                    acc = if k == 0 {
                        x
                    } else {
                        let s = self.val();
                        let ins = if t.float { "fadd" } else { "add" };
                        self.ins(&format!("{s} = {ins} {lane} {acc}, {x}"));
                        s
                    };
                }
                if t.float {
                    self.ins(&format!("{r} = bitcast double {acc} to i64"));
                } else {
                    return Ok(acc);
                }
                return Ok(r);
            }
        }
        self.vt.insert(r.clone(), t);
        Ok(r)
    }
    fn val(&mut self) -> String {
        let v = format!("%v{}", self.ssa);
        self.ssa += 1;
        v
    }
    fn label(&mut self, hint: &str) -> String {
        let l = format!("{hint}{}", self.blk);
        self.blk += 1;
        l
    }
    fn ins(&mut self, s: &str) {
        self.out.push_str("  ");
        self.out.push_str(s);
        self.out.push('\n');
    }
    fn block(&mut self, l: &str) {
        self.out.push_str(l);
        self.out.push_str(":\n");
        self.cur_block = l.to_string();
    }

    /// `AXION_CHECK_NOWRAP` audit of one proven operation: `+ - *` must not overflow, a
    /// `div`/`mod` must have a dividend `>= 0` and a divisor `> 0`; a trap otherwise.
    fn audit_nowrap(&mut self, o: &str, x: &str, y: &str) {
        let bad = self.val();
        match o {
            "+" | "-" | "*" => {
                let f = match o {
                    "+" => "sadd",
                    "-" => "ssub",
                    _ => "smul",
                };
                let p = self.val();
                self.ins(&format!(
                    "{p} = call {{i64, i1}} @llvm.{f}.with.overflow.i64(i64 {x}, i64 {y})"
                ));
                self.ins(&format!("{bad} = extractvalue {{i64, i1}} {p}, 1"));
            }
            _ => {
                let (a, b) = (self.val(), self.val());
                self.ins(&format!("{a} = icmp slt i64 {x}, 0"));
                self.ins(&format!("{b} = icmp sle i64 {y}, 0"));
                self.ins(&format!("{bad} = or i1 {a}, {b}"));
            }
        }
        let (trap, ok) = (self.label("nowrapfail"), self.label("nowrapok"));
        self.ins(&format!("br i1 {bad}, label %{trap}, label %{ok}"));
        self.block(&trap);
        self.ins("call void @llvm.trap()");
        self.ins("unreachable");
        self.block(&ok);
    }

    /// `load i64` from `base + off` (base is an i64-pointer).
    fn load(&mut self, base: &str, off: i32) -> String {
        let p = self.val();
        self.ins(&format!("{p} = inttoptr i64 {base} to ptr"));
        let g = self.val();
        self.ins(&format!("{g} = getelementptr i8, ptr {p}, i64 {off}"));
        let v = self.val();
        self.ins(&format!("{v} = load i64, ptr {g}"));
        v
    }
    fn store(&mut self, base: &str, off: i32, val: &str) {
        let p = self.val();
        self.ins(&format!("{p} = inttoptr i64 {base} to ptr"));
        let g = self.val();
        self.ins(&format!("{g} = getelementptr i8, ptr {p}, i64 {off}"));
        self.ins(&format!("store i64 {val}, ptr {g}"));
    }
    /// INLINE `getArray`/`setArray` (bench/perf: §array-unbox). The dense Array is `[i64 len][elems…]`
    /// (axion_array_new), so an access is a bounds-checked `load`/`store` at `arr + 8 + idx*8` — the
    /// SAME check and abort message as the runtime `axion_array_get`/`set`, but inline so LLVM can
    /// CSE/hoist/register-cache/vectorize the hot numeric loops instead of seeing opaque `@PLT` calls.
    /// `len` is clamped `>=0` at `new`, so `idx<0 || idx>=len` folds to one unsigned `icmp uge`. The
    /// cold OOB branch calls `axion_array_oob` and is `unreachable` (noreturn), keeping the hot path
    /// a straight load/store. Returns the loaded value (get). The element GEP is TYPED (`getelementptr
    /// i64`) so the stride is explicit to the optimizer.
    fn array_bounds_check(&mut self, arr: &str, idx: &str) {
        let n = self.val(); // length at offset 0, TBAA-tagged apart from the elements
        let ap = self.val();
        self.ins(&format!("{ap} = inttoptr i64 {arr} to ptr"));
        self.ins(&format!("{n} = load i64, ptr {ap}, !tbaa {TBAA_ARRAY_LEN}"));
        let oob = self.val();
        self.ins(&format!("{oob} = icmp uge i64 {idx}, {n}"));
        let lf = self.label("aoob");
        let lo = self.label("aok");
        self.ins(&format!("br i1 {oob}, label %{lf}, label %{lo}"));
        self.block(&lf);
        self.ins(&format!("call void @axion_array_oob(i64 {idx}, i64 {n})"));
        self.ins("unreachable");
        self.block(&lo);
    }
    /// element pointer `arr + 8 + idx*8`, as a typed `ptr` (stride 8 made explicit via `gep i64`).
    fn array_elem_ptr(&mut self, arr: &str, idx: &str) -> String {
        let ap = self.val();
        self.ins(&format!("{ap} = inttoptr i64 {arr} to ptr"));
        let dp = self.val();
        self.ins(&format!("{dp} = getelementptr i8, ptr {ap}, i64 8"));
        let ep = self.val();
        self.ins(&format!("{ep} = getelementptr i64, ptr {dp}, i64 {idx}"));
        ep
    }
    fn array_get_inline(&mut self, arr: &str, idx: &str) -> String {
        self.array_bounds_check(arr, idx);
        let ep = self.array_elem_ptr(arr, idx);
        let v = self.val();
        self.ins(&format!(
            "{v} = load i64, ptr {ep}, !tbaa {TBAA_ARRAY_ELEM}"
        ));
        v
    }
    fn array_set_inline(&mut self, arr: &str, idx: &str, val: &str) {
        self.array_bounds_check(arr, idx);
        let ep = self.array_elem_ptr(arr, idx);
        self.ins(&format!(
            "store i64 {val}, ptr {ep}, !tbaa {TBAA_ARRAY_ELEM}"
        ));
    }

    /// INLINE `allocateCell` (bench `alloc`): the bump of `axion_arena_alloc` for one `CELL_SIZE`
    /// cell. The runtime is a separately compiled Rust library, so a call per cell cannot be
    /// inlined by LTO the way the old C runtime's was. The layout is the runtime's (`axion-rt`):
    /// the arena is `{ cur: *Chunk }` and a chunk `{ prev @0, cap @8, off @16, data @24… }`. A cell
    /// that fits is `data + off`, and `off` moves past it; a full chunk takes the runtime call,
    /// which starts a new one.
    fn arena_alloc_inline(&mut self, arena: &str) -> String {
        let c = self.load(arena, 0);
        let off = self.load(&c, 16);
        let cap = self.load(&c, 8);
        let next = self.val();
        self.ins(&format!("{next} = add i64 {off}, {CELL_SIZE}"));
        let full = self.val();
        self.ins(&format!("{full} = icmp sgt i64 {next}, {cap}"));
        let (lfast, lslow, ldone) = (self.label("cfit"), self.label("cfull"), self.label("cdone"));
        self.ins(&format!(
            "br i1 {full}, label %{lslow}, label %{lfast}, !prof !{{!\"branch_weights\", i32 1, i32 1000}}"
        ));
        self.block(&lfast);
        let base = self.val();
        self.ins(&format!("{base} = add i64 {c}, 24"));
        let p = self.val();
        self.ins(&format!("{p} = add i64 {base}, {off}"));
        self.store(&c, 16, &next);
        self.ins(&format!("br label %{ldone}"));
        self.block(&lslow);
        let q = self.rt(
            "axion_arena_alloc",
            true,
            &[arena.to_string(), CELL_SIZE.to_string()],
        );
        self.ins(&format!("br label %{ldone}"));
        self.block(&ldone);
        let r = self.val();
        self.ins(&format!(
            "{r} = phi i64 [ {p}, %{lfast} ], [ {q}, %{lslow} ]"
        ));
        r
    }

    /// `Int` `div`/`mod` as the interpreter defines them: a zero divisor aborts
    /// (`axion_div_zero`), and
    /// `minBound / -1` wraps (to `minBound`, remainder 0). A plain `sdiv`/`srem` of either is
    /// undefined, which LLVM uses (`k / k` folded to 1 even when `k` is 0).
    fn int_div(&mut self, div: bool, x: &str, y: &str) -> String {
        // one test for both special divisors (`y + 1 <= 1` unsigned: `y` is 0 or -1), off the
        // common path: a division cannot be speculated, so this stays a predicted branch and the
        // common case is the plain `sdiv`/`srem`
        let (t, special) = (self.val(), self.val());
        self.ins(&format!("{t} = add i64 {y}, 1"));
        self.ins(&format!("{special} = icmp ule i64 {t}, 1"));
        let (lfast, lslow, lz, lm1, ldone) = (
            self.label("dfast"),
            self.label("dspecial"),
            self.label("dzero"),
            self.label("dneg1"),
            self.label("ddone"),
        );
        self.ins(&format!(
            "br i1 {special}, label %{lslow}, label %{lfast}, !prof !{{!\"branch_weights\", i32 1, i32 1000}}"
        ));
        self.block(&lslow);
        let z = self.val();
        self.ins(&format!("{z} = icmp eq i64 {y}, 0"));
        self.ins(&format!("br i1 {z}, label %{lz}, label %{lm1}"));
        self.block(&lz);
        self.ins("call void @axion_div_zero()");
        self.ins("unreachable");
        // `x / -1` wraps (`minBound / -1` is `minBound`), and `x mod -1` is 0
        self.block(&lm1);
        let neg = self.val();
        if div {
            self.ins(&format!("{neg} = sub i64 0, {x}"));
        } else {
            self.ins(&format!("{neg} = add i64 0, 0"));
        }
        self.ins(&format!("br label %{ldone}"));
        self.block(&lfast);
        let q = self.val();
        let op = if div { "sdiv" } else { "srem" };
        self.ins(&format!("{q} = {op} i64 {x}, {y}"));
        self.ins(&format!("br label %{ldone}"));
        self.block(&ldone);
        let r = self.val();
        self.ins(&format!(
            "{r} = phi i64 [ {neg}, %{lm1} ], [ {q}, %{lfast} ]"
        ));
        r
    }

    /// Call to a runtime function (`ret` indicates whether it returns a value).
    fn rt(&mut self, name: &str, ret: bool, args: &[String]) -> String {
        let a = args
            .iter()
            .map(|x| format!("i64 {x}"))
            .collect::<Vec<_>>()
            .join(", ");
        if ret {
            let r = self.val();
            self.ins(&format!("{r} = call i64 @{name}({a})"));
            r
        } else {
            self.ins(&format!("call void @{name}({a})"));
            "0".into()
        }
    }
    /// Allocates `nslots` × 8 bytes on the heap; returns the pointer (i64).
    fn alloc(&mut self, nslots: usize) -> String {
        self.rt("axion_alloc", true, &[(nslots as i64 * 8).to_string()])
    }

    /// Writes the constructor tag at offset 0, if its block has a tag slot (a sum type's
    /// constructor, except a mixed type's only field-carrying one).
    fn store_tag(&mut self, con: &str, ptr: &str) {
        if !self.records.has_tag_slot(con) {
            return;
        }
        if let Some(tag) = self.records.tag(con) {
            self.store(ptr, 0, &tag.to_string());
        }
    }

    /// Binds the sub-patterns (variables) of a constructor to its fields.
    fn destructure_con(&mut self, con: &str, subpats: &[CPat], sval: &str) -> Result<(), String> {
        for (j, p) in subpats.iter().enumerate() {
            match p {
                CPat::Wild => {}
                CPat::Var(n) => {
                    let off = self.records.field_offset(con, j);
                    let v = self.load(sval, off);
                    self.scope.insert(n.clone(), v);
                }
                _ => {
                    return Err(
                        "nested pattern in a constructor does not compile under --release".into(),
                    )
                }
            }
        }
        Ok(())
    }

    fn atom(&self, a: &Atom) -> Result<String, String> {
        match a {
            Atom::Int(n) => Ok(n.to_string()),
            // float literal: its f64 bit pattern as an i64 immediate.
            Atom::Float(f) => Ok((f.to_bits() as i64).to_string()),
            Atom::Var(n) => self
                .scope
                .get(n)
                .cloned()
                .ok_or_else(|| format!("variable '{n}' not bound in the LLVM IR")),
            Atom::Str(s) => {
                let i = self.strings.get(s).ok_or("string not interned")?;
                let n = s.len() + 1;
                // constant expression: the string pointer as i64, past the 8-byte
                // size-header (field 1 of `{ i64, [n x i8] }`).
                Ok(format!(
                    "ptrtoint (ptr getelementptr inbounds ({{ i64, [{n} x i8] }}, ptr @.str{i}, i32 0, i32 1) to i64)"
                ))
            }
        }
    }
    fn atoms(&self, xs: &[Atom]) -> Result<Vec<String>, String> {
        xs.iter().map(|a| self.atom(a)).collect()
    }

    /// The stack check, if this path still owes it (`core::op_is_pure`): near a segment's bottom,
    /// return what the function computes when called again on a fresh segment.
    fn stack_check(&mut self) {
        if !std::mem::take(&mut self.pending) {
            return;
        }
        let Some(call) = self.stk.clone() else {
            return;
        };
        use axion_rt::segstack::{RED, SEG};
        let (sp, spi, off, near, low) =
            (self.val(), self.val(), self.val(), self.val(), self.val());
        let (grow, cont) = (self.label("stk.grow"), self.label("stk.body"));
        self.ins(&format!("{sp} = call ptr @llvm.stacksave.p0()"));
        self.ins(&format!("{spi} = ptrtoint ptr {sp} to i64"));
        self.ins(&format!("{off} = and i64 {spi}, {}", SEG - 1));
        self.ins(&format!("{near} = icmp ult i64 {off}, {RED}"));
        self.ins(&format!(
            "{low} = call i1 @llvm.expect.i1(i1 {near}, i1 false)"
        ));
        self.ins(&format!("br i1 {low}, label %{grow}, label %{cont}"));
        self.block(&grow);
        let r = self.val();
        self.ins(&format!("{r} = {call}"));
        self.ins(&format!("ret i64 {r}"));
        self.block(&cont);
    }

    /// The end of a branch: unless only the function's `ret` follows, what follows the join may
    /// not be pure, so a path that has not checked its stack yet does it here.
    fn branch_end(&mut self) {
        if !self.tail {
            self.stack_check();
        }
    }

    fn term(&mut self, t: &Term) -> Result<String, String> {
        match t {
            Term::Let(x, rhs, sp, body) => {
                self.span = *sp;
                let tail = std::mem::replace(&mut self.tail, false);
                let v = self.rhs(rhs);
                self.tail = tail;
                self.scope.insert(x.clone(), v?);
                self.term(body)
            }
            Term::Drop(x, ty, skip, _, body) => {
                self.stack_check();
                let v = self.atom(&Atom::Var(x.clone()))?;
                // a String is reclaimed by the tagged runtime drop (frees a heap
                // string, skips a static literal via its zero size-header) — never
                // the plain `axion_free`, which would free a literal's rodata.
                if ty.as_deref() == Some("String") {
                    self.rt("axion_str_drop", false, &[v]);
                    return self.term(body);
                }
                // an Integer is a boxed BigNum → `axion_bignum_free` (struct + limbs).
                if ty.as_deref() == Some("Integer") {
                    self.rt("axion_bignum_free", false, &[v]);
                    return self.term(body);
                }
                // a Buffer is a libc-malloc'd header pointer → `axion_buf_free` (frees the
                // header directly); never `axion_free` (which assumes an axion_alloc data ptr).
                if ty.as_deref() == Some("Buffer") {
                    self.rt("axion_buf_free", false, &[v]);
                    return self.term(body);
                }
                // a closure cell → `axion_closure_drop`: its own destructor (an escaping closure
                // owning its heap captures) or a flat free (one that only borrows them).
                if ty.as_deref() == Some("Closure") {
                    self.rt("axion_closure_drop", false, &[v]);
                    return self.term(body);
                }
                let key = ty.as_deref().map(|t| {
                    if skip.is_empty() {
                        t.to_string()
                    } else {
                        // (numerically sorted and deduplicated, as `gen_skip_destructors` names them)
                        let mut sorted = skip.clone();
                        sorted.sort_unstable();
                        sorted.dedup();
                        let sn: Vec<String> = sorted.iter().map(|i| i.to_string()).collect();
                        format!("{t}_skip_{}", sn.join("_"))
                    }
                });
                match key.as_deref().filter(|k| self.drop_keys.contains(*k)) {
                    Some(k) => {
                        let r = self.val();
                        self.ins(&format!("{r} = call i64 @\"ax_axion_drop_{k}\"(i64 {v})"));
                    }
                    None => {
                        self.rt("axion_free", false, &[v]);
                    }
                }
                self.term(body)
            }
            Term::Ret(rhs, sp) => {
                self.span = *sp;
                self.rhs(rhs)
            }
        }
    }

    fn rhs(&mut self, rhs: &Rhs) -> Result<String, String> {
        match rhs {
            Rhs::Op(op) => {
                if !core::op_is_pure(op) {
                    self.stack_check();
                }
                self.op(op)
            }
            Rhs::If(cond, then, els) => {
                let c = self.atom(cond)?;
                let c1 = self.val();
                self.ins(&format!("{c1} = icmp ne i64 {c}, 0"));
                let (lt, le, lm) = (self.label("then"), self.label("else"), self.label("merge"));
                self.ins(&format!("br i1 {c1}, label %{lt}, label %{le}"));

                let pending = self.pending;
                self.block(&lt);
                let tv = self.term(then)?;
                self.branch_end();
                let tb = self.cur_block.clone();
                self.ins(&format!("br label %{lm}"));

                self.pending = pending;
                self.block(&le);
                let ev = self.term(els)?;
                self.branch_end();
                let eb = self.cur_block.clone();
                self.ins(&format!("br label %{lm}"));

                self.block(&lm);
                Ok(self.phi(&tv, &tb, &ev, &eb))
            }
            Rhs::Case(scrut, arms) => {
                let s = self.atom(scrut)?;
                self.case(&s, arms, 0)
            }
        }
    }

    /// `case` as an `if` chain (Int/var/`_`/tuple patterns; catch-all at the end).
    /// The effective constructor tag of a scrutinee, by its type's category:
    /// unboxed enum → the value; boxed sum → tag at offset 0; mixed →
    /// `(v & 1) ? (v >> 1) : load[v]` (or the one boxed constructor's index, untagged).
    fn case_eff_tag(&mut self, sval: &str, con: &str) -> String {
        if self.records.is_enum_con(con) {
            return sval.to_string();
        }
        if !self.records.is_mixed_con(con) {
            return self.load(sval, 0);
        }
        let bit = self.val();
        self.ins(&format!("{bit} = and i64 {sval}, 1"));
        let c = self.val();
        self.ins(&format!("{c} = icmp ne i64 {bit}, 0"));
        let (li, lp, lm) = (self.label("imm"), self.label("ptr"), self.label("tmerge"));
        self.ins(&format!("br i1 {c}, label %{li}, label %{lp}"));
        self.block(&li);
        let ei = self.val();
        self.ins(&format!("{ei} = lshr i64 {sval}, 1"));
        let ib = self.cur_block.clone();
        self.ins(&format!("br label %{lm}"));
        self.block(&lp);
        // a mixed type with one field-carrying constructor stores no tag: a pointer IS it
        let ep = match self.records.pointer_tag(con) {
            Some(t) => t.to_string(),
            None => self.load(sval, 0),
        };
        let pb = self.cur_block.clone();
        self.ins(&format!("br label %{lm}"));
        self.block(&lm);
        let r = self.val();
        self.ins(&format!("{r} = phi i64 [ {ei}, %{ib} ], [ {ep}, %{pb} ]"));
        r
    }

    fn case(&mut self, sval: &str, arms: &[(CPat, Term)], i: usize) -> Result<String, String> {
        let (pat, body) = &arms[i];
        match pat {
            CPat::Wild => self.term(body),
            CPat::Var(n) => {
                self.scope.insert(n.clone(), sval.to_string());
                self.term(body)
            }
            CPat::Tuple(ps) => {
                for (j, p) in ps.iter().enumerate() {
                    match p {
                        CPat::Wild => {}
                        CPat::Var(n) => {
                            let v = self.load(sval, j as i32 * 8);
                            self.scope.insert(n.clone(), v);
                        }
                        _ => {
                            return Err(
                                "nested tuple pattern does not compile under --release".into()
                            )
                        }
                    }
                }
                self.term(body)
            }
            CPat::Int(lit) => {
                if i + 1 >= arms.len() {
                    return Err("case without catch-all does not compile under --release".into());
                }
                let c1 = self.val();
                self.ins(&format!("{c1} = icmp eq i64 {sval}, {lit}"));
                let (lt, le, lm) = (self.label("then"), self.label("else"), self.label("merge"));
                self.ins(&format!("br i1 {c1}, label %{lt}, label %{le}"));

                let pending = self.pending;
                self.block(&lt);
                let tv = self.term(body)?;
                self.branch_end();
                let tb = self.cur_block.clone();
                self.ins(&format!("br label %{lm}"));

                self.pending = pending;
                self.block(&le);
                let ev = self.case(sval, arms, i + 1)?;
                self.branch_end();
                let eb = self.cur_block.clone();
                self.ins(&format!("br label %{lm}"));

                self.block(&lm);
                Ok(self.phi(&tv, &tb, &ev, &eb))
            }
            CPat::Con(con, subpats) => {
                // 1-constructor type (no tag) or last arm: destructure without
                // testing the tag; otherwise compare the tag (offset 0) with the constructor's.
                let last = i + 1 >= arms.len();
                match self.records.tag(con) {
                    None => {
                        self.destructure_con(con, subpats, sval)?;
                        self.term(body)
                    }
                    Some(_) if last => {
                        self.destructure_con(con, subpats, sval)?;
                        self.term(body)
                    }
                    Some(tag) => {
                        let ktag = self.case_eff_tag(sval, con);
                        let c1 = self.val();
                        self.ins(&format!("{c1} = icmp eq i64 {ktag}, {tag}"));
                        let (lt, le, lm) =
                            (self.label("then"), self.label("else"), self.label("merge"));
                        self.ins(&format!("br i1 {c1}, label %{lt}, label %{le}"));

                        let pending = self.pending;
                        self.block(&lt);
                        self.destructure_con(con, subpats, sval)?;
                        let tv = self.term(body)?;
                        self.branch_end();
                        let tb = self.cur_block.clone();
                        self.ins(&format!("br label %{lm}"));

                        self.pending = pending;
                        self.block(&le);
                        let ev = self.case(sval, arms, i + 1)?;
                        self.branch_end();
                        let eb = self.cur_block.clone();
                        self.ins(&format!("br label %{lm}"));

                        self.block(&lm);
                        Ok(self.phi(&tv, &tb, &ev, &eb))
                    }
                }
            }
        }
    }

    fn op(&mut self, op: &Op) -> Result<String, String> {
        match op {
            Op::Atom(a) => self.atom(a),
            Op::Prim(o, a, b) => {
                let x = self.atom(a)?;
                let y = self.atom(b)?;
                // `mod` is the remainder of the truncated `div` (the sign of the dividend; `urem` for
                // a positive constant divisor was wrong for a negative dividend). LLVM
                // strength-reduces a constant `srem` itself.
                // proven by `refine`: no overflow (`nsw`), or a dividend >= 0 over a constant
                // divisor > 0, where the truncating and unsigned division agree
                let proven =
                    self.span.1 > self.span.0 && self.nowrap.contains(&(self.span, o.clone()));
                // audit mode (`AXION_CHECK_NOWRAP=1`): each proven fact is checked at run time
                // instead (trap when it does not hold), and the plain operation is emitted
                if proven && nowrap_audit() {
                    self.audit_nowrap(o, &x, &y);
                    if o == "div" || o == "mod" {
                        return Ok(self.int_div(o == "div", &x, &y));
                    }
                }
                let proven = proven && !nowrap_audit();
                if o == "div" || o == "mod" {
                    if proven {
                        let r = self.val();
                        let ins = if o == "div" { "udiv" } else { "urem" };
                        self.ins(&format!("{r} = {ins} i64 {x}, {y}"));
                        return Ok(r);
                    }
                    return Ok(self.int_div(o == "div", &x, &y));
                }
                let nsw = if proven { " nsw" } else { "" };
                let (expr, is_cmp) = match o.as_str() {
                    "+" => (format!("add{nsw} i64 {x}, {y}"), false),
                    "-" => (format!("sub{nsw} i64 {x}, {y}"), false),
                    "*" => (format!("mul{nsw} i64 {x}, {y}"), false),
                    "band" | ".&." => (format!("and i64 {x}, {y}"), false),
                    ".|." => (format!("or i64 {x}, {y}"), false),
                    "xor" => (format!("xor i64 {x}, {y}"), false),
                    // an LLVM shift by >= 64 is poison: the amount is taken mod 64, as the others
                    "shiftL" | "shiftR" => {
                        let m = self.val();
                        self.ins(&format!("{m} = and i64 {y}, 63"));
                        let ins = if o == "shiftL" { "shl" } else { "ashr" };
                        (format!("{ins} i64 {x}, {m}"), false)
                    }
                    "==" => (format!("icmp eq i64 {x}, {y}"), true),
                    "<" => (format!("icmp slt i64 {x}, {y}"), true),
                    ">" => (format!("icmp sgt i64 {x}, {y}"), true),
                    other => {
                        return Err(format!(
                            "operator '{other}' does not compile under --release"
                        ))
                    }
                };
                let r = self.val();
                self.ins(&format!("{r} = {expr}"));
                if is_cmp {
                    let z = self.val();
                    self.ins(&format!("{z} = zext i1 {r} to i64"));
                    Ok(z)
                } else {
                    Ok(r)
                }
            }
            // float op: bitcast i64 bit-patterns to double, compute; arithmetic
            // bitcasts the double result back to i64, a comparison zext's the i1.
            Op::PrimF(o, a, b) => {
                let x = self.atom(a)?;
                let y = self.atom(b)?;
                let (xf, yf) = (self.val(), self.val());
                self.ins(&format!("{xf} = bitcast i64 {x} to double"));
                self.ins(&format!("{yf} = bitcast i64 {y} to double"));
                // ordered comparisons (`o*`): false if either operand is NaN.
                let cmp = match o.as_str() {
                    "==." => Some("oeq"),
                    "<." => Some("olt"),
                    ">." => Some("ogt"),
                    _ => None,
                };
                if let Some(pred) = cmp {
                    let (r, z) = (self.val(), self.val());
                    self.ins(&format!("{r} = fcmp {pred} double {xf}, {yf}"));
                    self.ins(&format!("{z} = zext i1 {r} to i64"));
                    return Ok(z);
                }
                let fop = match o.as_str() {
                    "+." => "fadd",
                    "-." => "fsub",
                    "*." => "fmul",
                    "/." => "fdiv",
                    other => {
                        return Err(format!(
                            "float operator '{other}' does not compile under --release"
                        ))
                    }
                };
                let (rf, z) = (self.val(), self.val());
                self.ins(&format!("{rf} = {fop} double {xf}, {yf}"));
                self.ins(&format!("{z} = bitcast double {rf} to i64"));
                Ok(z)
            }
            // Int → Float (signed) and Float → Int (truncating). The f64 is
            // carried as its i64 bit-pattern, so bitcast at the boundaries.
            Op::IntToFloat(a) => {
                let x = self.atom(a)?;
                let (f, z) = (self.val(), self.val());
                self.ins(&format!("{f} = sitofp i64 {x} to double"));
                self.ins(&format!("{z} = bitcast double {f} to i64"));
                Ok(z)
            }
            Op::FloatToInt(a) => {
                let x = self.atom(a)?;
                let (f, z) = (self.val(), self.val());
                self.ins(&format!("{f} = bitcast i64 {x} to double"));
                // saturating, like the interpreter (Rust `as`): NaN is 0 and a value out of range
                // the nearest `Int` — a plain `fptosi` of those is poison
                self.ins(&format!(
                    "{z} = call i64 @llvm.fptosi.sat.i64.f64(double {f})"
                ));
                Ok(z)
            }
            // unary Float math via LLVM intrinsics (`@llvm.sqrt.f64`, …).
            Op::FloatUnary(o, a) => {
                let intr = match o.as_str() {
                    "sqrt" => "llvm.sqrt.f64",
                    "floor" => "llvm.floor.f64",
                    "abs" => "llvm.fabs.f64",
                    other => {
                        return Err(format!(
                            "float builtin '{other}' does not compile under --release"
                        ))
                    }
                };
                let x = self.atom(a)?;
                let (f, r, z) = (self.val(), self.val(), self.val());
                self.ins(&format!("{f} = bitcast i64 {x} to double"));
                self.ins(&format!("{r} = call double @{intr}(double {f})"));
                self.ins(&format!("{z} = bitcast double {r} to i64"));
                Ok(z)
            }
            Op::CallDirect(name, args, _) => {
                // a direct call must match the callee's arity exactly; a mismatch is a
                // residual over-application (`(f a…) b…`) the lowering split missed —
                // fail loudly rather than emit garbage.
                if let Some(&arity) = self.fn_arity.get(name) {
                    if args.len() != arity {
                        return Err(format!(
                            "'{name}' called with {} argument(s) but takes {arity} \
                             (over-application not fully lowered)",
                            args.len()
                        ));
                    }
                }
                let callee = self.sigs.get(name);
                let a = self
                    .atoms(args)?
                    .iter()
                    .enumerate()
                    .map(
                        |(i, v)| match callee.and_then(|c| c.params.get(i).copied().flatten()) {
                            Some(t) => format!("{} {}", t.llvm(), self.as_vec(v)),
                            None => format!("i64 {v}"),
                        },
                    )
                    .collect::<Vec<_>>()
                    .join(", ");
                let r = self.val();
                match callee.and_then(|c| c.ret) {
                    Some(t) => {
                        self.ins(&format!("{r} = call {} @\"ax_{name}\"({a})", t.llvm()));
                        self.vt.insert(r.clone(), t);
                    }
                    None => self.ins(&format!("{r} = call i64 @\"ax_{name}\"({a})")),
                }
                Ok(r)
            }
            Op::CallClosure(clos, args, _) => {
                let c = self.atom(clos)?;
                let fp = self.load(&c, 0);
                let f = self.val();
                self.ins(&format!("{f} = inttoptr i64 {fp} to ptr"));
                let mut vals = vec![format!("i64 {c}")];
                for a in self.atoms(args)? {
                    vals.push(format!("i64 {a}"));
                }
                let r = self.val();
                self.ins(&format!("{r} = call i64 {f}({})", vals.join(", ")));
                Ok(r)
            }
            Op::MakeClosure { func, captures, .. } => {
                // `{fn_ptr, dtor, copier, captures…}`: `dtor`/`copier` are the closure's generated
                // destructor and copier when it owns its heap captures (`axion_drop_clo$<lambda>`,
                // `axion_copy_clo$<lambda>`), else 0. One with no captures is the function's
                // constant cell (see `collect_static_closures`), past its zero header.
                if captures.is_empty() {
                    return Ok(format!(
                        "ptrtoint (ptr getelementptr inbounds ([4 x i64], ptr @\"axclo${func}\", i32 0, i32 1) to i64)"
                    ));
                }
                let caps = self.atoms(captures)?;
                let env = self.alloc(3 + caps.len());
                self.store(&env, 0, &format!("ptrtoint (ptr @\"ax_{func}\" to i64)"));
                let dtor = if self.drop_keys.contains(&format!("clo${func}")) {
                    format!("ptrtoint (ptr @\"ax_axion_drop_clo${func}\" to i64)")
                } else {
                    "0".to_string()
                };
                self.store(&env, 8, &dtor);
                let copier = if self.drop_keys.contains(&format!("clo${func}")) {
                    format!("ptrtoint (ptr @\"ax_axion_copy_clo${func}\" to i64)")
                } else {
                    "0".to_string()
                };
                self.store(&env, 16, &copier);
                for (i, cv) in caps.iter().enumerate() {
                    self.store(&env, (i as i32 + 3) * 8, cv);
                }
                Ok(env)
            }
            Op::MakeTuple(xs) => {
                let vs = self.atoms(xs)?;
                let ptr = self.alloc(vs.len());
                for (i, v) in vs.iter().enumerate() {
                    self.store(&ptr, i as i32 * 8, v);
                }
                Ok(ptr)
            }
            Op::MakeRecord { con, fields, .. } => {
                let slots = self
                    .records
                    .con_slots(con)
                    .ok_or_else(|| format!("unknown constructor '{con}'"))?;
                let ptr = self.alloc(slots);
                self.store_tag(con, &ptr);
                for (fname, a) in fields {
                    let off = self
                        .records
                        .field(fname)
                        .map(|(o, _)| o)
                        .ok_or_else(|| format!("unknown field '{fname}'"))?;
                    let v = self.atom(a)?;
                    self.store(&ptr, off, &v);
                }
                Ok(ptr)
            }
            Op::MakeCon { con, args, .. } => {
                // unboxed enum constructor (all-nullary type): an immediate tag.
                if self.records.is_enum_con(con) {
                    return Ok(self.records.con_index(con).to_string());
                }
                // nullary constructor of a mixed type: tagged immediate `(idx<<1)|1`.
                if self.records.is_tagged_nullary(con) {
                    return Ok((((self.records.con_index(con) as i64) << 1) | 1).to_string());
                }
                let slots = self
                    .records
                    .con_slots(con)
                    .ok_or_else(|| format!("unknown constructor '{con}'"))?;
                let ptr = self.alloc(slots);
                self.store_tag(con, &ptr);
                for (i, a) in args.iter().enumerate() {
                    let off = self.records.field_offset(con, i);
                    let v = self.atom(a)?;
                    self.store(&ptr, off, &v);
                }
                Ok(ptr)
            }
            Op::UpdateRecord {
                base,
                fields,
                inplace,
                ..
            } => {
                let base_ptr = self.atom(base)?;
                // Linear Elision (§2): in-place mutates the base's block; otherwise allocates
                // um novo e copia.
                let target = if *inplace {
                    base_ptr
                } else {
                    let first = &fields.first().ok_or("empty update")?.0;
                    let nfields = self
                        .records
                        .field(first)
                        .map(|(_, fs)| fs.len())
                        .ok_or_else(|| format!("unknown field '{first}'"))?;
                    let ptr = self.alloc(nfields);
                    for i in 0..nfields {
                        let off = i as i32 * 8;
                        let v = self.load(&base_ptr, off);
                        self.store(&ptr, off, &v);
                    }
                    ptr
                };
                for (fname, a) in fields {
                    let off = self
                        .records
                        .field(fname)
                        .map(|(o, _)| o)
                        .ok_or_else(|| format!("unknown field '{fname}'"))?;
                    let v = self.atom(a)?;
                    self.store(&target, off, &v);
                }
                Ok(target)
            }
            Op::Field { name, rec } => {
                let off = self
                    .records
                    .field(name)
                    .map(|(o, _)| o)
                    .ok_or_else(|| format!("unknown field '{name}'"))?;
                let r = self.atom(rec)?;
                Ok(self.load(&r, off))
            }
            Op::LoadRaw(a, off) => {
                let r = self.atom(a)?;
                Ok(self.load(&r, *off))
            }
            Op::StoreRaw(ptr, off, val) => {
                let p = self.atom(ptr)?;
                let v = self.atom(val)?;
                self.store(&p, *off, &v);
                Ok(v)
            }
            Op::FuncAddr(name) => {
                let r = self.val();
                self.ins(&format!("{r} = ptrtoint ptr @\"ax_{name}\" to i64"));
                Ok(r)
            }
            Op::PutStrLn(a) => {
                let v = self.atom(a)?;
                self.rt("axion_puts", false, &[v]);
                Ok("0".into()) // IO () → token
            }
            Op::PutStr(a) => {
                let v = self.atom(a)?;
                self.rt("axion_put", false, &[v]);
                Ok("0".into()) // IO () → token
            }
            Op::ShowInt(a) => {
                let v = self.atom(a)?;
                Ok(self.rt("axion_show_int", true, &[v]))
            }
            // --- arenas (§3) ---
            Op::WithArena { clos, .. } => {
                let cv = self.atom(clos)?;
                let arena = self.rt("axion_arena_new", true, &[]);
                let fp = self.load(&cv, 0);
                let f = self.val();
                self.ins(&format!("{f} = inttoptr i64 {fp} to ptr"));
                let r = self.val();
                self.ins(&format!("{r} = call i64 {f}(i64 {cv}, i64 {arena})"));
                self.rt("axion_arena_reset", false, &[arena]);
                Ok(r)
            }
            Op::ArenaAlloc(a) => {
                let av = self.atom(a)?;
                Ok(self.arena_alloc_inline(&av))
            }
            Op::Promote(t, c) => {
                let tv = self.atom(t)?;
                let cv = self.atom(c)?;
                Ok(self.rt(
                    "axion_arena_promote",
                    true,
                    &[tv, cv, CELL_SIZE.to_string()],
                ))
            }
            Op::ArenaMark(a) => {
                let av = self.atom(a)?;
                Ok(self.rt("axion_arena_mark", true, &[av]))
            }
            Op::ArenaRelease(m) => {
                let mv = self.atom(m)?;
                self.rt("axion_arena_release", false, &[mv]);
                Ok("0".into())
            }
            // Array element access: inline the bounds-checked load/store instead of an opaque
            // runtime call, so LLVM can optimize the numeric loops (see `array_get_inline`).
            Op::RtCall { func, args, .. } if func == "axion_array_get" => {
                let vs = self.atoms(args)?;
                Ok(self.array_get_inline(&vs[0], &vs[1]))
            }
            Op::RtCall { func, args, .. } if func == "axion_array_set" => {
                let vs = self.atoms(args)?;
                self.array_set_inline(&vs[0], &vs[1], &vs[2]);
                Ok(vs[0].clone()) // setArray returns the (same) array handle
            }
            // the length word at offset 0 (TBAA-tagged like the bounds check's load), inline so LLVM
            // can hoist and combine it (the `bce.rs` entry guard reads it)
            Op::RtCall { func, args, .. } if func == "axion_array_len" => {
                let vs = self.atoms(args)?;
                let ap = self.val();
                self.ins(&format!("{ap} = inttoptr i64 {} to ptr", vs[0]));
                let n = self.val();
                self.ins(&format!("{n} = load i64, ptr {ap}, !tbaa {TBAA_ARRAY_LEN}"));
                Ok(n)
            }
            // a vector load/store's range check (`simd::RANGE`): inline, the runtime call only on
            // the cold failure path (it prints the first bad index and aborts)
            Op::RtCall { func, args, .. }
                if func == crate::simd::RANGE && matches!(args.get(2), Some(Atom::Int(_))) =>
            {
                let vs = self.atoms(args)?;
                let ap = self.val();
                self.ins(&format!("{ap} = inttoptr i64 {} to ptr", vs[0]));
                let n = self.val();
                self.ins(&format!("{n} = load i64, ptr {ap}, !tbaa {TBAA_ARRAY_LEN}"));
                let lim = self.val();
                self.ins(&format!("{lim} = sub i64 {n}, {}", vs[2]));
                let (c1, c2, bad) = (self.val(), self.val(), self.val());
                self.ins(&format!("{c1} = icmp slt i64 {}, 0", vs[1]));
                self.ins(&format!("{c2} = icmp sgt i64 {}, {lim}", vs[1]));
                self.ins(&format!("{bad} = or i1 {c1}, {c2}"));
                let (lf, lo) = (self.label("roob"), self.label("rok"));
                self.ins(&format!("br i1 {bad}, label %{lf}, label %{lo}"));
                self.block(&lf);
                self.rt(func, true, &vs);
                self.ins("unreachable");
                self.block(&lo);
                Ok(vs[1].clone())
            }
            // index proven in bounds for the whole loop by `bce.rs`'s entry guard: no check
            Op::RtCall { func, args, .. } if func == crate::bce::GET_NOBC => {
                let vs = self.atoms(args)?;
                let ep = self.array_elem_ptr(&vs[0], &vs[1]);
                let v = self.val();
                self.ins(&format!(
                    "{v} = load i64, ptr {ep}, !tbaa {TBAA_ARRAY_ELEM}"
                ));
                Ok(v)
            }
            Op::RtCall { func, args, .. } if func == crate::bce::SET_NOBC => {
                let vs = self.atoms(args)?;
                let ep = self.array_elem_ptr(&vs[0], &vs[1]);
                self.ins(&format!(
                    "store i64 {}, ptr {ep}, !tbaa {TBAA_ARRAY_ELEM}",
                    vs[2]
                ));
                Ok(vs[0].clone())
            }
            Op::RtCall {
                func,
                args,
                returns,
            } => {
                let vs = self.atoms(args)?;
                Ok(self.rt(func, *returns, &vs))
            }
            Op::Ffi {
                name,
                args,
                arg_kinds,
                ret,
            } => {
                // Each arg is i64, except a `Float` arg which must go in an FP register: Axión's
                // Float IS the f64 bit-pattern held in an i64, so `bitcast i64 -> double` recovers
                // the double the C ABI wants. A float result is `bitcast double -> i64` back. A
                // narrow C integer (`I32` = int, `U8`, …) is truncated to its width on the way in
                // and sign/zero-extended on the way out (the callee leaves the upper bits of the
                // register undefined); a `void` result reads as 0.
                use crate::ast::CTy;
                let vs = self.atoms(args)?;
                let a = vs
                    .iter()
                    .enumerate()
                    .map(|(i, v)| {
                        let t = arg_kinds.get(i).map_or(CTy::I64, |k| k.ty);
                        if t.is_float() {
                            let d = self.val();
                            self.ins(&format!("{d} = bitcast i64 {v} to double"));
                            format!("double {d}")
                        } else if t.narrow_bits().is_some() {
                            let n = self.val();
                            self.ins(&format!("{n} = trunc i64 {v} to {}", c_ty_ir(t)));
                            format!("{} {n}", c_param(t))
                        } else {
                            format!("i64 {v}")
                        }
                    })
                    .collect::<Vec<_>>()
                    .join(", ");
                let r = self.val();
                if *ret == CTy::Void {
                    self.ins(&format!("call void @{name}({a})"));
                    self.ins(&format!("{r} = add i64 0, 0"));
                    Ok(r)
                } else if ret.is_float() {
                    self.ins(&format!("{r} = call double @{name}({a})"));
                    let ri = self.val();
                    self.ins(&format!("{ri} = bitcast double {r} to i64"));
                    Ok(ri)
                } else if ret.narrow_bits().is_some() {
                    self.ins(&format!("{r} = call {} @{name}({a})", c_ret(*ret)));
                    let ri = self.val();
                    let ext = if ret.is_signed() { "sext" } else { "zext" };
                    self.ins(&format!("{ri} = {ext} {} {r} to i64", c_ty_ir(*ret)));
                    Ok(ri)
                } else if *ret == CTy::CStr {
                    // C keeps its string: the value is a fresh Axión copy
                    self.ins(&format!("{r} = call i64 @{name}({a})"));
                    Ok(self.rt("axion_str_from_cstr", true, &[r]))
                } else {
                    self.ins(&format!("{r} = call i64 @{name}({a})"));
                    Ok(r)
                }
            }
            Op::ArrayNew { len, init, .. } => {
                let l = self.atom(len)?;
                let i = self.atom(init)?;
                let r = self.val();
                self.ins(&format!(
                    "{r} = call i64 @axion_array_new(i64 {l}, i64 {i})"
                ));
                Ok(r)
            }
            Op::Vec(o, t, args) => self.vec_op(*o, *t, args),
            Op::Unsupported(m) => Err(format!("{m} does not compile under --release")),
        }
    }
}
