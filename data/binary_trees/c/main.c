// binary_trees: malloc / free per node, one thread.
#include <stdio.h>
#include <stdlib.h>
#define MAXDEPTH 18
typedef struct T { struct T *l, *r; } T;
static T *make(int d) {
  T *t = malloc(sizeof(T));
  if (d == 0) { t->l = t->r = NULL; } else { t->l = make(d - 1); t->r = make(d - 1); }
  return t;
}
static long check(T *t) { return t->l ? 1 + check(t->l) + check(t->r) : 1; }
static void drop(T *t) { if (t->l) { drop(t->l); drop(t->r); } free(t); }
int main(void) {
  int max = MAXDEPTH;
  T *s = make(max + 1);
  printf("stretch tree of depth %d\t check: %ld\n", max + 1, check(s));
  drop(s);
  T *longlived = make(max);
  for (int d = 4; d <= max; d += 2) {
    long iters = 1L << (max - d + 4), c = 0;
    for (long i = 0; i < iters; i++) { T *t = make(d); c += check(t); drop(t); }
    printf("%ld\t trees of depth %d\t check: %ld\n", iters, d, c);
  }
  printf("long lived tree of depth %d\t check: %ld\n", max, check(longlived));
  return 0;
}
