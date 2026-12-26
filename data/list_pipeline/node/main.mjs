// list_pipeline: each stage a fresh array (Array.from, map, filter, reduce).
const N = 1_000_000;
const ROUNDS = 100;

let total = 0;
for (let r = 0; r < ROUNDS; r++) {
  const xs = Array.from({ length: N }, (_, i) => i);
  const ys = xs.map((x) => (x * x + r) % 1000003);
  const zs = ys.filter((y) => y % 3 !== 0);
  const ws = zs.map((z) => z * 2 + 1);
  total += ws.reduce((s, w) => s + w, 0) + zs.length;
}
console.log(`total ${total}`);
