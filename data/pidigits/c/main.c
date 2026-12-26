// pidigits: the benchmarks game's pidigits, N = 5000 digits of pi by the
// unbounded spigot (Gibbons): acc, den and num big integers -- C has
// none, so a small one is written here (32-bit limbs, the few operations
// the spigot takes, acc's sign apart; the digit, below 10, found by
// subtracting den); ten
// digits a line, then a tab, ':' and how many so far.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define N 5000

typedef struct { uint32_t *d; size_t n, cap; } Big;  // little-endian limbs, no leading zero limb

static void reserve(Big *a, size_t n) { if (n > a->cap) { a->cap = n * 2; a->d = realloc(a->d, a->cap * sizeof(uint32_t)); } }
static void trim(Big *a) { while (a->n && a->d[a->n - 1] == 0) a->n--; }
static void set_small(Big *a, uint32_t v) { reserve(a, 1); a->n = 0; if (v) a->d[a->n++] = v; }
static void copy(Big *a, const Big *b) { reserve(a, b->n); memcpy(a->d, b->d, b->n * sizeof(uint32_t)); a->n = b->n; }

static void mul_small(Big *a, uint32_t m) {
  uint64_t carry = 0;
  for (size_t i = 0; i < a->n; i++) { uint64_t t = (uint64_t)a->d[i] * m + carry; a->d[i] = (uint32_t)t; carry = t >> 32; }
  if (carry) { reserve(a, a->n + 1); a->d[a->n++] = (uint32_t)carry; }
  if (m == 0) a->n = 0;
}

static void add(Big *a, const Big *b) {
  size_t n = a->n > b->n ? a->n : b->n;
  reserve(a, n + 1);
  for (size_t i = a->n; i < n; i++) a->d[i] = 0;
  uint64_t carry = 0;
  for (size_t i = 0; i < n; i++) {
    uint64_t t = (uint64_t)a->d[i] + (i < b->n ? b->d[i] : 0) + carry;
    a->d[i] = (uint32_t)t;
    carry = t >> 32;
  }
  a->n = n;
  if (carry) a->d[a->n++] = (uint32_t)carry;
}

static void sub(Big *a, const Big *b) {  // a >= b
  int64_t borrow = 0;
  for (size_t i = 0; i < a->n; i++) {
    int64_t t = (int64_t)a->d[i] - (i < b->n ? b->d[i] : 0) - borrow;
    borrow = t < 0;
    a->d[i] = (uint32_t)(t + (borrow << 32));
  }
  trim(a);
}

static int cmp(const Big *a, const Big *b) {
  if (a->n != b->n) return a->n < b->n ? -1 : 1;
  for (size_t i = a->n; i-- > 0;) if (a->d[i] != b->d[i]) return a->d[i] < b->d[i] ? -1 : 1;
  return 0;
}

// (acc goes below 0 after a digit is taken out: it is kept as a sign and a
// magnitude, and only these two of its operations look at the sign)
static Big scratch;

// (*a, *neg) += b, b >= 0
static void signed_add(Big *a, int *neg, const Big *b) {
  if (!*neg) { add(a, b); return; }
  if (cmp(a, b) >= 0) { sub(a, b); if (a->n == 0) *neg = 0; return; }
  copy(&scratch, b); sub(&scratch, a); copy(a, &scratch); *neg = 0;
}

// (*a, *neg) -= b, b >= 0
static void signed_sub(Big *a, int *neg, const Big *b) {
  if (*neg) { add(a, b); return; }
  if (cmp(a, b) >= 0) { sub(a, b); return; }
  copy(&scratch, b); sub(&scratch, a); copy(a, &scratch); *neg = 1;
}

int main(void) {
  Big acc = {0}, den = {0}, num = {0}, t = {0}, u = {0};
  set_small(&acc, 0); set_small(&den, 1); set_small(&num, 1);
  int neg = 0;  // acc's sign
  uint32_t k = 0;
  int i = 0;
  char line[11];
  int len = 0;
  while (i < N) {
    k++;
    uint32_t k2 = k * 2 + 1;
    copy(&t, &num); mul_small(&t, 2); signed_add(&acc, &neg, &t);
    mul_small(&acc, k2);
    mul_small(&den, k2);
    mul_small(&num, k);
    if (neg || cmp(&num, &acc) > 0) continue;  // (from here on acc >= num >= 0)
    copy(&t, &num); mul_small(&t, 3); add(&t, &acc);  // t = num * 3 + acc
    uint32_t d = 0;
    while (cmp(&t, &den) >= 0) { sub(&t, &den); d++; }
    add(&t, &num);  // (the remainder + num: below den when 4 gives the same digit)
    if (cmp(&t, &den) >= 0) continue;
    line[len++] = (char)('0' + d);
    i++;
    if (i % 10 == 0 || i == N) {
      while (len < 10) line[len++] = ' ';
      line[len] = 0;
      printf("%s\t:%d\n", line, i);
      len = 0;
    }
    copy(&u, &den); mul_small(&u, d); signed_sub(&acc, &neg, &u);
    mul_small(&acc, 10);
    mul_small(&num, 10);
  }
  return 0;
}
