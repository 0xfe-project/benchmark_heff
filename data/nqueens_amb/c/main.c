// nqueens_amb: the N queens' solutions counted, the direct version of the
// amb (pick/fail) program: for each column, each row 1..N in order is
// picked and checked against the queens placed so far (a cons list, the
// latest first, each cell in its caller's frame); a solution counts 1, a
// failed check 0.
#include <stdint.h>
#include <stdio.h>

#define N 13

typedef struct Cell { int64_t head; const struct Cell *tail; } Cell;

static int safe(int64_t queen, int64_t diag, const Cell *xs) {
  for (; xs; xs = xs->tail, diag++) {
    int64_t q = xs->head;
    if (!(queen != q && queen != q + diag && queen != q - diag)) return 0;
  }
  return 1;
}

static int64_t place(int64_t size, int64_t column, const Cell *rest) {
  if (column == 0) return 1;
  int64_t acc = 0;
  for (int64_t i = 1; i <= size; i++)
    if (safe(i, 1, rest)) {
      Cell cell = {i, rest};
      acc += place(size, column - 1, &cell);
    }
  return acc;
}

int main(void) {
  printf("%lld\n", (long long)place(N, N, NULL));
  return 0;
}
