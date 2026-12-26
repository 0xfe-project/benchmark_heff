# nqueens_amb: the N queens' solutions counted, the direct version of the
# amb (pick/fail) program: for each column, each row 1..N in order is
# picked and checked against the queens placed so far (a cons list of
# tuples, the latest first); a solution counts 1, a failed check 0.
N = 13


def safe(queen, diag, xs):
    while xs is not None:
        q, xs = xs
        if not (queen != q and queen != q + diag and queen != q - diag):
            return False
        diag += 1
    return True


def place(size, column, rest):
    if column == 0:
        return 1
    acc = 0
    for i in range(1, size + 1):
        if safe(i, 1, rest):
            acc += place(size, column - 1, (i, rest))
    return acc


print(place(N, N, None))
