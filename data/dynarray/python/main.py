# dynarray: a Python list grown by append (no presizing), popped by pop.
N = 20_000_000


def main():
    a = []
    for i in range(N):
        a.append(i * 2654435761 % 1000003)
    for i in range(1, len(a)):
        a[i] = (a[i] + a[i - 1]) % 1000003
    x = 7
    reads = 0
    for _ in range(N):
        x = x * 48271 % 2147483647
        reads += a[x % len(a)]
    popped = 0
    while len(a) > N // 2:
        popped += a.pop()
    print(f"len {len(a)}\nreads {reads}\npopped {popped}\nlast {a[-1]}")


main()
