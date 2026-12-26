// pipe: stdin to stdout, a line at a time (getline, stdio's buffer):
// each line as "N\tLINE\n", N its number from 1, LINE with a-z made A-Z.
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>

int main(void) {
  static char obuf[1 << 16];
  setvbuf(stdout, obuf, _IOFBF, sizeof obuf);
  char *line = NULL;
  size_t cap = 0;
  ssize_t n;
  long long no = 0;
  while ((n = getline(&line, &cap, stdin)) > 0) {
    if (line[n - 1] == '\n') n--;
    for (ssize_t i = 0; i < n; i++)
      if (line[i] >= 'a' && line[i] <= 'z') line[i] -= 32;
    printf("%lld\t", ++no);
    fwrite(line, 1, (size_t)n, stdout);
    putchar('\n');
  }
  free(line);
  return 0;
}
