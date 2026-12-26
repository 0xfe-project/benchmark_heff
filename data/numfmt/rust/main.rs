// numfmt: 1M integers and 1M floats formatted into one String, each on a
// line (write!, "{}" and "{:.6}"): the integers x - 1073741823, the floats
// ((x % 2000001) - 1000000) / 64 with six decimals (each exact in binary
// and in six decimals, so no rounding is asked of any formatter), x drawn
// from MINSTD (x = x * 48271 % 2147483647, from 42), an integer and then a
// float each step; prints the text's length and byte sum.
use std::fmt::Write;

const N: usize = 1000000;

fn main() {
    let mut out = String::with_capacity(1 << 20);
    let mut x: i64 = 42;
    for _ in 0..N {
        x = x * 48271 % 2147483647;
        writeln!(out, "{}", x - 1073741823).unwrap();
        x = x * 48271 % 2147483647;
        writeln!(out, "{:.6}", (x % 2000001 - 1000000) as f64 / 64.0).unwrap();
    }
    let sum: u64 = out.bytes().map(|c| c as u64).sum();
    println!("numbers {} bytes {} sum {}", 2 * N, out.len(), sum);
}
