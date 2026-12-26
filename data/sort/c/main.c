// sort: the library's sort (qsort) of 1M ints, 300k strings ("s" and a
// number, by bytes, strcmp) and 500k records (by key, then id descending),
// all drawn from one MINSTD stream (x = x * 48271 % 2147483647, from 42).
// Each sorted sequence's checksum: the sum of (rank + 1) * value mod 1e9+7
// (a string's value its number, a record's its id).
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define NI 1000000
#define NS 300000
#define NR 500000
#define M 1000000007LL

typedef struct { int key, id; } Rec;

static long long x = 42;
static long long next(void) { return x = x * 48271 % 2147483647; }

static int cmpint(const void *a, const void *b) { int p = *(const int *)a, q = *(const int *)b; return (p > q) - (p < q); }
static int cmpstr(const void *a, const void *b) { return strcmp(*(char *const *)a, *(char *const *)b); }
static int cmprec(const void *a, const void *b) {
  const Rec *p = a, *q = b;
  if (p->key != q->key) return p->key < q->key ? -1 : 1;
  return (p->id < q->id) - (p->id > q->id);
}

int main(void) {
  int *ints = malloc(NI * sizeof(int));
  for (int i = 0; i < NI; i++) ints[i] = (int)next();
  char **strs = malloc(NS * sizeof(char *));
  for (int i = 0; i < NS; i++) {
    char buf[24];
    int n = snprintf(buf, sizeof buf, "s%lld", next());
    strs[i] = memcpy(malloc(n + 1), buf, n + 1);
  }
  Rec *recs = malloc(NR * sizeof(Rec));
  for (int i = 0; i < NR; i++) recs[i] = (Rec){(int)(next() % 1000), i};
  qsort(ints, NI, sizeof(int), cmpint);
  qsort(strs, NS, sizeof(char *), cmpstr);
  qsort(recs, NR, sizeof(Rec), cmprec);
  long long ci = 0, cs = 0, cr = 0;
  for (long long i = 0; i < NI; i++) ci = (ci + (i + 1) * ints[i]) % M;
  for (long long i = 0; i < NS; i++) cs = (cs + (i + 1) * atoll(strs[i] + 1)) % M;
  for (long long i = 0; i < NR; i++) cr = (cr + (i + 1) * recs[i].id) % M;
  printf("ints %lld\nstrings %lld\nrecords %lld\n", ci, cs, cr);
  return 0;
}
