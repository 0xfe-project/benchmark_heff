// resume_nontail: what the handler does after each resumption, written
// direct: run(i) = if i == 0 then 10 else operator(i, run(i - 1)), plain
// non-tail recursion N deep; R runs of it, at depths N + r % 7, summed.
#include <stdio.h>
#define N 10000L
#define R 20000L
static long operator_(long x, long y) {
  long d = x - 503 * y + 37;
  if (d < 0) d = -d;
  return d % 1009;
}
__attribute__((noinline)) static long run(long i) {
  if (i == 0) return 10;
  return operator_(i, run(i - 1));
}
int main(void) {
  long total = 0;
  for (long r = 0; r < R; r++) total += run(N + r % 7);
  printf("%ld\n", total);
  return 0;
}
