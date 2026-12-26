# bigrams: the text split into lines and each line into words at ' '; each
# word and each pair of consecutive words on a line (a key w1 + " " + w2)
# counted in a collections.Counter; the bigram keys sorted().
from collections import Counter

P = 1000000007


def top(counts):
    # the most frequent key, the smallest of those tied
    return min(counts.items(), key=lambda kv: (-kv[1], kv[0]))


def main():
    with open("input.txt", encoding="ascii") as f:
        text = f.read()
    counts1 = Counter()
    counts2 = Counter()
    words = bigrams = 0
    for line in text.split("\n"):
        if not line:
            continue
        ws = line.split(" ")
        counts1.update(ws)
        words += len(ws)
        for a, b in zip(ws, ws[1:]):
            counts2[a + " " + b] += 1
            bigrams += 1
    check = 0
    for r, key in enumerate(sorted(counts2)):
        check = (check + (r + 1) * counts2[key]) % P
    tw, tn = top(counts1)
    tb, tbn = top(counts2)
    print(f"words {words}\nbigrams {bigrams}\ndistinct_words {len(counts1)}\ndistinct_bigrams {len(counts2)}")
    print(f"top_word {tw} {tn}\ntop_bigram {tb} {tbn}\ncheck {check}")


main()
