// opt_floats: an optional Number (null or a Number) and an either-of-int64-
// or-Number ({left: true, n: BigInt} or {left: false, f: Number}), made
// each step and taken apart at once.  The LCG on BigInt (BigInt.asIntN).
const STEPS = 50_000_000;

const next = (x) => BigInt.asIntN(64, x * 6364136223846793005n + 1442695040888963407n);

function ratio(i) {
  if (i % 7 === 0) return null;
  return (i % 1000) / (i % 7);
}

function pick(x, i) {
  if (i % 3 === 0) return { left: true, n: x };
  return { left: false, f: (i % 512) * 0.25 };
}

let x = 1n, ints = 0n, nothings = 0;
let floats = 0.0;
for (let i = 0; i < STEPS; i++) {
  x = next(x);
  const e = pick(x, i);
  const m = ratio(i);
  if (e.left) ints ^= e.n;
  floats = floats + (m !== null ? m : 0.0);
  if (!e.left) floats = floats + e.f;
  if (m === null) nothings++;
}
console.log(`check ${ints} ${Math.floor(floats)} ${nothings}`);
