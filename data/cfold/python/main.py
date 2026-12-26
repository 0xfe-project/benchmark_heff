# cfold: the Perceus paper's cfold benchmark.  An expression tree made by
# mk(D, 1) (mk(0, v) is Var 1 if v == 0 else Val v; else
# Add(mk(n-1, v+1), mk(n-1, max(v-1, 0)))), evaluated (Var as 0); then
# reassociated (the sums and products made right-leaning chains), constant
# folded bottom up, and evaluated again.  Prints both values.  The chains
# are 2^D long and every pass recurses down them: sys.setrecursionlimit
# raised.  Immutable nodes, tuples (VAR, n), (VAL, v), (ADD, l, r),
# (MUL, l, r); a new one built wherever the algorithm builds one.
import sys

D = 21
VAR, VAL, ADD, MUL = 0, 1, 2, 3


def mk(n, v):
    if n == 0:
        return (VAR, 1) if v == 0 else (VAL, v)
    return (ADD, mk(n - 1, v + 1), mk(n - 1, max(v - 1, 0)))


def append_add(e0, e3):
    if e0[0] == ADD:
        return (ADD, e0[1], append_add(e0[2], e3))
    return (ADD, e0, e3)


def append_mul(e0, e3):
    if e0[0] == MUL:
        return (MUL, e0[1], append_mul(e0[2], e3))
    return (MUL, e0, e3)


def reassoc(e):
    tag = e[0]
    if tag == ADD:
        return append_add(reassoc(e[1]), reassoc(e[2]))
    if tag == MUL:
        return append_mul(reassoc(e[1]), reassoc(e[2]))
    return e


def cfold(e):
    tag = e[0]
    if tag == ADD:
        a = cfold(e[1])
        b = cfold(e[2])
        if a[0] == VAL:
            if b[0] == VAL:
                return (VAL, a[1] + b[1])
            if b[0] == ADD and b[2][0] == VAL:
                return (ADD, (VAL, a[1] + b[2][1]), b[1])
            if b[0] == ADD and b[1][0] == VAL:
                return (ADD, (VAL, a[1] + b[1][1]), b[2])
        return (ADD, a, b)
    if tag == MUL:
        a = cfold(e[1])
        b = cfold(e[2])
        if a[0] == VAL:
            if b[0] == VAL:
                return (VAL, a[1] * b[1])
            if b[0] == MUL and b[2][0] == VAL:
                return (MUL, (VAL, a[1] * b[2][1]), b[1])
            if b[0] == MUL and b[1][0] == VAL:
                return (MUL, (VAL, a[1] * b[1][1]), b[2])
        return (MUL, a, b)
    return e


def eval_(e):
    tag = e[0]
    if tag == VAR:
        return 0
    if tag == VAL:
        return e[1]
    if tag == ADD:
        return eval_(e[1]) + eval_(e[2])
    return eval_(e[1]) * eval_(e[2])


def main():
    e = mk(D, 1)
    print(eval_(e))
    print(eval_(cfold(reassoc(e))))


sys.setrecursionlimit(1 << 26)
main()
