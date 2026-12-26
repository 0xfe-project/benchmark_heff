// rbtree: the Perceus paper's rbtree benchmark.  A red-black tree (Okasaki's
// insertion, as Koka's rbtree.kk writes it: ins with balance-left and
// balance-right, the root set black when it was red) from int keys to
// bools: the keys N-1, N-2, .., 0 inserted in that order, the value of key
// k being k % 10 == 0; then the nodes holding True counted by a fold.
// The tree is never shared, so each node matched is rebuilt in place (as
// Perceus reuses it): malloc'd nodes, none freed before the exit.
#include <stdio.h>
#include <stdlib.h>

#define N 4200000

enum { RED, BLACK };
typedef struct T { struct T *l, *r; long k; char c, v; } T;

static T *node(char c, T *l, long k, char v, T *r) {
  T *t = malloc(sizeof(T));
  t->c = c; t->l = l; t->k = k; t->v = v; t->r = r;
  return t;
}

static int is_red(const T *t) { return t && t->c == RED; }

// (the new left side `l` of the black node `t`, which keeps its key,
// value and right side)
static T *balance_left(T *l, T *t) {
  if (l->l && l->l->c == RED) {
    // Node(Red, Node(Black, lx, kx, vx, rx), ky, vy, Node(Black, ry, k, v, r))
    T *ll = l->l;
    ll->c = BLACK;
    t->l = l->r; t->c = BLACK;
    l->r = t; l->c = RED;
    return l;
  }
  if (l->r && l->r->c == RED) {
    // Node(Red, Node(Black, ly, ky, vy, lx), kx, vx, Node(Black, rx, k, v, r))
    T *lr = l->r;
    l->r = lr->l; l->c = BLACK;
    t->l = lr->r; t->c = BLACK;
    lr->l = l; lr->r = t; lr->c = RED;
    return lr;
  }
  // Node(Black, Node(Red, lx, kx, vx, rx), k, v, r)
  l->c = RED;
  t->l = l; t->c = BLACK;
  return t;
}

// (the new right side `r` of the black node `t`)
static T *balance_right(T *t, T *r) {
  if (r->l && r->l->c == RED) {
    // Node(Red, Node(Black, l, k, v, lx), kx, vx, Node(Black, rx, ky, vy, ry))
    T *rl = r->l;
    t->r = rl->l; t->c = BLACK;
    r->l = rl->r; r->c = BLACK;
    rl->l = t; rl->r = r; rl->c = RED;
    return rl;
  }
  if (r->r && r->r->c == RED) {
    // Node(Red, Node(Black, l, k, v, lx), kx, vx, Node(Black, ly, ky, vy, ry))
    T *rr = r->r;
    t->r = r->l; t->c = BLACK;
    rr->c = BLACK;
    r->l = t; r->c = RED;
    return r;
  }
  // Node(Black, l, k, v, Node(Red, lx, kx, vx, rx))
  r->c = RED;
  t->r = r; t->c = BLACK;
  return t;
}

static T *ins(T *t, long k, char v) {
  if (!t) return node(RED, NULL, k, v, NULL);
  if (t->c == RED) {
    if (k < t->k) t->l = ins(t->l, k, v);
    else if (k == t->k) t->v = v;
    else t->r = ins(t->r, k, v);
    return t;
  }
  if (k < t->k) {
    if (is_red(t->l)) return balance_left(ins(t->l, k, v), t);
    t->l = ins(t->l, k, v);
    return t;
  }
  if (k == t->k) { t->v = v; return t; }
  if (is_red(t->r)) return balance_right(t, ins(t->r, k, v));
  t->r = ins(t->r, k, v);
  return t;
}

static T *insert(T *t, long k, char v) {
  if (is_red(t)) {
    t = ins(t, k, v);
    t->c = BLACK;
    return t;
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

int main(void) {
  T *t = NULL;
  for (long k = N - 1; k >= 0; k--) t = insert(t, k, k % 10 == 0);
  printf("%ld\n", count(t, 0));
  return 0;
}
