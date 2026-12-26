// stats_stream: N MINSTD samples folded into running statistics: a Stats
// object mutated in place, an array of CatStats objects, a histogram array,
// and a ring buffer for the sliding window (plain numbers: every value
// stays below 2^53).
const N = 100_000_000;
const W = 1000;
const P = 1000000007;

class Stats {
  constructor() {
    this.count = 0; this.total = 0; this.sumsq = 0;
    this.minv = 10000; this.maxv = -1;
    this.run = 0; this.longest = 0; this.lastv = -1;
  }
  add(v) {
    this.count += 1;
    this.total += v;
    this.sumsq = (this.sumsq + v * v) % P;
    if (v < this.minv) this.minv = v;
    if (v > this.maxv) this.maxv = v;
    this.run = v > this.lastv ? this.run + 1 : 1;
    if (this.run > this.longest) this.longest = this.run;
    this.lastv = v;
  }
}

class CatStats {
  constructor() { this.n = 0; this.sum = 0; this.maxv = -1; }
  add(v) {
    this.n += 1;
    this.sum += v;
    if (v > this.maxv) this.maxv = v;
  }
}

function main() {
  const st = new Stats();
  const cats = Array.from({ length: 16 }, () => new CatStats());
  const hist = new Array(100).fill(0);
  const ring = new Array(W).fill(0);
  let head = 0, len = 0, wsum = 0, wtotal = 0, wmax = 0;
  let x = 3;
  for (let i = 0; i < N; i++) {
    x = (x * 48271) % 2147483647;
    const v = x % 10000;
    const c = Math.floor(x / 10000) % 16;
    st.add(v);
    cats[c].add(v);
    hist[Math.floor(v / 100)] += 1;
    if (len === W) { wsum -= ring[head]; } else { len += 1; }
    ring[head] = v;
    head = (head + 1) % W;
    wsum += v;
    if (len === W) {
      wtotal = (wtotal + wsum) % P;
      if (wsum > wmax) wmax = wsum;
    }
  }
  let k = 0;
  cats.forEach((cs, c) => { k = (k + (c + 1) * ((cs.n + (cs.sum % P) + cs.maxv) % P)) % P; });
  let h = 0;
  hist.forEach((n, b) => { h = (h + (b + 1) * n) % P; });
  console.log(`count ${st.count}\ntotal ${st.total}\nsumsq ${st.sumsq}\nmin ${st.minv}\nmax ${st.maxv}\nlongest ${st.longest}\ncats ${k}\nhist ${h}\nwtotal ${wtotal}\nwmax ${wmax}`);
}

main();
