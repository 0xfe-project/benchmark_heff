// bigfile: read IN whole, sum its bytes and count newlines, write it to
// OUT, read OUT back and compare, remove OUT.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

static unsigned char *slurp(const char *path, size_t *len) {
  FILE *f = fopen(path, "rb");
  if (!f) return NULL;
  size_t cap = 1 << 20, n = 0, got;
  unsigned char *b = malloc(cap);
  while ((got = fread(b + n, 1, cap - n, f)) > 0) {
    n += got;
    if (n == cap) { cap *= 2; b = realloc(b, cap); }
  }
  fclose(f);
  *len = n;
  return b;
}

int main(int argc, char **argv) {
  if (argc < 3) { puts("main IN OUT"); return 1; }
  size_t n;
  unsigned char *s = slurp(argv[1], &n);
  if (!s) { printf("cannot read %s\n", argv[1]); return 1; }
  int64_t sum = 0, nl = 0;
  for (size_t i = 0; i < n; i++) { sum += s[i]; nl += s[i] == '\n'; }
  FILE *o = fopen(argv[2], "wb");
  int ok = o && fwrite(s, 1, n, o) == n;
  if (o && fclose(o) != 0) ok = 0;
  size_t m;
  unsigned char *back = slurp(argv[2], &m);
  unlink(argv[2]);
  if (!ok) { printf("cannot write %s\n", argv[2]); return 1; }
  printf("bytes %zu lines %lld sum %lld copy %s\n", n, (long long)nl, (long long)sum,
         !back ? "unread" : (m == n && memcmp(back, s, n) == 0) ? "ok" : "differs");
  free(s); free(back);
  return 0;
}
