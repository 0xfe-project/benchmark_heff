// dynarray: a growable array of longs, grown by realloc to twice its
// capacity when full (from 0, no presizing).  N pushes of
// i * 2654435761 % 1000003; a prefix sum mod 1000003 in place; N reads at
// x % len (x MINSTD from 7); pops until N/2 are left.
#include <stdio.h>
#include <stdlib.h>
#define N 20000000L

typedef struct { long *data; long len, cap; } Vec;

static void push(Vec *v, long x) {
  if (v->len == v->cap) {
    v->cap = v->cap ? v->cap * 2 : 4;
    v->data = realloc(v->data, v->cap * sizeof(long));
  }
  v->data[v->len++] = x;
}

static long pop(Vec *v) { return v->data[--v->len]; }

int main(void) {
  Vec a = {NULL, 0, 0};
  for (long i = 0; i < N; i++) push(&a, i * 2654435761L % 1000003);
  for (long i = 1; i < a.len; i++) a.data[i] = (a.data[i] + a.data[i - 1]) % 1000003;
  long x = 7, reads = 0;
  for (long i = 0; i < N; i++) { x = x * 48271 % 2147483647; reads += a.data[x % a.len]; }
  long popped = 0;
  while (a.len > N / 2) popped += pop(&a);
  printf("len %ld\nreads %ld\npopped %ld\nlast %ld\n", a.len, reads, popped, a.data[a.len - 1]);
  return 0;
}
