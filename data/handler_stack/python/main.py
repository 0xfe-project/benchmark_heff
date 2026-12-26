# handler_stack: the reader, the writer and the state are a context object
# passed along; the exception a Thrown raised by guarded and caught by step.
N = 30_000_000


class Ctx:
    __slots__ = ("k", "state", "told")

    def __init__(self, k, state, told):
        self.k, self.state, self.told = k, state, told


class Thrown(Exception):
    def __init__(self, v):
        self.v = v


def guarded(s2):
    if s2 % 13 == 0:
        raise Thrown(s2)
    return 1


def step(c, i):
    s2 = (c.state * c.k + i) % 1000003
    c.state = s2
    if s2 % 10 == 0:
        c.told += s2
    try:
        return guarded(s2)
    except Thrown as t:
        return -(t.v % 5)


def main():
    c = Ctx(7, 1, 0)
    acc = 0
    for i in range(N):
        acc += step(c, i)
    print(f"acc {acc}\nstate {c.state}\ntold {c.told}")


main()
