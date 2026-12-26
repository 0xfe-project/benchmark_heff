// fasta_revcomp: the benchmarks game's fasta of N = 1M made in memory (the
// ALU repeated, IUB codes and Homo sapiens bases drawn by the game's LCG
// against cumulative probabilities, lines of 60, into a growing Buffer),
// then its reverse-complement (each record's sequence reversed and
// complemented, lines of 60); prints each text's length and Adler-32
// (written here: node's zlib has crc32, not adler32).
const N = 1000000;
const ALU = "GGCCGGGCGCGGTGGCTCACGCCTGTAATCCCAGCACTTTGGGAGGCCGAGGCGGGCGGATCACCTGAGGTCAGGAGTTCGAGACCAGCCTGGCCAACATGGTGAAACCCCGTCTCTACTAAAAATACAAAAATTAGCCGGGCGTGGTGGCGCGCGCCTGTAATCCCAGCTACTCGGGAGGCTGAGGCAGGAGAATCGCTTGAACCCGGGAGGCGGAGGTTGCAGTGAGCCGAGATCGCGCCACTGCACTCCAGCCTGGGCGACAGAGCGAGACTCCGTCTCAAAAA";
const IUB = [["a", 0.27], ["c", 0.12], ["g", 0.12], ["t", 0.27], ["B", 0.02], ["D", 0.02], ["H", 0.02], ["K", 0.02],
  ["M", 0.02], ["N", 0.02], ["R", 0.02], ["S", 0.02], ["V", 0.02], ["W", 0.02], ["Y", 0.02]];
const HOMO = [["a", 0.3029549426680], ["c", 0.1979883004921], ["g", 0.1975473066391], ["t", 0.3015094502008]];

class Out {
  b = Buffer.allocUnsafe(1 << 20);
  n = 0;
  room(k) {
    if (this.n + k > this.b.length) {
      const nb = Buffer.allocUnsafe(Math.max(this.b.length * 2, this.n + k));
      this.b.copy(nb, 0, 0, this.n);
      this.b = nb;
    }
  }
  str(s) { this.room(s.length); this.n += this.b.write(s, this.n, "latin1"); }
  byte(c) { this.room(1); this.b[this.n++] = c; }
  bytes() { return this.b.subarray(0, this.n); }
}

let last = 42;
const random = () => { last = (last * 3877 + 29573) % 139968; return last / 139968; };

function repeat(o, header, src, count) {
  o.str(header);
  for (let i = 0; i < count;) {
    for (let k = 0; k < 60 && i < count; k++, i++) o.byte(src.charCodeAt(i % src.length));
    o.byte(10);
  }
}

function randomly(o, header, table, count) {
  o.str(header);
  const codes = table.map(([c]) => c.charCodeAt(0));
  let p = 0;
  const cum = table.map(([, q]) => (p += q));
  for (let i = 0; i < count;) {
    for (let k = 0; k < 60 && i < count; k++, i++) {
      const r = random();
      let j = 0;
      while (j < cum.length - 1 && !(r < cum[j])) j++;
      o.byte(codes[j]);
    }
    o.byte(10);
  }
}

function adler32(s) {
  let a = 1, b = 0;
  for (let i = 0; i < s.length; i++) { a = (a + s[i]) % 65521; b = (b + a) % 65521; }
  return b * 65536 + a;
}

function revcomp(s) {
  const comp = new Uint8Array(256).map((_, c) => c);
  const from = "ACBDGHKMNSRUTWVYacbdghkmnsrutwvy", to = "TGVHCDMKNSYAAWBRTGVHCDMKNSYAAWBR";
  for (let i = 0; i < from.length; i++) comp[from.charCodeAt(i)] = to.charCodeAt(i);
  const o = new Out();
  const seq = new Out();
  let i = 0;
  while (i < s.length) {
    let e = s.indexOf(10, i) + 1;
    o.room(e - i);
    s.copy(o.b, o.n, i, e);
    o.n += e - i;
    i = e;
    seq.n = 0;
    while (i < s.length && s[i] !== 62) {
      e = s.indexOf(10, i);
      seq.room(e - i);
      s.copy(seq.b, seq.n, i, e);
      seq.n += e - i;
      i = e + 1;
    }
    for (let k = seq.n; k > 0;) {
      for (let m = 0; m < 60 && k > 0; m++) o.byte(comp[seq.b[--k]]);
      o.byte(10);
    }
  }
  return o.bytes();
}

const f = new Out();
repeat(f, ">ONE Homo sapiens alu\n", ALU, 2 * N);
randomly(f, ">TWO IUB ambiguity codes\n", IUB, 3 * N);
randomly(f, ">THREE Homo sapiens frequency\n", HOMO, 5 * N);
const fb = f.bytes();
const r = revcomp(fb);
console.log(`fasta ${fb.length} ${adler32(fb)}\nrevcomp ${r.length} ${adler32(r)}`);
