// persistent_map: a persistent (immutable, path-copying) AVL map from int
// to int, written here (JavaScript has no persistent map): frozen-by-
// convention {k, v, h, l, r} objects.  300k inserts of MINSTD keys x % 1M
// (x = x * 48271 % 2147483647, from 42), the version kept, then 150k
// deletes; 300k more keys looked up in both versions.  Prints both sizes,
// both hit counts and the sum of the last version's values.
const N = 300000;

const height = (t) => (t === null ? 0 : t.h);
const node = (l, k, v, r) => ({ k, v, h: Math.max(height(l), height(r)) + 1, l, r });

function bal(l, k, v, r) {
  const hl = height(l), hr = height(r);
  if (hl > hr + 1) {
    if (height(l.l) >= height(l.r)) return node(l.l, l.k, l.v, node(l.r, k, v, r));
    return node(node(l.l, l.k, l.v, l.r.l), l.r.k, l.r.v, node(l.r.r, k, v, r));
  }
  if (hr > hl + 1) {
    if (height(r.r) >= height(r.l)) return node(node(l, k, v, r.l), r.k, r.v, r.r);
    return node(node(l, k, v, r.l.l), r.l.k, r.l.v, node(r.l.r, r.k, r.v, r.r));
  }
  return node(l, k, v, r);
}

function insert(t, k, v) {
  if (t === null) return node(null, k, v, null);
  if (k < t.k) return bal(insert(t.l, k, v), t.k, t.v, t.r);
  if (k > t.k) return bal(t.l, t.k, t.v, insert(t.r, k, v));
  return node(t.l, k, v, t.r);
}

function removeMin(t) {
  if (t.l === null) return t.r;
  return bal(removeMin(t.l), t.k, t.v, t.r);
}

function del(t, k) {
  if (t === null) return t;
  if (k < t.k) return bal(del(t.l, k), t.k, t.v, t.r);
  if (k > t.k) return bal(t.l, t.k, t.v, del(t.r, k));
  if (t.l === null) return t.r;
  if (t.r === null) return t.l;
  let m = t.r;
  while (m.l !== null) m = m.l;
  return bal(t.l, m.k, m.v, removeMin(t.r));
}

function member(t, k) {
  while (t !== null) {
    if (k < t.k) t = t.l;
    else if (k > t.k) t = t.r;
    else return true;
  }
  return false;
}

function fold(t, acc) {
  for (; t !== null; t = t.r) {
    fold(t.l, acc);
    acc.size++;
    acc.sum += t.v;
  }
  return acc;
}

let x = 42;
const next = () => (x = (x * 48271) % 2147483647);
let m = null;
for (let i = 0; i < N; i++) m = insert(m, next() % 1000000, i);
const v1 = m;
for (let i = 0; i < N / 2; i++) m = del(m, next() % 1000000);
let h1 = 0, h2 = 0;
for (let i = 0; i < N; i++) {
  const k = next() % 1000000;
  if (member(v1, k)) h1++;
  if (member(m, k)) h2++;
}
const a = fold(v1, { size: 0, sum: 0 }), b = fold(m, { size: 0, sum: 0 });
console.log(`size1 ${a.size} size2 ${b.size} hits1 ${h1} hits2 ${h2} sum ${b.sum}`);
