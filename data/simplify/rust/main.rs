// simplify: random expression trees (constants, x, +, -, *, negation;
// drawn from MINSTD, x = x * 48271 % 2147483647 from 42), each one's
// derivative by x (raw, sharing its subtrees), then that simplified bottom
// up by rewriting (constant folding mod 1000003, x+0, x*1, x*0, --x); the
// sizes of the three and the simplified one's value at x = 3 summed over
// the trees.  Nodes an enum behind Rc, matched.
use std::rc::Rc;

const M: i64 = 1000003;
const TREES: usize = 3000;
const DEPTH: u32 = 14;

enum E { Const(i64), Var, Add(Rc<E>, Rc<E>), Sub(Rc<E>, Rc<E>), Mul(Rc<E>, Rc<E>), Neg(Rc<E>) }

struct Rng(i64);

impl Rng {
    fn next(&mut self) -> i64 { self.0 = self.0 * 48271 % 2147483647; self.0 }

    fn tree(&mut self, d: u32) -> Rc<E> {
        let x = self.next();
        if d == 0 || x % 6 == 0 {
            let y = self.next();
            return Rc::new(if y % 3 == 0 { E::Var } else { E::Const(y % 10) });
        }
        let op = x % 4;
        if op == 0 { return Rc::new(E::Neg(self.tree(d - 1))); }
        let a = self.tree(d - 1);
        let b = self.tree(d - 1);
        Rc::new(match op { 1 => E::Add(a, b), 2 => E::Sub(a, b), _ => E::Mul(a, b) })
    }
}

fn deriv(e: &Rc<E>) -> Rc<E> {
    Rc::new(match &**e {
        E::Const(_) => E::Const(0),
        E::Var => E::Const(1),
        E::Add(a, b) => E::Add(deriv(a), deriv(b)),
        E::Sub(a, b) => E::Sub(deriv(a), deriv(b)),
        E::Mul(a, b) => E::Add(Rc::new(E::Mul(deriv(a), b.clone())), Rc::new(E::Mul(a.clone(), deriv(b)))),
        E::Neg(a) => E::Neg(deriv(a)),
    })
}

fn add(a: Rc<E>, b: Rc<E>) -> Rc<E> {
    match (&*a, &*b) {
        (E::Const(x), E::Const(y)) => Rc::new(E::Const((x + y) % M)),
        (E::Const(0), _) => b,
        (_, E::Const(0)) => a,
        _ => Rc::new(E::Add(a, b)),
    }
}

fn sub(a: Rc<E>, b: Rc<E>) -> Rc<E> {
    match (&*a, &*b) {
        (E::Const(x), E::Const(y)) => Rc::new(E::Const((x - y).rem_euclid(M))),
        (_, E::Const(0)) => a,
        _ => Rc::new(E::Sub(a, b)),
    }
}

fn mul(a: Rc<E>, b: Rc<E>) -> Rc<E> {
    match (&*a, &*b) {
        (E::Const(x), E::Const(y)) => Rc::new(E::Const(x * y % M)),
        (E::Const(0), _) | (_, E::Const(0)) => Rc::new(E::Const(0)),
        (E::Const(1), _) => b,
        (_, E::Const(1)) => a,
        _ => Rc::new(E::Mul(a, b)),
    }
}

fn neg(a: Rc<E>) -> Rc<E> {
    match &*a {
        E::Const(x) => Rc::new(E::Const((M - x) % M)),
        E::Neg(y) => y.clone(),
        _ => Rc::new(E::Neg(a)),
    }
}

fn simplify(e: &Rc<E>) -> Rc<E> {
    match &**e {
        E::Add(a, b) => add(simplify(a), simplify(b)),
        E::Sub(a, b) => sub(simplify(a), simplify(b)),
        E::Mul(a, b) => mul(simplify(a), simplify(b)),
        E::Neg(a) => neg(simplify(a)),
        _ => e.clone(),
    }
}

fn size(e: &E) -> i64 {
    match e {
        E::Add(a, b) | E::Sub(a, b) | E::Mul(a, b) => 1 + size(a) + size(b),
        E::Neg(a) => 1 + size(a),
        _ => 1,
    }
}

fn value(e: &E) -> i64 {
    match e {
        E::Const(c) => *c,
        E::Var => 3,
        E::Add(a, b) => (value(a) + value(b)) % M,
        E::Sub(a, b) => (value(a) - value(b)).rem_euclid(M),
        E::Mul(a, b) => value(a) * value(b) % M,
        E::Neg(a) => (M - value(a)) % M,
    }
}

fn main() {
    let mut rng = Rng(42);
    let (mut se, mut sd, mut ss, mut ev) = (0, 0, 0, 0);
    for _ in 0..TREES {
        let e = rng.tree(DEPTH);
        let d = deriv(&e);
        let s = simplify(&d);
        se += size(&e);
        sd += size(&d);
        ss += size(&s);
        ev = (ev + value(&s)) % M;
    }
    println!("trees {} sizes {} {} {} eval {}", TREES, se, sd, ss, ev);
}
