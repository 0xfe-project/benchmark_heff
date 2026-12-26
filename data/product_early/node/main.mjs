// product_early: the product of a list [N, N-1, ..., 1, 0] (an immutable
// cons list of {head, tail} objects, built once) by non-tail recursion,
// abandoned at the 0: done(0) is a Done (an Error subclass carrying the
// value, a stack trace captured per throw) thrown from N frames deep and
// caught.  R times, each answer plus r summed.
const N = 10000;
const R = 10000;

class Done extends Error {
  constructor(v) {
    super("done");
    this.v = v;
  }
}

function product(xs) {
  if (xs === null) return 1;
  if (xs.head === 0) throw new Done(0);
  return xs.head * product(xs.tail);
}

let xs = null;
for (let i = 0; i <= N; i++) xs = { head: i, tail: xs };
let total = 0;
for (let r = 0; r < R; r++) {
  let v;
  try {
    v = product(xs);
  } catch (e) {
    if (!(e instanceof Done)) throw e;
    v = e.v;
  }
  total += v + r;
}
console.log(`${total}`);
