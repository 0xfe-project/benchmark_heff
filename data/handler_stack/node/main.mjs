// handler_stack: the reader, the writer and the state are a context object
// passed along; the exception a Thrown (Error subclass) thrown by guarded
// and caught by step.
const N = 30_000_000;

class Thrown extends Error {
  constructor(v) {
    super("thrown");
    this.v = v;
  }
}

function guarded(s2) {
  if (s2 % 13 === 0) throw new Thrown(s2);
  return 1;
}

function step(c, i) {
  const s2 = (c.state * c.k + i) % 1000003;
  c.state = s2;
  if (s2 % 10 === 0) c.told += s2;
  try {
    return guarded(s2);
  } catch (e) {
    if (!(e instanceof Thrown)) throw e;
    return -(e.v % 5);
  }
}

const c = { k: 7, state: 1, told: 0 };
let acc = 0;
for (let i = 0; i < N; i++) acc += step(c, i);
console.log(`acc ${acc}\nstate ${c.state}\ntold ${c.told}`);
