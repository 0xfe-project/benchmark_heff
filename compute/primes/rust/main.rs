// primes: the primes below N counted by a sieve of Eratosthenes over a
// byte for each number (1, perhaps prime): for each p from 2 while
// p * p < N whose byte is still 1, its multiples from p * p crossed off;
// then the bytes from 2 on counted.
const LIMIT: usize = 5_000_000;

fn main() {
    let limit = std::hint::black_box(LIMIT);
    let mut sieve = vec![1u8; limit];
    let mut p = 2;
    while p * p < limit {
        if sieve[p] == 1 {
            let mut j = p * p;
            while j < limit {
                sieve[j] = 0;
                j += p;
            }
        }
        p += 1;
    }
    let mut acc = 0i64;
    for i in 2..limit {
        acc += sieve[i] as i64;
    }
    println!("{}", acc);
}
