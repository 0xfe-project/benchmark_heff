// int64-bits: xorshift64 stream on BigInt (wrapped by BigInt.asUintN), SWAR
// popcount and bit reversal by hand, STEPS values.  Prints the sum of the
// counts and a hash of the reversals (h = h * 31 ^ reverse(x)).
const STEPS = 125_000_000;
const U = (x) => BigInt.asUintN(64, x);

function xorshift(x) {
  x ^= U(x << 13n);
  x ^= x >> 7n;
  x ^= U(x << 17n);
  return x;
}

function popcount(x) {
  const a = x - ((x >> 1n) & 0x5555555555555555n);
  const b = (a & 0x3333333333333333n) + ((a >> 2n) & 0x3333333333333333n);
  const c = (b + (b >> 4n)) & 0x0f0f0f0f0f0f0f0fn;
  return U(c * 0x0101010101010101n) >> 56n;
}

function reverse(x) {
  x = ((x >> 1n) & 0x5555555555555555n) | ((x & 0x5555555555555555n) << 1n);
  x = ((x >> 2n) & 0x3333333333333333n) | ((x & 0x3333333333333333n) << 2n);
  x = ((x >> 4n) & 0x0f0f0f0f0f0f0f0fn) | ((x & 0x0f0f0f0f0f0f0f0fn) << 4n);
  x = ((x >> 8n) & 0x00ff00ff00ff00ffn) | ((x & 0x00ff00ff00ff00ffn) << 8n);
  x = ((x >> 16n) & 0x0000ffff0000ffffn) | ((x & 0x0000ffff0000ffffn) << 16n);
  return (x >> 32n) | U(x << 32n);
}

let x = 88172645463325252n, pop = 0n, h = 0n;
for (let n = STEPS; n > 0; n--) {
  x = xorshift(x);
  pop += popcount(x);
  h = U(h * 31n) ^ reverse(x);
}
console.log(`${pop} ${h}`);
