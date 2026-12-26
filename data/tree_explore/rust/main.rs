// tree_explore: every root-to-leaf path of a tree of depth N (its subtrees
// shared by Rc, make(n) = Node(t, n, t) with t = make(n-1)) walked depth
// first, left (true) first, the direct version of the choose/get/put
// program: at each node the state s becomes operator(s, v), not restored
// when the walk backtracks; a leaf gives the state, and each node maps what
// its subtree gave by operator(v, x).  The results are collected into one
// Vec (each node mapping its subtree's range in place); its maximum is the
// state the next of 10 rounds starts from.
use std::rc::Rc;

const N: i64 = 21;

enum Tree {
    Leaf,
    Node(Rc<Tree>, i64, Rc<Tree>),
}

fn operator(x: i64, y: i64) -> i64 {
    (x - 503 * y + 37).abs() % 1009
}

fn make(k: i64) -> Rc<Tree> {
    if k == 0 {
        return Rc::new(Tree::Leaf);
    }
    let t = make(k - 1);
    Rc::new(Tree::Node(t.clone(), k, t))
}

fn explore(t: &Tree, state: &mut i64, out: &mut Vec<i64>) {
    match t {
        Tree::Leaf => out.push(*state),
        Tree::Node(l, v, r) => {
            for b in [true, false] {
                let start = out.len();
                *state = operator(*state, *v);
                explore(if b { l } else { r }, state, out);
                for x in &mut out[start..] {
                    *x = operator(*v, *x);
                }
            }
        }
    }
}

fn main() {
    let tree = make(N);
    let mut state = 0;
    for _ in 0..10 {
        let mut out = Vec::new();
        explore(&tree, &mut state, &mut out);
        state = *out.iter().max().unwrap();
    }
    println!("{}", state);
}
