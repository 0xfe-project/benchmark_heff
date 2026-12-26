# opt_floats: an optional float (None or a float) and an either-of-int64-or-
# float (a (is_left, value) tuple), made each step and taken apart at once.
# The LCG wrapped to a signed 64-bit value by a mask.
import math

STEPS = 50_000_000
M = (1 << 64) - 1
SIGN = 1 << 63


def next_(x):
    return (((x * 6364136223846793005 + 1442695040888963407) & M) ^ SIGN) - SIGN


def ratio(i):
    if i % 7 == 0:
        return None
    return (i % 1000) / (i % 7)


def pick(x, i):
    if i % 3 == 0:
        return (True, x)
    return (False, (i % 512) * 0.25)


def main():
    x = 1
    ints = nothings = 0
    floats = 0.0
    for i in range(STEPS):
        x = next_(x)
        left, e = pick(x, i)
        m = ratio(i)
        if left:
            ints ^= e
        floats = floats + (m if m is not None else 0.0)
        if not left:
            floats = floats + e
        if m is None:
            nothings += 1
    print(f"check {ints} {math.floor(floats)} {nothings}")


main()
