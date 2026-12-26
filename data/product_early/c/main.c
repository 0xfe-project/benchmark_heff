// product_early: the product of a list [N, N-1, ..., 1, 0] (a cons list,
// built once) by non-tail recursion, abandoned at the 0: done(0) is an error
// code returned up through every frame, the value in an out parameter.
// R times, each answer plus r summed.
#include <stdio.h>
#include <stdlib.h>
#define N 10000L
#define R 10000L
typedef struct Cons { long head; struct Cons *tail; } Cons;
// 0: a product in *out; 1: done, its value in *out
__attribute__((noinline)) static int product(const Cons *xs, long *out) {
  if (xs == NULL) { *out = 1; return 0; }
  if (xs->head == 0) { *out = 0; return 1; }
  long p;
  if (product(xs->tail, &p)) { *out = p; return 1; }
  *out = xs->head * p;
  return 0;
}
int main(void) {
  Cons *xs = NULL;
  for (long i = 0; i <= N; i++) {
    Cons *c = malloc(sizeof(Cons));
    c->head = i; c->tail = xs; xs = c;
  }
  long total = 0;
  for (long r = 0; r < R; r++) {
    long v;
    product(xs, &v);
    total += v + r;
  }
  printf("%ld\n", total);
  return 0;
}
