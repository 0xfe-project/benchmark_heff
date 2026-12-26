# int64-bits: xorshift64 stream, SWAR popcount and bit reversal by hand (no
# int.bit_count), STEPS values, every value masked to 64 bits.  Prints the
# sum of the counts and a hash of the reversals (h = h * 31 ^ reverse(x)).
STEPS = 125_000_000
M = (1 << 64) - 1


def xorshift(x):
    x ^= (x << 13) & M
    x ^= x >> 7
    x ^= (x << 17) & M
    return x


def popcount(x):
    a = x - ((x >> 1) & 0x5555555555555555)
    b = (a & 0x3333333333333333) + ((a >> 2) & 0x3333333333333333)
    c = (b + (b >> 4)) & 0x0F0F0F0F0F0F0F0F
    return ((c * 0x0101010101010101) & M) >> 56


def reverse(x):
    x = ((x >> 1) & 0x5555555555555555) | ((x & 0x5555555555555555) << 1)
    x = ((x >> 2) & 0x3333333333333333) | ((x & 0x3333333333333333) << 2)
    x = ((x >> 4) & 0x0F0F0F0F0F0F0F0F) | ((x & 0x0F0F0F0F0F0F0F0F) << 4)
    x = ((x >> 8) & 0x00FF00FF00FF00FF) | ((x & 0x00FF00FF00FF00FF) << 8)
    x = ((x >> 16) & 0x0000FFFF0000FFFF) | ((x & 0x0000FFFF0000FFFF) << 16)
    return (x >> 32) | ((x << 32) & M)


def main():
    x, pop, h = 88172645463325252, 0, 0
    for _ in range(STEPS):
        x = xorshift(x)
        pop += popcount(x)
        h = ((h * 31) & M) ^ reverse(x)
    print(pop, h)


main()
