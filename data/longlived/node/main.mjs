// longlived: a heap of many small long-lived objects: 1M records (id, a
// name string of its own, a score; objects) live for the whole run, and 10
// passes each replace every record by a new object (the same id and name,
// the score rehashed) -- 10M records made and dropped while the 1M others
// live in the old generation.  Prints the count, the names' total length
// and the scores' sum.
const N = 1000000, PASSES = 10;

let x = 42;
const recs = new Array(N);
for (let i = 0; i < N; i++) {
  x = (x * 48271) % 2147483647;
  recs[i] = { id: i, name: "item" + i, score: x % 1000 };
}
for (let p = 0; p < PASSES; p++)
  for (let i = 0; i < N; i++) {
    const old = recs[i];
    recs[i] = { id: old.id, name: old.name, score: (old.score * 31 + i + p) % 1000003 };
  }
let names = 0, sum = 0;
for (const r of recs) { names += r.name.length; sum += r.score; }
console.log(`records ${N} names ${names} checksum ${sum}`);
