// exn_loop: an error code returned, the value through a pointer.
#include <stdio.h>
#define N 200000000L
__attribute__((noinline)) static int validate(long i, long *out) {
  if (i % 3 == 0) { *out = i % 7; return 1; }   // failed: *out is the error
  *out = i % 1000; return 0;
}
int main(void) {
  long acc = 0;
  for (long i = 0; i < N; i++) {
    long v;
    if (validate(i, &v)) v = 0 - v;
    acc += v;
  }
  printf("sum %ld\n", acc);
  return 0;
}
