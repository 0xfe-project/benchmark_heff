// sort: the library's sort of 1M ints (an Int32Array's sort, numeric),
// 300k strings ("s" and a number; the default sort, by UTF-16 units = bytes
// here) and 500k records (Array.prototype.sort with a comparator: by key,
// then id descending), all drawn from one MINSTD stream (x = x * 48271 %
// 2147483647, from 42).  Each sorted sequence's checksum: the sum of
// (rank + 1) * value mod 1e9+7 (a string's value its number, a record's
// its id).
const M = 1000000007;
let x = 42;
const next = () => (x = (x * 48271) % 2147483647);

const ints = new Int32Array(1000000);
for (let i = 0; i < ints.length; i++) ints[i] = next();
const strs = Array.from({ length: 300000 }, () => "s" + next());
const recs = Array.from({ length: 500000 }, (_, i) => ({ key: next() % 1000, id: i }));
ints.sort();
strs.sort();
recs.sort((a, b) => a.key - b.key || b.id - a.id);

// ((i + 1) * v stays below 2^53: v < 2^31, i < 2^20)
function check(n, value) {
  let c = 0;
  for (let i = 0; i < n; i++) c = (c + ((i + 1) * value(i)) % M) % M;
  return c;
}
console.log(`ints ${check(ints.length, (i) => ints[i])}`);
console.log(`strings ${check(strs.length, (i) => Number(strs[i].slice(1)))}`);
console.log(`records ${check(recs.length, (i) => recs[i].id)}`);
