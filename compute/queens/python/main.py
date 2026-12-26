# queens: the N queens' solutions counted by backtracking; the queens placed
# so far are a cons list of (head, tail) tuples, the latest first, each
# column of a row checked against all of them.
N = 13


def safe(c, d, qs):
    while qs is not None:
        q, qs = qs
        if not (c != q and c - q != d and q - c != d):
            return False
        d += 1
    return True


def place(size, row, qs):
    if row == size:
        return 1
    acc = 0
    for c in range(size):
        if safe(c, 1, qs):
            acc += place(size, row + 1, (c, qs))
    return acc


print(place(N, 0, None))
