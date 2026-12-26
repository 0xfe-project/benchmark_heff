// rbtree_ck: the Perceus paper's rbtree-ck benchmark.  rbtree's red-black
// tree (Okasaki's insertion, as Koka's rbtree.kk writes it) from i64 keys
// to bools, the keys N-1, N-2, .., 0 inserted in that order (the value of
// key k is k % 10 == 0), but every FREQ-th tree made (the 0th, the
// FREQ-th, ..) kept in a list, newest first, so the old versions share
// nodes with the new ones and cannot be updated in place.  Prints the
// list's length, then the count of true values in its head (the newest
// kept) and in its last (the oldest).  Immutable Rc nodes, path copying:
// a new node built wherever the algorithm builds one; the kept versions a
// Vec (pushed, so its last is the newest).

use std::rc::Rc;

const N: i64 = 1000000;
const FREQ: i64 = 10;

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

type Tree = Option<Rc<Node>>;

fn node(c: Color, l: Tree, k: i64, v: bool, r: Tree) -> Tree {
    Some(Rc::new(Node { c, l, k, v, r }))
}

fn is_red(t: &Tree) -> bool {
    matches!(t, Some(n) if n.c == Red)
}

fn balance_left(l: Tree, k: i64, v: bool, r: Tree) -> Tree {
    let Some(l) = l else { return None };
    if let Some(x) = l.l.as_ref().filter(|x| x.c == Red) {
        return node(Red, node(Black, x.l.clone(), x.k, x.v, x.r.clone()), l.k, l.v, node(Black, l.r.clone(), k, v, r));
    }
    if let Some(x) = l.r.as_ref().filter(|x| x.c == Red) {
        return node(Red, node(Black, l.l.clone(), l.k, l.v, x.l.clone()), x.k, x.v, node(Black, x.r.clone(), k, v, r));
    }
    node(Black, node(Red, l.l.clone(), l.k, l.v, l.r.clone()), k, v, r)
}

fn balance_right(l: Tree, k: i64, v: bool, r: Tree) -> Tree {
    let Some(r) = r else { return None };
    if let Some(x) = r.l.as_ref().filter(|x| x.c == Red) {
        return node(Red, node(Black, l, k, v, x.l.clone()), x.k, x.v, node(Black, x.r.clone(), r.k, r.v, r.r.clone()));
    }
    if let Some(y) = r.r.as_ref().filter(|y| y.c == Red) {
        return node(Red, node(Black, l, k, v, r.l.clone()), r.k, r.v, node(Black, y.l.clone(), y.k, y.v, y.r.clone()));
    }
    node(Black, l, k, v, node(Red, r.l.clone(), r.k, r.v, r.r.clone()))
}

fn ins(t: &Tree, k: i64, v: bool) -> Tree {
    let Some(t) = t else { return node(Red, None, k, v, None) };
    if t.c == Red {
        if k < t.k {
            return node(Red, ins(&t.l, k, v), t.k, t.v, t.r.clone());
        }
        if k == t.k {
            return node(Red, t.l.clone(), k, v, t.r.clone());
        }
        return node(Red, t.l.clone(), t.k, t.v, ins(&t.r, k, v));
    }
    if k < t.k {
        if is_red(&t.l) {
            return balance_left(ins(&t.l, k, v), t.k, t.v, t.r.clone());
        }
        node(Black, ins(&t.l, k, v), t.k, t.v, t.r.clone())
    } else if k == t.k {
        node(Black, t.l.clone(), k, v, t.r.clone())
    } else if is_red(&t.r) {
        balance_right(t.l.clone(), t.k, t.v, ins(&t.r, k, v))
    } else {
        node(Black, t.l.clone(), t.k, t.v, ins(&t.r, k, v))
    }
}

fn set_black(t: Tree) -> Tree {
    match t {
        Some(n) => node(Black, n.l.clone(), n.k, n.v, n.r.clone()),
        None => None,
    }
}

fn insert(t: &Tree, k: i64, v: bool) -> Tree {
    if is_red(t) { set_black(ins(t, k, v)) } else { ins(t, k, v) }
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
    let mut kept: Vec<Tree> = Vec::new();
    for i in 0..N {
        let k = N - 1 - i;
        t = insert(&t, k, k % 10 == 0);
        if i % FREQ == 0 {
            kept.push(t.clone());
        }
    }
    println!("{}", kept.len());
    println!("{}", count(kept.last().unwrap()));
    println!("{}", count(&kept[0]));
}
