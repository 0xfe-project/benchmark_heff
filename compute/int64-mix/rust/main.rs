// int64-mix: an LCG and a xorshift, all 64 bits used (heff issue #39's mix).
const STEPS: i64 = 200_000_000;

fn mix(mut x: i64, mut acc: i64, mut n: i64) -> i64 {
    while n > 0 {
        let y = x.wrapping_mul(6364136223846793005).wrapping_add(1442695040888963407);
        acc ^= y >> 29;
        x = y;
        n -= 1;
    }
    x.wrapping_add(acc)
}

fn main() {
    println!("{}", mix(1, 0, STEPS));
}
