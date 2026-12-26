// int64-mix: an LCG and a xorshift, all 64 bits used (heff issue #39's mix),
// on BigInt wrapped by BigInt.asIntN (so >> is the arithmetic shift).
const STEPS = 200_000_000;

function mix(x, acc, n) {
  while (n > 0) {
    const y = BigInt.asIntN(64, x * 6364136223846793005n + 1442695040888963407n);
    acc ^= y >> 29n;
    x = y;
    n--;
  }
  return BigInt.asIntN(64, x + acc);
}

console.log(String(mix(1n, 0n, STEPS)));
