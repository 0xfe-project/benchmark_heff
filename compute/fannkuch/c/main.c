// fannkuch: the benchmarks game's fannkuch-redux, sequential: every
// permutation of 0..N-1 (in the game's order), each one's flips (the
// prefix up to the first element reversed until it is 0) counted; the
// checksum (flips added for even permutations, subtracted for odd) and the
// most flips.
#include <stdio.h>
#include <string.h>

#define N 10

int main(void) {
  int perm[N], perm1[N], count[N];
  int maxflips = 0, checksum = 0, permcount = 0, r = N;
  for (int i = 0; i < N; i++) perm1[i] = i;
  for (;;) {
    while (r != 1) { count[r - 1] = r; r--; }
    memcpy(perm, perm1, sizeof perm);
    int flips = 0, k;
    while ((k = perm[0]) != 0) {
      for (int i = 0, j = k; i < j; i++, j--) { int t = perm[i]; perm[i] = perm[j]; perm[j] = t; }
      flips++;
    }
    if (flips > maxflips) maxflips = flips;
    checksum += permcount % 2 == 0 ? flips : -flips;
    for (;;) {
      if (r == N) { printf("%d\nPfannkuchen(%d) = %d\n", checksum, N, maxflips); return 0; }
      int perm0 = perm1[0];
      for (int i = 0; i < r; i++) perm1[i] = perm1[i + 1];
      perm1[r] = perm0;
      if (--count[r] > 0) break;
      r++;
    }
    permcount++;
  }
}
