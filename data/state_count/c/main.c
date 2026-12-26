// state_count: the state is a local variable.
#include <stdio.h>
#define N 80000000L
int main(void) {
  long s = 1;
  for (long i = 0; i < N; i++) s = (s * 31 + i) % 1000003;
  printf("state %ld\n", s);
  return 0;
}
