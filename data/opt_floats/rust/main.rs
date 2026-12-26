// opt_floats: an Option<f64> and an Either<i64, f64> enum, made and taken
// apart at once.
const STEPS: i64 = 50_000_000;

enum Either { Left(i64), Right(f64) }

fn next(x: i64) -> i64 { x.wrapping_mul(6364136223846793005).wrapping_add(1442695040888963407) }

fn ratio(i: i64) -> Option<f64> {
    if i % 7 == 0 { None } else { Some((i % 1000) as f64 / (i % 7) as f64) }
}

fn pick(x: i64, i: i64) -> Either {
    if i % 3 == 0 { Either::Left(x) } else { Either::Right((i % 512) as f64 * 0.25) }
}

fn main() {
    let (mut x, mut ints, mut nothings) = (1i64, 0i64, 0i64);
    let mut floats = 0.0f64;
    for i in 0..STEPS {
        x = next(x);
        let e = pick(x, i);
        let m = ratio(i);
        if let Either::Left(n) = e { ints ^= n; }
        floats = floats + m.unwrap_or(0.0);
        if let Either::Right(f) = e { floats = floats + f; }
        if m.is_none() { nothings += 1; }
    }
    println!("check {} {} {}", ints, floats.floor() as i64, nothings);
}
