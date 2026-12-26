// int64-bits: xorshift64 stream, SWAR popcount and bit reversal by hand
// (no builtins), STEPS values.  Prints the sum of the counts and a hash of
// the reversals (h = h * 31 ^ reverse(x)).
#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>

#define STEPS 125000000LL

static uint64_t xorshift(uint64_t x) {
  x ^= x << 13;
  x ^= x >> 7;
  x ^= x << 17;
  return x;
}

static uint64_t popcount(uint64_t x) {
  uint64_t a = x - ((x >> 1) & 0x5555555555555555ULL);
  uint64_t b = (a & 0x3333333333333333ULL) + ((a >> 2) & 0x3333333333333333ULL);
  uint64_t c = (b + (b >> 4)) & 0x0F0F0F0F0F0F0F0FULL;
  return (c * 0x0101010101010101ULL) >> 56;
}

static uint64_t reverse(uint64_t x) {
  x = ((x >> 1) & 0x5555555555555555ULL) | ((x & 0x5555555555555555ULL) << 1);
  x = ((x >> 2) & 0x3333333333333333ULL) | ((x & 0x3333333333333333ULL) << 2);
  x = ((x >> 4) & 0x0F0F0F0F0F0F0F0FULL) | ((x & 0x0F0F0F0F0F0F0F0FULL) << 4);
  x = ((x >> 8) & 0x00FF00FF00FF00FFULL) | ((x & 0x00FF00FF00FF00FFULL) << 8);
  x = ((x >> 16) & 0x0000FFFF0000FFFFULL) | ((x & 0x0000FFFF0000FFFFULL) << 16);
  return (x >> 32) | (x << 32);
}

int main(void) {
  uint64_t x = 88172645463325252ULL, pop = 0, h = 0;
  for (long long n = STEPS; n > 0; n--) {
    x = xorshift(x);
    pop += popcount(x);
    h = (h * 31) ^ reverse(x);
  }
  printf("%" PRIu64 " %" PRIu64 "\n", pop, h);
  return 0;
}
