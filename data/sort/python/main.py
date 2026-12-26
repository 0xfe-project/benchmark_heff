# sort: the library's sort (list.sort, Timsort) of 1M ints, 300k strings
# ("s" and a number, by code point = byte here) and 500k records (by key,
# then id descending: a key function), all drawn from one MINSTD stream
# (x = x * 48271 % 2147483647, from 42).  Each sorted sequence's checksum:
# the sum of (rank + 1) * value mod 1e9+7 (a string's value its number, a
# record's its id).
M = 1000000007


def main():
    x = 42

    def nxt():
        nonlocal x
        x = x * 48271 % 2147483647
        return x

    ints = [nxt() for _ in range(1000000)]
    strs = [f"s{nxt()}" for _ in range(300000)]
    recs = [(nxt() % 1000, i) for i in range(500000)]
    ints.sort()
    strs.sort()
    recs.sort(key=lambda r: (r[0], -r[1]))

    def check(values):
        c = 0
        for i, v in enumerate(values, 1):
            c = (c + i * v) % M
        return c

    print(f"ints {check(ints)}")
    print(f"strings {check(int(s[1:]) for s in strs)}")
    print(f"records {check(r[1] for r in recs)}")


main()
