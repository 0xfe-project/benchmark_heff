# binary_trees: a tree is a (left, right) tuple, a leaf (None, None); the
# garbage left to CPython's reference counting.
MAXDEPTH = 18


def make(d):
    return (None, None) if d == 0 else (make(d - 1), make(d - 1))


def check(t):
    l, r = t
    return 1 if l is None else 1 + check(l) + check(r)


def main():
    mx = MAXDEPTH
    print(f"stretch tree of depth {mx + 1}\t check: {check(make(mx + 1))}")
    longlived = make(mx)
    for d in range(4, mx + 1, 2):
        iters = 1 << (mx - d + 4)
        c = 0
        for _ in range(iters):
            c += check(make(d))
        print(f"{iters}\t trees of depth {d}\t check: {c}")
    print(f"long lived tree of depth {mx}\t check: {check(longlived)}")


main()
