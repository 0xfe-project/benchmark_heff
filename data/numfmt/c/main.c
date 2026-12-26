// numfmt: 1M integers and 1M floats formatted into one text, each on a
// line: the integers x - 1073741823 (signed decimal), the floats
// ((x % 2000001) - 1000000) / 64 with six decimals ("%.6f"; each exact in
// binary and in six decimals, so no rounding is asked of any formatter),
// x drawn from MINSTD (x = x * 48271 % 2147483647, from 42), an integer
// and then a float each step; prints the text's length and byte sum.
#include <stdio.h>
#include <stdlib.h>

#define N 1000000

int main(void) {
  size_t cap = 1 << 20, n = 0;
  char *out = malloc(cap);
  long long x = 42;
  for (int i = 0; i < N; i++) {
    if (n + 64 > cap) out = realloc(out, cap *= 2);
    x = x * 48271 % 2147483647;
    n += (size_t)snprintf(out + n, 64, "%lld\n", x - 1073741823);
    x = x * 48271 % 2147483647;
    n += (size_t)snprintf(out + n, 64, "%.6f\n", (double)(x % 2000001 - 1000000) / 64.0);
  }
  long long sum = 0;
  for (size_t i = 0; i < n; i++) sum += (unsigned char)out[i];
  printf("numbers %d bytes %zu sum %lld\n", 2 * N, n, sum);
  return 0;
}
