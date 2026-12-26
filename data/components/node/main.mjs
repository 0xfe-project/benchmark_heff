// components: a pipeline of K components of six kinds behind one
// step(x) method (classes, two of them holding closures: Threshold's
// onFire captures the one shared Stats object, Map's f captures a and b),
// T ticks of a MINSTD value pushed through it.  The values stay below
// 2^53, so plain numbers are exact.
const K = 1000;
const T = 100000;
const M = 1000003;

let seed = 11;
const next = () => (seed = (seed * 48271) % 2147483647);

class Stats {
  constructor() { this.fired = 0; this.firedSum = 0; }
}

class Counter {
  constructor() { this.n = 0; }
  step(x) { this.n += 1; return (x + this.n) % M; }
}

class Scale {
  constructor(a) { this.a = a; }
  step(x) { return (x * this.a) % M; }
}

class Accumulate {
  constructor() { this.acc = 0; }
  step(x) { this.acc = (this.acc + x) % M; return this.acc; }
}

class Threshold {
  constructor(limit, onFire) { this.limit = limit; this.onFire = onFire; }
  step(x) { if (x > this.limit) this.onFire(x); return x; }
}

class Delay {
  constructor() { this.ring = [0, 0, 0, 0]; this.pos = 0; }
  step(x) {
    const out = this.ring[this.pos];
    this.ring[this.pos] = x;
    this.pos = (this.pos + 1) % 4;
    return out;
  }
}

class MapC {
  constructor(f) { this.f = f; }
  step(x) { return this.f(x); }
}

const stats = new Stats();
const pipeline = [];
for (let j = 0; j < K; j++) {
  const r = next();
  const kind = r % 6;
  const a = (Math.floor(r / 6) % 1000) + 1;
  const b = Math.floor(r / 6000) % 1000;
  switch (kind) {
    case 0: pipeline.push(new Counter()); break;
    case 1: pipeline.push(new Scale(a)); break;
    case 2: pipeline.push(new Accumulate()); break;
    case 3:
      pipeline.push(new Threshold(a * 1000, (x) => {
        stats.fired += 1;
        stats.firedSum = (stats.firedSum + x * a) % M;
      }));
      break;
    case 4: pipeline.push(new Delay()); break;
    default: pipeline.push(new MapC((v) => (v * a + b) % M)); break;
  }
}

let total = 0;
for (let t = 0; t < T; t++) {
  let x = next() % M;
  for (const c of pipeline) x = c.step(x);
  total = (total + x) % M;
}
console.log(`total ${total}\nfired ${stats.fired}\nfiredsum ${stats.firedSum}`);
