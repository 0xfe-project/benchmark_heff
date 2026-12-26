# persistent_map: a persistent (immutable, path-copying) AVL map from int
# to int, written here (Python has no persistent map): 300k inserts of
# MINSTD keys x % 1M (x = x * 48271 % 2147483647, from 42), the version
# kept, then 150k deletes; 300k more keys looked up in both versions.
# Prints both sizes, both hit counts and the sum of the last version's
# values.  Nodes are (key, value, height, left, right) tuples.
N = 300_000


def height(t):
    return t[2] if t else 0


def node(l, k, v, r):
    hl, hr = height(l), height(r)
    return (k, v, (hl if hl > hr else hr) + 1, l, r)


def bal(l, k, v, r):
    hl, hr = height(l), height(r)
    if hl > hr + 1:
        lk, lv, _, ll, lr = l
        if height(ll) >= height(lr):
            return node(ll, lk, lv, node(lr, k, v, r))
        lrk, lrv, _, lrl, lrr = lr
        return node(node(ll, lk, lv, lrl), lrk, lrv, node(lrr, k, v, r))
    if hr > hl + 1:
        rk, rv, _, rl, rr = r
        if height(rr) >= height(rl):
            return node(node(l, k, v, rl), rk, rv, rr)
        rlk, rlv, _, rll, rlr = rl
        return node(node(l, k, v, rll), rlk, rlv, node(rlr, rk, rv, rr))
    return node(l, k, v, r)


def insert(t, k, v):
    if not t:
        return (k, v, 1, None, None)
    tk, tv, _, l, r = t
    if k < tk:
        return bal(insert(l, k, v), tk, tv, r)
    if k > tk:
        return bal(l, tk, tv, insert(r, k, v))
    return (k, v, t[2], l, r)


def remove_min(t):
    k, v, _, l, r = t
    if not l:
        return r
    return bal(remove_min(l), k, v, r)


def min_binding(t):
    while t[3]:
        t = t[3]
    return t[0], t[1]


def delete(t, k):
    if not t:
        return t
    tk, tv, _, l, r = t
    if k < tk:
        return bal(delete(l, k), tk, tv, r)
    if k > tk:
        return bal(l, tk, tv, delete(r, k))
    if not l:
        return r
    if not r:
        return l
    mk, mv = min_binding(r)
    return bal(l, mk, mv, remove_min(r))


def member(t, k):
    while t:
        tk = t[0]
        if k < tk:
            t = t[3]
        elif k > tk:
            t = t[4]
        else:
            return True
    return False


def fold(t):
    """(size, sum of values)"""
    size = total = 0
    stack = [t] if t else []
    while stack:
        n = stack.pop()
        size += 1
        total += n[1]
        if n[3]:
            stack.append(n[3])
        if n[4]:
            stack.append(n[4])
    return size, total


def main():
    x = 42
    m = None
    for i in range(N):
        x = x * 48271 % 2147483647
        m = insert(m, x % 1000000, i)
    v1 = m
    for _ in range(N // 2):
        x = x * 48271 % 2147483647
        m = delete(m, x % 1000000)
    h1 = h2 = 0
    for _ in range(N):
        x = x * 48271 % 2147483647
        k = x % 1000000
        h1 += member(v1, k)
        h2 += member(m, k)
    s1, _ = fold(v1)
    s2, total = fold(m)
    print(f"size1 {s1} size2 {s2} hits1 {h1} hits2 {h2} sum {total}")


main()
