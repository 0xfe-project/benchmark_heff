// int-int64-mixed: an int counter hashed into an i64 (FNV-1a style),
// bits of the hash added back to an int sum.
const STEPS: i64 = 200_000_000;

fn main() {
    let mut h: i64 = -3750763034362895579;
    let mut acc: i64 = 0;
    for i in 0..STEPS {
        h = (h ^ i).wrapping_mul(1099511628211);
        let lo = (h >> 20) & 1023;
        acc = acc + lo + i % 7;
    }
    println!("{} {}", acc, h);
}
