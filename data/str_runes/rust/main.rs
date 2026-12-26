// str_runes: str::chars() over the input (validated once), PASSES times.
const PASSES: usize = 8;

fn main() {
    let b = std::fs::read("input.txt").expect("no input.txt");
    let s = std::str::from_utf8(&b).expect("utf-8");
    let (mut n, mut k, mut sum) = (0u64, 0u64, 0u64);
    for _ in 0..PASSES {
        for c in s.chars() {
            n += 1;
            let c = c as u64;
            if c >= 128 {
                k += 1;
                sum += c;
            }
        }
    }
    println!("runes {}\nnonascii {}\ncpsum {}", n, k, sum);
}
