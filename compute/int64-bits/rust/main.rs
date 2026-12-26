// int64-bits: xorshift64 stream, SWAR popcount and bit reversal by hand
// (not count_ones / reverse_bits), STEPS values.
const STEPS: u64 = 125_000_000;

fn xorshift(mut x: u64) -> u64 {
    x ^= x << 13;
    x ^= x >> 7;
    x ^= x << 17;
    x
}

fn popcount(x: u64) -> u64 {
    let a = x - ((x >> 1) & 0x5555555555555555);
    let b = (a & 0x3333333333333333) + ((a >> 2) & 0x3333333333333333);
    let c = (b + (b >> 4)) & 0x0F0F0F0F0F0F0F0F;
    c.wrapping_mul(0x0101010101010101) >> 56
}

fn reverse(mut x: u64) -> u64 {
    x = ((x >> 1) & 0x5555555555555555) | ((x & 0x5555555555555555) << 1);
    x = ((x >> 2) & 0x3333333333333333) | ((x & 0x3333333333333333) << 2);
    x = ((x >> 4) & 0x0F0F0F0F0F0F0F0F) | ((x & 0x0F0F0F0F0F0F0F0F) << 4);
    x = ((x >> 8) & 0x00FF00FF00FF00FF) | ((x & 0x00FF00FF00FF00FF) << 8);
    x = ((x >> 16) & 0x0000FFFF0000FFFF) | ((x & 0x0000FFFF0000FFFF) << 16);
    (x >> 32) | (x << 32)
}

fn main() {
    let (mut x, mut pop, mut h) = (88172645463325252u64, 0u64, 0u64);
    for _ in 0..STEPS {
        x = xorshift(x);
        pop = pop.wrapping_add(popcount(x));
        h = h.wrapping_mul(31) ^ reverse(x);
    }
    println!("{} {}", pop, h);
}
