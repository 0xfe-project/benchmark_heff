// edit_distance: the Levenshtein distance of two strings of L letters of
// "acgt" (each letter x % 4 of a MINSTD stream, x = x * 48271 % 2147483647,
// from 1 and from 2), by the dynamic programming table kept as two rows.
const L: usize = 15000;

fn letters(mut x: u64) -> Vec<u8> {
    (0..L).map(|_| { x = x * 48271 % 2147483647; b"acgt"[(x % 4) as usize] }).collect()
}

fn main() {
    let (s, t) = (letters(1), letters(2));
    let mut prev: Vec<usize> = (0..=L).collect();
    let mut cur = vec![0usize; L + 1];
    for i in 1..=L {
        cur[0] = i;
        for j in 1..=L {
            let d = prev[j - 1] + (s[i - 1] != t[j - 1]) as usize;
            cur[j] = d.min(prev[j] + 1).min(cur[j - 1] + 1);
        }
        std::mem::swap(&mut prev, &mut cur);
    }
    println!("distance {}", prev[L]);
}
