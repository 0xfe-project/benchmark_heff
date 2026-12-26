// bigrams: lines split at '\n', words at ' '; each word counted in an
// open-addressing FNV-1a hash table, and each pair of consecutive words on a
// line built into a buffer as "w1 w2" and counted in another (a new key
// copied into an arena); the bigram keys then qsorted by bytes.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#define P 1000000007L

typedef struct { const char *p; size_t n; long c; } E;
typedef struct { E *tab; size_t cap, used; } Table;

static uint64_t fnv(const char *p, size_t n) {
  uint64_t h = 1469598103934665603ULL;
  for (size_t i = 0; i < n; i++) { h ^= (unsigned char)p[i]; h *= 1099511628211ULL; }
  return h;
}

// a bump allocator for the keys
static char *arena; static size_t arena_left = 0;
static const char *keep(const char *p, size_t n) {
  if (arena_left < n) { arena_left = n > (1 << 20) ? n : (1 << 20); arena = malloc(arena_left); }
  char *q = arena; memcpy(q, p, n); arena += n; arena_left -= n;
  return q;
}

static void grow(Table *t) {
  E *old = t->tab; size_t oc = t->cap;
  t->cap = oc ? oc * 2 : 1 << 12; t->tab = calloc(t->cap, sizeof(E));
  for (size_t j = 0; j < oc; j++) if (old[j].p) {
    size_t i = fnv(old[j].p, old[j].n) & (t->cap - 1);
    while (t->tab[i].p) i = (i + 1) & (t->cap - 1);
    t->tab[i] = old[j];
  }
  free(old);
}

// one more of the key p[0..n) (copied if it is new and `copy`)
static void bump(Table *t, const char *p, size_t n, int copy) {
  if ((t->used + 1) * 2 > t->cap) grow(t);
  size_t i = fnv(p, n) & (t->cap - 1);
  while (t->tab[i].p) {
    if (t->tab[i].n == n && memcmp(t->tab[i].p, p, n) == 0) { t->tab[i].c++; return; }
    i = (i + 1) & (t->cap - 1);
  }
  t->tab[i].p = copy ? keep(p, n) : p; t->tab[i].n = n; t->tab[i].c = 1; t->used++;
}

static int cmp(const void *a, const void *b) {
  const E *x = a, *y = b;
  size_t n = x->n < y->n ? x->n : y->n;
  int c = memcmp(x->p, y->p, n);
  if (c) return c;
  return x->n < y->n ? -1 : x->n > y->n;
}

// the most frequent entry (ties: the smallest key)
static E top(const Table *t) {
  E best = { 0, 0, 0 };
  for (size_t j = 0; j < t->cap; j++) {
    const E *e = &t->tab[j];
    if (e->p && (e->c > best.c || (e->c == best.c && cmp(e, &best) < 0))) best = *e;
  }
  return best;
}

int main(void) {
  FILE *f = fopen("input.txt", "rb");
  if (!f) { puts("no input.txt"); return 1; }
  fseek(f, 0, SEEK_END); long len = ftell(f); fseek(f, 0, SEEK_SET);
  char *s = malloc(len + 1);
  if (fread(s, 1, len, f) != (size_t)len) return 1;
  fclose(f);
  s[len] = '\n';
  Table t1 = { 0 }, t2 = { 0 };
  grow(&t1); grow(&t2);
  char key[4096];
  long words = 0, bigrams = 0;
  const char *prev = NULL; size_t prevn = 0;
  long start = 0;
  for (long i = 0; i <= len; i++) {
    if (s[i] != ' ' && s[i] != '\n') continue;
    if (start < i) {
      const char *w = s + start; size_t n = i - start;
      bump(&t1, w, n, 0);
      words++;
      if (prev) {
        memcpy(key, prev, prevn); key[prevn] = ' '; memcpy(key + prevn + 1, w, n);
        bump(&t2, key, prevn + 1 + n, 1);
        bigrams++;
      }
      prev = w; prevn = n;
    }
    if (s[i] == '\n') prev = NULL;
    start = i + 1;
  }
  E *all = malloc(t2.used * sizeof(E)); size_t d = 0;
  for (size_t j = 0; j < t2.cap; j++) if (t2.tab[j].p) all[d++] = t2.tab[j];
  qsort(all, d, sizeof(E), cmp);
  long check = 0;
  for (size_t j = 0; j < d; j++) check = (check + (long)(j + 1) * all[j].c) % P;
  E tw = top(&t1), tb = top(&t2);
  printf("words %ld\nbigrams %ld\ndistinct_words %zu\ndistinct_bigrams %zu\n", words, bigrams, t1.used, t2.used);
  printf("top_word %.*s %ld\ntop_bigram %.*s %ld\ncheck %ld\n", (int)tw.n, tw.p, tw.c, (int)tb.n, tb.p, tb.c, check);
  return 0;
}
