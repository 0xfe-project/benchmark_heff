// graph: a random directed graph of 1M nodes and 5M weighted edges (u, v,
// w drawn from MINSTD, x = x * 48271 % 2147483647 from 42: u and v x % V,
// w x % 100 + 1; adjacency kept as compressed rows in Int32Arrays, in that
// order), a breadth-first search from node 0 (an Int32Array queue) and
// Dijkstra's shortest paths from node 0 (a binary heap written here:
// JavaScript has none; stale entries skipped).  Prints for each how many
// nodes it reached, the sum and the largest of their depths or distances.
const V = 1000000, E = 5000000;

let x = 42;
const next = () => (x = (x * 48271) % 2147483647);
const eu = new Int32Array(E), ev = new Int32Array(E), ew = new Int32Array(E);
for (let e = 0; e < E; e++) { eu[e] = next() % V; ev[e] = next() % V; ew[e] = (next() % 100) + 1; }
const start = new Int32Array(V + 1), to = new Int32Array(E), wt = new Int32Array(E), fill = new Int32Array(V);
for (let e = 0; e < E; e++) start[eu[e] + 1]++;
for (let v = 0; v < V; v++) start[v + 1] += start[v];
for (let e = 0; e < E; e++) { const p = start[eu[e]] + fill[eu[e]]++; to[p] = ev[e]; wt[p] = ew[e]; }

const depth = new Int32Array(V).fill(-1), queue = new Int32Array(V);
let qh = 0, qt = 0;
depth[0] = 0;
queue[qt++] = 0;
while (qh < qt) {
  const u = queue[qh++];
  for (let p = start[u]; p < start[u + 1]; p++) if (depth[to[p]] < 0) { depth[to[p]] = depth[u] + 1; queue[qt++] = to[p]; }
}
function stats(a, ok) {
  let r = 0, s = 0, m = 0;
  for (const d of a) if (ok(d)) { r++; s += d; if (d > m) m = d; }
  return [r, s, m];
}
let [r, s, m] = stats(depth, (d) => d >= 0);
console.log(`bfs reached ${r} depthsum ${s} maxdepth ${m}`);

class Heap {
  d = [];
  v = [];
  get size() { return this.d.length; }
  push(d, v) {
    let i = this.d.length;
    this.d.push(d); this.v.push(v);
    while (i > 0) {
      const p = (i - 1) >> 1;
      if (this.d[p] <= d) break;
      this.d[i] = this.d[p]; this.v[i] = this.v[p];
      i = p;
    }
    this.d[i] = d; this.v[i] = v;
  }
  pop() {
    const top = [this.d[0], this.v[0]];
    const ld = this.d.pop(), lv = this.v.pop();
    const n = this.d.length;
    if (n > 0) {
      let i = 0;
      for (;;) {
        let c = 2 * i + 1;
        if (c >= n) break;
        if (c + 1 < n && this.d[c + 1] < this.d[c]) c++;
        if (this.d[c] >= ld) break;
        this.d[i] = this.d[c]; this.v[i] = this.v[c];
        i = c;
      }
      this.d[i] = ld; this.v[i] = lv;
    }
    return top;
  }
}

const dist = new Float64Array(V).fill(Infinity);
dist[0] = 0;
const h = new Heap();
h.push(0, 0);
while (h.size > 0) {
  const [d, u] = h.pop();
  if (d > dist[u]) continue;
  for (let p = start[u]; p < start[u + 1]; p++) {
    const nd = d + wt[p];
    if (nd < dist[to[p]]) { dist[to[p]] = nd; h.push(nd, to[p]); }
  }
}
[r, s, m] = stats(dist, (d) => d !== Infinity);
console.log(`dijkstra reached ${r} distsum ${s} maxdist ${m}`);
