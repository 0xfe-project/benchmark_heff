// int-int64-mixed: an int counter hashed into an int64 (FNV-1a style,
// h = (h ^ i) * prime), bits of the hash added back to an int sum.
// heff's Int is unbounded; here a 64-bit integer, which the sum never
// outgrows.
#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>

#define STEPS 200000000LL

int main(void) {
  int64_t h = -3750763034362895579LL, acc = 0;
  for (int64_t i = 0; i < STEPS; i++) {
    h = (int64_t)(((uint64_t)h ^ (uint64_t)i) * 1099511628211ULL);
    int64_t lo = (h >> 20) & 1023;
    acc = acc + lo + i % 7;
  }
  printf("%" PRId64 " %" PRId64 "\n", acc, h);
  return 0;
}
