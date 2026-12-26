// persistent_map: a persistent (immutable, path-copying) AVL map from int
// to int, written here (std has no persistent map): nodes shared through
// Rc.  300k inserts of MINSTD keys x % 1M (x = x * 48271 % 2147483647,
// from 42), the version kept, then 150k deletes; 300k more keys looked up
// in both versions.  Prints both sizes, both hit counts and the sum of the
// last version's values.
use std::rc::Rc;

const N: i64 = 300000;

type Tree = Option<Rc<Node>>;

struct Node { k: i64, v: i64, h: i32, l: Tree, r: Tree }

fn height(t: &Tree) -> i32 { t.as_ref().map_or(0, |n| n.h) }

fn node(l: Tree, k: i64, v: i64, r: Tree) -> Tree {
    let h = height(&l).max(height(&r)) + 1;
    Some(Rc::new(Node { k, v, h, l, r }))
}

fn bal(l: Tree, k: i64, v: i64, r: Tree) -> Tree {
    let (hl, hr) = (height(&l), height(&r));
    if hl > hr + 1 {
        let ln = l.as_ref().unwrap();
        if height(&ln.l) >= height(&ln.r) {
            return node(ln.l.clone(), ln.k, ln.v, node(ln.r.clone(), k, v, r));
        }
        let lr = ln.r.as_ref().unwrap();
        return node(node(ln.l.clone(), ln.k, ln.v, lr.l.clone()), lr.k, lr.v, node(lr.r.clone(), k, v, r));
    }
    if hr > hl + 1 {
        let rn = r.as_ref().unwrap();
        if height(&rn.r) >= height(&rn.l) {
            return node(node(l, k, v, rn.l.clone()), rn.k, rn.v, rn.r.clone());
        }
        let rl = rn.l.as_ref().unwrap();
        return node(node(l, k, v, rl.l.clone()), rl.k, rl.v, node(rl.r.clone(), rn.k, rn.v, rn.r.clone()));
    }
    node(l, k, v, r)
}

fn insert(t: &Tree, k: i64, v: i64) -> Tree {
    match t {
        None => node(None, k, v, None),
        Some(n) if k < n.k => bal(insert(&n.l, k, v), n.k, n.v, n.r.clone()),
        Some(n) if k > n.k => bal(n.l.clone(), n.k, n.v, insert(&n.r, k, v)),
        Some(n) => node(n.l.clone(), k, v, n.r.clone()),
    }
}

fn remove_min(n: &Node) -> Tree {
    match &n.l {
        None => n.r.clone(),
        Some(l) => bal(remove_min(l), n.k, n.v, n.r.clone()),
    }
}

fn delete(t: &Tree, k: i64) -> Tree {
    let n = t.as_ref()?;
    if k < n.k { return bal(delete(&n.l, k), n.k, n.v, n.r.clone()); }
    if k > n.k { return bal(n.l.clone(), n.k, n.v, delete(&n.r, k)); }
    match (&n.l, &n.r) {
        (None, r) => r.clone(),
        (l, None) => l.clone(),
        (l, Some(r)) => {
            let mut m = r;
            while let Some(ml) = &m.l { m = ml; }
            bal(l.clone(), m.k, m.v, remove_min(r))
        }
    }
}

fn member(mut t: &Tree, k: i64) -> bool {
    while let Some(n) = t {
        if k < n.k { t = &n.l; } else if k > n.k { t = &n.r; } else { return true; }
    }
    false
}

fn fold(mut t: &Tree, size: &mut i64, sum: &mut i64) {
    while let Some(n) = t {
        fold(&n.l, size, sum);
        *size += 1;
        *sum += n.v;
        t = &n.r;
    }
}

fn main() {
    let mut x: i64 = 42;
    let mut m: Tree = None;
    for i in 0..N {
        x = x * 48271 % 2147483647;
        m = insert(&m, x % 1000000, i);
    }
    let v1 = m.clone();
    for _ in 0..N / 2 {
        x = x * 48271 % 2147483647;
        m = delete(&m, x % 1000000);
    }
    let (mut h1, mut h2) = (0, 0);
    for _ in 0..N {
        x = x * 48271 % 2147483647;
        h1 += member(&v1, x % 1000000) as i64;
        h2 += member(&m, x % 1000000) as i64;
    }
    let (mut s1, mut t1, mut s2, mut t2) = (0, 0, 0, 0);
    fold(&v1, &mut s1, &mut t1);
    fold(&m, &mut s2, &mut t2);
    println!("size1 {} size2 {} hits1 {} hits2 {} sum {}", s1, s2, h1, h2, t2);
}
