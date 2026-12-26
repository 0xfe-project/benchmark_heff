// edit_distance: the Levenshtein distance of two strings of L letters of
// "acgt" (each letter x % 4 of a MINSTD stream, x = x * 48271 % 2147483647,
// from 1 and from 2), by the dynamic programming table kept as two rows.
const L = 15000;

function letters(x) {
  let s = "";
  for (let i = 0; i < L; i++) {
    x = (x * 48271) % 2147483647;
    s += "acgt"[x % 4];
  }
  return s;
}

const s = letters(1), t = letters(2);
let prev = Int32Array.from({ length: L + 1 }, (_, j) => j), cur = new Int32Array(L + 1);
for (let i = 1; i <= L; i++) {
  cur[0] = i;
  const si = s.charCodeAt(i - 1);
  for (let j = 1; j <= L; j++) {
    const d = prev[j - 1] + (si !== t.charCodeAt(j - 1) ? 1 : 0);
    cur[j] = Math.min(d, prev[j] + 1, cur[j - 1] + 1);
  }
  [prev, cur] = [cur, prev];
}
console.log(`distance ${prev[L]}`);
