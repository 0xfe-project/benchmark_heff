// queens: the N queens' solutions counted by backtracking; the queens placed
// so far are a cons list of {head, tail} objects, the latest first, each
// column of a row checked against all of them.
const N = 13;

function safe(c, d, qs) {
  for (; qs !== null; qs = qs.tail, d++) {
    const q = qs.head;
    if (!(c !== q && c - q !== d && q - c !== d)) return false;
  }
  return true;
}

function place(size, row, qs) {
  if (row === size) return 1;
  let acc = 0;
  for (let c = 0; c <= size - 1; c++)
    if (safe(c, 1, qs)) acc += place(size, row + 1, { head: c, tail: qs });
  return acc;
}

console.log(String(place(N, 0, null)));
