//! `axionc` — the Axion compiler binary.
//!
//! The whole compiler lives in the `axionc` library crate so that both this CLI
//! and the `axion-lsp` server (`--features lsp`) can share it. This binary is a
//! thin shell over [`axionc::run_cli`].

/// The compiler's own stack. Its passes recurse along the program's Core, where a `do` block is
/// a chain of nested `let`s: a few thousand statements overflowed the 8 MiB main thread (a
/// 2,000-line `do` block in a release build, `examples/axmpv/CoreTest.axi` in a debug one). Only
/// the pages a compilation touches are committed, as for the interpreter's stack.
const COMPILER_STACK_SIZE: usize = 1 << 30; // 1 GiB

/// mimalloc: compiling allocates and frees many small strings and types (see Cargo.toml).
#[global_allocator]
static GLOBAL: mimalloc::MiMalloc = mimalloc::MiMalloc;

fn main() -> std::process::ExitCode {
    std::thread::Builder::new()
        .name("axionc".into())
        .stack_size(COMPILER_STACK_SIZE)
        .spawn(axionc::run_cli)
        .map_or_else(
            // no thread (an address-space limit): compile on the main thread's stack
            |_| axionc::run_cli(),
            |h| {
                h.join()
                    .unwrap_or_else(|panic| std::panic::resume_unwind(panic))
            },
        )
}
