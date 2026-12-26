// knucleotide: the benchmarks game's k-nucleotide on input.txt (FASTA):
// the >THREE sequence (upper-cased) and its k-mers counted for k = 1, 2,
// 3, 4, 6, 12, 18 in an open-addressing hash table keyed by the k-mer
// packed 2 bits a base (C has no hash map); prints the 1-mers and 2-mers
// by count (then by name) and the counts of five sequences.  (Counts, not
// the game's percentages: no float to round.)
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct { uint64_t key; long count; } E;
typedef struct { E *t; size_t cap, used; } Tab;

static int code(char c) { return c == 'A' ? 0 : c == 'C' ? 1 : c == 'G' ? 2 : 3; }

static size_t slot(uint64_t k, size_t cap) { return (size_t)((k * 0x9E3779B97F4A7C15ULL) >> 20) & (cap - 1); }

static void bump(Tab *t, uint64_t key);

static void grow(Tab *t) {
  Tab n = {calloc(t->cap * 2, sizeof(E)), t->cap * 2, 0};
  for (size_t i = 0; i < t->cap; i++)
    if (t->t[i].count) {
      size_t j = slot(t->t[i].key, n.cap);
      while (n.t[j].count) j = (j + 1) & (n.cap - 1);
      n.t[j] = t->t[i];
      n.used++;
    }
  free(t->t);
  *t = n;
}

static void bump(Tab *t, uint64_t key) {
  if (t->used * 2 >= t->cap) grow(t);
  size_t j = slot(key, t->cap);
  while (t->t[j].count && t->t[j].key != key) j = (j + 1) & (t->cap - 1);
  if (!t->t[j].count) { t->t[j].key = key; t->used++; }
  t->t[j].count++;
}

static long get(const Tab *t, uint64_t key) {
  size_t j = slot(key, t->cap);
  while (t->t[j].count) { if (t->t[j].key == key) return t->t[j].count; j = (j + 1) & (t->cap - 1); }
  return 0;
}

static Tab count(const char *s, size_t n, int k) {
  Tab t = {calloc(64, sizeof(E)), 64, 0};
  uint64_t mask = k == 32 ? ~0ULL : (1ULL << (2 * k)) - 1, key = 0;
  for (size_t i = 0; i < n; i++) {
    key = (key << 2 | (uint64_t)code(s[i])) & mask;
    if (i + 1 >= (size_t)k) bump(&t, key);
  }
  return t;
}

static uint64_t pack(const char *s, int k) {
  uint64_t key = 0;
  for (int i = 0; i < k; i++) key = key << 2 | (uint64_t)code(s[i]);
  return key;
}

static int K;
static void unpack(uint64_t key, int k, char *out) {
  for (int i = k - 1; i >= 0; i--) { out[i] = "ACGT"[key & 3]; key >>= 2; }
  out[k] = 0;
}

static int bycount(const void *a, const void *b) {
  const E *x = a, *y = b;
  if (x->count != y->count) return x->count > y->count ? -1 : 1;
  return x->key < y->key ? -1 : x->key > y->key;  // (packed A<C<G<T: the names' order)
}

int main(void) {
  FILE *f = fopen("input.txt", "rb");
  if (!f) { puts("no input.txt"); return 1; }
  fseek(f, 0, SEEK_END); long len = ftell(f); fseek(f, 0, SEEK_SET);
  char *text = malloc((size_t)len + 1);
  if (fread(text, 1, (size_t)len, f) != (size_t)len) return 1;
  text[len] = 0;
  fclose(f);
  char *p = strstr(text, ">THREE");
  p = strchr(p, '\n') + 1;
  char *seq = malloc((size_t)len);
  size_t n = 0;
  for (; *p && *p != '>'; p++) if (*p != '\n') seq[n++] = (char)(*p >= 'a' ? *p - 32 : *p);
  for (int k = 1; k <= 2; k++) {
    Tab t = count(seq, n, k);
    E *all = malloc(t.used * sizeof(E));
    size_t m = 0;
    for (size_t i = 0; i < t.cap; i++) if (t.t[i].count) all[m++] = t.t[i];
    qsort(all, m, sizeof(E), bycount);
    char name[3];
    for (size_t i = 0; i < m; i++) { unpack(all[i].key, k, name); printf("%s %ld\n", name, all[i].count); }
    printf("\n");
  }
  static const char *seqs[] = {"GGT", "GGTA", "GGTATT", "GGTATTTTAATT", "GGTATTTTAATTTATAGT"};
  for (int i = 0; i < 5; i++) {
    int k = (int)strlen(seqs[i]);
    Tab t = count(seq, n, k);
    printf("%ld\t%s\n", get(&t, pack(seqs[i], k)), seqs[i]);
  }
  (void)K;
  return 0;
}
