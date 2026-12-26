# graphemes: input.txt split into lines and words (' '), each word into
# grapheme clusters by the restricted rule over its str's code points (the
# stdlib has no UAX #29 segmentation); clusters counted in a dict keyed by
# the cluster's str; each word reversed by clusters into a reversed text,
# hashed code point by code point: h = (h * 31 + cp) mod 1000000007.
P = 1000000007


def extends(c):
    return 0x300 <= c <= 0x36F or c == 0xFE0F or c == 0x20E3 or 0x1F3FB <= c <= 0x1F3FF or c == 0x200D


def regional(c):
    return 0x1F1E6 <= c <= 0x1F1FF


def clusters(word):
    out = []
    cur = ""
    after_zwj = False
    for ch in word:
        c = ord(ch)
        if cur and (extends(c) or after_zwj or (regional(c) and len(cur) == 1 and regional(ord(cur)))):
            cur += ch
        else:
            if cur:
                out.append(cur)
            cur = ch
        after_zwj = c == 0x200D
    if cur:
        out.append(cur)
    return out


def main():
    with open("input.txt", encoding="utf-8") as f:
        text = f.read()
    lines = text.split("\n")
    if lines and lines[-1] == "":
        lines.pop()
    words = graphemes = scalars = 0
    counts = {}
    out = []
    for line in lines:
        rev = []
        for word in line.split(" "):
            words += 1
            g = clusters(word)
            graphemes += len(g)
            scalars += len(word)
            for c in g:
                counts[c] = counts.get(c, 0) + 1
            rev.append("".join(reversed(g)))
        out.append(" ".join(rev))
        out.append("\n")
    h = 0
    for ch in "".join(out):
        h = (h * 31 + ord(ch)) % P
    print(f"lines {len(lines)}")
    print(f"words {words}")
    print(f"graphemes {graphemes}")
    print(f"scalars {scalars}")
    print(f"distinct {len(counts)}")
    print(f"maxcount {max(counts.values())}")
    print(f"hash {h}")


main()
