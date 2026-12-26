// rbtree_ck: the Perceus paper's rbtree-ck benchmark.  rbtree's red-black
// tree (Okasaki's insertion, as Koka's rbtree.kk writes it) from int keys
// to bools, the keys N-1, N-2, .., 0 inserted in that order (the value of
// key k is k % 10 == 0), but every FREQ-th tree made (the 0th, the
// FREQ-th, ..) kept in a list, newest first, so the old versions share
// nodes with the new ones and none can be updated in place.  Prints the
// list's length, then the count of True values in its head (the newest
// kept) and in its last (the oldest).  Path copying; versions share their
// nodes, so none is freed (C has no collector): they come from a bump arena.
#include <stdio.h>
#include <stdlib.h>

#define N 1000000
#define FREQ 10

enum { RED, BLACK };
// (an int key: a node is 24 bytes, the arena the smaller)
typedef struct T { const struct T *l, *r; int k; char c, v; } T;

static char *arena, *arena_end;

static const T *node(char c, const T *l, long k, char v, const T *r) {
  if (arena + sizeof(T) > arena_end) { arena = malloc(1 << 24); arena_end = arena + (1 << 24); }
  T *t = (T *)arena;
  arena += sizeof(T);
  *t = (T){l, r, k, c, v};
  return t;
}

static int is_red(const T *t) { return t && t->c == RED; }

static const T *balance_left(const T *l, long k, char v, const T *r) {
  if (l->l && l->l->c == RED) {
    const T *x = l->l;
    return node(RED, node(BLACK, x->l, x->k, x->v, x->r), l->k, l->v, node(BLACK, l->r, k, v, r));
  }
  if (l->r && l->r->c == RED) {
    const T *x = l->r;
    return node(RED, node(BLACK, l->l, l->k, l->v, x->l), x->k, x->v, node(BLACK, x->r, k, v, r));
  }
  return node(BLACK, node(RED, l->l, l->k, l->v, l->r), k, v, r);
}

static const T *balance_right(const T *l, long k, char v, const T *r) {
  if (r->l && r->l->c == RED) {
    const T *x = r->l;
    return node(RED, node(BLACK, l, k, v, x->l), x->k, x->v, node(BLACK, x->r, r->k, r->v, r->r));
  }
  if (r->r && r->r->c == RED) {
    const T *y = r->r;
    return node(RED, node(BLACK, l, k, v, r->l), r->k, r->v, node(BLACK, y->l, y->k, y->v, y->r));
  }
  return node(BLACK, l, k, v, node(RED, r->l, r->k, r->v, r->r));
}

static const T *ins(const T *t, long k, char v) {
  if (!t) return node(RED, NULL, k, v, NULL);
  if (t->c == RED) {
    if (k < t->k) return node(RED, ins(t->l, k, v), t->k, t->v, t->r);
    if (k == t->k) return node(RED, t->l, k, v, t->r);
    return node(RED, t->l, t->k, t->v, ins(t->r, k, v));
  }
  if (k < t->k) {
    if (is_red(t->l)) return balance_left(ins(t->l, k, v), t->k, t->v, t->r);
    return node(BLACK, ins(t->l, k, v), t->k, t->v, t->r);
  }
  if (k == t->k) return node(BLACK, t->l, k, v, t->r);
  if (is_red(t->r)) return balance_right(t->l, t->k, t->v, ins(t->r, k, v));
  return node(BLACK, t->l, t->k, t->v, ins(t->r, k, v));
}

static const T *insert(const T *t, long k, char v) {
  if (is_red(t)) {
    const T *u = ins(t, k, v);
    return node(BLACK, u->l, u->k, u->v, u->r);
  }
  return ins(t, k, v);
}

static long count(const T *t, long acc) {
  while (t) {
    acc = count(t->l, acc) + (t->v ? 1 : 0);
    t = t->r;
  }
  return acc;
}

typedef struct L { const T *t; const struct L *next; } L;

int main(void) {
  const T *t = NULL;
  const L *kept = NULL;
  for (long i = 0; i < N; i++) {
    long k = N - 1 - i;
    t = insert(t, k, k % 10 == 0);
    if (i % FREQ == 0) {
      L *c = malloc(sizeof(L));
      c->t = t; c->next = kept;
      kept = c;
    }
  }
  long len = 0;
  const L *last = kept;
  for (const L *c = kept; c; c = c->next) { len++; last = c; }
  printf("%ld\n%ld\n%ld\n", len, count(kept->t, 0), count(last->t, 0));
  return 0;
}
