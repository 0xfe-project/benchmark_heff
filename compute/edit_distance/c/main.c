// edit_distance: the Levenshtein distance of two strings of L letters of
// "acgt" (each letter x % 4 of a MINSTD stream, x = x * 48271 % 2147483647,
// from 1 and from 2), by the dynamic programming table kept as two rows.
#include <stdio.h>
#include <stdlib.h>

#define L 15000

static char *letters(long x) {
  char *s = malloc(L);
  for (int i = 0; i < L; i++) { x = x * 48271 % 2147483647; s[i] = "acgt"[x % 4]; }
  return s;
}

int main(void) {
  char *s = letters(1), *t = letters(2);
  int *prev = malloc((L + 1) * sizeof(int)), *cur = malloc((L + 1) * sizeof(int));
  for (int j = 0; j <= L; j++) prev[j] = j;
  for (int i = 1; i <= L; i++) {
    cur[0] = i;
    for (int j = 1; j <= L; j++) {
      int d = prev[j - 1] + (s[i - 1] != t[j - 1]);
      int up = prev[j] + 1, left = cur[j - 1] + 1;
      if (up < d) d = up;
      if (left < d) d = left;
      cur[j] = d;
    }
    int *tmp = prev; prev = cur; cur = tmp;
  }
  printf("distance %d\n", prev[L]);
  return 0;
}
