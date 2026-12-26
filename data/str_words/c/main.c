// str_words: words split at ' ' and '\n', counted in an open-addressing
// hash table keyed by slices of the input, then sorted by bytes.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

typedef struct { const unsigned char *p; size_t n; long c; } E;
static E *tab; static size_t cap = 1 << 16, used = 0;

static uint64_t fnv(const unsigned char *p, size_t n) {
  uint64_t h = 1469598103934665603ULL;
  for (size_t i = 0; i < n; i++) { h ^= p[i]; h *= 1099511628211ULL; }
  return h;
}
static void grow(void);
static void bump(const unsigned char *p, size_t n) {
  if (used * 2 >= cap) grow();
  size_t i = fnv(p, n) & (cap - 1);
  while (tab[i].p) {
    if (tab[i].n == n && memcmp(tab[i].p, p, n) == 0) { tab[i].c++; return; }
    i = (i + 1) & (cap - 1);
  }
  tab[i].p = p; tab[i].n = n; tab[i].c = 1; used++;
}
static void grow(void) {
  E *old = tab; size_t oc = cap;
  cap *= 2; tab = calloc(cap, sizeof(E));
  for (size_t j = 0; j < oc; j++) if (old[j].p) {
    size_t i = fnv(old[j].p, old[j].n) & (cap - 1);
    while (tab[i].p) i = (i + 1) & (cap - 1);
    tab[i] = old[j];
  }
  free(old);
}
static int cmp(const void *a, const void *b) {
  const E *x = a, *y = b;
  size_t n = x->n < y->n ? x->n : y->n;
  int c = memcmp(x->p, y->p, n);
  if (c) return c;
  return x->n < y->n ? -1 : x->n > y->n;
}
int main(void) {
  FILE *f = fopen("input.txt", "rb");
  if (!f) { puts("no input.txt"); return 1; }
  fseek(f, 0, SEEK_END); long len = ftell(f); fseek(f, 0, SEEK_SET);
  unsigned char *s = malloc(len);
  if (fread(s, 1, len, f) != (size_t)len) return 1;
  fclose(f);
  tab = calloc(cap, sizeof(E));
  long words = 0, start = 0;
  for (long i = 0; i <= len; i++) {
    if (i == len || s[i] == ' ' || s[i] == '\n') {
      if (start < i) { bump(s + start, i - start); words++; }
      start = i + 1;
    }
  }
  E *all = malloc(used * sizeof(E)); size_t d = 0;
  for (size_t j = 0; j < cap; j++) if (tab[j].p) all[d++] = tab[j];
  qsort(all, d, sizeof(E), cmp);
  long best = 0, sum = 0;
  for (size_t j = 0; j < d; j++) {
    if (all[j].c > best) best = all[j].c;
    sum = (sum + (long)(j + 1) * all[j].c) % 1000000007;
  }
  printf("words %ld\ndistinct %zu\nmax %ld\ncheck %ld\n", words, d, best, sum);
  return 0;
}
