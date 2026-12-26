// quicksort: N Ints (x = x * 48271 % 2147483647 from 5, each x % 1e9)
// sorted in place by a hand-written quicksort: median of three, Hoare
// partition, insertion sort below 16 elements.  Then the first, median and
// last, the number of distinct values and the sum of (i + 1) * a[i] mod
// 1e9+7.  A malloc'd int64_t array.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

#define N 5000000
#define P 1000000007LL

static void swap(int64_t *a, long i, long j) { int64_t t = a[i]; a[i] = a[j]; a[j] = t; }

static void insertion(int64_t *a, long lo, long hi) {
  for (long k = lo + 1; k <= hi; k++) {
    int64_t v = a[k];
    long m = k - 1;
    while (m >= lo && a[m] > v) { a[m + 1] = a[m]; m--; }
    a[m + 1] = v;
  }
}

static void qsort_(int64_t *a, long lo, long hi) {
  if (hi - lo < 16) { insertion(a, lo, hi); return; }
  long mid = lo + (hi - lo) / 2;
  if (a[mid] < a[lo]) swap(a, lo, mid);
  if (a[hi] < a[lo]) swap(a, lo, hi);
  if (a[hi] < a[mid]) swap(a, mid, hi);
  int64_t p = a[mid];
  long i = lo - 1, j = hi + 1;
  for (;;) {
    do i++; while (a[i] < p);
    do j--; while (a[j] > p);
    if (i >= j) break;
    swap(a, i, j);
  }
  qsort_(a, lo, j);
  qsort_(a, j + 1, hi);
}

int main(void) {
  int64_t *a = malloc(N * sizeof(int64_t));
  int64_t x = 5;
  for (long i = 0; i < N; i++) { x = x * 48271 % 2147483647; a[i] = x % 1000000000; }
  qsort_(a, 0, N - 1);
  long distinct = 1;
  int64_t check = 0;
  for (long i = 0; i < N; i++) {
    if (i > 0 && a[i] != a[i - 1]) distinct++;
    check = (check + (i + 1) * a[i]) % P;
  }
  printf("n %d\nfirst %lld\nmedian %lld\nlast %lld\ndistinct %ld\ncheck %lld\n", N, (long long)a[0], (long long)a[N / 2], (long long)a[N - 1], distinct, (long long)check);
  free(a);
  return 0;
}
