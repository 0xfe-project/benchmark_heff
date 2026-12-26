// primes: the primes below N counted by a sieve of Eratosthenes over a
// byte for each number (1, perhaps prime): for each p from 2 while
// p * p < N whose byte is still 1, its multiples from p * p crossed off;
// then the bytes from 2 on counted.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define LIMIT 5000000

int main(void) {
  uint8_t *sieve = malloc(LIMIT);
  memset(sieve, 1, LIMIT);
  for (int64_t p = 2; p * p < LIMIT; p++)
    if (sieve[p])
      for (int64_t j = p * p; j < LIMIT; j += p) sieve[j] = 0;
  int64_t acc = 0;
  for (int64_t i = 2; i < LIMIT; i++) acc += sieve[i];
  printf("%lld\n", (long long)acc);
  free(sieve);
  return 0;
}
