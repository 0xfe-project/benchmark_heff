// ackermann: Ackermann's function A(3, 10) by its plain recursion (deep:
// some 8000 frames, 44M calls).
fn ack(m: u64, n: u64) -> u64 {
    if m == 0 { n + 1 } else if n == 0 { ack(m - 1, 1) } else { ack(m - 1, ack(m, n - 1)) }
}

fn main() { println!("ack(3,10) = {}", ack(3, 10)); }
