# knucleotide: the benchmarks game's k-nucleotide on input.txt (FASTA):
# the >THREE sequence (upper-cased) and its k-mers counted in a dict for
# k = 1, 2, 3, 4, 6, 12, 18 (each a slice of the str); prints the 1-mers
# and 2-mers by count (then by name) and the counts of five sequences.
# (Counts, not the game's percentages: no float to round.)
from collections import Counter


def counts(seq, k):
    return Counter(seq[i : i + k] for i in range(len(seq) - k + 1))


def main():
    try:
        with open("input.txt", "rb") as f:
            text = f.read().decode("latin-1")
    except OSError:
        print("no input.txt")
        raise SystemExit(1)
    start = text.index("\n", text.index(">THREE")) + 1
    end = text.find(">", start)
    seq = text[start : end if end >= 0 else len(text)].replace("\n", "").upper()
    out = []
    for k in (1, 2):
        for name, c in sorted(counts(seq, k).items(), key=lambda kv: (-kv[1], kv[0])):
            out.append(f"{name} {c}")
        out.append("")
    for s in ("GGT", "GGTA", "GGTATT", "GGTATTTTAATT", "GGTATTTTAATTTATAGT"):
        out.append(f"{counts(seq, len(s))[s]}\t{s}")
    print("\n".join(out))


main()
