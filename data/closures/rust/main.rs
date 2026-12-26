// closures: R rounds; each makes K fresh closures (Rc<dyn Fn> capturing
// j and r) in a Vec, threads x through them, composes them into one g
// (a Box<dyn Fn> capturing the previous Box and an Rc of f) and adds
// g(r) to the total.
use std::rc::Rc;

const K: i64 = 1000;
const R: i64 = 20000;
const M: i64 = 1000003;

fn main() {
    let mut x: i64 = 1;
    let mut total: i64 = 0;
    for r in 0..R {
        let fs: Vec<Rc<dyn Fn(i64) -> i64>> = (0..K)
            .map(|j| Rc::new(move |v: i64| (v * (j % 7 + 1) + j + r) % M) as Rc<dyn Fn(i64) -> i64>)
            .collect();
        for f in &fs {
            x = f(x);
        }
        let mut g: Box<dyn Fn(i64) -> i64> = Box::new(|v| v);
        for f in &fs {
            let f = Rc::clone(f);
            g = Box::new(move |v| f(g(v)));
        }
        total = (total + g(r)) % M;
    }
    println!("x {}\ntotal {}", x, total);
}
