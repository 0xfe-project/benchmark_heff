// bigrams: the text split into lines and each line into words at ' '; each
// word counted in a HashMap<String, u64>, and each pair of consecutive words
// on a line (a key built by format!("{} {}")) in another; the bigram keys
// sorted.
use std::collections::HashMap;
use std::fs;

const P: u64 = 1_000_000_007;

// the most frequent key, the smallest of those tied
fn top(m: &HashMap<String, u64>) -> (&str, u64) {
    let mut best: (&str, u64) = ("", 0);
    for (k, &n) in m {
        if n > best.1 || (n == best.1 && k.as_str() < best.0) {
            best = (k, n);
        }
    }
    best
}

fn main() {
    let text = match fs::read_to_string("input.txt") {
        Ok(t) => t,
        Err(_) => {
            println!("no input.txt");
            std::process::exit(1);
        }
    };
    let mut counts1: HashMap<String, u64> = HashMap::new();
    let mut counts2: HashMap<String, u64> = HashMap::new();
    let (mut words, mut bigrams) = (0u64, 0u64);
    for line in text.lines() {
        if line.is_empty() {
            continue;
        }
        let ws: Vec<&str> = line.split(' ').collect();
        for (i, w) in ws.iter().enumerate() {
            *counts1.entry(w.to_string()).or_insert(0) += 1;
            words += 1;
            if i > 0 {
                *counts2.entry(format!("{} {}", ws[i - 1], w)).or_insert(0) += 1;
                bigrams += 1;
            }
        }
    }
    let mut keys: Vec<&String> = counts2.keys().collect();
    keys.sort();
    let mut check = 0u64;
    for (r, k) in keys.iter().enumerate() {
        check = (check + (r as u64 + 1) * counts2[*k]) % P;
    }
    let (tw, tn) = top(&counts1);
    let (tb, tbn) = top(&counts2);
    println!("words {}\nbigrams {}\ndistinct_words {}\ndistinct_bigrams {}", words, bigrams, counts1.len(), counts2.len());
    println!("top_word {} {}\ntop_bigram {} {}\ncheck {}", tw, tn, tb, tbn, check);
}
