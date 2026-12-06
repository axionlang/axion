//! The compiler's hash maps and sets, with a fast non-cryptographic hasher (the "Fx" hash rustc
//! uses: a multiply and a rotate per word). The standard `RandomState` (SipHash) resists
//! deliberately colliding keys, which a compiler does not need, and hashing was about a fifth of
//! a native build's instructions (callgrind, axfm). Iteration order was random per process before
//! and is fixed now; nothing may depend on it either way.
use std::hash::{BuildHasherDefault, Hasher};

/// `std::collections::HashMap` with the Fx hasher.
pub type HashMap<K, V> = std::collections::HashMap<K, V, FxBuild>;
/// `std::collections::HashSet` with the Fx hasher.
pub type HashSet<T> = std::collections::HashSet<T, FxBuild>;
/// Builds an [`FxHasher`] (a map made with `default()` uses it).
pub type FxBuild = BuildHasherDefault<FxHasher>;

const SEED: u64 = 0x51_7c_c1_b7_27_22_0a_95;

/// The Fx hash: for each word, rotate the state, xor the word in, multiply by a constant.
#[derive(Default, Clone, Copy, Debug)]
pub struct FxHasher {
    hash: u64,
}

impl FxHasher {
    #[inline]
    fn add(&mut self, word: u64) {
        self.hash = (self.hash.rotate_left(5) ^ word).wrapping_mul(SEED);
    }
}

impl Hasher for FxHasher {
    #[inline]
    fn write(&mut self, bytes: &[u8]) {
        let (words, rest) = bytes.as_chunks::<8>();
        for w in words {
            self.add(u64::from_le_bytes(*w));
        }
        if !rest.is_empty() {
            let mut buf = [0u8; 8];
            buf[..rest.len()].copy_from_slice(rest);
            self.add(u64::from_le_bytes(buf));
        }
    }
    #[inline]
    fn write_u8(&mut self, i: u8) {
        self.add(u64::from(i));
    }
    #[inline]
    fn write_u32(&mut self, i: u32) {
        self.add(u64::from(i));
    }
    #[inline]
    fn write_u64(&mut self, i: u64) {
        self.add(i);
    }
    #[inline]
    fn write_usize(&mut self, i: usize) {
        self.add(i as u64);
    }
    #[inline]
    fn finish(&self) -> u64 {
        self.hash
    }
}
