// int64_tree: an unbalanced binary search tree of int64_t keys, malloc'd
// nodes, inserted into in place.  Wrapping arithmetic on uint64_t.
#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

#define COUNT 1000000

typedef struct Node { struct Node *l, *r; int64_t k; } Node;

static int64_t next(int64_t x) { return (int64_t)((uint64_t)x * 6364136223846793005ULL + 1442695040888963407ULL); }

static void insert(Node **t, int64_t k) {
  while (*t) {
    if (k < (*t)->k) t = &(*t)->l;
    else if ((*t)->k < k) t = &(*t)->r;
    else return;
  }
  Node *n = malloc(sizeof(Node));
  n->l = n->r = NULL; n->k = k;
  *t = n;
}

static int member(const Node *t, int64_t k) {
  while (t) {
    if (k < t->k) t = t->l;
    else if (t->k < k) t = t->r;
    else return 1;
  }
  return 0;
}

static uint64_t sum(uint64_t acc, const Node *t) {
  while (t) {
    acc = sum(acc, t->l) + (uint64_t)t->k;
    t = t->r;
  }
  return acc;
}

static long found(const Node *t, int64_t x) {
  long n = 0;
  for (int i = 0; i < COUNT; i++) { x = next(x); if (member(t, x)) n++; }
  return n;
}

int main(void) {
  Node *t = NULL;
  int64_t x = 1;
  for (int i = 0; i < COUNT; i++) { x = next(x); insert(&t, x); }
  long hits = found(t, 1) + found(t, 2);
  printf("check %ld %" PRId64 "\n", hits, (int64_t)sum(0, t));
  return 0;
}
