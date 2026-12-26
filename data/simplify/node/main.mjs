// simplify: random expression trees (constants, x, +, -, *, negation;
// drawn from MINSTD, x = x * 48271 % 2147483647 from 42), each one's
// derivative by x (raw, sharing its subtrees), then that simplified bottom
// up by rewriting (constant folding mod 1000003, x+0, x*1, x*0, --x); the
// sizes of the three and the simplified one's value at x = 3 summed over
// the trees.  Nodes are {t, c, a, b} objects, taken apart by switch.
const M = 1000003, TREES = 3000, DEPTH = 14;
let seed = 42;
const next = () => (seed = (seed * 48271) % 2147483647);
const cnst = (c) => ({ t: "const", c, a: null, b: null });
const VAR = { t: "var", c: 0, a: null, b: null };
const node = (t, a, b = null) => ({ t, c: 0, a, b });

function gen(d) {
  const x = next();
  if (d === 0 || x % 6 === 0) {
    const y = next();
    return y % 3 === 0 ? VAR : cnst(y % 10);
  }
  const op = x % 4;
  if (op === 0) return node("neg", gen(d - 1));
  const a = gen(d - 1);
  const b = gen(d - 1);
  return node(op === 1 ? "add" : op === 2 ? "sub" : "mul", a, b);
}

function deriv(e) {
  switch (e.t) {
    case "const": return cnst(0);
    case "var": return cnst(1);
    case "add": case "sub": return node(e.t, deriv(e.a), deriv(e.b));
    case "mul": return node("add", node("mul", deriv(e.a), e.b), node("mul", e.a, deriv(e.b)));
    default: return node("neg", deriv(e.a));
  }
}

const is = (e, c) => e.t === "const" && e.c === c;

function add(a, b) {
  if (a.t === "const" && b.t === "const") return cnst((a.c + b.c) % M);
  if (is(a, 0)) return b;
  if (is(b, 0)) return a;
  return node("add", a, b);
}

function sub(a, b) {
  if (a.t === "const" && b.t === "const") return cnst((((a.c - b.c) % M) + M) % M);
  if (is(b, 0)) return a;
  return node("sub", a, b);
}

function mul(a, b) {
  if (a.t === "const" && b.t === "const") return cnst((a.c * b.c) % M);
  if (is(a, 0) || is(b, 0)) return cnst(0);
  if (is(a, 1)) return b;
  if (is(b, 1)) return a;
  return node("mul", a, b);
}

function neg(a) {
  if (a.t === "const") return cnst((M - a.c) % M);
  if (a.t === "neg") return a.a;
  return node("neg", a);
}

function simplify(e) {
  switch (e.t) {
    case "add": return add(simplify(e.a), simplify(e.b));
    case "sub": return sub(simplify(e.a), simplify(e.b));
    case "mul": return mul(simplify(e.a), simplify(e.b));
    case "neg": return neg(simplify(e.a));
    default: return e;
  }
}

const size = (e) => 1 + (e.a ? size(e.a) : 0) + (e.b ? size(e.b) : 0);

function value(e) {
  switch (e.t) {
    case "const": return e.c;
    case "var": return 3;
    case "add": return (value(e.a) + value(e.b)) % M;
    case "sub": return (((value(e.a) - value(e.b)) % M) + M) % M;
    case "mul": return (value(e.a) * value(e.b)) % M;
    default: return (M - value(e.a)) % M;
  }
}

let se = 0, sd = 0, ss = 0, ev = 0;
for (let t = 0; t < TREES; t++) {
  const e = gen(DEPTH), d = deriv(e), s = simplify(d);
  se += size(e);
  sd += size(d);
  ss += size(s);
  ev = (ev + value(s)) % M;
}
console.log(`trees ${TREES} sizes ${se} ${sd} ${ss} eval ${ev}`);
