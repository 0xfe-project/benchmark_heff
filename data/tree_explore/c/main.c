// tree_explore: every root-to-leaf path of a tree of depth N (its subtrees
// shared, `make n = Node t n t` with t = make (n-1)) walked depth first,
// left (true) first, the direct version of the choose/get/put program: at
// each node the state s becomes operator(s, v), not restored when the walk
// backtracks; a leaf gives the state, and each node maps what its subtree
// gave by operator(v, x).  The results are collected into one array (each
// node mapping its subtree's range in place); its maximum is the state the
// next of 10 rounds starts from.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

#define N 21

typedef struct Node { const struct Node *l; int64_t v; const struct Node *r; } Node;   // NULL is a Leaf

static int64_t operator_(int64_t x, int64_t y) { return llabs(x - 503 * y + 37) % 1009; }

static const Node *make(int64_t n) {
  if (n == 0) return NULL;
  const Node *t = make(n - 1);
  Node *node = malloc(sizeof *node);
  node->l = t; node->v = n; node->r = t;
  return node;
}

typedef struct { int64_t *a; size_t len, cap; } Vec;

static void push(Vec *out, int64_t x) {
  if (out->len == out->cap) {
    out->cap = out->cap ? out->cap * 2 : 16;
    out->a = realloc(out->a, out->cap * sizeof *out->a);
  }
  out->a[out->len++] = x;
}

static int64_t state;

static void explore(const Node *t, Vec *out) {
  if (!t) { push(out, state); return; }
  for (int b = 1; b >= 0; b--) {
    size_t start = out->len;
    state = operator_(state, t->v);
    explore(b ? t->l : t->r, out);
    for (size_t i = start; i < out->len; i++) out->a[i] = operator_(t->v, out->a[i]);
  }
}

int main(void) {
  const Node *tree = make(N);
  state = 0;
  for (int round = 0; round < 10; round++) {
    Vec out = {0};
    explore(tree, &out);
    int64_t m = out.a[0];
    for (size_t i = 1; i < out.len; i++) if (out.a[i] > m) m = out.a[i];
    state = m;
    free(out.a);
  }
  printf("%lld\n", (long long)state);
  return 0;
}
