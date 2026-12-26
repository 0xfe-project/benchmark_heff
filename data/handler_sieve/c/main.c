// handler_sieve: the sum of the primes below N, each prime found adding a
// test in front of the others: a chain of closures (a function pointer and
// an environment struct), newest first, test_p(e) = e % p != 0 && test_old(e),
// the base always true.  Each candidate is asked of the newest test.
#include <stdio.h>
#include <stdlib.h>
#define N 40000L
typedef struct Test Test;
struct Test {
  int (*fn)(const Test *self, long e);
  long p;
  const Test *old;
};
static int base_fn(const Test *self, long e) { (void)self; (void)e; return 1; }
static int prime_fn(const Test *self, long e) {
  return e % self->p != 0 && self->old->fn(self->old, e);
}
int main(void) {
  Test *base = malloc(sizeof(Test));
  base->fn = base_fn; base->p = 0; base->old = NULL;
  const Test *test = base;
  long a = 0;
  for (long i = 2; i < N; i++) {
    if (test->fn(test, i)) {
      Test *t = malloc(sizeof(Test));
      t->fn = prime_fn; t->p = i; t->old = test;
      test = t;
      a += i;
    }
  }
  printf("%ld\n", a);
  return 0;
}
