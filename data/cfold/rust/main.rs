// cfold: the Perceus paper's cfold benchmark.  An expression tree made by
// mk(D, 1) (mk(0, v) is Var 1 if v == 0 else Val v; else
// Add(mk(n-1, v+1), mk(n-1, max(v-1, 0)))), evaluated (Var as 0); then
// reassociated (the sums and products made right-leaning chains), constant
// folded bottom up, and evaluated again.  Prints both values.  The chains
// are 2^D long and every pass recurses down them, so the work runs in a
// thread with a large stack.  An enum of Box'd children, each pass taking
// its tree by value (the boxes moved, never shared).

use std::thread;

const D: i64 = 21;

#[allow(dead_code)] // (the name of a Var, never read)
enum Expr {
    Var(i64),
    Val(i64),
    Add(Box<Expr>, Box<Expr>),
    Mul(Box<Expr>, Box<Expr>),
}
use Expr::*;

fn mk(n: i64, v: i64) -> Box<Expr> {
    if n == 0 {
        return Box::new(if v == 0 { Var(1) } else { Val(v) });
    }
    let l = mk(n - 1, v + 1);
    Box::new(Add(l, mk(n - 1, (v - 1).max(0))))
}

fn append_add(e0: Box<Expr>, e3: Box<Expr>) -> Box<Expr> {
    match *e0 {
        Add(e1, e2) => Box::new(Add(e1, append_add(e2, e3))),
        e0 => Box::new(Add(Box::new(e0), e3)),
    }
}

fn append_mul(e0: Box<Expr>, e3: Box<Expr>) -> Box<Expr> {
    match *e0 {
        Mul(e1, e2) => Box::new(Mul(e1, append_mul(e2, e3))),
        e0 => Box::new(Mul(Box::new(e0), e3)),
    }
}

fn reassoc(e: Box<Expr>) -> Box<Expr> {
    match *e {
        Add(e1, e2) => {
            let a = reassoc(e1);
            append_add(a, reassoc(e2))
        }
        Mul(e1, e2) => {
            let a = reassoc(e1);
            append_mul(a, reassoc(e2))
        }
        e => Box::new(e),
    }
}

fn cfold(e: Box<Expr>) -> Box<Expr> {
    match *e {
        Add(e1, e2) => {
            let a = cfold(e1);
            let b = cfold(e2);
            match (*a, *b) {
                (Val(a), Val(b)) => Box::new(Val(a + b)),
                (Val(a), Add(e, b)) if matches!(*b, Val(_)) => {
                    let Val(b) = *b else { unreachable!() };
                    Box::new(Add(Box::new(Val(a + b)), e))
                }
                (Val(a), Add(b, e)) if matches!(*b, Val(_)) => {
                    let Val(b) = *b else { unreachable!() };
                    Box::new(Add(Box::new(Val(a + b)), e))
                }
                (a, b) => Box::new(Add(Box::new(a), Box::new(b))),
            }
        }
        Mul(e1, e2) => {
            let a = cfold(e1);
            let b = cfold(e2);
            match (*a, *b) {
                (Val(a), Val(b)) => Box::new(Val(a * b)),
                (Val(a), Mul(e, b)) if matches!(*b, Val(_)) => {
                    let Val(b) = *b else { unreachable!() };
                    Box::new(Mul(Box::new(Val(a * b)), e))
                }
                (Val(a), Mul(b, e)) if matches!(*b, Val(_)) => {
                    let Val(b) = *b else { unreachable!() };
                    Box::new(Mul(Box::new(Val(a * b)), e))
                }
                (a, b) => Box::new(Mul(Box::new(a), Box::new(b))),
            }
        }
        e => Box::new(e),
    }
}

fn eval(e: &Expr) -> i64 {
    match e {
        Var(_) => 0,
        Val(v) => *v,
        Add(a, b) => eval(a) + eval(b),
        Mul(a, b) => eval(a) * eval(b),
    }
}

fn main() {
    let worker = thread::Builder::new()
        .stack_size(4 << 30)
        .spawn(|| {
            let e = mk(D, 1);
            println!("{}", eval(&e));
            println!("{}", eval(&cfold(reassoc(e))));
        })
        .unwrap();
    worker.join().unwrap();
}
