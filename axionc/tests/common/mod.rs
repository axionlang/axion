//! Shared by the integration tests that sweep the whole corpus (every fixture, or a generated
//! family). Each item is checked by its own `axionc` process (or its own in-process engine), so the
//! items are independent: `par_map` runs them on one worker thread per core instead of one after
//! another, which is where most of the test suite's time went.
// a test helper module, included by each sweeping test crate with `mod common;`
#![allow(unreachable_pub)]

use std::sync::atomic::{AtomicUsize, Ordering};

/// `f` applied to every item, on a pool of worker threads, with the results in the items' order
/// (so a sweep's report reads exactly as a serial loop's would). A panic in `f` fails the test, as
/// in a serial loop; the worker's panic message is printed first. `AXION_TEST_JOBS` caps the
/// number of workers (default: one per core).
pub fn par_map<T: Sync, R: Send>(items: &[T], f: impl Fn(&T) -> R + Sync) -> Vec<R> {
    let jobs = std::env::var("AXION_TEST_JOBS")
        .ok()
        .and_then(|j| j.parse::<usize>().ok())
        .filter(|j| *j > 0)
        .unwrap_or_else(|| std::thread::available_parallelism().map_or(4, |n| n.get()))
        .min(items.len())
        .max(1);
    let next = AtomicUsize::new(0);
    let mut out: Vec<(usize, R)> = std::thread::scope(|s| {
        let workers: Vec<_> = (0..jobs)
            .map(|_| {
                s.spawn(|| {
                    let mut done = Vec::new();
                    loop {
                        let i = next.fetch_add(1, Ordering::Relaxed);
                        let Some(item) = items.get(i) else { break };
                        done.push((i, f(item)));
                    }
                    done
                })
            })
            .collect();
        workers
            .into_iter()
            .flat_map(|w| {
                w.join()
                    .expect("a corpus worker panicked (see its message above)")
            })
            .collect()
    });
    out.sort_by_key(|(i, _)| *i);
    out.into_iter().map(|(_, r)| r).collect()
}

/// The `.axi` files directly in each of `dirs` (paths relative to the crate root; a missing
/// directory is skipped), sorted, minus the file names in `skip`.
#[allow(dead_code)] // props_mem sweeps generated programs, not files
pub fn axi_files(dirs: &[&str], skip: &[&str]) -> Vec<std::path::PathBuf> {
    let mut files = Vec::new();
    for base in dirs {
        let dir = format!("{}/{base}", env!("CARGO_MANIFEST_DIR"));
        let Ok(entries) = std::fs::read_dir(&dir) else {
            continue;
        };
        for entry in entries.flatten() {
            let path = entry.path();
            if path.extension().and_then(|e| e.to_str()) != Some("axi") {
                continue;
            }
            if path
                .file_name()
                .and_then(|n| n.to_str())
                .is_some_and(|n| skip.contains(&n))
            {
                continue;
            }
            files.push(path);
        }
    }
    files.sort();
    files
}
