// dynarray: a JavaScript Array grown by push (no presizing), popped by pop.
const N = 20_000_000;

// (i * 2654435761 passes 2^53 here, so the product is taken mod 1000003
// factor by factor: the same value, exact in a double)
const K = 2654435761 % 1000003;
const a = [];
for (let i = 0; i < N; i++) a.push(((i % 1000003) * K) % 1000003);
for (let i = 1; i < a.length; i++) a[i] = (a[i] + a[i - 1]) % 1000003;
let x = 7, reads = 0;
for (let i = 0; i < N; i++) {
  x = (x * 48271) % 2147483647;
  reads += a[x % a.length];
}
let popped = 0;
while (a.length > N / 2) popped += a.pop();
console.log(`len ${a.length}\nreads ${reads}\npopped ${popped}\nlast ${a[a.length - 1]}`);
