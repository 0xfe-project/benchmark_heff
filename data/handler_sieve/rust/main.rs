// handler_sieve: the sum of the primes below N, each prime found adding a
// test in front of the others: a chain of boxed closures (Box<dyn Fn>, each
// owning the one before it), newest first, test(e) = e % p != 0 && old(e),
// the base always true.  Each candidate is asked of the newest test.
const N: i64 = 40000;

fn main() {
    let mut test: Box<dyn Fn(i64) -> bool> = Box::new(|_| true);
    let mut a: i64 = 0;
    for i in 2..N {
        if test(i) {
            let old = test;
            test = Box::new(move |e| e % i != 0 && old(e));
            a += i;
        }
    }
    println!("{}", a);
}
