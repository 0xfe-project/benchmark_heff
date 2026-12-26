# int64-mix: an LCG and a xorshift, all 64 bits used (heff issue #39's mix).
# Python ints are unbounded: each product wrapped to a signed 64-bit value,
# so that >> is the arithmetic shift.
STEPS = 200_000_000
M = (1 << 64) - 1
SIGN = 1 << 63


def mix(x, acc, n):
    while n > 0:
        y = (x * 6364136223846793005 + 1442695040888963407) & M
        y = (y ^ SIGN) - SIGN
        acc ^= y >> 29
        x = y
        n -= 1
    s = (x + acc) & M
    return (s ^ SIGN) - SIGN


print(mix(1, 0, STEPS))
