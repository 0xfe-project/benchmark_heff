// resume_nontail: what the handler does after each resumption, written
// direct: run(i) = if i == 0 then 10 else operator(i, run(i - 1)), plain
// non-tail recursion N deep; R runs, at depths N + r % 7, summed.
const N: i64 = 10000;
const R: i64 = 20000;

fn operator(x: i64, y: i64) -> i64 {
    (x - 503 * y + 37).abs() % 1009
}

#[inline(never)]
fn run(i: i64) -> i64 {
    if i == 0 { 10 } else { operator(i, run(i - 1)) }
}

fn main() {
    let mut total: i64 = 0;
    for r in 0..R {
        total += run(N + r % 7);
    }
    println!("{}", total);
}
