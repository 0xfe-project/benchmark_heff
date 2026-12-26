# primes: the primes below N counted by a sieve of Eratosthenes over a
# bytearray (1, perhaps prime): for each p from 2 while p * p < N whose byte
# is still 1, its multiples from p * p crossed off (by an extended-slice
# assignment, the Python way to write that loop); then the bytes from 2 on
# counted.
LIMIT = 5_000_000


def main():
    sieve = bytearray(b"\x01") * LIMIT
    p = 2
    while p * p < LIMIT:
        if sieve[p]:
            sieve[p * p :: p] = bytes(len(range(p * p, LIMIT, p)))
        p += 1
    print(sieve.count(1, 2))


main()
