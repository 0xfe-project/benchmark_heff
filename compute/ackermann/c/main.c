// ackermann: Ackermann's function A(3, 10) by its plain recursion (deep:
// some 8000 frames, 44M calls).
#include <stdio.h>

static long ack(long m, long n) {
  if (m == 0) return n + 1;
  if (n == 0) return ack(m - 1, 1);
  return ack(m - 1, ack(m, n - 1));
}

int main(void) {
  printf("ack(3,10) = %ld\n", ack(3, 10));
  return 0;
}
