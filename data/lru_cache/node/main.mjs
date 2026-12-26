// lru_cache: an LRU cache of C entries from Int keys to a use count,
// driven by N accesses whose keys come from MINSTD (x = x * 48271 %
// 2147483647, from 7): r % 4 == 0 picks (r / 4) % 1000000, else
// (r / 4) % 100000.  A hit bumps the count and makes the entry the most
// recently used; a miss evicts the least recently used one when full
// (evsum += key * count) and inserts the key with count 1.  At the end
// check = sum over the entries, most recently used first, of
// (rank + 1) * (key + count), mod P.
// The JS idiom: a Map is insertion ordered, so delete + set moves a key
// to the back (most recent) and map.keys().next() is the least recent.
// The values stay below 2^53, so plain numbers are exact.
const C = 200000;
const N = 10000000;
const P = 1000000007;

let x = 7;
const next = () => (x = (x * 48271) % 2147483647);

const cache = new Map();
let hits = 0, misses = 0, evictions = 0, evsum = 0;
for (let i = 0; i < N; i++) {
  const r = next();
  const q = Math.floor(r / 4);
  const key = r % 4 === 0 ? q % 1000000 : q % 100000;
  const count = cache.get(key);
  if (count !== undefined) {
    hits++;
    cache.delete(key);
    cache.set(key, count + 1);
  } else {
    misses++;
    if (cache.size === C) {
      const [k, c] = cache.entries().next().value;
      cache.delete(k);
      evictions++;
      evsum = (evsum + k * c) % P;
    }
    cache.set(key, 1);
  }
}

// (the Map runs least recent first: rank counted down from the back)
let check = 0;
let rank = cache.size;
for (const [k, c] of cache) {
  check = (check + rank * (k + c)) % P;
  rank--;
}
console.log(`hits ${hits}\nmisses ${misses}\nevictions ${evictions}\nevsum ${evsum}\ncheck ${check}`);
