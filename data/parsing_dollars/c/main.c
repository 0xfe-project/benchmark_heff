// parsing_dollars: a parser of lines of '$'s, each line's count
// emitted, reading characters made on demand by a feeder: for i in
// 1..N, a '\n' then i '$'s, then one more '\n', then the feeder stops.
// The feeder is a struct with its i, j (read returns -1 for stop), the
// emitted counts are added up in a struct of their own, and stop leaves
// the parse loop.
#include <stdio.h>

#define N 30000L

typedef struct { long n, i, j; } Feeder;
typedef struct { long sum; } Summer;

__attribute__((noinline)) static int feed_read(Feeder *f) {
  if (f->i > f->n) return -1;                       // stop
  if (f->j == 0) { f->i++; f->j = f->i; return '\n'; }
  f->j--; return '$';
}

__attribute__((noinline)) static void emit(Summer *s, long a) { s->sum += a; }

// parse(a): '$' counts, '\n' emits the count and starts again, else stop
static void parse(Feeder *f, Summer *s) {
  long a = 0;
  for (;;) {
    int c = feed_read(f);
    if (c == '$') a++;
    else if (c == '\n') { emit(s, a); a = 0; }
    else return;
  }
}

int main(void) {
  Feeder f = { N, 0, 0 };
  Summer s = { 0 };
  parse(&f, &s);
  printf("%ld\n", s.sum);
  return 0;
}
