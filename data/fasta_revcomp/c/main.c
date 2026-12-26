// fasta_revcomp: the benchmarks game's fasta of N = 1M made in memory (the
// ALU repeated, IUB codes and Homo sapiens bases drawn by the game's LCG
// against cumulative probabilities, lines of 60), then its
// reverse-complement (each record's sequence reversed and complemented,
// lines of 60); prints each text's length and Adler-32.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define N 1000000

typedef struct { char *b; size_t n, cap; } Buf;

static void put(Buf *o, const char *s, size_t k) {
  if (o->n + k > o->cap) { while (o->n + k > o->cap) o->cap = o->cap ? o->cap * 2 : 1 << 20; o->b = realloc(o->b, o->cap); }
  memcpy(o->b + o->n, s, k);
  o->n += k;
}

static const char *ALU =
  "GGCCGGGCGCGGTGGCTCACGCCTGTAATCCCAGCACTTTGGGAGGCCGAGGCGGGCGGATCACCTGAGGTCAGGAGTTCGAGACCAGCCTGGCCAACATGGTGAAACCCCGTCTCTACTAAAAATACAAAAATTAGCCGGGCGTGGTGGCGCGCGCCTGTAATCCCAGCTACTCGGGAGGCTGAGGCAGGAGAATCGCTTGAACCCGGGAGGCGGAGGTTGCAGTGAGCCGAGATCGCGCCACTGCACTCCAGCCTGGGCGACAGAGCGAGACTCCGTCTCAAAAA";

typedef struct { char c; double p; } Prob;
static Prob IUB[] = {{'a', 0.27}, {'c', 0.12}, {'g', 0.12}, {'t', 0.27}, {'B', 0.02}, {'D', 0.02}, {'H', 0.02}, {'K', 0.02},
                     {'M', 0.02}, {'N', 0.02}, {'R', 0.02}, {'S', 0.02}, {'V', 0.02}, {'W', 0.02}, {'Y', 0.02}};
static Prob HOMO[] = {{'a', 0.3029549426680}, {'c', 0.1979883004921}, {'g', 0.1975473066391}, {'t', 0.3015094502008}};

static long last = 42;
static double random1(void) { last = (last * 3877 + 29573) % 139968; return (double)last / 139968.0; }

static void repeat(Buf *o, const char *header, const char *src, long count) {
  put(o, header, strlen(header));
  size_t len = strlen(src);
  char line[61];
  for (long i = 0; i < count;) {
    int k = 0;
    for (; k < 60 && i < count; k++, i++) line[k] = src[i % len];
    line[k++] = '\n';
    put(o, line, (size_t)k);
  }
}

static void randomly(Buf *o, const char *header, Prob *t, int nt, long count) {
  put(o, header, strlen(header));
  double cum[16], p = 0.0;
  for (int i = 0; i < nt; i++) { p += t[i].p; cum[i] = p; }
  char line[61];
  for (long i = 0; i < count;) {
    int k = 0;
    for (; k < 60 && i < count; k++, i++) {
      double r = random1();
      int j = 0;
      while (j < nt - 1 && !(r < cum[j])) j++;
      line[k] = t[j].c;
    }
    line[k++] = '\n';
    put(o, line, (size_t)k);
  }
}

static uint32_t adler32(const char *s, size_t n) {
  uint32_t a = 1, b = 0;
  for (size_t i = 0; i < n; i++) { a = (a + (unsigned char)s[i]) % 65521; b = (b + a) % 65521; }
  return b << 16 | a;
}

static void revcomp(Buf *o, const char *s, size_t n) {
  static char comp[256];
  for (int c = 0; c < 256; c++) comp[c] = (char)c;
  const char *from = "ACBDGHKMNSRUTWVYacbdghkmnsrutwvy", *to = "TGVHCDMKNSYAAWBRTGVHCDMKNSYAAWBR";
  for (int i = 0; from[i]; i++) comp[(unsigned char)from[i]] = to[i];
  Buf seq = {0};
  size_t i = 0;
  while (i < n) {
    size_t e = i;
    while (e < n && s[e] != '\n') e++;
    put(o, s + i, e - i + 1);  // the header, its line feed with it
    i = e + 1;
    seq.n = 0;
    while (i < n && s[i] != '>') {
      e = i;
      while (e < n && s[e] != '\n') e++;
      put(&seq, s + i, e - i);
      i = e + 1;
    }
    char line[61];
    for (size_t k = seq.n; k > 0;) {
      int m = 0;
      for (; m < 60 && k > 0; m++) line[m] = comp[(unsigned char)seq.b[--k]];
      line[m++] = '\n';
      put(o, line, (size_t)m);
    }
  }
  free(seq.b);
}

int main(void) {
  Buf f = {0}, r = {0};
  repeat(&f, ">ONE Homo sapiens alu\n", ALU, 2L * N);
  randomly(&f, ">TWO IUB ambiguity codes\n", IUB, 15, 3L * N);
  randomly(&f, ">THREE Homo sapiens frequency\n", HOMO, 4, 5L * N);
  revcomp(&r, f.b, f.n);
  printf("fasta %zu %u\nrevcomp %zu %u\n", f.n, adler32(f.b, f.n), r.n, adler32(r.b, r.n));
  return 0;
}
