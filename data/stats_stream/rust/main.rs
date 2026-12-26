// stats_stream: N MINSTD samples folded into running statistics: a Stats
// struct mutated in place by a &mut self method, a Vec of CatStats, a
// histogram Vec, and a VecDeque (with_capacity W) for the sliding window.
use std::collections::VecDeque;

const N: usize = 100_000_000;
const W: usize = 1000;
const P: i64 = 1_000_000_007;

struct Stats { count: i64, total: i64, sumsq: i64, minv: i64, maxv: i64, run: i64, longest: i64, lastv: i64 }

impl Stats {
    fn new() -> Self {
        Stats { count: 0, total: 0, sumsq: 0, minv: 10000, maxv: -1, run: 0, longest: 0, lastv: -1 }
    }

    fn add(&mut self, v: i64) {
        self.count += 1;
        self.total += v;
        self.sumsq = (self.sumsq + v * v) % P;
        self.minv = self.minv.min(v);
        self.maxv = self.maxv.max(v);
        self.run = if v > self.lastv { self.run + 1 } else { 1 };
        self.longest = self.longest.max(self.run);
        self.lastv = v;
    }
}

#[derive(Clone)]
struct CatStats { n: i64, sum: i64, maxv: i64 }

impl CatStats {
    fn add(&mut self, v: i64) {
        self.n += 1;
        self.sum += v;
        self.maxv = self.maxv.max(v);
    }
}

fn main() {
    let mut st = Stats::new();
    let mut cats = vec![CatStats { n: 0, sum: 0, maxv: -1 }; 16];
    let mut hist = vec![0i64; 100];
    let mut window: VecDeque<i64> = VecDeque::with_capacity(W);
    let (mut wsum, mut wtotal, mut wmax) = (0i64, 0i64, 0i64);
    let mut x: i64 = 3;
    for _ in 0..N {
        x = x * 48271 % 2147483647;
        let v = x % 10000;
        let c = (x / 10000 % 16) as usize;
        st.add(v);
        cats[c].add(v);
        hist[(v / 100) as usize] += 1;
        if window.len() == W {
            wsum -= window.pop_front().unwrap();
        }
        window.push_back(v);
        wsum += v;
        if window.len() == W {
            wtotal = (wtotal + wsum) % P;
            wmax = wmax.max(wsum);
        }
    }
    let k = cats.iter().enumerate().fold(0, |k, (c, cs)| (k + (c as i64 + 1) * ((cs.n + cs.sum % P + cs.maxv) % P)) % P);
    let h = hist.iter().enumerate().fold(0, |h, (b, n)| (h + (b as i64 + 1) * n) % P);
    println!("count {}\ntotal {}\nsumsq {}\nmin {}\nmax {}\nlongest {}\ncats {}\nhist {}\nwtotal {}\nwmax {}",
             st.count, st.total, st.sumsq, st.minv, st.maxv, st.longest, k, h, wtotal, wmax);
}
