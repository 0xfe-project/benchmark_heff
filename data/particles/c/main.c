// particles: an array of structs, updated in place.
#include <stdio.h>
#include <stdlib.h>
#define COUNT 1000
#define STEPS 400000
typedef struct { long x, y, vx, vy, hits; } P;
int main(void) {
  P *ps = malloc(COUNT * sizeof(P));
  for (long k = 0; k < COUNT; k++)
    ps[k] = (P){ k * 7919 % 100000, k * 104729 % 100000, k % 201 - 100, k % 151 - 75, 0 };
  for (int t = 0; t < STEPS; t++)
    for (int k = 0; k < COUNT; k++) {
      P *p = &ps[k];
      p->vy -= 1;
      p->x += p->vx; p->y += p->vy;
      if (p->x < 0) { p->x = -p->x; p->vx = -p->vx; p->hits++; }
      else if (p->x >= 100000) { p->x = 199998 - p->x; p->vx = -p->vx; p->hits++; }
      if (p->y < 0) { p->y = -p->y; p->vy = (-p->vy) * 9 / 10; p->hits++; }
    }
  long s = 0;
  for (int k = 0; k < COUNT; k++) {
    P p = ps[k];
    s += p.x + 3 * p.y + 7 * p.hits + labs(p.vx) + labs(p.vy);
  }
  printf("check %ld\n", s);
  return 0;
}
