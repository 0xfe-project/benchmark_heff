// handler_stack: the reader, the writer and the state are a context
// struct passed by pointer; the exception an error code returned.
#include <stdio.h>
#define N 30000000L
typedef struct { long k; long state; long told; } Ctx;
__attribute__((noinline)) static int guarded(long s2, long *out) {
  if (s2 % 13 == 0) { *out = s2; return 1; }
  *out = 1; return 0;
}
__attribute__((noinline)) static long step(Ctx *c, long i) {
  long k = c->k, s = c->state;
  long s2 = (s * k + i) % 1000003;
  c->state = s2;
  if (s2 % 10 == 0) c->told += s2;
  long r;
  if (guarded(s2, &r)) r = 0 - r % 5;
  return r;
}
int main(void) {
  Ctx c = { 7, 1, 0 };
  long acc = 0;
  for (long i = 0; i < N; i++) acc += step(&c, i);
  printf("acc %ld\nstate %ld\ntold %ld\n", acc, c.state, c.told);
  return 0;
}
