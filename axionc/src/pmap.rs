//! A persistent map from names: a balanced (AVL) tree whose nodes are shared between copies, so
//! cloning a map is O(1) and inserting into a copy rebuilds only the O(log n) nodes on one path.
//!
//! For scopes that a pass copies at every binding it enters (the refinement checker's context):
//! with a `HashMap` each copy cost the whole scope, and every level of a deep recursion kept its
//! own copy alive, so a long `do` block took quadratic time and memory.
use std::rc::Rc;

pub struct PMap<V> {
    root: Option<Rc<Node<V>>>,
}

struct Node<V> {
    key: String,
    val: V,
    left: Option<Rc<Node<V>>>,
    right: Option<Rc<Node<V>>>,
    height: u8,
}

impl<V> Clone for PMap<V> {
    fn clone(&self) -> Self {
        Self {
            root: self.root.clone(),
        }
    }
}

impl<V> Default for PMap<V> {
    fn default() -> Self {
        Self { root: None }
    }
}

fn height<V>(n: Option<&Rc<Node<V>>>) -> u8 {
    n.map_or(0, |n| n.height)
}

fn node<V>(
    key: String,
    val: V,
    left: Option<Rc<Node<V>>>,
    right: Option<Rc<Node<V>>>,
) -> Rc<Node<V>> {
    let height = 1 + height(left.as_ref()).max(height(right.as_ref()));
    Rc::new(Node {
        key,
        val,
        left,
        right,
        height,
    })
}

/// A node over `left` and `right` (each a valid AVL tree, heights differing by at most two),
/// rotated back into balance.
fn balance<V: Clone>(
    key: String,
    val: V,
    left: Option<Rc<Node<V>>>,
    right: Option<Rc<Node<V>>>,
) -> Rc<Node<V>> {
    let (hl, hr) = (height(left.as_ref()), height(right.as_ref()));
    if hl > hr + 1 {
        let Some(l) = left else {
            return node(key, val, None, right);
        };
        if height(l.left.as_ref()) >= height(l.right.as_ref()) {
            // single right rotation
            let r = node(key, val, l.right.clone(), right);
            node(l.key.clone(), l.val.clone(), l.left.clone(), Some(r))
        } else {
            // left-right double rotation
            let Some(lr) = l.right.clone() else {
                return node(key, val, Some(l), right);
            };
            let nl = node(
                l.key.clone(),
                l.val.clone(),
                l.left.clone(),
                lr.left.clone(),
            );
            let nr = node(key, val, lr.right.clone(), right);
            node(lr.key.clone(), lr.val.clone(), Some(nl), Some(nr))
        }
    } else if hr > hl + 1 {
        let Some(r) = right else {
            return node(key, val, left, None);
        };
        if height(r.right.as_ref()) >= height(r.left.as_ref()) {
            // single left rotation
            let l = node(key, val, left, r.left.clone());
            node(r.key.clone(), r.val.clone(), Some(l), r.right.clone())
        } else {
            // right-left double rotation
            let Some(rl) = r.left.clone() else {
                return node(key, val, left, Some(r));
            };
            let nl = node(key, val, left, rl.left.clone());
            let nr = node(
                r.key.clone(),
                r.val.clone(),
                rl.right.clone(),
                r.right.clone(),
            );
            node(rl.key.clone(), rl.val.clone(), Some(nl), Some(nr))
        }
    } else {
        node(key, val, left, right)
    }
}

fn insert<V: Clone>(t: Option<&Rc<Node<V>>>, key: String, val: V) -> Rc<Node<V>> {
    let Some(n) = t else {
        return node(key, val, None, None);
    };
    match key.as_str().cmp(n.key.as_str()) {
        std::cmp::Ordering::Less => {
            let l = insert(n.left.as_ref(), key, val);
            balance(n.key.clone(), n.val.clone(), Some(l), n.right.clone())
        }
        std::cmp::Ordering::Greater => {
            let r = insert(n.right.as_ref(), key, val);
            balance(n.key.clone(), n.val.clone(), n.left.clone(), Some(r))
        }
        std::cmp::Ordering::Equal => node(key, val, n.left.clone(), n.right.clone()),
    }
}

/// `t` without `key`; `found` says whether it was there (when not, `t` is returned unchanged).
fn remove<V: Clone>(t: Option<&Rc<Node<V>>>, key: &str, found: &mut bool) -> Option<Rc<Node<V>>> {
    let n = t?;
    match key.cmp(n.key.as_str()) {
        std::cmp::Ordering::Less => {
            let l = remove(n.left.as_ref(), key, found);
            if !*found {
                return Some(n.clone());
            }
            Some(balance(n.key.clone(), n.val.clone(), l, n.right.clone()))
        }
        std::cmp::Ordering::Greater => {
            let r = remove(n.right.as_ref(), key, found);
            if !*found {
                return Some(n.clone());
            }
            Some(balance(n.key.clone(), n.val.clone(), n.left.clone(), r))
        }
        std::cmp::Ordering::Equal => {
            *found = true;
            match (&n.left, &n.right) {
                (None, r) => r.clone(),
                (l, None) => l.clone(),
                (Some(_), Some(r)) => {
                    let (k, v, r) = remove_min(r);
                    Some(balance(k, v, n.left.clone(), r))
                }
            }
        }
    }
}

