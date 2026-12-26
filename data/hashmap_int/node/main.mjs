// hashmap_int: JavaScript's Map, Number keys and values.
const N = 4_000_000;

const m = new Map();
let x = 42;
for (let i = 0; i < N; i++) {
  x = (x * 48271) % 2147483647;
  m.set(x % (2 * N), i);
}
const size = m.size;
let hits = 0, sum = 0;
for (let i = 0; i < N; i++) {
  x = (x * 48271) % 2147483647;
  const v = m.get(x % (2 * N));
  if (v !== undefined) { hits++; sum += v; }
}
let deleted = 0;
for (let i = 0; i < N / 2; i++) {
  x = (x * 48271) % 2147483647;
  if (m.delete(x % (2 * N))) deleted++;
}
console.log(`size ${size}\nhits ${hits}\nsum ${sum}\ndeleted ${deleted}\nleft ${m.size}`);
