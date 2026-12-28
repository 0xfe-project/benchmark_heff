#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

enum { SIZE = 1000, ROUNDS = 1000, MODULUS = 1000003 };

typedef enum { REQUIRED, STRONG_PREFERRED, PREFERRED, STRONG_DEFAULT, NORMAL, WEAK_DEFAULT, WEAKEST } Strength;
typedef enum { NONE, FORWARD, BACKWARD } Direction;
typedef enum { STAY, EDIT, EQUALITY, SCALE } Kind;

typedef struct Constraint Constraint;
typedef struct Variable Variable;

typedef struct {
  Constraint **items;
  size_t count, capacity;
} Constraints;

struct Variable {
  int64_t value;
  Constraints constraints;
  Constraint *determined_by;
  int64_t mark;
  Strength walk;
  bool stay;
};

struct Constraint {
  Kind kind;
  Strength strength;
  Direction direction;
  Variable *first, *second, *scale, *offset;
};

typedef struct {
  int64_t mark;
} Planner;

static void die(const char *message) {
  fprintf(stderr, "%s\n", message);
  exit(1);
}

static void push(Constraints *list, Constraint *c) {
  if (list->count == list->capacity) {
    list->capacity = list->capacity ? list->capacity * 2 : 4;
    list->items = realloc(list->items, list->capacity * sizeof *list->items);
    if (!list->items) die("out of memory");
  }
  list->items[list->count++] = c;
}

static void discard(Constraints *list, Constraint *c) {
  size_t i = list->count;
  while (list->items[--i] != c) {
  }
  for (; i + 1 < list->count; i++) list->items[i] = list->items[i + 1];
  list->count--;
}

static Variable *variable(int64_t value) {
  Variable *v = calloc(1, sizeof *v);
  if (!v) die("out of memory");
  v->value = value;
  v->walk = WEAKEST;
  v->stay = true;
  return v;
}

static void free_variable(Variable *v) {
  free(v->constraints.items);
  free(v);
}

static bool stronger(Strength a, Strength b) { return a < b; }
static Strength weakest(Strength a, Strength b) { return a > b ? a : b; }

static bool is_unary(const Constraint *c) { return c->kind == STAY || c->kind == EDIT; }
static bool is_satisfied(const Constraint *c) { return c->direction != NONE; }

static Variable *input(const Constraint *c) { return c->direction == FORWARD ? c->first : c->second; }
static Variable *output(const Constraint *c) {
  return is_unary(c) || c->direction == BACKWARD ? c->first : c->second;
}

static void connect(Constraint *c) {
  push(&c->first->constraints, c);
  if (c->second) push(&c->second->constraints, c);
  if (c->scale) push(&c->scale->constraints, c);
  if (c->offset) push(&c->offset->constraints, c);
  c->direction = NONE;
}

static void disconnect(Constraint *c) {
  discard(&c->first->constraints, c);
  if (c->second) discard(&c->second->constraints, c);
  if (c->scale) discard(&c->scale->constraints, c);
  if (c->offset) discard(&c->offset->constraints, c);
  c->direction = NONE;
}

static void choose_method(Constraint *c, int64_t mark) {
  Variable *a = c->first, *b = c->second;
  if (is_unary(c))
    c->direction = a->mark != mark && stronger(c->strength, a->walk) ? FORWARD : NONE;
  else if (a->mark == mark)
    c->direction = b->mark != mark && stronger(c->strength, b->walk) ? FORWARD : NONE;
  else if (b->mark == mark)
    c->direction = stronger(c->strength, a->walk) ? BACKWARD : NONE;
  else if (stronger(b->walk, a->walk))
    c->direction = stronger(c->strength, a->walk) ? BACKWARD : NONE;
  else
    c->direction = stronger(c->strength, b->walk) ? FORWARD : NONE;
}

static void mark_inputs(Constraint *c, int64_t mark) {
  switch (c->kind) {
  case STAY:
  case EDIT: break;
  case SCALE:
    c->scale->mark = mark;
    c->offset->mark = mark;
    input(c)->mark = mark;
    break;
  case EQUALITY: input(c)->mark = mark; break;
  }
}

static bool inputs_known(const Constraint *c, int64_t mark) {
  if (is_unary(c)) return true;
  Variable *in = input(c);
  return in->mark == mark || in->stay || !in->determined_by;
}

