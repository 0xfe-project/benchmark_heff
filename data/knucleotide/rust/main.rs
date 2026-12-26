// knucleotide: the benchmarks game's k-nucleotide on input.txt (FASTA):
// the >THREE sequence (upper-cased) and its k-mers counted in a
// HashMap<&[u8], u32> of slices for k = 1, 2, 3, 4, 6, 12, 18; prints the
// 1-mers and 2-mers by count (then by name) and the counts of five
// sequences.  (Counts, not the game's percentages: no float to round.)
use std::collections::HashMap;

fn count(seq: &[u8], k: usize) -> HashMap<&[u8], u32> {
    let mut m = HashMap::new();
    for w in seq.windows(k) {
        *m.entry(w).or_insert(0) += 1;
    }
    m
}

fn main() {
    let text = std::fs::read("input.txt").unwrap_or_else(|_| { println!("no input.txt"); std::process::exit(1) });
    let start = text.windows(6).position(|w| w == b">THREE").unwrap();
    let start = start + text[start..].iter().position(|&c| c == b'\n').unwrap() + 1;
    let body = &text[start..];
    let body = &body[..body.iter().position(|&c| c == b'>').unwrap_or(body.len())];
    let seq: Vec<u8> = body.iter().filter(|&&c| c != b'\n').map(|c| c.to_ascii_uppercase()).collect();
    let mut out = String::new();
    for k in 1..=2 {
        let mut all: Vec<(&[u8], u32)> = count(&seq, k).into_iter().collect();
        all.sort_by(|a, b| b.1.cmp(&a.1).then(a.0.cmp(b.0)));
        for (name, c) in all {
            out += &format!("{} {}\n", String::from_utf8_lossy(name), c);
        }
        out.push('\n');
    }
    for s in ["GGT", "GGTA", "GGTATT", "GGTATTTTAATT", "GGTATTTTAATTTATAGT"] {
        out += &format!("{}\t{}\n", count(&seq, s.len()).get(s.as_bytes()).copied().unwrap_or(0), s);
    }
    print!("{}", out);
}
