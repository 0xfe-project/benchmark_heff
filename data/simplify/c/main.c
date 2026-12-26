// simplify: random expression trees (constants, x, +, -, *, negation;
// drawn from MINSTD, x = x * 48271 % 2147483647 from 42), each one's
// derivative by x (raw, sharing its subtrees), then that simplified bottom
// up by rewriting (constant folding mod 1000003, x+0, x*1, x*0, --x); the
// sizes of the three and the simplified one's value at x = 3 summed over
// the trees.  Nodes are tagged structs, shared, reference counted
// (malloc/free) as a C program would keep a DAG.
#include <stdio.h>
#include <stdlib.h>

#define M 1000003
#define TREES 3000
#define DEPTH 14

typedef enum { CONST, VAR, ADD, SUB, MUL, NEG } Tag;
typedef struct E { int rc; Tag tag; long c; struct E *a, *b; } E;

static long seed = 42;
static long next(void) { return seed = seed * 48271 % 2147483647; }

static E *share(E *e) { e->rc++; return e; }
static void drop(E *e) {
  if (--e->rc) return;
  if (e->a) drop(e->a);
  if (e->b) drop(e->b);
  free(e);
}

// (a node that takes over a and b)
static E *mk(Tag t, long c, E *a, E *b) {
  E *e = malloc(sizeof(E));
  *e = (E){1, t, c, a, b};
  return e;
}

static E *gen(int d) {
  long x = next();
  if (d == 0 || x % 6 == 0) {
    long y = next();
    return y % 3 == 0 ? mk(VAR, 0, NULL, NULL) : mk(CONST, y % 10, NULL, NULL);
  }
  int op = (int)(x % 4);
  if (op == 0) return mk(NEG, 0, gen(d - 1), NULL);
  E *a = gen(d - 1);
  E *b = gen(d - 1);
  return mk(op == 1 ? ADD : op == 2 ? SUB : MUL, 0, a, b);
}

static E *deriv(E *e) {
  switch (e->tag) {
    case CONST: return mk(CONST, 0, NULL, NULL);
    case VAR: return mk(CONST, 1, NULL, NULL);
    case ADD: return mk(ADD, 0, deriv(e->a), deriv(e->b));
    case SUB: return mk(SUB, 0, deriv(e->a), deriv(e->b));
    case MUL: return mk(ADD, 0, mk(MUL, 0, deriv(e->a), share(e->b)), mk(MUL, 0, share(e->a), deriv(e->b)));
    case NEG: return mk(NEG, 0, deriv(e->a), NULL);
  }
  return NULL;
}

static int is(E *e, long c) { return e->tag == CONST && e->c == c; }

// (smart constructors: they take over a and b)
static E *add(E *a, E *b) {
  if (a->tag == CONST && b->tag == CONST) { E *r = mk(CONST, (a->c + b->c) % M, NULL, NULL); drop(a); drop(b); return r; }
  if (is(a, 0)) { drop(a); return b; }
  if (is(b, 0)) { drop(b); return a; }
  return mk(ADD, 0, a, b);
}

static E *sub(E *a, E *b) {
  if (a->tag == CONST && b->tag == CONST) { E *r = mk(CONST, ((a->c - b->c) % M + M) % M, NULL, NULL); drop(a); drop(b); return r; }
  if (is(b, 0)) { drop(b); return a; }
  return mk(SUB, 0, a, b);
}

static E *mul(E *a, E *b) {
  if (a->tag == CONST && b->tag == CONST) { E *r = mk(CONST, a->c * b->c % M, NULL, NULL); drop(a); drop(b); return r; }
  if (is(a, 0) || is(b, 0)) { drop(a); drop(b); return mk(CONST, 0, NULL, NULL); }
  if (is(a, 1)) { drop(a); return b; }
  if (is(b, 1)) { drop(b); return a; }
  return mk(MUL, 0, a, b);
}

static E *neg(E *a) {
  if (a->tag == CONST) { E *r = mk(CONST, (M - a->c) % M, NULL, NULL); drop(a); return r; }
  if (a->tag == NEG) { E *r = share(a->a); drop(a); return r; }
  return mk(NEG, 0, a, NULL);
}

static E *simplify(E *e) {
  switch (e->tag) {
    case ADD: return add(simplify(e->a), simplify(e->b));
    case SUB: return sub(simplify(e->a), simplify(e->b));
    case MUL: return mul(simplify(e->a), simplify(e->b));
    case NEG: return neg(simplify(e->a));
    default: return share(e);
  }
}

static long size(E *e) { return 1 + (e->a ? size(e->a) : 0) + (e->b ? size(e->b) : 0); }

static long value(E *e) {
  switch (e->tag) {
    case CONST: return e->c;
    case VAR: return 3;
    case ADD: return (value(e->a) + value(e->b)) % M;
    case SUB: return ((value(e->a) - value(e->b)) % M + M) % M;
    case MUL: return value(e->a) * value(e->b) % M;
    case NEG: return (M - value(e->a)) % M;
  }
  return 0;
}

int main(void) {
  long se = 0, sd = 0, ss = 0, ev = 0;
  for (int t = 0; t < TREES; t++) {
    E *e = gen(DEPTH), *d = deriv(e), *s = simplify(d);
    se += size(e);
    sd += size(d);
    ss += size(s);
    ev = (ev + value(s)) % M;
    drop(s);
    drop(d);
    drop(e);
  }
  printf("trees %d sizes %ld %ld %ld eval %ld\n", TREES, se, sd, ss, ev);
  return 0;
}
