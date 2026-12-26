// exn_loop: Result<i64, i64>, matched.
const N: i64 = 200000000;

#[inline(never)]
fn validate(i: i64) -> Result<i64, i64> {
    if i % 3 == 0 { Err(i % 7) } else { Ok(i % 1000) }
}

fn main() {
    let mut acc: i64 = 0;
    for i in 0..N {
        acc += match validate(i) { Ok(v) => v, Err(e) => -e };
    }
    println!("sum {}", acc);
}
