// components: a pipeline of K components of six kinds behind one
// Component trait, in a Vec<Box<dyn Component>>; Threshold's on_fire a
// Box<dyn Fn(i64)> capturing the one shared Rc<RefCell<Stats>>, Map's f
// a Box<dyn Fn(i64) -> i64> capturing a and b.  T ticks of a MINSTD
// value pushed through it.
use std::cell::RefCell;
use std::rc::Rc;

const K: usize = 1000;
const T: usize = 100000;
const M: i64 = 1000003;

struct Rng(i64);

impl Rng {
    fn next(&mut self) -> i64 {
        self.0 = self.0 * 48271 % 2147483647;
        self.0
    }
}

#[derive(Default)]
struct Stats {
    fired: i64,
    fired_sum: i64,
}

trait Component {
    fn step(&mut self, x: i64) -> i64;
}

struct Counter {
    n: i64,
}

impl Component for Counter {
    fn step(&mut self, x: i64) -> i64 {
        self.n += 1;
        (x + self.n) % M
    }
}

struct Scale {
    a: i64,
}

impl Component for Scale {
    fn step(&mut self, x: i64) -> i64 {
        x * self.a % M
    }
}

struct Accumulate {
    acc: i64,
}

impl Component for Accumulate {
    fn step(&mut self, x: i64) -> i64 {
        self.acc = (self.acc + x) % M;
        self.acc
    }
}

struct Threshold {
    limit: i64,
    on_fire: Box<dyn Fn(i64)>,
}

impl Component for Threshold {
    fn step(&mut self, x: i64) -> i64 {
        if x > self.limit {
            (self.on_fire)(x);
        }
        x
    }
}

struct Delay {
    ring: [i64; 4],
    pos: usize,
}

impl Component for Delay {
    fn step(&mut self, x: i64) -> i64 {
        let out = self.ring[self.pos];
        self.ring[self.pos] = x;
        self.pos = (self.pos + 1) % 4;
        out
    }
}

struct Map {
    f: Box<dyn Fn(i64) -> i64>,
}

impl Component for Map {
    fn step(&mut self, x: i64) -> i64 {
        (self.f)(x)
    }
}

fn main() {
    let mut rng = Rng(11);
    let stats = Rc::new(RefCell::new(Stats::default()));
    let mut pipeline: Vec<Box<dyn Component>> = Vec::with_capacity(K);
    for _ in 0..K {
        let r = rng.next();
        let kind = r % 6;
        let a = r / 6 % 1000 + 1;
        let b = r / 6000 % 1000;
        let c: Box<dyn Component> = match kind {
            0 => Box::new(Counter { n: 0 }),
            1 => Box::new(Scale { a }),
            2 => Box::new(Accumulate { acc: 0 }),
            3 => {
                let stats = Rc::clone(&stats);
                Box::new(Threshold {
                    limit: a * 1000,
                    on_fire: Box::new(move |x| {
                        let mut s = stats.borrow_mut();
                        s.fired += 1;
                        s.fired_sum = (s.fired_sum + x * a) % M;
                    }),
                })
            }
            4 => Box::new(Delay { ring: [0; 4], pos: 0 }),
            _ => Box::new(Map { f: Box::new(move |v| (v * a + b) % M) }),
        };
        pipeline.push(c);
    }
    let mut total: i64 = 0;
    for _ in 0..T {
        let mut x = rng.next() % M;
        for c in pipeline.iter_mut() {
            x = c.step(x);
        }
        total = (total + x) % M;
    }
    let s = stats.borrow();
    println!("total {}\nfired {}\nfiredsum {}", total, s.fired, s.fired_sum);
}
