//! Stage 3 of the async-sockets arc (docs/async-sockets.md): a native async socket server. An
//! Axión server built from a `bound $ do` session — `netListen`/`netAccept`/`netRecv`/`netSend`
//! compiled by `SessGen` into suspension points that park the fd — handles a real TCP client. We
//! spawn the compiled server as a subprocess, connect a std client, and assert the echo.
#![cfg(feature = "native")]
#![allow(clippy::unwrap_used, clippy::expect_used, let_underscore_drop)]

use std::io::{Read, Write};
use std::net::{TcpListener, TcpStream};
use std::process::{Child, Command};
use std::time::{Duration, Instant};

fn axionc() -> Command {
    Command::new(env!("CARGO_BIN_EXE_axionc"))
}

/// A free localhost port (bind :0, read it, drop the listener).
fn free_port() -> u16 {
    TcpListener::bind("127.0.0.1:0")
        .unwrap()
        .local_addr()
        .unwrap()
        .port()
}

/// Connect with retry until the server is up (or 120 s elapse). The time includes compiling the
/// server, which takes much longer than usual while the rest of the suite loads every core; the
/// deadline only matters when the server never comes up.
fn connect_retry(port: u16) -> TcpStream {
    let deadline = Instant::now() + Duration::from_secs(120);
    loop {
        if let Ok(s) = TcpStream::connect(("127.0.0.1", port)) {
            return s;
        }
        assert!(Instant::now() < deadline, "server never came up on {port}");
        std::thread::sleep(Duration::from_millis(50));
    }
}

/// Kill + reap the server child on drop.
struct Kill(Child);
impl Drop for Kill {
    fn drop(&mut self) {
        let _ = self.0.kill();
        let _ = self.0.wait();
    }
}

fn run_echo_server(backend: &[&str]) {
    let port = free_port();
    let src = format!(
        "main :: Int\n\
         main = bound $ do\n\
        \x20 l <- netListen {port}\n\
        \x20 s <- netAccept l\n\
        \x20 msg <- netRecv s\n\
        \x20 _ <- netSend s msg\n\
        \x20 _ <- netClose s\n\
        \x20 _ <- netCloseL l\n\
        \x20 0\n"
    );
    let path = std::env::temp_dir().join(format!("axion_echo_{}_{port}.axi", std::process::id()));
    std::fs::write(&path, src).unwrap();

    let child = axionc().args(backend).arg(&path).spawn().unwrap();
    let _guard = Kill(child);

    let mut s = connect_retry(port);
    s.set_read_timeout(Some(Duration::from_secs(30))).unwrap();
    s.write_all(b"hello-axion").unwrap();
    let mut buf = [0u8; 64];
    let n = s.read(&mut buf).unwrap();
    let _ = std::fs::remove_file(&path);
    assert_eq!(&buf[..n], b"hello-axion", "server should echo the payload");
}

#[test]
fn native_cranelift_echo_server_handles_a_client() {
    run_echo_server(&["--backend", "cranelift"]);
}

#[test]
fn native_release_echo_server_handles_a_client() {
    // `--release` compiles a standalone binary via clang + the axion-rt staticlib (LTO); the same
    // net-op suspension state machine, on the LLVM backend.
    run_echo_server(&["--release"]);
}

/// Stage 4: a CONCURRENT server — `serve` forks one `handler` per connection (socket-spawn, no
/// channel), the nursery runs in PAR mode. Connect N clients concurrently and assert each gets its
/// own echo back — proving many handlers run at once, each parked on its own socket fd.
#[test]
fn native_cranelift_concurrent_echo_server_handles_many_clients() {
    let port = free_port();
    let src = format!(
        "handler :: Sock %1 -> IO ()\n\
         handler s = do\n\
        \x20 msg <- netRecv s\n\
        \x20 _ <- netSend s msg\n\
        \x20 netClose s\n\
         serve :: Listener %1 -> IO ()\n\
         serve l = do\n\
        \x20 s <- netAccept l\n\
        \x20 _ <- spawn (handler s)\n\
        \x20 serve l\n\
         main :: Int\n\
         main = bound $ do\n\
        \x20 l <- netListen {port}\n\
        \x20 _ <- spawn (serve l)\n\
        \x20 0\n"
    );
    let path = std::env::temp_dir().join(format!("axion_conc_{}_{port}.axi", std::process::id()));
    std::fs::write(&path, src).unwrap();
    let child = axionc()
        .args(["--backend", "cranelift"])
        .arg(&path)
        .spawn()
        .unwrap();
    let _guard = Kill(child);

    // ensure the listener is up, then fire N clients concurrently.
    drop(connect_retry(port));
    let n = 6;
    let mut handles = Vec::new();
    for i in 0..n {
        handles.push(std::thread::spawn(move || {
            let mut s = TcpStream::connect(("127.0.0.1", port)).unwrap();
            s.set_read_timeout(Some(Duration::from_secs(30))).unwrap();
            let msg = format!("client-{i}");
            s.write_all(msg.as_bytes()).unwrap();
            let mut buf = [0u8; 64];
            let r = s.read(&mut buf).unwrap();
            (msg, String::from_utf8_lossy(&buf[..r]).into_owned())
        }));
    }
    let _ = std::fs::remove_file(&path);
    for h in handles {
        let (sent, got) = h.join().unwrap();
        assert_eq!(got, sent, "each concurrent client should get its own echo");
    }
}

