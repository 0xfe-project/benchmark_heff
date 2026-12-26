# str_words: words split at b' ' and b'\n' (bytes.split, empty pieces
# dropped), counted in a collections.Counter (a dict) keyed by bytes, then
# sorted by bytes.
from collections import Counter


def main():
    try:
        with open("input.txt", "rb") as f:
            s = f.read()
    except OSError:
        print("no input.txt")
        raise SystemExit(1)
    counts = Counter(w for w in s.replace(b"\n", b" ").split(b" ") if w)
    words = sum(counts.values())
    best = total = 0
    for j, (_, c) in enumerate(sorted(counts.items())):
        best = max(best, c)
        total = (total + (j + 1) * c) % 1000000007
    print(f"words {words}\ndistinct {len(counts)}\nmax {best}\ncheck {total}")


main()
