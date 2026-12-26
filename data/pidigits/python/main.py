# pidigits: the benchmarks game's pidigits, N = 5000 digits of pi by the
# unbounded spigot (Gibbons) on Python's arbitrary-precision ints; ten
# digits a line, then a tab, ':' and how many so far.
N = 5_000


def main():
    k, acc, den, num = 0, 0, 1, 1
    i = 0
    line = []
    out = []
    while i < N:
        k += 1
        k2 = k * 2 + 1
        acc += num * 2
        acc *= k2
        den *= k2
        num *= k
        if num > acc:
            continue
        d, r = divmod(num * 3 + acc, den)
        if r + num >= den:
            continue
        line.append(str(d))
        i += 1
        if i % 10 == 0 or i == N:
            out.append(f"{''.join(line).ljust(10)}\t:{i}")
            line = []
        acc -= den * d
        acc *= 10
        num *= 10
    print("\n".join(out))


main()
