# simplify: random expression trees (constants, x, +, -, *, negation;
# drawn from MINSTD, x = x * 48271 % 2147483647 from 42), each one's
# derivative by x (raw, sharing its subtrees), then that simplified bottom
# up by rewriting (constant folding mod 1000003, x+0, x*1, x*0, --x);
# the sizes of the three and the simplified one's value at x = 3 summed
# over the trees.  Trees are tuples tagged by their first field, taken
# apart by match.
import sys

sys.setrecursionlimit(10_000)

M = 1000003
TREES = 3000
DEPTH = 14

seed = 42


def nxt():
    global seed
    seed = seed * 48271 % 2147483647
    return seed


VAR = ("var",)
ZERO = ("const", 0)
ONE = ("const", 1)


def gen(d):
    x = nxt()
    if d == 0 or x % 6 == 0:
        y = nxt()
        return VAR if y % 3 == 0 else ("const", y % 10)
    op = x % 4
    if op == 0:
        return ("neg", gen(d - 1))
    a = gen(d - 1)
    b = gen(d - 1)
    return (("add", "sub", "mul")[op - 1], a, b)


def deriv(e):
    match e:
        case ("const", _):
            return ZERO
        case ("var",):
            return ONE
        case ("add", a, b):
            return ("add", deriv(a), deriv(b))
        case ("sub", a, b):
            return ("sub", deriv(a), deriv(b))
        case ("mul", a, b):
            return ("add", ("mul", deriv(a), b), ("mul", a, deriv(b)))
        case ("neg", a):
            return ("neg", deriv(a))


def add(a, b):
    match a, b:
        case ("const", x), ("const", y):
            return ("const", (x + y) % M)
        case ("const", 0), _:
            return b
        case _, ("const", 0):
            return a
    return ("add", a, b)


def sub(a, b):
    match a, b:
        case ("const", x), ("const", y):
            return ("const", (x - y) % M)
        case _, ("const", 0):
            return a
    return ("sub", a, b)


def mul(a, b):
    match a, b:
        case ("const", x), ("const", y):
            return ("const", x * y % M)
        case ("const", 0), _:
            return ZERO
        case _, ("const", 0):
            return ZERO
        case ("const", 1), _:
            return b
        case _, ("const", 1):
            return a
    return ("mul", a, b)


def neg(a):
    match a:
        case ("const", x):
            return ("const", (M - x) % M)
        case ("neg", y):
            return y
    return ("neg", a)


def simplify(e):
    match e:
        case ("add", a, b):
            return add(simplify(a), simplify(b))
        case ("sub", a, b):
            return sub(simplify(a), simplify(b))
        case ("mul", a, b):
            return mul(simplify(a), simplify(b))
        case ("neg", a):
            return neg(simplify(a))
    return e


def size(e):
    match e:
        case (_, a, b):
            return 1 + size(a) + size(b)
        case ("neg", a):
            return 1 + size(a)
    return 1


def value(e):
    match e:
        case ("const", c):
            return c
        case ("var",):
            return 3
        case ("add", a, b):
            return (value(a) + value(b)) % M
        case ("sub", a, b):
            return (value(a) - value(b)) % M
        case ("mul", a, b):
            return value(a) * value(b) % M
        case ("neg", a):
            return (M - value(a)) % M


def main():
    se = sd = ss = ev = 0
    for _ in range(TREES):
        e = gen(DEPTH)
        d = deriv(e)
        s = simplify(d)
        se += size(e)
        sd += size(d)
        ss += size(s)
        ev = (ev + value(s)) % M
    print(f"trees {TREES} sizes {se} {sd} {ss} eval {ev}")


main()
