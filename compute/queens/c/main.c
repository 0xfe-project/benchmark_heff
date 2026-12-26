// queens: the N queens' solutions counted by backtracking; the queens placed
// so far are a list of cons cells (the latest first, each cell in its
// caller's frame), each column of a row checked against all of them -- the
// walk heff's `safe` does on its List.
#include <stdint.h>
#include <stdio.h>

#define N 13

typedef struct Cell { int64_t head; const struct Cell *tail; } Cell;

static int safe(int64_t c, int64_t d, const Cell *qs) {
  for (; qs; qs = qs->tail, d++) {
    int64_t q = qs->head;
    if (!(c != q && c - q != d && q - c != d)) return 0;
  }
  return 1;
}

static int64_t place(int64_t size, int64_t row, const Cell *qs) {
  if (row == size) return 1;
  int64_t acc = 0;
  for (int64_t c = 0; c <= size - 1; c++)
    if (safe(c, 1, qs)) {
      Cell cell = {c, qs};
      acc += place(size, row + 1, &cell);
    }
  return acc;
}

int main(void) {
  printf("%lld\n", (long long)place(N, 0, NULL));
  return 0;
}
