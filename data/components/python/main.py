# components: a pipeline of K components of six kinds behind one
# step(x) method (classes, two of them holding closures: Threshold's
# on_fire captures the one shared Stats object, Map's f captures a and
# b), T ticks of a MINSTD value pushed through it.
K = 1000
T = 100000
M = 1000003


class Rng:
    def __init__(self, seed):
        self.x = seed

    def next(self):
        self.x = self.x * 48271 % 2147483647
        return self.x


class Stats:
    def __init__(self):
        self.fired = 0
        self.fired_sum = 0


class Counter:
    def __init__(self):
        self.n = 0

    def step(self, x):
        self.n += 1
        return (x + self.n) % M


class Scale:
    def __init__(self, a):
        self.a = a

    def step(self, x):
        return x * self.a % M


class Accumulate:
    def __init__(self):
        self.acc = 0

    def step(self, x):
        self.acc = (self.acc + x) % M
        return self.acc


class Threshold:
    def __init__(self, limit, on_fire):
        self.limit = limit
        self.on_fire = on_fire

    def step(self, x):
        if x > self.limit:
            self.on_fire(x)
        return x


class Delay:
    def __init__(self):
        self.ring = [0, 0, 0, 0]
        self.pos = 0

    def step(self, x):
        out = self.ring[self.pos]
        self.ring[self.pos] = x
        self.pos = (self.pos + 1) % 4
        return out


class Map:
    def __init__(self, f):
        self.f = f

    def step(self, x):
        return self.f(x)


def make_on_fire(stats, a):
    def on_fire(x):
        stats.fired += 1
        stats.fired_sum = (stats.fired_sum + x * a) % M
    return on_fire


def make_affine(a, b):
    return lambda v: (v * a + b) % M


def main():
    rng = Rng(11)
    stats = Stats()
    pipeline = []
    for _ in range(K):
        r = rng.next()
        kind = r % 6
        a = r // 6 % 1000 + 1
        b = r // 6000 % 1000
        if kind == 0:
            pipeline.append(Counter())
        elif kind == 1:
            pipeline.append(Scale(a))
        elif kind == 2:
            pipeline.append(Accumulate())
        elif kind == 3:
            pipeline.append(Threshold(a * 1000, make_on_fire(stats, a)))
        elif kind == 4:
            pipeline.append(Delay())
        else:
            pipeline.append(Map(make_affine(a, b)))
    total = 0
    for _ in range(T):
        x = rng.next() % M
        for c in pipeline:
            x = c.step(x)
        total = (total + x) % M
    print("total", total)
    print("fired", stats.fired)
    print("firedsum", stats.fired_sum)


main()
