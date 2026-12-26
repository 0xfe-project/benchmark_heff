// mandelbrot-f32: mandelbrot's escape times on float (single precision)
// over a SIZE x SIZE grid of [-1.5, 0.5] x [-1, 1], at most MAXITER
// iterations; prints the sum of the iteration counts.  Built with
// -ffp-contract=off: a fused multiply-add would change some counts.
#include <stdio.h>

#define SIZE 1600
#define MAXITER 200

static int escape(float cr, float ci) {
  float zr = 0.0f, zi = 0.0f, tr = 0.0f, ti = 0.0f;
  int i = 0;
  while (i < MAXITER && tr + ti <= 4.0f) {
    zi = 2.0f * zr * zi + ci;
    zr = tr - ti + cr;
    tr = zr * zr;
    ti = zi * zi;
    i++;
  }
  return i;
}

static float coord(int k, float off) { return 2.0f * (float)k / (float)SIZE - off; }

int main(void) {
  long long acc = 0;
  for (int y = 0; y < SIZE; y++) {
    float ci = coord(y, 1.0f);
    for (int x = 0; x < SIZE; x++) acc += escape(coord(x, 1.5f), ci);
  }
  printf("%lld\n", acc);
  return 0;
}
