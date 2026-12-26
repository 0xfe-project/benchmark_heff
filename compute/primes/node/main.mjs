// primes: the primes below N counted by a sieve of Eratosthenes over a
// Uint8Array (1, perhaps prime): for each p from 2 while p * p < N whose
// byte is still 1, its multiples from p * p crossed off; then the bytes from
// 2 on counted.
const LIMIT = 5_000_000;

const sieve = new Uint8Array(LIMIT).fill(1);
for (let p = 2; p * p < LIMIT; p++)
  if (sieve[p]) for (let j = p * p; j < LIMIT; j += p) sieve[j] = 0;
let acc = 0;
for (let i = 2; i < LIMIT; i++) acc += sieve[i];
console.log(String(acc));
