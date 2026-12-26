// map_str: a mutable AVL tree (recursive insert) written by hand -- JavaScript
// has no ordered map -- keys "k<decimal>" (string comparison).
const N = 1_000_000;

const height = (t) => (t === null ? 0 : t.h);
const update = (t) => { t.h = 1 + Math.max(height(t.l), height(t.r)); };

function rotRight(y) {
  const x = y.l;
  y.l = x.r; x.r = y;
  update(y); update(x);
  return x;
}

function rotLeft(x) {
  const y = x.r;
  x.r = y.l; y.l = x;
  update(x); update(y);
  return y;
}

function balance(t) {
  update(t);
  const b = height(t.l) - height(t.r);
  if (b > 1) {
    if (height(t.l.l) < height(t.l.r)) t.l = rotLeft(t.l);
    return rotRight(t);
  }
  if (b < -1) {
    if (height(t.r.r) < height(t.r.l)) t.r = rotRight(t.r);
    return rotLeft(t);
  }
  return t;
}

class AVLMap {
  root = null;
  size = 0;

  insert(k, v) { this.root = this.#insert(this.root, k, v); }

  #insert(t, k, v) {
    if (t === null) { this.size++; return { k, v, h: 1, l: null, r: null }; }
    if (k < t.k) t.l = this.#insert(t.l, k, v);
    else if (k > t.k) t.r = this.#insert(t.r, k, v);
    else { t.v = v; return t; }
    return balance(t);
  }

  get(k) {
    let t = this.root;
    while (t !== null) {
      if (k < t.k) t = t.l;
      else if (k > t.k) t = t.r;
      else return t;
    }
    return null;
  }
}

const m = new AVLMap();
let x = 42;
for (let i = 0; i < N; i++) {
  x = (x * 48271) % 2147483647;
  m.insert("k" + (x % (2 * N)), i);
}
let hits = 0, sum = 0;
for (let i = 0; i < N; i++) {
  x = (x * 48271) % 2147483647;
  const f = m.get("k" + (x % (2 * N)));
  if (f !== null) { hits++; sum += f.v; }
}
console.log(`size ${m.size}\nhits ${hits}\nsum ${sum}`);
