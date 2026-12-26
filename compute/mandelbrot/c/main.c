// mandelbrot: the escape time of each point of a SIZE x SIZE grid over
// [-1.5, 0.5] x [-1, 1], at most MAXITER iterations of z = z^2 + c while
// |z|^2 <= 4, on double; prints the sum of the iteration counts.  Built
// with -ffp-contract=off: a fused multiply-add would change some counts.
#include <stdio.h>

#define SIZE 1600
#define MAXITER 200

static int escape(double cr, double ci) {
  double zr = 0.0, zi = 0.0, tr = 0.0, ti = 0.0;
  int i = 0;
  while (i < MAXITER && tr + ti <= 4.0) {
    zi = 2.0 * zr * zi + ci;
    zr = tr - ti + cr;
    tr = zr * zr;
    ti = zi * zi;
    i++;
  }
  return i;
}

int main(void) {
  long long acc = 0;
  for (int y = 0; y < SIZE; y++) {
    double ci = 2.0 * (double)y / (double)SIZE - 1.0;
    for (int x = 0; x < SIZE; x++) {
      double cr = 2.0 * (double)x / (double)SIZE - 1.5;
      acc += escape(cr, ci);
    }
  }
  printf("%lld\n", acc);
  return 0;
}
