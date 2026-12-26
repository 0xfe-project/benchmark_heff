// csv: input.csv (a header, then rows id,name,city,amount,qty,note; fields
// may be quoted, "" a quote inside) parsed by a hand-written RFC 4180
// state machine (C has no CSV library), and per city: rows, the sum of
// the amounts (in cents), the sum of the quantities and the largest
// amount; the cities in byte order.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct { char name[32]; long long rows, cents, qty, max; } City;

static City cities[1024];
static int ncities = 0;

static City *city(const char *s, size_t n) {
  for (int i = 0; i < ncities; i++)
    if (strlen(cities[i].name) == n && memcmp(cities[i].name, s, n) == 0) return &cities[i];
  City *c = &cities[ncities++];
  memcpy(c->name, s, n);
  c->name[n] = 0;
  return c;
}

static int cmp(const void *a, const void *b) { return strcmp(((const City *)a)->name, ((const City *)b)->name); }

int main(void) {
  FILE *f = fopen("input.csv", "rb");
  if (!f) { puts("no input.csv"); return 1; }
  fseek(f, 0, SEEK_END); long len = ftell(f); fseek(f, 0, SEEK_SET);
  char *s = malloc((size_t)len + 1);
  if (fread(s, 1, (size_t)len, f) != (size_t)len) return 1;
  fclose(f);
  size_t n = (size_t)len, i = 0;
  while (i < n && s[i] != '\n') i++;  // the header
  i++;
  // (a field's text: unquoted ones point into s; quoted ones are unescaped into buf)
  static char buf[6][256];
  const char *field[6];
  size_t flen[6];
  long long rows = 0;
  while (i < n) {
    int k = 0;
    for (;;) {
      if (s[i] == '"') {
        size_t m = 0;
        i++;
        for (;;) {
          if (s[i] == '"') {
            if (s[i + 1] == '"') { if (k < 6) buf[k][m++] = '"'; i += 2; continue; }
            i++;
            break;
          }
          if (k < 6) buf[k][m++] = s[i];
          i++;
        }
        if (k < 6) { field[k] = buf[k]; flen[k] = m; }
      } else {
        size_t st = i;
        while (i < n && s[i] != ',' && s[i] != '\n') i++;
        if (k < 6) { field[k] = s + st; flen[k] = i - st; }
      }
      k++;
      if (i >= n || s[i] == '\n') { i++; break; }
      i++;  // the comma
    }
    rows++;
    long long cents = 0, qty = 0;
    for (size_t j = 0; j < flen[3]; j++) if (field[3][j] != '.') cents = cents * 10 + (field[3][j] - '0');
    for (size_t j = 0; j < flen[4]; j++) qty = qty * 10 + (field[4][j] - '0');
    City *c = city(field[2], flen[2]);
    c->rows++;
    c->cents += cents;
    c->qty += qty;
    if (cents > c->max) c->max = cents;
  }
  qsort(cities, (size_t)ncities, sizeof(City), cmp);
  printf("rows %lld\n", rows);
  for (int j = 0; j < ncities; j++) printf("%s %lld %lld %lld %lld\n", cities[j].name, cities[j].rows, cities[j].cents, cities[j].qty, cities[j].max);
  return 0;
}
