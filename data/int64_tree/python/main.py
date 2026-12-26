# int64_tree: an unbalanced binary search tree of signed 64-bit keys, nodes
# as objects inserted into in place.  Python ints are unbounded: the LCG
# and the sum wrapped to 64 bits by a mask.
COUNT = 1_000_000
M = (1 << 64) - 1
SIGN = 1 << 63


class Node:
    __slots__ = ("l", "r", "k")

    def __init__(self, k):
        self.l = self.r = None
        self.k = k


def next_(x):
    return (((x * 6364136223846793005 + 1442695040888963407) & M) ^ SIGN) - SIGN


def insert(root, k):
    if root is None:
        return Node(k)
    t = root
    while True:
        if k < t.k:
            if t.l is None:
                t.l = Node(k)
                return root
            t = t.l
        elif t.k < k:
            if t.r is None:
                t.r = Node(k)
                return root
            t = t.r
        else:
            return root


def member(t, k):
    while t is not None:
        if k < t.k:
            t = t.l
        elif t.k < k:
            t = t.r
        else:
            return True
    return False


def total(acc, t):
    while t is not None:
        acc = (total(acc, t.l) + t.k) & M
        t = t.r
    return acc


def found(t, x):
    n = 0
    for _ in range(COUNT):
        x = next_(x)
        if member(t, x):
            n += 1
    return n


def main():
    t = None
    x = 1
    for _ in range(COUNT):
        x = next_(x)
        t = insert(t, x)
    hits = found(t, 1) + found(t, 2)
    print(f"check {hits} {(total(0, t) ^ SIGN) - SIGN}")


main()
