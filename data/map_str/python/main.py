# map_str: a mutable AVL tree (recursive insert) written by hand -- Python's
# standard library has no ordered map -- keys "k<decimal>" (str comparison).
N = 1_000_000


class Node:
    __slots__ = ("k", "v", "h", "l", "r")

    def __init__(self, k, v):
        self.k, self.v, self.h = k, v, 1
        self.l = self.r = None


def height(t):
    return t.h if t is not None else 0


def update(t):
    t.h = 1 + max(height(t.l), height(t.r))


def rot_right(y):
    x = y.l
    y.l, x.r = x.r, y
    update(y)
    update(x)
    return x


def rot_left(x):
    y = x.r
    x.r, y.l = y.l, x
    update(x)
    update(y)
    return y


def balance(t):
    update(t)
    b = height(t.l) - height(t.r)
    if b > 1:
        if height(t.l.l) < height(t.l.r):
            t.l = rot_left(t.l)
        return rot_right(t)
    if b < -1:
        if height(t.r.r) < height(t.r.l):
            t.r = rot_right(t.r)
        return rot_left(t)
    return t


class AVLMap:
    def __init__(self):
        self.root = None
        self.size = 0

    def insert(self, k, v):
        self.root = self._insert(self.root, k, v)

    def _insert(self, t, k, v):
        if t is None:
            self.size += 1
            return Node(k, v)
        if k < t.k:
            t.l = self._insert(t.l, k, v)
        elif k > t.k:
            t.r = self._insert(t.r, k, v)
        else:
            t.v = v
            return t
        return balance(t)

    def get(self, k):
        t = self.root
        while t is not None:
            if k < t.k:
                t = t.l
            elif k > t.k:
                t = t.r
            else:
                return t
        return None


def main():
    m = AVLMap()
    x = 42
    for i in range(N):
        x = x * 48271 % 2147483647
        m.insert(f"k{x % (2 * N)}", i)
    hits = total = 0
    for _ in range(N):
        x = x * 48271 % 2147483647
        f = m.get(f"k{x % (2 * N)}")
        if f is not None:
            hits += 1
            total += f.v
    print(f"size {m.size}\nhits {hits}\nsum {total}")


main()
