# edit_distance: the Levenshtein distance of two strings of L letters of
# "acgt" (each letter x % 4 of a MINSTD stream, x = x * 48271 % 2147483647,
# from 1 and from 2), by the dynamic programming table kept as two rows.
L = 15000


def letters(x):
    out = []
    for _ in range(L):
        x = x * 48271 % 2147483647
        out.append("acgt"[x % 4])
    return "".join(out)


def main():
    s, t = letters(1), letters(2)
    prev = list(range(L + 1))
    for i in range(1, L + 1):
        cur = [i] * (L + 1)
        si = s[i - 1]
        left = i
        for j in range(1, L + 1):
            d = prev[j - 1] + (si != t[j - 1])
            up = prev[j] + 1
            if up < d:
                d = up
            if left + 1 < d:
                d = left + 1
            cur[j] = left = d
        prev = cur
    print(f"distance {prev[L]}")


main()
