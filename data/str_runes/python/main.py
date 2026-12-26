# str_runes: the input decoded once (bytes.decode), then its code points
# iterated (ord of each character of the str), PASSES times.
PASSES = 8


def main():
    try:
        with open("input.txt", "rb") as f:
            s = f.read().decode("utf-8")
    except OSError:
        print("no input.txt")
        raise SystemExit(1)
    n = k = total = 0
    for _ in range(PASSES):
        for c in map(ord, s):
            n += 1
            if c >= 128:
                k += 1
                total += c
    print(f"runes {n}\nnonascii {k}\ncpsum {total}")


main()
