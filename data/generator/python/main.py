# generator: each generator a generator function (yield), the two zipped.
N = 80_000_000


def squares():
    for i in range(N):
        yield (i * i) % 1000


def randoms():
    x = 42
    for _ in range(N):
        x = x * 48271 % 2147483647
        yield x % 1000


def main():
    total = above = 0
    for x, y in zip(squares(), randoms()):
        total += x * y
        if x > y:
            above += 1
    print(f"sum {total}\nabove {above}")


main()
