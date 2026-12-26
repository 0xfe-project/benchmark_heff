// closures: R rounds; each makes K fresh closures
//   f_j(v) = (v * (j % 7 + 1) + j + r) % 1000003,
// threads x through them (indirect calls), composes them into one
// g = f_{K-1} . ... . f_0 (closures capturing closures) and adds g(r)
// to the total.  A closure is a function pointer and a malloc'd
// environment struct; each round's are freed at its end.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

#define K 1000
#define R 20000
#define M 1000003

typedef struct Closure Closure;
typedef int64_t (*Code)(Closure *self, int64_t v);
struct Closure { Code code; };

typedef struct { Closure base; int64_t j, r; } Affine;     // f_j
typedef struct { Closure base; Closure *f, *g; } Compose;  // \v -> f(g(v))

static int64_t identity_code(Closure *self, int64_t v) { (void)self; return v; }
static Closure identity = { identity_code };

static int64_t affine_code(Closure *self, int64_t v) {
  Affine *a = (Affine *)self;
  return (v * (a->j % 7 + 1) + a->j + a->r) % M;
}

static int64_t compose_code(Closure *self, int64_t v) {
  Compose *c = (Compose *)self;
  return c->f->code(c->f, c->g->code(c->g, v));
}

static Closure *affine(int64_t j, int64_t r) {
  Affine *a = malloc(sizeof *a);
  a->base.code = affine_code; a->j = j; a->r = r;
  return &a->base;
}

static Closure *compose(Closure *f, Closure *g) {
  Compose *c = malloc(sizeof *c);
  c->base.code = compose_code; c->f = f; c->g = g;
  return &c->base;
}

int main(void) {
  static Closure *fs[K], *gs[K];
  int64_t x = 1, total = 0;
  for (int64_t r = 0; r < R; r++) {
    for (int64_t j = 0; j < K; j++) fs[j] = affine(j, r);
    for (int j = 0; j < K; j++) x = fs[j]->code(fs[j], x);
    Closure *g = &identity;
    for (int j = 0; j < K; j++) g = gs[j] = compose(fs[j], g);
    total = (total + g->code(g, r)) % M;
    for (int j = 0; j < K; j++) { free(fs[j]); free(gs[j]); }
  }
  printf("x %lld\ntotal %lld\n", (long long)x, (long long)total);
  return 0;
}