static void execute(Constraint *c) {
  switch (c->kind) {
  case STAY:
  case EDIT: break;
  case EQUALITY: output(c)->value = input(c)->value; break;
  case SCALE:
    if (c->direction == FORWARD)
      c->second->value = c->first->value * c->scale->value + c->offset->value;
    else
      c->first->value = (c->second->value - c->offset->value) / c->scale->value;
    break;
  }
}

static void recalculate(Constraint *c) {
  Variable *out = output(c);
  switch (c->kind) {
  case STAY:
  case EDIT:
    out->walk = c->strength;
    out->stay = c->kind == STAY;
    break;
  case EQUALITY:
    out->walk = weakest(c->strength, input(c)->walk);
    out->stay = input(c)->stay;
    break;
  case SCALE:
    out->walk = weakest(c->strength, input(c)->walk);
    out->stay = input(c)->stay && c->scale->stay && c->offset->stay;
    break;
  }
  if (out->stay) execute(c);
}

static void add_consumers(const Variable *v, Constraints *todo) {
  for (size_t i = v->constraints.count; i-- > 0;) {
    Constraint *c = v->constraints.items[i];
    if (c != v->determined_by && is_satisfied(c)) push(todo, c);
  }
}

static void add_propagate(Constraint *c, int64_t mark) {
  Constraints todo = {0};
  push(&todo, c);
  while (todo.count) {
    Constraint *d = todo.items[--todo.count];
    if (output(d)->mark == mark) die("cycle encountered");
    recalculate(d);
    add_consumers(output(d), &todo);
  }
  free(todo.items);
}

static Constraint *satisfy(Constraint *c, int64_t mark) {
  choose_method(c, mark);
  if (!is_satisfied(c)) {
    if (c->strength == REQUIRED) die("could not satisfy a required constraint");
    return NULL;
  }
  mark_inputs(c, mark);
  Variable *out = output(c);
  Constraint *overridden = out->determined_by;
  if (overridden) overridden->direction = NONE;
  out->determined_by = c;
  add_propagate(c, mark);
  out->mark = mark;
  return overridden;
}

static void incremental_add(Planner *p, Constraint *c) {
  int64_t mark = ++p->mark;
  while (c) c = satisfy(c, mark);
}

static Constraints remove_propagate_from(Variable *out) {
  Constraints unsatisfied = {0}, todo = {0};
  out->determined_by = NULL;
  out->walk = WEAKEST;
  out->stay = true;
  Variable *v = out;
  for (;;) {
    for (size_t i = v->constraints.count; i-- > 0;)
      if (!is_satisfied(v->constraints.items[i])) push(&unsatisfied, v->constraints.items[i]);
    add_consumers(v, &todo);
    if (!todo.count) break;
    Constraint *c = todo.items[--todo.count];
    recalculate(c);
    v = output(c);
  }
  free(todo.items);
  return unsatisfied;
}

static Constraint *add_constraint(Planner *p, Constraint made) {
  Constraint *c = malloc(sizeof *c);
  if (!c) die("out of memory");
  *c = made;
  connect(c);
  incremental_add(p, c);
  return c;
}

static void destroy_constraint(Planner *p, Constraint *c) {
  if (is_satisfied(c)) {
    Variable *out = output(c);
    disconnect(c);
    Constraints unsatisfied = remove_propagate_from(out);
    for (Strength s = REQUIRED; s < WEAKEST; s++)
      for (size_t i = unsatisfied.count; i-- > 0;)
        if (unsatisfied.items[i]->strength == s) incremental_add(p, unsatisfied.items[i]);
    free(unsatisfied.items);
  } else {
    disconnect(c);
  }
  free(c);
}

static Constraints extract_plan(Planner *p, Constraint *edit) {
  Constraints plan = {0}, todo = {0};
  int64_t mark = ++p->mark;
  if (edit->kind == EDIT && is_satisfied(edit)) push(&todo, edit);
  while (todo.count) {
    Constraint *c = todo.items[--todo.count];
    if (output(c)->mark != mark && inputs_known(c, mark)) {
      push(&plan, c);
      output(c)->mark = mark;
      add_consumers(output(c), &todo);
    }
  }
  free(todo.items);
  return plan;
}

static void execute_plan(const Constraints *plan) {
  for (size_t i = 0; i < plan->count; i++) execute(plan->items[i]);
}

