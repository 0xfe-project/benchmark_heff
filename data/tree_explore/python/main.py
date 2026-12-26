# tree_explore: every root-to-leaf path of a tree of depth N (its subtrees
# shared, make(n) = Node(t, n, t) with t = make(n-1)) walked depth first,
# left (true) first, the direct version of the choose/get/put program: at
# each node the state s becomes operator(s, v), not restored when the walk
# backtracks; a leaf gives the state, and each node maps what its subtree
# gave by operator(v, x).  The results are collected into one list (each
# node mapping its subtree's slice in place); its maximum is the state the
# next of 10 rounds starts from.
N = 21


def operator(x, y):
    return abs(x - 503 * y + 37) % 1009


def make(n):
    if n == 0:
        return None  # a Leaf
    t = make(n - 1)
    return (t, n, t)


state = 0


def explore(t, out):
    global state
    if t is None:
        out.append(state)
        return
    l, v, r = t
    for b in (True, False):
        start = len(out)
        state = operator(state, v)
        explore(l if b else r, out)
        for i in range(start, len(out)):
            out[i] = operator(v, out[i])


tree = make(N)
for _ in range(10):
    out = []
    explore(tree, out)
    state = max(out)
print(state)
