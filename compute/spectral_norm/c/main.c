// spectral_norm: the benchmarks game's spectral-norm, N = 2500: 10 rounds
// of u <- AtA v, v <- AtA u from u = 1, A(i,j) = 1 / ((i+j)(i+j+1)/2 + i + 1),
// each sum over j in order; prints round(sqrt(u.v / v.v) * 1e9).
#include <math.h>
#include <stdio.h>
#include <stdlib.h>

#define N 2500

static double a(long i, long j) { return 1.0 / (double)((i + j) * (i + j + 1) / 2 + i + 1); }

static void av(const double *v, double *out) {
  for (long i = 0; i < N; i++) {
    double s = 0.0;
    for (long j = 0; j < N; j++) s += a(i, j) * v[j];
    out[i] = s;
  }
}

static void atv(const double *v, double *out) {
  for (long i = 0; i < N; i++) {
    double s = 0.0;
    for (long j = 0; j < N; j++) s += a(j, i) * v[j];
    out[i] = s;
  }
}

static void atav(const double *v, double *out, double *tmp) { av(v, tmp); atv(tmp, out); }

int main(void) {
  double *u = malloc(N * sizeof(double)), *v = malloc(N * sizeof(double)), *t = malloc(N * sizeof(double));
  for (int i = 0; i < N; i++) u[i] = 1.0;
  for (int k = 0; k < 10; k++) { atav(u, v, t); atav(v, u, t); }
  double vbv = 0.0, vv = 0.0;
  for (int i = 0; i < N; i++) { vbv += u[i] * v[i]; vv += v[i] * v[i]; }
  printf("%lld\n", (long long)floor(sqrt(vbv / vv) * 1000000000.0 + 0.5));
  return 0;
}