/// The least binding of `n`, and `n` without it.
fn remove_min<V: Clone>(n: &Rc<Node<V>>) -> (String, V, Option<Rc<Node<V>>>) {
    match &n.left {
        None => (n.key.clone(), n.val.clone(), n.right.clone()),
        Some(l) => {
            let (k, v, l) = remove_min(l);
            let t = balance(n.key.clone(), n.val.clone(), l, n.right.clone());
            (k, v, Some(t))
        }
    }
}

/// The bindings of a map in key order.
pub struct Iter<'a, V> {
    stack: Vec<&'a Node<V>>,
}

impl<'a, V> Iter<'a, V> {
    fn descend(&mut self, mut t: Option<&'a Rc<Node<V>>>) {
        while let Some(n) = t {
            self.stack.push(n);
            t = n.left.as_ref();
        }
    }
}

impl<'a, V> Iterator for Iter<'a, V> {
    type Item = (&'a str, &'a V);
    fn next(&mut self) -> Option<Self::Item> {
        let n = self.stack.pop()?;
        self.descend(n.right.as_ref());
        Some((n.key.as_str(), &n.val))
    }
}

impl<V> PMap<V> {
    /// The bindings in key order.
    pub fn iter(&self) -> Iter<'_, V> {
        let mut it = Iter { stack: Vec::new() };
        it.descend(self.root.as_ref());
        it
    }
}

impl<V: Clone> PMap<V> {
    pub fn get(&self, key: &str) -> Option<&V> {
        let mut cur = self.root.as_ref();
        while let Some(n) = cur {
            match key.cmp(n.key.as_str()) {
                std::cmp::Ordering::Less => cur = n.left.as_ref(),
                std::cmp::Ordering::Greater => cur = n.right.as_ref(),
                std::cmp::Ordering::Equal => return Some(&n.val),
            }
        }
        None
    }

    pub fn contains_key(&self, key: &str) -> bool {
        self.get(key).is_some()
    }

    /// Binds `key` to `val`, replacing any binding it had.
    pub fn insert(&mut self, key: String, val: V) {
        self.root = Some(insert(self.root.as_ref(), key, val));
    }

    /// Unbinds `key` (nothing when it is not bound).
    pub fn remove(&mut self, key: &str) {
        let mut found = false;
        let t = remove(self.root.as_ref(), key, &mut found);
        if found {
            self.root = t;
        }
    }

    /// Binds `key` to `val` unless it is bound already.
    pub fn insert_if_absent(&mut self, key: String, val: V) {
        if !self.contains_key(&key) {
            self.insert(key, val);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::PMap;

    fn check<V>(t: Option<&std::rc::Rc<super::Node<V>>>) -> u8 {
        let Some(n) = t else { return 0 };
        let (l, r) = (check(n.left.as_ref()), check(n.right.as_ref()));
        assert!(l.abs_diff(r) <= 1, "unbalanced");
        if let Some(x) = &n.left {
            assert!(x.key < n.key);
        }
        if let Some(x) = &n.right {
            assert!(x.key > n.key);
        }
        assert_eq!(n.height, 1 + l.max(r));
        n.height
    }

    #[test]
    fn behaves_like_a_map_and_copies_are_independent() {
        let mut m: PMap<usize> = PMap::default();
        let mut reference = crate::fxhash::HashMap::default();
        // a deterministic shuffle of keys, with overwrites
        for i in 0..2000usize {
            let k = format!("k{}", (i * 7919) % 1500);
            m.insert(k.clone(), i);
            reference.insert(k, i);
        }
        check(m.root.as_ref());
        for (k, v) in &reference {
            assert_eq!(m.get(k), Some(v));
        }
        assert_eq!(m.get("absent"), None);
        let before = m.clone();
        m.insert("k1".into(), 99_999);
        m.insert_if_absent("k2".into(), 1);
        m.insert_if_absent("new".into(), 7);
        assert_eq!(m.get("k1"), Some(&99_999));
        assert_eq!(before.get("k1"), reference.get("k1"));
        assert_eq!(m.get("k2"), reference.get("k2"));
        assert_eq!(m.get("new"), Some(&7));
        assert!(!before.contains_key("new"));
        check(m.root.as_ref());
    }

    #[test]
    fn removes_and_iterates_in_order() {
        let mut m: PMap<usize> = PMap::default();
        let mut reference = std::collections::BTreeMap::new();
        for i in 0..3000usize {
            let k = format!("k{}", (i * 7919) % 1000);
            if i % 3 == 0 {
                m.remove(&k);
                reference.remove(&k);
            } else {
                m.insert(k.clone(), i);
                reference.insert(k, i);
            }
            if i % 97 == 0 {
                check(m.root.as_ref());
            }
        }
        check(m.root.as_ref());
        let before = m.clone();
        let got: Vec<(String, usize)> = m.iter().map(|(k, v)| (k.to_string(), *v)).collect();
        let want: Vec<(String, usize)> = reference.iter().map(|(k, v)| (k.clone(), *v)).collect();
        assert_eq!(got, want);
        for k in reference.keys() {
            m.remove(k);
            check(m.root.as_ref());
        }
        assert!(m.iter().next().is_none());
        m.remove("absent");
        assert_eq!(before.iter().count(), reference.len());
    }
}
