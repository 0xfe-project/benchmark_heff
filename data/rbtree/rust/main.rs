// rbtree: the Perceus paper's rbtree benchmark.  A red-black tree
// (Okasaki's insertion, as Koka's rbtree.kk writes it: ins with
// balance_left and balance_right, the root set black when it was red) from
// i64 keys to bools: the keys N-1, N-2, .., 0 inserted in that order, the
// value of key k being k % 10 == 0; then the nodes holding true counted by
// a fold.  Owned Option<Box<Node>> moved through insert: the tree is
// never shared, so each node taken apart is rebuilt in its own box (as
// Perceus reuses it).

const N: i64 = 4200000;

#[derive(Clone, Copy, PartialEq)]
enum Color {
    Red,
    Black,
}
use Color::*;

struct Node {
    c: Color,
    l: Tree,
    k: i64,
    v: bool,
    r: Tree,
}

type Tree = Option<Box<Node>>;

fn is_red(t: &Tree) -> bool {
    matches!(t, Some(n) if n.c == Red)
}

// (`t` holds k, v and r; `l` is its new left side)
fn balance_left(mut l: Box<Node>, mut t: Box<Node>) -> Box<Node> {
    if is_red(&l.l) {
        // Node(Red, Node(Black, lx, kx, vx, rx), ky, vy, Node(Black, ry, k, v, r))
        let mut ll = l.l.take().unwrap();
        ll.c = Black;
        t.l = l.r.take();
        t.c = Black;
        l.l = Some(ll);
        l.r = Some(t);
        l.c = Red;
        l
    } else if is_red(&l.r) {
        // Node(Red, Node(Black, ly, ky, vy, lx), kx, vx, Node(Black, rx, k, v, r))
        let mut lr = l.r.take().unwrap();
        l.r = lr.l.take();
        l.c = Black;
        t.l = lr.r.take();
        t.c = Black;
        lr.l = Some(l);
        lr.r = Some(t);
        lr.c = Red;
        lr
    } else {
        // Node(Black, Node(Red, lx, kx, vx, rx), k, v, r)
        l.c = Red;
        t.l = Some(l);
        t.c = Black;
        t
    }
}

// (`t` holds l, k and v; `r` is its new right side)
fn balance_right(mut t: Box<Node>, mut r: Box<Node>) -> Box<Node> {
    if is_red(&r.l) {
        // Node(Red, Node(Black, l, k, v, lx), kx, vx, Node(Black, rx, ky, vy, ry))
        let mut rl = r.l.take().unwrap();
        t.r = rl.l.take();
        t.c = Black;
        r.l = rl.r.take();
        r.c = Black;
        rl.l = Some(t);
        rl.r = Some(r);
        rl.c = Red;
        rl
    } else if is_red(&r.r) {
        // Node(Red, Node(Black, l, k, v, lx), kx, vx, Node(Black, ly, ky, vy, ry))
        t.r = r.l.take();
        t.c = Black;
        if let Some(rr) = r.r.as_mut() {
            rr.c = Black;
        }
        r.l = Some(t);
        r.c = Red;
        r
    } else {
        // Node(Black, l, k, v, Node(Red, lx, kx, vx, rx))
        r.c = Red;
        t.r = Some(r);
        t.c = Black;
        t
    }
}

fn ins(t: Tree, k: i64, v: bool) -> Box<Node> {
    let mut t = match t {
        None => return Box::new(Node { c: Red, l: None, k, v, r: None }),
        Some(t) => t,
    };
    if t.c == Red {
        if k < t.k {
            t.l = Some(ins(t.l.take(), k, v));
        } else if k == t.k {
            t.v = v;
        } else {
            t.r = Some(ins(t.r.take(), k, v));
        }
        return t;
    }
    if k < t.k {
        if is_red(&t.l) {
            let l = ins(t.l.take(), k, v);
            return balance_left(l, t);
        }
        t.l = Some(ins(t.l.take(), k, v));
        t
    } else if k == t.k {
        t.v = v;
        t
    } else if is_red(&t.r) {
        let r = ins(t.r.take(), k, v);
        balance_right(t, r)
    } else {
        t.r = Some(ins(t.r.take(), k, v));
        t
    }
}

fn insert(t: Tree, k: i64, v: bool) -> Tree {
    let red = is_red(&t);
    let mut u = ins(t, k, v);
    if red {
        u.c = Black;
    }
    Some(u)
}

fn fold<B>(t: &Tree, acc: B, f: &impl Fn(i64, bool, B) -> B) -> B {
    match t {
        Some(n) => {
            let a = fold(&n.l, acc, f);
            fold(&n.r, f(n.k, n.v, a), f)
        }
        None => acc,
    }
}

fn count(t: &Tree) -> i64 {
    fold(t, 0, &|_, v, r| if v { r + 1 } else { r })
}

fn main() {
    let mut t: Tree = None;
    for k in (0..N).rev() {
        t = insert(t, k, k % 10 == 0);
    }
    println!("{}", count(&t));
}
