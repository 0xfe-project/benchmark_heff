// matmul: C = A x B, N x N matrices of doubles, the naive O(N^3) product
// (loops i, k, j over rows kept flat).  A(i,j) = (3i + 5j) % 17 - 8,
// B(i,j) = (7i + 2j) % 13 - 6: small integers, so every sum is exact and
// any order of the additions gives the same C.  Prints the sum of C and
// C(N/2, N/3).
#include <stdio.h>
#include <stdlib.h>

#define N 1000

int main(void) {
  double *a = malloc(sizeof(double) * N * N), *b = malloc(sizeof(double) * N * N), *c = calloc(N * N, sizeof(double));
  for (int i = 0; i < N; i++)
    for (int j = 0; j < N; j++) {
      a[i * N + j] = (double)((3 * i + 5 * j) % 17 - 8);
      b[i * N + j] = (double)((7 * i + 2 * j) % 13 - 6);
    }
  for (int i = 0; i < N; i++)
    for (int k = 0; k < N; k++) {
      double aik = a[i * N + k];
      for (int j = 0; j < N; j++) c[i * N + j] += aik * b[k * N + j];
    }
  double sum = 0.0;
  for (int i = 0; i < N * N; i++) sum += c[i];
  printf("sum %lld center %lld\n", (long long)sum, (long long)c[(N / 2) * N + N / 3]);
  return 0;
}
