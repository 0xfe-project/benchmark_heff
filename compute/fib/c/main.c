// fib: the doubly recursive Fibonacci, fib N.
#include <stdint.h>
#include <stdio.h>

#define N 40

static int64_t fib(int64_t k) { return k < 2 ? k : fib(k - 1) + fib(k - 2); }

int main(void) {
  printf("%lld\n", (long long)fib(N));
  return 0;
}
