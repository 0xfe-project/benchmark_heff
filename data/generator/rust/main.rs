// generator: each generator an Iterator (a closure by iter::from_fn), zipped.
const N: i64 = 80000000;

fn squares() -> impl Iterator<Item = i64> {
    let mut i = 0;
    std::iter::from_fn(move || if i >= N { None } else { let v = (i * i) % 1000; i += 1; Some(v) })
}

fn randoms() -> impl Iterator<Item = i64> {
    let (mut i, mut x) = (0, 42i64);
    std::iter::from_fn(move || {
        if i >= N { None } else { x = x * 48271 % 2147483647; i += 1; Some(x % 1000) }
    })
}

fn main() {
    let (mut sum, mut above) = (0i64, 0i64);
    for (x, y) in squares().zip(randoms()) {
        sum += x * y;
        if x > y { above += 1; }
    }
    println!("sum {}\nabove {}", sum, above);
}
