// hashmap_int: std::collections::HashMap<u64, u64> with its default
// hasher (SipHash 1-3), not presized.
use std::collections::HashMap;
const N: u64 = 4000000;

fn main() {
    let mut m: HashMap<u64, u64> = HashMap::new();
    let mut x: u64 = 42;
    for i in 0..N {
        x = x * 48271 % 2147483647;
        m.insert(x % (2 * N), i);
    }
    let size = m.len();
    let (mut hits, mut sum) = (0u64, 0u64);
    for _ in 0..N {
        x = x * 48271 % 2147483647;
        if let Some(v) = m.get(&(x % (2 * N))) {
            hits += 1;
            sum += v;
        }
    }
    let mut deleted = 0u64;
    for _ in 0..N / 2 {
        x = x * 48271 % 2147483647;
        if m.remove(&(x % (2 * N))).is_some() {
            deleted += 1;
        }
    }
    println!("size {}\nhits {}\nsum {}\ndeleted {}\nleft {}", size, hits, sum, deleted, m.len());
}
