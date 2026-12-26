# handler_sieve: the sum of the primes below N, each prime found adding a
# test in front of the others: a chain of closures, newest first,
# test(e) = e % p != 0 and old(e), the base always True (the recursion limit
# raised, the chain being pi(N) deep).  Each candidate is asked of the newest.
import sys

N = 40000

sys.setrecursionlimit(N + 1000)


def base(e):
    return True


def extend(p, old):
    def test(e):
        return e % p != 0 and old(e)

    return test


def main():
    test = base
    a = 0
    for i in range(2, N):
        if test(i):
            test = extend(i, test)
            a += i
    print(a)


main()
