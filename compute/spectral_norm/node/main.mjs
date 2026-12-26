// spectral_norm: the benchmarks game's spectral-norm, N = 2500: 10 rounds
// of u <- AtA v, v <- AtA u from u = 1, A(i,j) = 1 / ((i+j)(i+j+1)/2 + i + 1),
// each sum over j in order; prints round(sqrt(u.v / v.v) * 1e9).
const N = 2500;

const a = (i, j) => 1.0 / (((i + j) * (i + j + 1)) / 2 + i + 1);

function av(v, out) {
  for (let i = 0; i < N; i++) {
    let s = 0.0;
    for (let j = 0; j < N; j++) s += a(i, j) * v[j];
    out[i] = s;
  }
}

function atv(v, out) {
  for (let i = 0; i < N; i++) {
    let s = 0.0;
    for (let j = 0; j < N; j++) s += a(j, i) * v[j];
    out[i] = s;
  }
}

function atav(v, out, tmp) { av(v, tmp); atv(tmp, out); }

const u = new Float64Array(N).fill(1.0), v = new Float64Array(N), t = new Float64Array(N);
for (let k = 0; k < 10; k++) { atav(u, v, t); atav(v, u, t); }
let vbv = 0.0, vv = 0.0;
for (let i = 0; i < N; i++) { vbv += u[i] * v[i]; vv += v[i] * v[i]; }
console.log(String(Math.floor(Math.sqrt(vbv / vv) * 1000000000.0 + 0.5)));
