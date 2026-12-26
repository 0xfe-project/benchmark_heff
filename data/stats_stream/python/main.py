# stats_stream: N MINSTD samples folded into running statistics: a Stats
# object (__slots__) updated in place, a list of CatStats objects, a
# histogram list, and a collections.deque (maxlen W) for the sliding window.
import sys
from collections import deque

N = 100_000_000
W = 1000
P = 1000000007


class Stats:
    __slots__ = ("count", "total", "sumsq", "minv", "maxv", "run", "longest", "lastv")

    def __init__(self):
        self.count = 0
        self.total = 0
        self.sumsq = 0
        self.minv = 10000
        self.maxv = -1
        self.run = 0
        self.longest = 0
        self.lastv = -1

    def add(self, v):
        self.count += 1
        self.total += v
        self.sumsq = (self.sumsq + v * v) % P
        if v < self.minv:
            self.minv = v
        if v > self.maxv:
            self.maxv = v
        self.run = self.run + 1 if v > self.lastv else 1
        if self.run > self.longest:
            self.longest = self.run
        self.lastv = v


class CatStats:
    __slots__ = ("n", "sum", "maxv")

    def __init__(self):
        self.n = 0
        self.sum = 0
        self.maxv = -1

    def add(self, v):
        self.n += 1
        self.sum += v
        if v > self.maxv:
            self.maxv = v


def main():
    st = Stats()
    cats = [CatStats() for _ in range(16)]
    hist = [0] * 100
    window = deque(maxlen=W)
    wsum = wtotal = wmax = 0
    x = 3
    for _ in range(N):
        x = x * 48271 % 2147483647
        v = x % 10000
        c = x // 10000 % 16
        st.add(v)
        cats[c].add(v)
        hist[v // 100] += 1
        if len(window) == W:
            wsum -= window[0]
        window.append(v)
        wsum += v
        if len(window) == W:
            wtotal = (wtotal + wsum) % P
            if wsum > wmax:
                wmax = wsum
    k = sum((c + 1) * (cs.n + cs.sum % P + cs.maxv) for c, cs in enumerate(cats)) % P
    h = sum((b + 1) * n for b, n in enumerate(hist)) % P
    sys.stdout.write(f"count {st.count}\ntotal {st.total}\nsumsq {st.sumsq}\nmin {st.minv}\nmax {st.maxv}\n"
                     f"longest {st.longest}\ncats {k}\nhist {h}\nwtotal {wtotal}\nwmax {wmax}\n")


main()
