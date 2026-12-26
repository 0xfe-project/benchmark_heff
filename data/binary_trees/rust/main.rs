// binary_trees: Box per node (the global allocator), one thread.
const MAX_DEPTH: u32 = 18;

struct Tree { kids: Option<(Box<Tree>, Box<Tree>)> }

fn make(d: u32) -> Box<Tree> {
    Box::new(Tree { kids: if d == 0 { None } else { Some((make(d - 1), make(d - 1))) } })
}

fn check(t: &Tree) -> u64 {
    match &t.kids { None => 1, Some((l, r)) => 1 + check(l) + check(r) }
}

fn main() {
    println!("stretch tree of depth {}\t check: {}", MAX_DEPTH + 1, check(&make(MAX_DEPTH + 1)));
    let long = make(MAX_DEPTH);
    let mut d = 4;
    while d <= MAX_DEPTH {
        let iters = 1u64 << (MAX_DEPTH - d + 4);
        let mut c = 0;
        for _ in 0..iters { c += check(&make(d)); }
        println!("{}\t trees of depth {}\t check: {}", iters, d, c);
        d += 2;
    }
    println!("long lived tree of depth {}\t check: {}", MAX_DEPTH, check(&long));
}
