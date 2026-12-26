# rbtree_ck: the Perceus paper's rbtree-ck benchmark.  rbtree's red-black
# tree (Okasaki's insertion, as Koka's rbtree.kk writes it) from int keys
# to bools, the keys N-1, N-2, .., 0 inserted in that order (the value of
# key k is k % 10 == 0), but every FREQ-th tree made (the 0th, the
# FREQ-th, ..) kept in a list, newest first, so the old versions share
# nodes with the new ones and cannot be updated in place.  Prints the
# list's length, then the count of true values in its head (the newest
# kept) and in its last (the oldest).
# Immutable nodes, tuples (color, left, key, value, right), None the leaf;
# a new one built wherever the algorithm builds one.  The kept list a cons
# list of pairs.

N = 1000000
FREQ = 10
RED, BLACK = 0, 1


def is_red(t):
    return t is not None and t[0] == RED


def balance_left(l, k, v, r):
    if l is None:
        return None
    _, ll, ky, vy, ry = l
    if ll is not None and ll[0] == RED:
        _, lx, kx, vx, rx = ll
        return (RED, (BLACK, lx, kx, vx, rx), ky, vy, (BLACK, ry, k, v, r))
    if ry is not None and ry[0] == RED:
        _, lx, kx, vx, rx = ry
        return (RED, (BLACK, ll, ky, vy, lx), kx, vx, (BLACK, rx, k, v, r))
    return (BLACK, (RED, ll, ky, vy, ry), k, v, r)


def balance_right(l, k, v, r):
    if r is None:
        return None
    _, rl, ky, vy, rr = r
    if rl is not None and rl[0] == RED:
        _, lx, kx, vx, rx = rl
        return (RED, (BLACK, l, k, v, lx), kx, vx, (BLACK, rx, ky, vy, rr))
    if rr is not None and rr[0] == RED:
        _, ly, kz, vz, ry = rr
        return (RED, (BLACK, l, k, v, rl), ky, vy, (BLACK, ly, kz, vz, ry))
    return (BLACK, l, k, v, (RED, rl, ky, vy, rr))


def ins(t, k, v):
    if t is None:
        return (RED, None, k, v, None)
    c, l, kx, vx, r = t
    if c == RED:
        if k < kx:
            return (RED, ins(l, k, v), kx, vx, r)
        if k == kx:
            return (RED, l, k, v, r)
        return (RED, l, kx, vx, ins(r, k, v))
    if k < kx:
        if is_red(l):
            return balance_left(ins(l, k, v), kx, vx, r)
        return (BLACK, ins(l, k, v), kx, vx, r)
    if k == kx:
        return (BLACK, l, k, v, r)
    if is_red(r):
        return balance_right(l, kx, vx, ins(r, k, v))
    return (BLACK, l, kx, vx, ins(r, k, v))


def set_black(t):
    if t is None:
        return t
    _, l, k, v, r = t
    return (BLACK, l, k, v, r)


def insert(t, k, v):
    if is_red(t):
        return set_black(ins(t, k, v))
    return ins(t, k, v)


def fold(t, acc, f):
    while t is not None:
        _, l, k, v, r = t
        acc = f(k, v, fold(l, acc, f))
        t = r
    return acc


def count(t):
    return fold(t, 0, lambda k, v, r: r + 1 if v else r)


def main():
    t = None
    kept = None  # a linked list of (tree, rest), newest first
    for i in range(N):
        k = N - 1 - i
        t = insert(t, k, k % 10 == 0)
        if i % FREQ == 0:
            kept = (t, kept)
    length, last, c = 0, kept, kept
    while c is not None:
        length += 1
        last = c
        c = c[1]
    print(length)
    print(count(kept[0]))
    print(count(last[0]))


main()
