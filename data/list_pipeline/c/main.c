// list_pipeline: each stage a fresh malloc'd array.
#include <stdio.h>
#include <stdlib.h>
#define N 1000000L
#define ROUNDS 100
int main(void) {
  long total = 0;
  for (long r = 0; r < ROUNDS; r++) {
    long *xs = malloc(N * sizeof(long));
    for (long i = 0; i < N; i++) xs[i] = i;
    long *ys = malloc(N * sizeof(long));
    for (long i = 0; i < N; i++) ys[i] = (xs[i] * xs[i] + r) % 1000003;
    long *zs = malloc(N * sizeof(long)); long nz = 0;
    for (long i = 0; i < N; i++) if (ys[i] % 3 != 0) zs[nz++] = ys[i];
    long *ws = malloc(nz * sizeof(long));
    for (long i = 0; i < nz; i++) ws[i] = zs[i] * 2 + 1;
    long s = 0;
    for (long i = 0; i < nz; i++) s += ws[i];
    total += s + nz;
    free(xs); free(ys); free(zs); free(ws);
  }
  printf("total %ld\n", total);
  return 0;
}
