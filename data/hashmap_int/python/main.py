# hashmap_int: Python's dict, int keys and values.
N = 4_000_000


def main():
    m = {}
    x = 42
    for i in range(N):
        x = x * 48271 % 2147483647
        m[x % (2 * N)] = i
    size = len(m)
    hits = total = 0
    for _ in range(N):
        x = x * 48271 % 2147483647
        v = m.get(x % (2 * N))
        if v is not None:
            hits += 1
            total += v
    deleted = 0
    for _ in range(N // 2):
        x = x * 48271 % 2147483647
        k = x % (2 * N)
        if k in m:
            del m[k]
            deleted += 1
    print(f"size {size}\nhits {hits}\nsum {total}\ndeleted {deleted}\nleft {len(m)}")


main()