static int64_t mix(int64_t hash, int64_t value) { return (hash * 31 + value) % MODULUS; }

static int64_t chain_test(int64_t n, int64_t round, int64_t hash) {
  Planner planner = {0};
  Variable **variables = malloc((n + 1) * sizeof *variables);
  Constraint **equalities = malloc(n * sizeof *equalities);
  for (int64_t i = 0; i <= n; i++) variables[i] = variable(0);
  for (int64_t i = 0; i < n; i++)
    equalities[i] = add_constraint(&planner, (Constraint){.kind = EQUALITY, .strength = REQUIRED, .first = variables[i], .second = variables[i + 1]});
  Variable *first = variables[0], *last = variables[n];
  Constraint *stay = add_constraint(&planner, (Constraint){.kind = STAY, .strength = STRONG_DEFAULT, .first = last});
  Constraint *edit = add_constraint(&planner, (Constraint){.kind = EDIT, .strength = PREFERRED, .first = first});
  Constraints plan = extract_plan(&planner, edit);
  for (int64_t i = 0; i < 100; i++) {
    first->value = i + round;
    execute_plan(&plan);
    if (last->value != i + round) die("chain test failed");
    hash = mix(hash, last->value);
  }
  free(plan.items);
  destroy_constraint(&planner, edit);
  free(stay);
  for (int64_t i = 0; i < n; i++) free(equalities[i]);
  for (int64_t i = 0; i <= n; i++) free_variable(variables[i]);
  free(equalities);
  free(variables);
  return hash;
}

static void change(Planner *p, Variable *v, int64_t value) {
  Constraint *edit = add_constraint(p, (Constraint){.kind = EDIT, .strength = PREFERRED, .first = v});
  Constraints plan = extract_plan(p, edit);
  for (int i = 0; i < 10; i++) {
    v->value = value;
    execute_plan(&plan);
  }
  free(plan.items);
  destroy_constraint(p, edit);
}

static int64_t check_all(Variable **sources, Variable **targets, int64_t n, int64_t scale, int64_t offset, int64_t hash) {
  for (int64_t i = 0; i < n; i++) {
    if (targets[i]->value != sources[i]->value * scale + offset) die("projection test failed");
    hash = mix(hash, targets[i]->value);
  }
  return hash;
}

static int64_t projection_test(int64_t n, int64_t round, int64_t hash) {
  Planner planner = {0};
  Variable *scale = variable(10), *offset = variable(1000);
  Variable **sources = malloc(n * sizeof *sources), **targets = malloc(n * sizeof *targets);
  Constraint **constraints = malloc(2 * n * sizeof *constraints);
  for (int64_t i = 0; i < n; i++) {
    sources[i] = variable(i);
    targets[i] = variable(i);
    constraints[2 * i] = add_constraint(&planner, (Constraint){.kind = STAY, .strength = NORMAL, .first = sources[i]});
    constraints[2 * i + 1] = add_constraint(&planner, (Constraint){.kind = SCALE, .strength = REQUIRED, .first = sources[i], .second = targets[i], .scale = scale, .offset = offset});
  }
  Variable *source = sources[n - 1], *target = targets[n - 1];
  change(&planner, source, 17 + round);
  if (target->value != (17 + round) * 10 + 1000) die("projection 1 failed");
  hash = mix(hash, target->value);
  change(&planner, target, 1050);
  if (source->value != 5) die("projection 2 failed");
  hash = mix(hash, source->value);
  change(&planner, scale, 5);
  hash = check_all(sources, targets, n, 5, 1000, hash);
  change(&planner, offset, 2000);
  hash = check_all(sources, targets, n, 5, 2000, hash);
  for (int64_t i = 0; i < 2 * n; i++) free(constraints[i]);
  for (int64_t i = 0; i < n; i++) {
    free_variable(sources[i]);
    free_variable(targets[i]);
  }
  free_variable(scale);
  free_variable(offset);
  free(constraints);
  free(sources);
  free(targets);
  return hash;
}

int main(void) {
  int64_t chain = 0, projection = 0;
  for (int64_t round = 0; round < ROUNDS; round++) {
    chain = chain_test(SIZE, round, chain);
    projection = projection_test(SIZE, round, projection);
  }
  printf("chain %lld\nprojection %lld\n", (long long)chain, (long long)projection);
}
