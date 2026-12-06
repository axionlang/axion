//! `axion-lsp` — the Language Server binary (§8). A thin async shell over
//! [`axionc::lsp::run`]; built only under `--features lsp`.

/// mimalloc: compiling allocates and frees many small strings and types (see Cargo.toml).
#[global_allocator]
static GLOBAL: mimalloc::MiMalloc = mimalloc::MiMalloc;

#[tokio::main]
async fn main() {
    axionc::lsp::run().await;
}
