// persistent_map: a persistent (immutable, path-copying) AVL map from int
// to int, written here: 300k inserts of MINSTD keys x % 1M (x = x * 48271
// % 2147483647, from 42), the version kept, then 150k deletes; 300k more
// keys looked up in both versions.  Prints both sizes, both hit counts and
// the sum of the last version's values.  Versions share their nodes, so
// none is freed (C has no collector): they come from a bump arena.
#include <stdio.h>
#include <stdlib.h>

#define N 300000

typedef struct T { long k, v; int h; const struct T *l, *r; } T;

static char *arena, *arena_end;

static T *alloc(void) {
  if (arena + sizeof(T) > arena_end) { arena = malloc(1 << 24); arena_end = arena + (1 << 24); }
  T *t = (T *)arena;
  arena += sizeof(T);
  return t;
}

static int height(const T *t) { return t ? t->h : 0; }

static const T *node(const T *l, long k, long v, const T *r) {
  T *t = alloc();
  int hl = height(l), hr = height(r);
  *t = (T){k, v, (hl > hr ? hl : hr) + 1, l, r};
  return t;
}

static const T *bal(const T *l, long k, long v, const T *r) {
  int hl = height(l), hr = height(r);
  if (hl > hr + 1) {
    if (height(l->l) >= height(l->r)) return node(l->l, l->k, l->v, node(l->r, k, v, r));
    return node(node(l->l, l->k, l->v, l->r->l), l->r->k, l->r->v, node(l->r->r, k, v, r));
  }
  if (hr > hl + 1) {
    if (height(r->r) >= height(r->l)) return node(node(l, k, v, r->l), r->k, r->v, r->r);
    return node(node(l, k, v, r->l->l), r->l->k, r->l->v, node(r->l->r, r->k, r->v, r->r));
  }
  return node(l, k, v, r);
}

static const T *insert(const T *t, long k, long v) {
  if (!t) return node(NULL, k, v, NULL);
  if (k < t->k) return bal(insert(t->l, k, v), t->k, t->v, t->r);
  if (k > t->k) return bal(t->l, t->k, t->v, insert(t->r, k, v));
  return node(t->l, k, v, t->r);
}

static const T *remove_min(const T *t) {
  if (!t->l) return t->r;
  return bal(remove_min(t->l), t->k, t->v, t->r);
}

static const T *delete(const T *t, long k) {
  if (!t) return t;
  if (k < t->k) return bal(delete(t->l, k), t->k, t->v, t->r);
  if (k > t->k) return bal(t->l, t->k, t->v, delete(t->r, k));
  if (!t->l) return t->r;
  if (!t->r) return t->l;
  const T *m = t->r;
  while (m->l) m = m->l;
  return bal(t->l, m->k, m->v, remove_min(t->r));
}

static int member(const T *t, long k) {
  while (t) {
    if (k < t->k) t = t->l;
    else if (k > t->k) t = t->r;
    else return 1;
  }
  return 0;
}

static void fold(const T *t, long *size, long *sum) {
  while (t) { fold(t->l, size, sum); ++*size; *sum += t->v; t = t->r; }
}

int main(void) {
  long x = 42;
  const T *m = NULL;
  for (long i = 0; i < N; i++) { x = x * 48271 % 2147483647; m = insert(m, x % 1000000, i); }
  const T *v1 = m;
  for (long i = 0; i < N / 2; i++) { x = x * 48271 % 2147483647; m = delete(m, x % 1000000); }
  long h1 = 0, h2 = 0;
  for (long i = 0; i < N; i++) {
    x = x * 48271 % 2147483647;
    h1 += member(v1, x % 1000000);
    h2 += member(m, x % 1000000);
  }
  long s1 = 0, t1 = 0, s2 = 0, t2 = 0;
  fold(v1, &s1, &t1);
  fold(m, &s2, &t2);
  printf("size1 %ld size2 %ld hits1 %ld hits2 %ld sum %ld\n", s1, s2, h1, h2, t2);
  return 0;
}
