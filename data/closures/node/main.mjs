// closures: R rounds; each makes K fresh closures (arrow functions
// capturing j and r) in an array, threads x through them, composes them
// into one g (closures capturing closures) and adds g(r) to the total.
// The values stay below 2^53, so plain numbers are exact.
const K = 1000;
const R = 20000;
const M = 1000003;

let x = 1;
let total = 0;
for (let r = 0; r < R; r++) {
  const fs = [];
  for (let j = 0; j < K; j++) fs.push((v) => (v * ((j % 7) + 1) + j + r) % M);
  for (const f of fs) x = f(x);
  let g = (v) => v;
  for (const f of fs) {
    const prev = g;
    g = (v) => f(prev(v));
  }
  total = (total + g(r)) % M;
}
console.log(`x ${x}\ntotal ${total}`);
