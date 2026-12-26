// pidigits: the benchmarks game's pidigits, N = 5000 digits of pi by the
// unbounded spigot (Gibbons): acc, den and num big integers -- std has
// none, so a small one is written here (Vec<u32> limbs, the few operations
// the spigot takes, acc's sign apart; the digit, below 10, found by
// subtracting den); ten digits a line, then a tab, ':' and how many so far.
use std::cmp::Ordering;
use std::fmt::Write;

const N: usize = 5000;

#[derive(Clone)]
struct Big(Vec<u32>); // little-endian, no leading zero limb

impl Big {
    fn small(v: u32) -> Big { Big(if v == 0 { vec![] } else { vec![v] }) }

    fn mul_small(&mut self, m: u32) {
        if m == 0 { self.0.clear(); return; }
        let mut carry = 0u64;
        for d in self.0.iter_mut() {
            let t = *d as u64 * m as u64 + carry;
            *d = t as u32;
            carry = t >> 32;
        }
        if carry > 0 { self.0.push(carry as u32); }
    }

    fn add(&mut self, b: &Big) {
        if self.0.len() < b.0.len() { self.0.resize(b.0.len(), 0); }
        let mut carry = 0u64;
        for (i, d) in self.0.iter_mut().enumerate() {
            let t = *d as u64 + *b.0.get(i).unwrap_or(&0) as u64 + carry;
            *d = t as u32;
            carry = t >> 32;
        }
        if carry > 0 { self.0.push(carry as u32); }
    }

    fn sub(&mut self, b: &Big) {
        let mut borrow = 0i64;
        for (i, d) in self.0.iter_mut().enumerate() {
            let mut t = *d as i64 - *b.0.get(i).unwrap_or(&0) as i64 - borrow;
            borrow = (t < 0) as i64;
            t += borrow << 32;
            *d = t as u32;
        }
        while self.0.last() == Some(&0) { self.0.pop(); }
    }

    fn cmp(&self, b: &Big) -> Ordering {
        self.0.len().cmp(&b.0.len()).then_with(|| self.0.iter().rev().cmp(b.0.iter().rev()))
    }
}

// (acc goes below 0 after a digit is taken out: a sign and a magnitude)
struct Signed { neg: bool, mag: Big }

impl Signed {
    fn add(&mut self, b: &Big) {
        if !self.neg { self.mag.add(b); }
        else if self.mag.cmp(b) != Ordering::Less { self.mag.sub(b); if self.mag.0.is_empty() { self.neg = false; } }
        else { let mut t = b.clone(); t.sub(&self.mag); self.mag = t; self.neg = false; }
    }

    fn sub(&mut self, b: &Big) {
        if self.neg { self.mag.add(b); }
        else if self.mag.cmp(b) != Ordering::Less { self.mag.sub(b); }
        else { let mut t = b.clone(); t.sub(&self.mag); self.mag = t; self.neg = true; }
    }
}

fn main() {
    let mut acc = Signed { neg: false, mag: Big::small(0) };
    let (mut den, mut num) = (Big::small(1), Big::small(1));
    let (mut k, mut i) = (0u32, 0usize);
    let mut line = String::new();
    let mut out = String::new();
    while i < N {
        k += 1;
        let k2 = k * 2 + 1;
        let mut t = num.clone();
        t.mul_small(2);
        acc.add(&t);
        acc.mag.mul_small(k2);
        den.mul_small(k2);
        num.mul_small(k);
        if acc.neg || num.cmp(&acc.mag) == Ordering::Greater { continue; }
        let mut t = num.clone();
        t.mul_small(3);
        t.add(&acc.mag);
        let mut d = 0;
        while t.cmp(&den) != Ordering::Less { t.sub(&den); d += 1; }
        t.add(&num);
        if t.cmp(&den) != Ordering::Less { continue; }
        line.push((b'0' + d as u8) as char);
        i += 1;
        if i % 10 == 0 || i == N {
            writeln!(out, "{:<10}\t:{}", line, i).unwrap();
            line.clear();
        }
        let mut u = den.clone();
        u.mul_small(d);
        acc.sub(&u);
        acc.mag.mul_small(10);
        num.mul_small(10);
    }
    print!("{}", out);
}
