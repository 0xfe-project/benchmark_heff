# product_early: the product of a list [N, N-1, ..., 1, 0] (a cons list of
# tuples, built once) by non-tail recursion, abandoned at the 0: done(0) is a
# Done exception raised from N frames deep and caught (the recursion limit
# raised).  R times, each answer plus r summed.
import sys

N = 10000
R = 10000

sys.setrecursionlimit(N + 1000)


class Done(Exception):
    def __init__(self, v):
        self.v = v


def product(xs):
    if xs is None:
        return 1
    y, ys = xs
    if y == 0:
        raise Done(0)
    return y * product(ys)


def main():
    xs = None
    for i in range(N + 1):
        xs = (i, xs)
    total = 0
    for r in range(R):
        try:
            v = product(xs)
        except Done as d:
            v = d.v
        total += v + r
    print(total)


main()
