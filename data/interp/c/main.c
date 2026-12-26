// interp: a tree-walking interpreter of a small functional language
// (numbers, variables, +, -, <, if, one-parameter lambdas, application,
// letrec of a function), environments as linked (name, value, next) cells
// searched by name (strcmp), closures capturing them; runs fib 30 and
// tak 22 16 8 (curried: each partial application a closure).  The AST is
// tagged structs; cells and closures are reference counted (malloc/free),
// as a C interpreter keeps them.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef enum { NUM, VAR, ADD, SUB, LT, IF, LAM, APP, LETREC } Tag;

typedef struct Expr {
  Tag tag;
  long n;
  const char *name, *param;          // VAR: name; LAM: param; LETREC: name (the function) and param
  struct Expr *a, *b, *c;            // operands; LAM: a body; LETREC: a body, b the rest
} Expr;

typedef struct Clo Clo;
typedef struct { Clo *c; long n; } Value;  // c NULL: a number
typedef struct Env { int rc; const char *name; Value v; struct Env *next; } Env;
struct Clo { int rc; int rec; const char *fname, *param; Expr *body; Env *env; };

static Expr *mk(Tag t) { Expr *e = calloc(1, sizeof(Expr)); e->tag = t; return e; }
static Expr *num(long n) { Expr *e = mk(NUM); e->n = n; return e; }
static Expr *var(const char *s) { Expr *e = mk(VAR); e->name = s; return e; }
static Expr *bin(Tag t, Expr *a, Expr *b) { Expr *e = mk(t); e->a = a; e->b = b; return e; }
static Expr *iff(Expr *c, Expr *t, Expr *f) { Expr *e = mk(IF); e->a = c; e->b = t; e->c = f; return e; }
static Expr *lam(const char *p, Expr *body) { Expr *e = mk(LAM); e->param = p; e->a = body; return e; }
static Expr *letrec(const char *f, const char *p, Expr *body, Expr *rest) { Expr *e = mk(LETREC); e->name = f; e->param = p; e->a = body; e->b = rest; return e; }

static void release_env(Env *e);

static void retain(Value v) { if (v.c) v.c->rc++; }
static void release(Value v) {
  if (v.c && --v.c->rc == 0) { release_env(v.c->env); free(v.c); }
}
static void release_env(Env *e) {
  while (e && --e->rc == 0) {
    Env *next = e->next;
    release(e->v);
    free(e);
    e = next;
  }
}

// (a cell in front of `next`, which it takes over; v is taken over too)
static Env *cons(const char *name, Value v, Env *next) {
  Env *e = malloc(sizeof(Env));
  *e = (Env){1, name, v, next};
  return e;
}

static Value lookup(Env *env, const char *name) {
  for (; env; env = env->next)
    if (strcmp(env->name, name) == 0) { retain(env->v); return env->v; }
  fprintf(stderr, "unbound %s\n", name);
  exit(1);
}

static Value number(long n) { return (Value){NULL, n}; }

// (eval gives its caller the value it owns; env is borrowed)
static Value eval(Expr *e, Env *env) {
  switch (e->tag) {
    case NUM: return number(e->n);
    case VAR: return lookup(env, e->name);
    case ADD: return number(eval(e->a, env).n + eval(e->b, env).n);
    case SUB: return number(eval(e->a, env).n - eval(e->b, env).n);
    case LT: { long a = eval(e->a, env).n; return number(a < eval(e->b, env).n); }
    case IF: return eval(e->a, env).n != 0 ? eval(e->b, env) : eval(e->c, env);
    case LAM: {
      Clo *c = malloc(sizeof(Clo));
      *c = (Clo){1, 0, NULL, e->param, e->a, env};
      if (env) env->rc++;
      return (Value){c, 0};
    }
    case APP: {
      Value f = eval(e->a, env), a = eval(e->b, env);
      Clo *c = f.c;
      if (c->env) c->env->rc++;
      Env *inner = c->rec ? cons(c->param, a, cons(c->fname, f, c->env)) : cons(c->param, a, c->env);
      Value r = eval(c->body, inner);
      if (!c->rec) release(f);
      release_env(inner);
      return r;
    }
    case LETREC: {
      Clo *c = malloc(sizeof(Clo));
      *c = (Clo){1, 1, e->name, e->param, e->a, env};
      if (env) env->rc++;
      if (env) env->rc++;
      Env *inner = cons(e->name, (Value){c, 0}, env);
      Value r = eval(e->b, inner);
      release_env(inner);
      return r;
    }
  }
  return number(0);
}

static Expr *app(Expr *f, Expr *a) { return bin(APP, f, a); }
static Expr *app3(Expr *f, Expr *a, Expr *b, Expr *c) { return app(app(app(f, a), b), c); }

int main(void) {
  Expr *fib = letrec("fib", "n",
    iff(bin(LT, var("n"), num(2)), var("n"),
        bin(ADD, app(var("fib"), bin(SUB, var("n"), num(1))), app(var("fib"), bin(SUB, var("n"), num(2))))),
    app(var("fib"), num(30)));
  Expr *takbody = iff(bin(LT, var("y"), var("x")),
    app3(var("tak"), app3(var("tak"), bin(SUB, var("x"), num(1)), var("y"), var("z")),
                     app3(var("tak"), bin(SUB, var("y"), num(1)), var("z"), var("x")),
                     app3(var("tak"), bin(SUB, var("z"), num(1)), var("x"), var("y"))),
    var("z"));
  Expr *tak = letrec("tak", "x", lam("y", lam("z", takbody)), app3(var("tak"), num(22), num(16), num(8)));
  printf("fib %ld\n", eval(fib, NULL).n);
  printf("tak %ld\n", eval(tak, NULL).n);
  return 0;
}
