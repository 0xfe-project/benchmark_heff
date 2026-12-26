# particles: a list of objects, updated in place.  (C's integer division
# truncates toward zero: so does the helper below, unlike //.)
COUNT = 1000
STEPS = 400_000


class P:
    __slots__ = ("x", "y", "vx", "vy", "hits")

    def __init__(self, x, y, vx, vy):
        self.x, self.y, self.vx, self.vy, self.hits = x, y, vx, vy, 0


def div_trunc(a, b):
    q = abs(a) // abs(b)
    return q if (a >= 0) == (b > 0) else -q


def main():
    ps = [P(k * 7919 % 100000, k * 104729 % 100000, k % 201 - 100, k % 151 - 75) for k in range(COUNT)]
    for _ in range(STEPS):
        for p in ps:
            p.vy -= 1
            p.x += p.vx
            p.y += p.vy
            if p.x < 0:
                p.x = -p.x
                p.vx = -p.vx
                p.hits += 1
            elif p.x >= 100000:
                p.x = 199998 - p.x
                p.vx = -p.vx
                p.hits += 1
            if p.y < 0:
                p.y = -p.y
                p.vy = div_trunc(-p.vy * 9, 10)
                p.hits += 1
    s = sum(p.x + 3 * p.y + 7 * p.hits + abs(p.vx) + abs(p.vy) for p in ps)
    print(f"check {s}")


main()
