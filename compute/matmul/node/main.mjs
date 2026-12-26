// matmul: C = A x B, N x N matrices of doubles, the naive O(N^3) product
// (loops i, k, j over flat Float64Arrays).  A(i,j) = (3i + 5j) % 17 - 8,
// B(i,j) = (7i + 2j) % 13 - 6: small integers, so every sum is exact.
// Prints the sum of C and C(N/2, N/3).
const N = 1000;

const a = new Float64Array(N * N), b = new Float64Array(N * N), c = new Float64Array(N * N);
for (let i = 0; i < N; i++)
  for (let j = 0; j < N; j++) {
    a[i * N + j] = ((3 * i + 5 * j) % 17) - 8;
    b[i * N + j] = ((7 * i + 2 * j) % 13) - 6;
  }
for (let i = 0; i < N; i++)
  for (let k = 0; k < N; k++) {
    const aik = a[i * N + k];
    for (let j = 0; j < N; j++) c[i * N + j] += aik * b[k * N + j];
  }
let sum = 0;
for (let i = 0; i < N * N; i++) sum += c[i];
console.log(`sum ${Math.trunc(sum)} center ${Math.trunc(c[Math.floor(N / 2) * N + Math.floor(N / 3)])}`);
