// str_words: words split at ' ' and '\n', counted in a HashMap of slices, keys sorted.
use std::collections::HashMap;

fn main() {
    let s = std::fs::read("input.txt").expect("no input.txt");
    let mut counts: HashMap<&[u8], u64> = HashMap::new();
    let mut words = 0u64;
    for w in s.split(|&b| b == b' ' || b == b'\n') {
        if !w.is_empty() {
            *counts.entry(w).or_insert(0) += 1;
            words += 1;
        }
    }
    let mut keys: Vec<(&[u8], u64)> = counts.into_iter().collect();
    keys.sort_unstable_by(|a, b| a.0.cmp(b.0));
    let (mut best, mut sum) = (0u64, 0u64);
    for (j, (_, c)) in keys.iter().enumerate() {
        best = best.max(*c);
        sum = (sum + (j as u64 + 1) * c) % 1000000007;
    }
    println!("words {}\ndistinct {}\nmax {}\ncheck {}", words, keys.len(), best, sum);
}
