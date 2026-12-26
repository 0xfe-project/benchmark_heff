// graphemes: input.txt split into lines and words (' '), each word into
// grapheme clusters by a UTF-8 decoder and the restricted rule (a mark of
// U+0300..036F, U+FE0F, U+20E3, a skin tone U+1F3FB..1F3FF or ZWJ extends
// the cluster, as does the scalar after a ZWJ, and a regional indicator
// after a lone one); clusters counted in an open-addressing hash table
// keyed by slices of the input; each word's clusters copied in reverse
// order into a reversed text, hashed scalar by scalar at the end.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#define P 1000000007LL

typedef struct { const unsigned char *p; size_t n; long c; } E;
static E *tab; static size_t cap = 1 << 10, used = 0;

static uint64_t fnv(const unsigned char *p, size_t n) {
  uint64_t h = 1469598103934665603ULL;
  for (size_t i = 0; i < n; i++) { h ^= p[i]; h *= 1099511628211ULL; }
  return h;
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
static void bump(const unsigned char *p, size_t n) {
  if (used * 2 >= cap) grow();
  size_t i = fnv(p, n) & (cap - 1);
  while (tab[i].p) {
    if (tab[i].n == n && memcmp(tab[i].p, p, n) == 0) { tab[i].c++; return; }
    i = (i + 1) & (cap - 1);
  }
  tab[i].p = p; tab[i].n = n; tab[i].c = 1; used++;
}

// (the scalar at s[*i], *i moved past it)
static uint32_t decode(const unsigned char *s, long *i) {
  uint32_t c = s[*i];
  if (c < 0x80) { *i += 1; return c; }
  if (c < 0xE0) { c = ((c & 0x1F) << 6) | (s[*i + 1] & 0x3F); *i += 2; return c; }
  if (c < 0xF0) { c = ((c & 0x0F) << 12) | ((s[*i + 1] & 0x3F) << 6) | (s[*i + 2] & 0x3F); *i += 3; return c; }
  c = ((c & 0x07) << 18) | ((s[*i + 1] & 0x3F) << 12) | ((s[*i + 2] & 0x3F) << 6) | (s[*i + 3] & 0x3F);
  *i += 4; return c;
}
static int extend(uint32_t c) {
  return (c >= 0x300 && c <= 0x36F) || c == 0xFE0F || c == 0x20E3 || (c >= 0x1F3FB && c <= 0x1F3FF) || c == 0x200D;
}
static int regional(uint32_t c) { return c >= 0x1F1E6 && c <= 0x1F1FF; }

int main(void) {
  FILE *f = fopen("input.txt", "rb");
  if (!f) { puts("no input.txt"); return 1; }
  fseek(f, 0, SEEK_END); long len = ftell(f); fseek(f, 0, SEEK_SET);
  unsigned char *s = malloc(len);
  if (fread(s, 1, len, f) != (size_t)len) return 1;
  fclose(f);
  tab = calloc(cap, sizeof(E));
  unsigned char *out = malloc(len);
  long o = 0;
  long lines = 0, words = 0, graphemes = 0, scalars = 0;
  long *starts = malloc(sizeof(long) * 4096); // a word's clusters' starts
  long i = 0;
  while (i < len) {
    // one word, from i to the next ' ' or '\n'
    long w = i, k = 0;
    uint32_t prev = 0; long cstart = i; int ris = 0; // regional indicators alone in the cluster so far
    while (i < len && s[i] != ' ' && s[i] != '\n') {
      long at = i;
      uint32_t c = decode(s, &i);
      scalars++;
      int joins = at > w && (extend(c) || prev == 0x200D || (regional(c) && ris == 1));
      if (!joins) {
        if (at > w) bump(s + cstart, at - cstart);
        starts[k++] = at; cstart = at; ris = regional(c);
      } else ris = 0;
      prev = c;
    }
    if (i > w) bump(s + cstart, i - cstart);
    graphemes += k; words++;
    for (long j = k - 1; j >= 0; j--) {
      long e = j + 1 < k ? starts[j + 1] : i;
      memcpy(out + o, s + starts[j], e - starts[j]); o += e - starts[j];
    }
    if (i < len) { if (s[i] == '\n') lines++; out[o++] = s[i]; i++; }
  }
  long long h = 0;
  for (long j = 0; j < o;) h = (h * 31 + decode(out, &j)) % P;
  long best = 0;
  for (size_t j = 0; j < cap; j++) if (tab[j].p && tab[j].c > best) best = tab[j].c;
  printf("lines %ld\nwords %ld\ngraphemes %ld\nscalars %ld\ndistinct %zu\nmaxcount %ld\nhash %lld\n",
         lines, words, graphemes, scalars, used, best, h);
  return 0;
}
