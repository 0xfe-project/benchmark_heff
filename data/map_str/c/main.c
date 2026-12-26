// map_str: a mutable AVL tree (recursive insert), keys "k<decimal>" (strcmp).
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#define N 1000000L

typedef struct T { char *k; long v; int h; struct T *l, *r; } T;
static int H(T *t) { return t ? t->h : 0; }
static void upd(T *t) { int a = H(t->l), b = H(t->r); t->h = 1 + (a > b ? a : b); }
static T *rotR(T *y) { T *x = y->l; y->l = x->r; x->r = y; upd(y); upd(x); return x; }
static T *rotL(T *x) { T *y = x->r; x->r = y->l; y->l = x; upd(x); upd(y); return y; }
static T *bal(T *t) {
  upd(t);
  int b = H(t->l) - H(t->r);
  if (b > 1) { if (H(t->l->l) < H(t->l->r)) t->l = rotL(t->l); return rotR(t); }
  if (b < -1) { if (H(t->r->r) < H(t->r->l)) t->r = rotR(t->r); return rotL(t); }
  return t;
}
static long size = 0;
static T *insert(T *t, const char *k, long v) {
  if (!t) { t = malloc(sizeof(T)); t->k = strdup(k); t->v = v; t->h = 1; t->l = t->r = NULL; size++; return t; }
  int c = strcmp(k, t->k);
  if (c < 0) t->l = insert(t->l, k, v);
  else if (c > 0) t->r = insert(t->r, k, v);
  else { t->v = v; return t; }
  return bal(t);
}
static T *lookup(T *t, const char *k) {
  while (t) { int c = strcmp(k, t->k); if (c < 0) t = t->l; else if (c > 0) t = t->r; else return t; }
  return NULL;
}
int main(void) {
  T *m = NULL; long x = 42; char key[32];
  for (long i = 0; i < N; i++) {
    x = x * 48271 % 2147483647;
    snprintf(key, sizeof key, "k%ld", x % (2 * N));
    m = insert(m, key, i);
  }
  long hits = 0, sum = 0;
  for (long i = 0; i < N; i++) {
    x = x * 48271 % 2147483647;
    snprintf(key, sizeof key, "k%ld", x % (2 * N));
    T *f = lookup(m, key);
    if (f) { hits++; sum += f->v; }
  }
  printf("size %ld\nhits %ld\nsum %ld\n", size, hits, sum);
  return 0;
}
