// int-int64-mixed: a Number counter hashed into a 64-bit BigInt (FNV-1a
// style, h = (h ^ i) * prime, wrapped by BigInt.asUintN), bits of the hash
// added back to a Number sum (which stays below 2^53).
const STEPS = 200_000_000;

let h = BigInt.asUintN(64, -3750763034362895579n);
let acc = 0;
for (let i = 0; i < STEPS; i++) {
  h = BigInt.asUintN(64, (h ^ BigInt(i)) * 1099511628211n);
  acc += Number((h >> 20n) & 1023n) + (i % 7);
}
console.log(`${acc} ${BigInt.asIntN(64, h)}`);
