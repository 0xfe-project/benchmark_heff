// regex_redux: the benchmarks game's regex-redux on input.txt (FASTA): the
// headers and line feeds removed (">[^\n]*\n|\n"), the nine variants'
// matches counted, then the five IUB substitutions made one after another;
// prints the counts and the three lengths.  POSIX regex (regcomp/regexec,
// REG_EXTENDED; REG_STARTEND so that each search starts where the last
// ended, without a strlen).
#include <regex.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct { char *s; size_t n; } Str;

static regex_t compile(const char *pat) {
  regex_t re;
  if (regcomp(&re, pat, REG_EXTENDED)) { fprintf(stderr, "bad regex %s\n", pat); exit(1); }
  return re;
}

// (the next match in s from `from`: 0 if there is none)
static int find(regex_t *re, Str s, size_t from, regmatch_t *m) {
  m->rm_so = (regoff_t)from;
  m->rm_eo = (regoff_t)s.n;
  return regexec(re, s.s, 1, m, REG_STARTEND) == 0;
}

static long count(const char *pat, Str s) {
  regex_t re = compile(pat);
  regmatch_t m;
  long c = 0;
  for (size_t at = 0; at < s.n && find(&re, s, at, &m); at = (size_t)m.rm_eo) c++;
  regfree(&re);
  return c;
}

static Str replace(const char *pat, const char *with, Str s) {
  regex_t re = compile(pat);
  size_t wl = strlen(with), cap = s.n + 1, n = 0, at = 0;
  char *out = malloc(cap);
  regmatch_t m;
  while (at < s.n && find(&re, s, at, &m)) {
    size_t keep = (size_t)m.rm_so - at;
    if (n + keep + wl + 1 > cap) { while (n + keep + wl + 1 > cap) cap *= 2; out = realloc(out, cap); }
    memcpy(out + n, s.s + at, keep); n += keep;
    memcpy(out + n, with, wl); n += wl;
    at = (size_t)m.rm_eo;
  }
  size_t keep = s.n - at;
  if (n + keep + 1 > cap) out = realloc(out, cap = n + keep + 1);
  memcpy(out + n, s.s + at, keep); n += keep;
  out[n] = 0;
  regfree(&re);
  return (Str){out, n};
}

int main(void) {
  FILE *f = fopen("input.txt", "rb");
  if (!f) { puts("no input.txt"); return 1; }
  fseek(f, 0, SEEK_END); long len = ftell(f); fseek(f, 0, SEEK_SET);
  Str text = {malloc((size_t)len + 1), (size_t)len};
  if (fread(text.s, 1, text.n, f) != text.n) return 1;
  text.s[text.n] = 0;
  fclose(f);
  Str seq = replace(">[^\n]*\n|\n", "", text);
  static const char *variants[] = {
    "agggtaaa|tttaccct", "[cgt]gggtaaa|tttaccc[acg]", "a[act]ggtaaa|tttacc[agt]t",
    "ag[act]gtaaa|tttac[agt]ct", "agg[act]taaa|ttta[agt]cct", "aggg[acg]aaa|ttt[cgt]ccct",
    "agggt[cgt]aa|tt[acg]accct", "agggta[cgt]a|t[acg]taccct", "agggtaa[cgt]|[acg]ttaccct"};
  for (int i = 0; i < 9; i++) printf("%s %ld\n", variants[i], count(variants[i], seq));
  static const char *subst[][2] = {
    {"tHa[Nt]", "<4>"}, {"aND|caN|Ha[DS]|WaS", "<3>"}, {"a[NSt]|BY", "<2>"}, {"<[^>]*>", "|"}, {"\\|[^|][^|]*\\|", "-"}};
  Str s = seq;
  for (int i = 0; i < 5; i++) s = replace(subst[i][0], subst[i][1], s);
  printf("\n%zu\n%zu\n%zu\n", text.n, seq.n, s.n);
  return 0;
}
