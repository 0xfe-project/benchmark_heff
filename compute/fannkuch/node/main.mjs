// fannkuch: the benchmarks game's fannkuch-redux, sequential: every
// permutation of 0..N-1 (in the game's order), each one's flips counted;
// the checksum (flips added for even permutations, subtracted for odd) and
// the most flips.
const N = 10;

const perm1 = Int32Array.from({ length: N }, (_, i) => i);
const perm = new Int32Array(N), count = new Int32Array(N);
let maxflips = 0, checksum = 0, permcount = 0, r = N;
outer: for (;;) {
  while (r !== 1) { count[r - 1] = r; r--; }
  perm.set(perm1);
  let flips = 0;
  for (let k = perm[0]; k !== 0; k = perm[0]) {
    for (let i = 0, j = k; i < j; i++, j--) { const t = perm[i]; perm[i] = perm[j]; perm[j] = t; }
    flips++;
  }
  if (flips > maxflips) maxflips = flips;
  checksum += permcount % 2 === 0 ? flips : -flips;
  for (;;) {
    if (r === N) break outer;
    const perm0 = perm1[0];
    perm1.copyWithin(0, 1, r + 1);
    perm1[r] = perm0;
    if (--count[r] > 0) break;
    r++;
  }
  permcount++;
}
console.log(`${checksum}\nPfannkuchen(${N}) = ${maxflips}`);
