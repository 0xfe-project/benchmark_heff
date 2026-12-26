// cfold: the Perceus paper's cfold benchmark.  An expression tree made by
// mk(D, 1) (mk(0, v) is Var 1 if v === 0 else Val v; else
// Add(mk(n-1, v+1), mk(n-1, max(v-1, 0)))), evaluated (Var as 0); then
// reassociated (the sums and products made right-leaning chains), constant
// folded bottom up, and evaluated again.  Prints both values.  The chains
// are 2^D long and every pass recurses down them, so the work runs in a
// worker thread given a large stack (resourceLimits.stackSizeMb).
// Immutable node objects of one class (a tag, a value, two children), a
// new one built wherever the algorithm builds one.
import { Worker, isMainThread } from "node:worker_threads";

const D = 21;
const VAR = 0, VAL = 1, ADD = 2, MUL = 3;

class Expr {
  constructor(tag, v, l, r) {
    this.tag = tag; this.v = v; this.l = l; this.r = r;
  }
}

const leaf = (tag, v) => new Expr(tag, v, null, null);
const bin = (tag, l, r) => new Expr(tag, 0, l, r);

function mk(n, v) {
  if (n === 0) return v === 0 ? leaf(VAR, 1) : leaf(VAL, v);
  const l = mk(n - 1, v + 1);
  return bin(ADD, l, mk(n - 1, Math.max(v - 1, 0)));
}

// (append_add for ADD, append_mul for MUL)
function append(tag, e0, e3) {
  if (e0.tag === tag) return bin(tag, e0.l, append(tag, e0.r, e3));
  return bin(tag, e0, e3);
}

function reassoc(e) {
  if (e.tag === ADD || e.tag === MUL) {
    const l = reassoc(e.l);
    return append(e.tag, l, reassoc(e.r));
  }
  return e;
}

const op = (tag, a, b) => (tag === ADD ? a + b : a * b);

function cfold(e) {
  if (e.tag !== ADD && e.tag !== MUL) return e;
  const a = cfold(e.l), b = cfold(e.r);
  if (a.tag === VAL) {
    if (b.tag === VAL) return leaf(VAL, op(e.tag, a.v, b.v));
    if (b.tag === e.tag && b.r.tag === VAL) return bin(e.tag, leaf(VAL, op(e.tag, a.v, b.r.v)), b.l);
    if (b.tag === e.tag && b.l.tag === VAL) return bin(e.tag, leaf(VAL, op(e.tag, a.v, b.l.v)), b.r);
  }
  return bin(e.tag, a, b);
}

function evaluate(e) {
  switch (e.tag) {
    case VAR: return 0;
    case VAL: return e.v;
    case ADD: return evaluate(e.l) + evaluate(e.r);
    default: return evaluate(e.l) * evaluate(e.r);
  }
}

if (isMainThread) {
  new Worker(new URL(import.meta.url), { resourceLimits: { stackSizeMb: 2048 } });
} else {
  const e = mk(D, 1);
  console.log(evaluate(e));
  console.log(evaluate(cfold(reassoc(e))));
}
