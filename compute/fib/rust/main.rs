// fib: the doubly recursive Fibonacci, fib N.
const N: i64 = 40;

fn fib(k: i64) -> i64 {
    if k < 2 { k } else { fib(k - 1) + fib(k - 2) }
}

fn main() {
    println!("{}", fib(std::hint::black_box(N)));
}
