// lines: wc and grep at once, a line at a time (getline): each line's
// words (runs of bytes other than space and tab), and whether "heff" is
// in it.
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main(int argc, char **argv) {
  if (argc < 2) { puts("main FILE"); return 1; }
  FILE *f = fopen(argv[1], "rb");
  if (!f) { printf("cannot read %s\n", argv[1]); return 1; }
  char *line = NULL;
  size_t cap = 0;
  ssize_t n;
  long long lines = 0, words = 0, bytes = 0, matches = 0;
  while ((n = getline(&line, &cap, f)) > 0) {
    bytes += n;
    size_t len = (size_t)n;
    if (line[len - 1] == '\n') { lines++; len--; }
    int inw = 0;
    for (size_t i = 0; i < len; i++) {
      char c = line[i];
      if (c == ' ' || c == '\t') inw = 0;
      else { if (!inw) words++; inw = 1; }
    }
    if (memmem(line, len, "heff", 4)) matches++;
  }
  fclose(f);
  free(line);
  printf("lines %lld words %lld bytes %lld match %lld\n", lines, words, bytes, matches);
  return 0;
}