/// A KEEP-ALIVE handler loops (recv/echo) until the peer closes — needs `SessGen` branch support
/// (`if` in the session spine, with a suspension + self-recursion in one arm). Assert one connection
/// gets MULTIPLE messages echoed on the SAME socket. Concurrent clients exercise the fd-poll set.
#[test]
fn native_cranelift_keepalive_echo_server() {
    let port = free_port();
    let src = format!(
        "handler :: Sock %1 -> IO ()\n\
         handler s = do\n\
        \x20 msg <- netRecv s\n\
        \x20 if strLen msg == 0\n\
        \x20   then netClose s\n\
        \x20   else do\n\
        \x20     _ <- netSend s msg\n\
        \x20     handler s\n\
         serve :: Listener %1 -> IO ()\n\
         serve l = do\n\
        \x20 s <- netAccept l\n\
        \x20 _ <- spawn (handler s)\n\
        \x20 serve l\n\
         main :: Int\n\
         main = bound $ do\n\
        \x20 l <- netListen {port}\n\
        \x20 _ <- spawn (serve l)\n\
        \x20 0\n"
    );
    let path = std::env::temp_dir().join(format!("axion_ka_{}_{port}.axi", std::process::id()));
    std::fs::write(&path, src).unwrap();
    let child = axionc()
        .args(["--backend", "cranelift"])
        .arg(&path)
        .spawn()
        .unwrap();
    let _guard = Kill(child);
    drop(connect_retry(port));

    let mut handles = Vec::new();
    for c in 0..3 {
        handles.push(std::thread::spawn(move || {
            let mut s = TcpStream::connect(("127.0.0.1", port)).unwrap();
            s.set_read_timeout(Some(Duration::from_secs(30))).unwrap();
            // several round-trips on ONE persistent connection (keep-alive).
            for i in 0..5 {
                let m = format!("c{c}-{i}");
                s.write_all(m.as_bytes()).unwrap();
                let mut buf = [0u8; 64];
                let r = s.read(&mut buf).unwrap();
                assert_eq!(
                    &buf[..r],
                    m.as_bytes(),
                    "keep-alive round-trip {i} for client {c}"
                );
            }
        }));
    }
    let _ = std::fs::remove_file(&path);
    for h in handles {
        h.join().unwrap();
    }
}

/// Sockets are served while every worker computes: tasks that loop on a computation keep each
/// worker's own queue busy, and the server must still answer. Socket readiness used to reach the
/// workers through the shared queue, which a worker with a non-empty queue never looked at, so
/// this server answered nothing; now a busy worker looks for ready sockets itself, by time, and
/// checks the shared queue every few tasks.
#[test]
fn echo_server_answers_while_tasks_compute() {
    let port = free_port();
    let src = format!(
        "fib :: Int -> Int\n\
         fib n = if n < 2 then n else fib (n - 1) + fib (n - 2)\n\
         burn :: Int -> IO ()\n\
         burn n = do\n\
        \x20 let x = fib 22\n\
        \x20 burn (n + x - x)\n\
         handler :: Sock %1 -> IO ()\n\
         handler s = do\n\
        \x20 msg <- netRecv s\n\
        \x20 if strLen msg == 0\n\
        \x20   then netClose s\n\
        \x20   else do\n\
        \x20     _ <- netSend s msg\n\
        \x20     handler s\n\
         serve :: Listener %1 -> IO ()\n\
         serve l = do\n\
        \x20 s <- netAccept l\n\
        \x20 _ <- spawn (handler s)\n\
        \x20 serve l\n\
         main :: Int\n\
         main = bound $ do\n\
        \x20 l <- netListen {port}\n\
        \x20 _ <- spawn (serve l)\n\
        \x20 _ <- spawn (burn 1)\n\
        \x20 _ <- spawn (burn 2)\n\
        \x20 _ <- spawn (burn 3)\n\
        \x20 _ <- spawn (burn 4)\n\
        \x20 0\n"
    );
    let path = std::env::temp_dir().join(format!("axion_busy_{}_{port}.axi", std::process::id()));
    std::fs::write(&path, src).unwrap();
    for threads in ["1", "2"] {
        let child = axionc()
            .args(["--backend", "cranelift"])
            .arg(&path)
            .env("AXION_SESS_THREADS", threads)
            .spawn()
            .unwrap();
        let _guard = Kill(child);
        let mut s = connect_retry(port);
        s.set_read_timeout(Some(Duration::from_secs(20))).unwrap();
        for i in 0..20 {
            let m = format!("busy-{threads}-{i}");
            s.write_all(m.as_bytes()).unwrap();
            let mut buf = [0u8; 64];
            let r = s
                .read(&mut buf)
                .unwrap_or_else(|e| panic!("{threads} worker(s): no echo {i} ({e})"));
            assert_eq!(&buf[..r], m.as_bytes(), "{threads} worker(s): echo {i}");
        }
        drop(s);
        drop(_guard);
        // the next run binds the same port
        std::thread::sleep(Duration::from_millis(200));
    }
    let _ = std::fs::remove_file(&path);
}
