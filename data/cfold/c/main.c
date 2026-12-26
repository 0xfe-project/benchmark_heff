// cfold: the Perceus paper's cfold benchmark.  An expression tree
//   data Expr = Var Int | Val Int | Add Expr Expr | Mul Expr Expr
// made by mk(D, 1) (mk(0, v) = v == 0 ? Var 1 : Val v, else
// Add (mk(n-1, v+1)) (mk(n-1, max(v-1, 0)))), evaluated (Var as 0); then
// reassociated (the sums and products made right-leaning chains), constant
// folded bottom up, and evaluated again.  Prints both values.  The chains
// are 2^D long and every pass recurses down them, so the work runs in a
// thread with a large stack.  malloc'd nodes; each pass consumes its tree,
// rebuilding a node it takes apart in place (as Perceus reuses it) and
// freeing the ones it drops.
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>

#define D 21

enum { VAR, VAL, ADD, MUL };
typedef struct E { int tag; long v; struct E *l, *r; } E;

static E *leaf(int tag, long v) {
  E *e = malloc(sizeof(E));
  e->tag = tag; e->v = v; e->l = e->r = NULL;
  return e;
}

static E *bin(int tag, E *l, E *r) {
  E *e = malloc(sizeof(E));
  e->tag = tag; e->v = 0; e->l = l; e->r = r;
  return e;
}

static E *mk(int n, long v) {
  if (n == 0) return v == 0 ? leaf(VAR, 1) : leaf(VAL, v);
  E *l = mk(n - 1, v + 1);
  return bin(ADD, l, mk(n - 1, v - 1 > 0 ? v - 1 : 0));
}

// (append_add for ADD, append_mul for MUL)
static E *append(int tag, E *e0, E *e3) {
  if (e0->tag == tag) { e0->r = append(tag, e0->r, e3); return e0; }
  return bin(tag, e0, e3);
}

static E *reassoc(E *e) {
  if (e->tag == ADD || e->tag == MUL) {
    E *l = reassoc(e->l), *r = reassoc(e->r);
    int tag = e->tag;
    free(e);
    return append(tag, l, r);
  }
  return e;
}

static long op(int tag, long a, long b) { return tag == ADD ? a + b : a * b; }

static E *cfold(E *e) {
  if (e->tag != ADD && e->tag != MUL) return e;
  E *a = cfold(e->l), *b = cfold(e->r);
  if (a->tag == VAL) {
    if (b->tag == VAL) {                                     // (Val a, Val b)
      a->v = op(e->tag, a->v, b->v);
      free(b); free(e);
      return a;
    }
    if (b->tag == e->tag && b->r->tag == VAL) {              // (Val a, Op e (Val b))
      E *x = b->l, *vb = b->r;
      a->v = op(e->tag, a->v, vb->v);
      free(vb); free(e);
      b->l = a; b->r = x;
      return b;
    }
    if (b->tag == e->tag && b->l->tag == VAL) {              // (Val a, Op (Val b) e)
      E *vb = b->l;
      a->v = op(e->tag, a->v, vb->v);
      free(vb); free(e);
      b->l = a;
      return b;
    }
  }
  e->l = a; e->r = b;
  return e;
}

static long eval(const E *e) {
  switch (e->tag) {
  case VAR: return 0;
  case VAL: return e->v;
  case ADD: return eval(e->l) + eval(e->r);
  default: return eval(e->l) * eval(e->r);
  }
}

static void *work(void *arg) {
  (void)arg;
  E *e = mk(D, 1);
  printf("%ld\n", eval(e));
  printf("%ld\n", eval(cfold(reassoc(e))));
  return NULL;
}

int main(void) {
  pthread_attr_t a;
  pthread_t t;
  pthread_attr_init(&a);
  pthread_attr_setstacksize(&a, (size_t)4 << 30);
  pthread_create(&t, &a, work, NULL);
  pthread_join(t, NULL);
  return 0;
}
