// nqueens_amb: the N queens' solutions counted, the direct version of the
// amb (pick/fail) program: for each column, each row 1..N in order is
// picked and checked against the queens placed so far (a cons list of
// objects, the latest first); a solution counts 1, a failed check 0.
const N = 13;

function safe(queen, diag, xs) {
  for (; xs !== null; xs = xs.tail, diag++) {
    const q = xs.head;
    if (!(queen !== q && queen !== q + diag && queen !== q - diag)) return false;
  }
  return true;
}

function place(size, column, rest) {
  if (column === 0) return 1;
  let acc = 0;
  for (let i = 1; i <= size; i++)
    if (safe(i, 1, rest)) acc += place(size, column - 1, { head: i, tail: rest });
  return acc;
}

console.log(String(place(N, N, null)));
