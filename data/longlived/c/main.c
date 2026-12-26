// longlived: a heap of many small long-lived objects: 1M records (id, a
// name string of its own, a score) live for the whole run, and 10 passes
// each replace every record by a new one (the same id and name, the score
// rehashed) -- 10M records made and dropped while the 1M others live
// (malloc for each new one, free for the one it replaces).  Prints the
// count, the names' total length and the scores' sum.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define N 1000000
#define PASSES 10

typedef struct { long id; char *name; long score; } Rec;

int main(void) {
  Rec **recs = malloc(N * sizeof(Rec *));
  long x = 42;
  for (long i = 0; i < N; i++) {
    x = x * 48271 % 2147483647;
    char buf[24];
    int n = snprintf(buf, sizeof buf, "item%ld", i);
    Rec *r = malloc(sizeof(Rec));
    *r = (Rec){i, memcpy(malloc((size_t)n + 1), buf, (size_t)n + 1), x % 1000};
    recs[i] = r;
  }
  for (long p = 0; p < PASSES; p++)
    for (long i = 0; i < N; i++) {
      Rec *old = recs[i], *r = malloc(sizeof(Rec));
      *r = (Rec){old->id, old->name, (old->score * 31 + i + p) % 1000003};
      recs[i] = r;
      free(old);
    }
  long names = 0, sum = 0;
  for (long i = 0; i < N; i++) { names += (long)strlen(recs[i]->name); sum += recs[i]->score; }
  printf("records %d names %ld checksum %ld\n", N, names, sum);
  return 0;
}
