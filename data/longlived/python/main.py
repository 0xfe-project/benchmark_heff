# longlived: a heap of many small long-lived objects: 1M records (id, a
# name string of its own, a score; tuples) live for the whole run, and 10
# passes each replace every record by a new tuple (the same id and name,
# the score rehashed) -- 10M records made and dropped while the 1M others
# live.  Prints the count, the names' total length and the scores' sum.
N = 1_000_000
PASSES = 10


def main():
    x = 42
    recs = []
    for i in range(N):
        x = x * 48271 % 2147483647
        recs.append((i, f"item{i}", x % 1000))
    for p in range(PASSES):
        for i, (rid, name, score) in enumerate(recs):
            recs[i] = (rid, name, (score * 31 + i + p) % 1000003)
    names = sum(len(r[1]) for r in recs)
    total = sum(r[2] for r in recs)
    print(f"records {N} names {names} checksum {total}")


main()
