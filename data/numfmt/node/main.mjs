// numfmt: 1M integers and 1M floats formatted into one text, each on a
// line (String(), Number.prototype.toFixed(6)): the integers
// x - 1073741823, the floats ((x % 2000001) - 1000000) / 64 with six
// decimals (each exact in binary and in six decimals, so no rounding is
// asked of any formatter), x drawn from MINSTD (x = x * 48271 %
// 2147483647, from 42), an integer and then a float each step; prints the
// text's length and byte sum.
const N = 1000000;

const parts = [];
let x = 42;
for (let i = 0; i < N; i++) {
  x = (x * 48271) % 2147483647;
  const a = x - 1073741823;
  x = (x * 48271) % 2147483647;
  parts.push(`${a}\n${(((x % 2000001) - 1000000) / 64.0).toFixed(6)}\n`);
}
const out = parts.join("");
let sum = 0;
for (let i = 0; i < out.length; i++) sum += out.charCodeAt(i);
console.log(`numbers ${2 * N} bytes ${out.length} sum ${sum}`);
