// int64-mix: an LCG and a xorshift, all 64 bits used (heff issue #39's mix).
// Arithmetic on uint64_t so that wrapping is defined; the shift right is
// arithmetic, as heff's Int64 shiftR is.
#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>

#define STEPS 200000000LL

static int64_t mix(int64_t x, int64_t acc, int64_t n) {
  while (n > 0) {
    int64_t y = (int64_t)((uint64_t)x * 6364136223846793005ULL + 1442695040888963407ULL);
    acc ^= y >> 29;
    x = y;
    n--;
  }
  return (int64_t)((uint64_t)x + (uint64_t)acc);
}

int main(void) {
  printf("%" PRId64 "\n", mix(1, 0, STEPS));
  return 0;
}
