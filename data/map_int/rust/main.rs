// map_int: std::collections::BTreeMap<u64, u64>.
use std::collections::BTreeMap;
const N: u64 = 1000000;

fn main() {
    let mut m = BTreeMap::new();
    let mut x: u64 = 42;
    for i in 0..N {
        x = x * 48271 % 2147483647;
        m.insert(x % (2 * N), i);
    }
    let (mut hits, mut sum) = (0u64, 0u64);
    for _ in 0..N {
        x = x * 48271 % 2147483647;
        if let Some(v) = m.get(&(x % (2 * N))) {
            hits += 1;
            sum += v;
        }
    }
    println!("size {}\nhits {}\nsum {}", m.len(), hits, sum);
}
