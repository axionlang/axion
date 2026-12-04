// Binary-trees allocation kernel: the Rust tier for bench/trees.axi (one Box per node; an empty
// child is None, as Axion's Leaf is an unallocated immediate and C's is NULL).
struct Node { l: Option<Box<Node>>, r: Option<Box<Node>> }
fn make(d: i64) -> Box<Node> {
    if d == 0 { Box::new(Node { l: None, r: None }) }
    else { Box::new(Node { l: Some(make(d - 1)), r: Some(make(d - 1)) }) }
}
fn check(t: Option<Box<Node>>) -> i64 {
    match t { None => 0, Some(n) => { let Node { l, r } = *n; 1 + check(l) + check(r) } }
}
fn main() {
    let long = make(18);
    let mut s = 0i64;
    let mut d = 4;
    while d <= 18 {
        for _ in 0..(1i64 << (18 - d + 4)) { s += check(Some(make(d))); }
        d += 2;
    }
    println!("{}", s + check(Some(long)));
}
