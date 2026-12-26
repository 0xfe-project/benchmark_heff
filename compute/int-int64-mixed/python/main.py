# int-int64-mixed: an int counter hashed into a 64-bit value (FNV-1a style,
# h = (h ^ i) * prime, wrapped to 64 bits by a mask), bits of the hash added
# back to an int sum.
STEPS = 200_000_000
MASK = (1 << 64) - 1


def signed(x):
    return x - (1 << 64) if x >> 63 else x


def main():
    h = -3750763034362895579 & MASK
    acc = 0
    for i in range(STEPS):
        h = ((h ^ i) * 1099511628211) & MASK
        acc += ((h >> 20) & 1023) + i % 7
    print(acc, signed(h))


main()
