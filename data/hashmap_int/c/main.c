// hashmap_int: a hand-written open-addressing hash table, long keys and
// values: linear probing, deleted slots left as tombstones, the table
// doubled (and the tombstones dropped) when more than 3/4 of it is used.
// x runs through MINSTD from 42; N times m[x % 2N] = i, N lookups of
// x % 2N (hits, the sum of the values found), N/2 deletes of x % 2N.
#include <stdio.h>
#include <stdlib.h>
#define N 4000000L
#define EMPTY (-1L)
#define TOMB (-2L)

typedef struct { long *keys, *vals; long cap, size, used; } Map;

static unsigned long hash(long k) { return (unsigned long)k * 0x9E3779B97F4A7C15UL; }

static void init(Map *m, long cap) {
  m->cap = cap; m->size = m->used = 0;
  m->keys = malloc(cap * sizeof(long)); m->vals = malloc(cap * sizeof(long));
  for (long i = 0; i < cap; i++) m->keys[i] = EMPTY;
}

static long slot(const Map *m, long k) {  // where k is, or -1
  long mask = m->cap - 1, i = (long)(hash(k) >> 20) & mask;
  for (;;) {
    long q = m->keys[i];
    if (q == k) return i;
    if (q == EMPTY) return -1;
    i = (i + 1) & mask;
  }
}

static void put(Map *m, long k, long v);

static void grow(Map *m) {
  long *ok = m->keys, *ov = m->vals, oc = m->cap;
  init(m, oc * 2);
  for (long i = 0; i < oc; i++) if (ok[i] >= 0) put(m, ok[i], ov[i]);
  free(ok); free(ov);
}

static void put(Map *m, long k, long v) {
  long mask = m->cap - 1, i = (long)(hash(k) >> 20) & mask, tomb = -1;
  for (;;) {
    long q = m->keys[i];
    if (q == k) { m->vals[i] = v; return; }
    if (q == EMPTY) break;
    if (q == TOMB && tomb < 0) tomb = i;
    i = (i + 1) & mask;
  }
  if (tomb >= 0) i = tomb; else m->used++;
  m->keys[i] = k; m->vals[i] = v; m->size++;
  if (m->used * 4 > m->cap * 3) grow(m);
}

static int del(Map *m, long k) {
  long i = slot(m, k);
  if (i < 0) return 0;
  m->keys[i] = TOMB; m->size--;
  return 1;
}

int main(void) {
  Map m; init(&m, 16);
  long x = 42;
  for (long i = 0; i < N; i++) { x = x * 48271 % 2147483647; put(&m, x % (2 * N), i); }
  long size1 = m.size, hits = 0, sum = 0, deleted = 0;
  for (long i = 0; i < N; i++) {
    x = x * 48271 % 2147483647;
    long s = slot(&m, x % (2 * N));
    if (s >= 0) { hits++; sum += m.vals[s]; }
  }
  for (long i = 0; i < N / 2; i++) {
    x = x * 48271 % 2147483647;
    deleted += del(&m, x % (2 * N));
  }
  printf("size %ld\nhits %ld\nsum %ld\ndeleted %ld\nleft %ld\n", size1, hits, sum, deleted, m.size);
  return 0;
}
