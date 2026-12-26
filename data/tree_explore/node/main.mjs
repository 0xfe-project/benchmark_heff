// tree_explore: every root-to-leaf path of a tree of depth N (its subtrees
// shared, make(n) = Node(t, n, t) with t = make(n-1)) walked depth first,
// left (true) first, the direct version of the choose/get/put program: at
// each node the state s becomes operator(s, v), not restored when the walk
// backtracks; a leaf gives the state, and each node maps what its subtree
// gave by operator(v, x).  The results are collected into one array (each
// node mapping its subtree's range in place); its maximum is the state the
// next of 10 rounds starts from.
const N = 21;

const operator = (x, y) => Math.abs(x - 503 * y + 37) % 1009;

function make(k) {
  if (k === 0) return null; // a Leaf
  const t = make(k - 1);
  return { l: t, v: k, r: t };
}

let state = 0;

function explore(t, out) {
  if (t === null) { out.push(state); return; }
  for (const b of [true, false]) {
    const start = out.length;
    state = operator(state, t.v);
    explore(b ? t.l : t.r, out);
    for (let i = start; i < out.length; i++) out[i] = operator(t.v, out[i]);
  }
}

const tree = make(N);
for (let round = 0; round < 10; round++) {
  const out = [];
  explore(tree, out);
  let m = out[0];
  for (let i = 1; i < out.length; i++) if (out[i] > m) m = out[i];
  state = m;
}
console.log(String(state));
