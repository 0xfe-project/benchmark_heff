# closures: R rounds; each makes K fresh closures (lambdas capturing j
# and r), threads x through them, composes them into one g (lambdas
# capturing lambdas) and adds g(r) to the total.
import sys

K = 1000
R = 20000
M = 1000003


def affine(j, r):
    return lambda v: (v * (j % 7 + 1) + j + r) % M


def compose(f, g):
    return lambda v: f(g(v))


def main():
    sys.setrecursionlimit(10000)  # g(r) is a K-deep call chain
    x = 1
    total = 0
    for r in range(R):
        fs = [affine(j, r) for j in range(K)]
        for f in fs:
            x = f(x)
        g = lambda v: v
        for f in fs:
            g = compose(f, g)
        total = (total + g(r)) % M
    print("x", x)
    print("total", total)


main()
