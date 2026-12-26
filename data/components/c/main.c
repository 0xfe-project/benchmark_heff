// components: a pipeline of K components of six kinds behind one
// interface, T ticks of a MINSTD value pushed through it.  A component
// is a C "object": a struct whose first field is its step function
// pointer, followed by its own state; each malloc'd.  The two closures
// (Threshold's onFire, capturing the one shared Stats and a; Map's f,
// capturing a and b) are a function pointer plus an environment pointer.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

#define K 1000
#define T 100000
#define M 1000003

static int64_t seed = 11;
static int64_t next(void) { return seed = seed * 48271 % 2147483647; }

typedef struct { int64_t fired, fired_sum; } Stats;

typedef struct Component Component;
struct Component { int64_t (*step)(Component *self, int64_t x); };

typedef struct { void (*code)(void *env, int64_t x); void *env; } Sink;      // (Int) -> Void
typedef struct { int64_t (*code)(void *env, int64_t v); void *env; } Func;   // (Int) -> Int

typedef struct { Component base; int64_t n; } Counter;
typedef struct { Component base; int64_t a; } Scale;
typedef struct { Component base; int64_t acc; } Accumulate;
typedef struct { Component base; int64_t limit; Sink on_fire; } Threshold;
typedef struct { Component base; int64_t ring[4]; int pos; } Delay;
typedef struct { Component base; Func f; } Map;

static int64_t counter_step(Component *self, int64_t x) {
  Counter *c = (Counter *)self;
  c->n += 1;
  return (x + c->n) % M;
}

static int64_t scale_step(Component *self, int64_t x) {
  return x * ((Scale *)self)->a % M;
}

static int64_t accumulate_step(Component *self, int64_t x) {
  Accumulate *c = (Accumulate *)self;
  c->acc = (c->acc + x) % M;
  return c->acc;
}

static int64_t threshold_step(Component *self, int64_t x) {
  Threshold *c = (Threshold *)self;
  if (x > c->limit) c->on_fire.code(c->on_fire.env, x);
  return x;
}

static int64_t delay_step(Component *self, int64_t x) {
  Delay *c = (Delay *)self;
  int64_t out = c->ring[c->pos];
  c->ring[c->pos] = x;
  c->pos = (c->pos + 1) % 4;
  return out;
}

static int64_t map_step(Component *self, int64_t x) {
  Map *c = (Map *)self;
  return c->f.code(c->f.env, x);
}

// onFire's environment: the shared stats and this component's a
typedef struct { Stats *stats; int64_t a; } FireEnv;
static void fire_code(void *env, int64_t x) {
  FireEnv *e = env;
  e->stats->fired += 1;
  e->stats->fired_sum = (e->stats->fired_sum + x * e->a) % M;
}

// f's environment: a and b
typedef struct { int64_t a, b; } AffineEnv;
static int64_t affine_code(void *env, int64_t v) {
  AffineEnv *e = env;
  return (v * e->a + e->b) % M;
}

static Component *make(Stats *stats) {
  int64_t r = next();
  int64_t kind = r % 6, a = r / 6 % 1000 + 1, b = r / 6000 % 1000;
  switch (kind) {
  case 0: {
    Counter *c = malloc(sizeof *c);
    c->base.step = counter_step; c->n = 0;
    return &c->base;
  }
  case 1: {
    Scale *c = malloc(sizeof *c);
    c->base.step = scale_step; c->a = a;
    return &c->base;
  }
  case 2: {
    Accumulate *c = malloc(sizeof *c);
    c->base.step = accumulate_step; c->acc = 0;
    return &c->base;
  }
  case 3: {
    FireEnv *e = malloc(sizeof *e);
    e->stats = stats; e->a = a;
    Threshold *c = malloc(sizeof *c);
    c->base.step = threshold_step; c->limit = a * 1000;
    c->on_fire.code = fire_code; c->on_fire.env = e;
    return &c->base;
  }
  case 4: {
    Delay *c = calloc(1, sizeof *c);
    c->base.step = delay_step;
    return &c->base;
  }
  default: {
    AffineEnv *e = malloc(sizeof *e);
    e->a = a; e->b = b;
    Map *c = malloc(sizeof *c);
    c->base.step = map_step;
    c->f.code = affine_code; c->f.env = e;
    return &c->base;
  }
  }
}

int main(void) {
  Stats *stats = calloc(1, sizeof *stats);
  static Component *pipeline[K];
  for (int j = 0; j < K; j++) pipeline[j] = make(stats);
  int64_t total = 0;
  for (int t = 0; t < T; t++) {
    int64_t x = next() % M;
    for (int j = 0; j < K; j++) x = pipeline[j]->step(pipeline[j], x);
    total = (total + x) % M;
  }
  printf("total %lld\nfired %lld\nfiredsum %lld\n", (long long)total,
         (long long)stats->fired, (long long)stats->fired_sum);
  return 0;
}
