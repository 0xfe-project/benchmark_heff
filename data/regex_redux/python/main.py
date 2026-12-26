# regex_redux: the benchmarks game's regex-redux on input.txt (FASTA): the
# headers and line feeds removed (">[^\n]*\n|\n"), the nine variants'
# matches counted, then the five IUB substitutions made one after another;
# prints the counts and the three lengths.  Module re, on bytes.
import re

VARIANTS = [
    "agggtaaa|tttaccct", "[cgt]gggtaaa|tttaccc[acg]", "a[act]ggtaaa|tttacc[agt]t",
    "ag[act]gtaaa|tttac[agt]ct", "agg[act]taaa|ttta[agt]cct", "aggg[acg]aaa|ttt[cgt]ccct",
    "agggt[cgt]aa|tt[acg]accct", "agggta[cgt]a|t[acg]taccct", "agggtaa[cgt]|[acg]ttaccct",
]
SUBST = [("tHa[Nt]", "<4>"), ("aND|caN|Ha[DS]|WaS", "<3>"), ("a[NSt]|BY", "<2>"), ("<[^>]*>", "|"), (r"\|[^|][^|]*\|", "-")]


def main():
    try:
        with open("input.txt", "rb") as f:
            text = f.read()
    except OSError:
        print("no input.txt")
        raise SystemExit(1)
    seq = re.sub(b">[^\n]*\n|\n", b"", text)
    for v in VARIANTS:
        print(v, len(re.findall(v.encode(), seq)))
    s = seq
    for p, r in SUBST:
        s = re.sub(p.encode(), r.encode(), s)
    print(f"\n{len(text)}\n{len(seq)}\n{len(s)}")


main()
