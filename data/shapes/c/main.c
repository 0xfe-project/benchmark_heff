// shapes: an array of tagged structs, measured and rescaled in place.
// -ffp-contract=off keeps every product rounded, as heff's are.
#include <math.h>
#include <stdio.h>
#include <stdlib.h>

#define COUNT 1000
#define PASSES 100000

enum { CIRCLE, RECT, TRI };
typedef struct { int kind; double a, b, c; } Shape;

static const double pi = 3.141592653589793;

static double area(const Shape *s) {
  switch (s->kind) {
  case CIRCLE: return pi * s->a * s->a;
  case RECT: return s->a * s->b;
  default: {
    double h = (s->a + s->b + s->c) * 0.5;
    return sqrt(h * (h - s->a) * (h - s->b) * (h - s->c));
  }
  }
}

static double perimeter(const Shape *s) {
  switch (s->kind) {
  case CIRCLE: return 2.0 * pi * s->a;
  case RECT: return 2.0 * (s->a + s->b);
  default: return s->a + s->b + s->c;
  }
}

static void scale(Shape *s, double f) {
  switch (s->kind) {
  case CIRCLE: s->a *= f; break;
  case RECT: s->a *= f; s->b *= f; break;
  default: s->a *= f; s->b *= f; s->c *= f; break;
  }
}

int main(void) {
  Shape *ss = malloc(COUNT * sizeof(Shape));
  for (int k = 0; k < COUNT; k++) {
    if (k % 3 == 0) ss[k] = (Shape){CIRCLE, 1.0 + (double)(k % 17) * 0.25, 0, 0};
    else if (k % 3 == 1) ss[k] = (Shape){RECT, 1.0 + (double)(k % 13) * 0.5, 2.0 + (double)(k % 7) * 0.25, 0};
    else {
      double t = (double)(k % 5) * 0.5;
      ss[k] = (Shape){TRI, 3.0 + t, 4.0 + t, 5.0 + t};
    }
  }
  double acc = 0.0;
  for (int p = 0; p < PASSES; p++) {
    for (int k = 0; k < COUNT; k++) {
      acc = acc + area(&ss[k]);
      acc = acc + perimeter(&ss[k]);
    }
    double f = p % 2 == 0 ? 1.25 : 0.8;
    for (int k = 0; k < COUNT; k++) scale(&ss[k], f);
  }
  printf("check %lld\n", (long long)floor(acc));
  free(ss);
  return 0;
}
