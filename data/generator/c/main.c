// generator: each generator a state machine (a struct and its next()).
#include <stdio.h>
#define N 80000000L
typedef struct { long i; } Squares;
typedef struct { long i, x; } Randoms;
__attribute__((noinline)) static int sq_next(Squares *g, long *v) {
  if (g->i >= N) return 0;
  *v = (g->i * g->i) % 1000; g->i++; return 1;
}
__attribute__((noinline)) static int rn_next(Randoms *g, long *v) {
  if (g->i >= N) return 0;
  g->x = g->x * 48271 % 2147483647; *v = g->x % 1000; g->i++; return 1;
}
int main(void) {
  Squares a = { 0 }; Randoms b = { 0, 42 };
  long sum = 0, above = 0, x, y;
  while (sq_next(&a, &x) && rn_next(&b, &y)) { sum += x * y; if (x > y) above++; }
  printf("sum %ld\nabove %ld\n", sum, above);
  return 0;
}
