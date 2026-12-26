// resume_nontail: what the handler does after each resumption, written
// direct: run(i) = i === 0 ? 10 : operator(i, run(i - 1)), plain non-tail
// recursion N deep; R runs, at depths N + r % 7, summed.
const N = 10000;
const R = 20000;

function operator(x, y) {
  return Math.abs(x - 503 * y + 37) % 1009;
}

function run(i) {
  if (i === 0) return 10;
  return operator(i, run(i - 1));
}

let total = 0;
for (let r = 0; r < R; r++) total += run(N + (r % 7));
console.log(`${total}`);
