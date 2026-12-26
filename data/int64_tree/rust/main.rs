// int64_tree: an unbalanced binary search tree of i64 keys, Box'd nodes,
// inserted into in place.
const COUNT: usize = 1_000_000;

struct Node { l: Tree, r: Tree, k: i64 }
type Tree = Option<Box<Node>>;

fn next(x: i64) -> i64 { x.wrapping_mul(6364136223846793005).wrapping_add(1442695040888963407) }

fn insert(mut t: &mut Tree, k: i64) {
    while let Some(n) = t {
        if k < n.k { t = &mut n.l; }
        else if n.k < k { t = &mut n.r; }
        else { return; }
    }
    *t = Some(Box::new(Node { l: None, r: None, k }));
}

fn member(mut t: &Tree, k: i64) -> bool {
    while let Some(n) = t {
        if k < n.k { t = &n.l; }
        else if n.k < k { t = &n.r; }
        else { return true; }
    }
    false
}

fn sum(mut acc: i64, mut t: &Tree) -> i64 {
    while let Some(n) = t {
        acc = sum(acc, &n.l).wrapping_add(n.k);
        t = &n.r;
    }
    acc
}

fn found(t: &Tree, mut x: i64) -> usize {
    let mut n = 0;
    for _ in 0..COUNT { x = next(x); if member(t, x) { n += 1; } }
    n
}

fn main() {
    let mut t: Tree = None;
    let mut x = 1i64;
    for _ in 0..COUNT { x = next(x); insert(&mut t, x); }
    let hits = found(&t, 1) + found(&t, 2);
    println!("check {} {}", hits, sum(0, &t));
}
