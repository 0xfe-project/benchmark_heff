// str_concat: a growing buffer (realloc, doubling) for s; fields kept as
// offsets into s; t joined into a buffer of the exact size.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#define N 10000000L
int main(void) {
  size_t cap = 16, len = 0;
  char *s = malloc(cap);
  for (long i = 0; i < N; i++) {
    char tmp[24];
    int k = snprintf(tmp, sizeof tmp, "%ld,", (i * 7919) % 1000003);
    if (len + k > cap) { while (len + k > cap) cap *= 2; s = realloc(s, cap); }
    memcpy(s + len, tmp, k); len += k;
  }
  size_t *off = malloc(N * sizeof(size_t)), *fl = malloc(N * sizeof(size_t));
  long nf = 0, h = 0; size_t start = 0;
  for (size_t i = 0; i < len; i++) if (s[i] == ',') {
    off[nf] = start; fl[nf] = i - start; nf++;
    h = (h * 31 + (long)(i - start) + (unsigned char)s[start]) % 1000000007;
    start = i + 1;
  }
  size_t tl = 0;
  for (long j = 0; j < nf; j++) tl += fl[j] + (j ? 1 : 0);
  char *t = malloc(tl); size_t p = 0;
  for (long j = nf - 1; j >= 0; j--) {
    memcpy(t + p, s + off[j], fl[j]); p += fl[j];
    if (j) t[p++] = ';';
  }
  long sample = 0;
  for (size_t i = 0; i < tl; i += 1000) sample += (unsigned char)t[i];
  printf("len_s %zu\nfields %ld\nhash %ld\nlen_t %zu\nsample %ld\n", len, nf, h, tl, sample);
  return 0;
}
