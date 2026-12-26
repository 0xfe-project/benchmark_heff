// graphemes: input.txt split into lines and words (' '), each word into
// grapheme clusters over its char_indices() with the restricted rule (std
// has no UAX #29 segmentation); clusters counted in a HashMap<&str, u64>
// keyed by slices of the input; each word reversed by clusters into a
// String, the reversed text hashed char by char:
// h = (h * 31 + c) mod 1000000007.
use std::collections::HashMap;
use std::fs;

const P: u64 = 1_000_000_007;

fn extends(c: char) -> bool {
    matches!(c, '\u{300}'..='\u{36F}' | '\u{FE0F}' | '\u{20E3}' | '\u{1F3FB}'..='\u{1F3FF}' | '\u{200D}')
}

fn regional(c: char) -> bool {
    matches!(c, '\u{1F1E6}'..='\u{1F1FF}')
}

// (the word's grapheme clusters, into g)
fn clusters<'a>(word: &'a str, g: &mut Vec<&'a str>) {
    g.clear();
    let mut start = 0;
    let mut prev = '\0';
    let mut lone = false; // the cluster so far is one regional indicator
    for (i, c) in word.char_indices() {
        if i > 0 && (extends(c) || prev == '\u{200D}' || (regional(c) && lone)) {
            lone = false;
        } else {
            if i > 0 {
                g.push(&word[start..i]);
            }
            start = i;
            lone = regional(c);
        }
        prev = c;
    }
    if !word.is_empty() {
        g.push(&word[start..]);
    }
}

fn main() {
    let text = fs::read_to_string("input.txt").expect("no input.txt");
    let mut counts: HashMap<&str, u64> = HashMap::new();
    let mut reversed = String::with_capacity(text.len());
    let (mut lines, mut words, mut graphemes, mut scalars) = (0u64, 0u64, 0u64, 0u64);
    let mut g = Vec::new();
    for line in text.lines() {
        lines += 1;
        for (j, word) in line.split(' ').enumerate() {
            words += 1;
            clusters(word, &mut g);
            graphemes += g.len() as u64;
            scalars += word.chars().count() as u64;
            for c in &g {
                *counts.entry(c).or_insert(0) += 1;
            }
            if j > 0 {
                reversed.push(' ');
            }
            for c in g.iter().rev() {
                reversed.push_str(c);
            }
        }
        reversed.push('\n');
    }
    let h = reversed.chars().fold(0u64, |h, c| (h * 31 + c as u64) % P);
    println!("lines {lines}");
    println!("words {words}");
    println!("graphemes {graphemes}");
    println!("scalars {scalars}");
    println!("distinct {}", counts.len());
    println!("maxcount {}", counts.values().max().unwrap_or(&0));
    println!("hash {h}");
}
