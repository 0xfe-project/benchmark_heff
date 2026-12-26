// opt_floats: an optional double and an either-of-int64-or-double as
// small tagged structs returned by value (no heap), taken apart at once.
// Wrapping arithmetic on uint64_t; -ffp-contract=off.
#include <inttypes.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>

#define STEPS 50000000LL

typedef struct { int just; double f; } Maybe;
typedef struct { int left; int64_t n; double f; } Either;

static int64_t next(int64_t x) { return (int64_t)((uint64_t)x * 6364136223846793005ULL + 1442695040888963407ULL); }

static Maybe ratio(int64_t i) {
  if (i % 7 == 0) return (Maybe){0, 0.0};
  return (Maybe){1, (double)(i % 1000) / (double)(i % 7)};
}

static Either pick(int64_t x, int64_t i) {
  if (i % 3 == 0) return (Either){1, x, 0.0};
  return (Either){0, 0, (double)(i % 512) * 0.25};
}

int main(void) {
  int64_t x = 1, ints = 0, nothings = 0;
  double floats = 0.0;
  for (int64_t i = 0; i < STEPS; i++) {
    x = next(x);
    Either e = pick(x, i);
    Maybe m = ratio(i);
    if (e.left) ints ^= e.n;
    floats = floats + (m.just ? m.f : 0.0);
    if (!e.left) floats = floats + e.f;
    if (!m.just) nothings++;
  }
  printf("check %" PRId64 " %lld %" PRId64 "\n", ints, (long long)floor(floats), nothings);
  return 0;
}
