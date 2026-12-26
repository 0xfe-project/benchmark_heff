# parsing_dollars: a parser of lines of '$'s reading characters made on
# demand by a feeder object (its i, j: for i in 1..N, a '\n' then i '$'s,
# then one more '\n'); each line's count emitted to a summer object;
# read gives None for stop, which leaves the parse loop.
N = 30000


class Feeder:
    __slots__ = ("n", "i", "j")

    def __init__(self, n):
        self.n = n
        self.i = 0
        self.j = 0

    def read(self):
        if self.i > self.n:
            return None  # stop
        if self.j == 0:
            self.i += 1
            self.j = self.i
            return "\n"
        self.j -= 1
        return "$"


class Summer:
    __slots__ = ("total",)

    def __init__(self):
        self.total = 0

    def emit(self, a):
        self.total += a


def parse(feeder, summer):
    a = 0
    while True:
        c = feeder.read()
        if c == "$":
            a += 1
        elif c == "\n":
            summer.emit(a)
            a = 0
        else:
            return


def main():
    summer = Summer()
    parse(Feeder(N), summer)
    print(summer.total)


main()
