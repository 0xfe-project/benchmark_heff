// handler_sieve: the sum of the primes below N, each prime found adding a
// test in front of the others: a chain of closures, newest first,
// test(e) = e % p !== 0 && old(e), the base always true.  Each candidate is
// asked of the newest test.
const N = 40000;

function extend(p, old) {
  return (e) => e % p !== 0 && old(e);
}

let test = (e) => true;
let a = 0;
for (let i = 2; i < N; i++) {
  if (test(i)) {
    test = extend(i, test);
    a += i;
  }
}
console.log(`${a}`);
