// pidigits: the benchmarks game's pidigits, N = 5000 digits of pi by the
// unbounded spigot (Gibbons) on BigInts; ten digits a line, then a tab,
// ':' and how many so far.
const N = 5000;

let acc = 0n, den = 1n, num = 1n, k = 0n;
let i = 0, line = "";
const out = [];
while (i < N) {
  k++;
  const k2 = k * 2n + 1n;
  acc += num * 2n;
  acc *= k2;
  den *= k2;
  num *= k;
  if (num > acc) continue;
  const t = num * 3n + acc;
  const d = t / den;
  if (t - d * den + num >= den) continue;
  line += d;
  i++;
  if (i % 10 === 0 || i === N) {
    out.push(`${line.padEnd(10)}\t:${i}`);
    line = "";
  }
  acc -= den * d;
  acc *= 10n;
  num *= 10n;
}
console.log(out.join("\n"));
