# fasta_revcomp: the benchmarks game's fasta of N = 1M made in memory (the
# ALU repeated, IUB codes and Homo sapiens bases drawn by the game's LCG
# against cumulative probabilities, lines of 60), then its
# reverse-complement (each record's sequence reversed by a slice and
# complemented by bytes.translate, lines of 60); prints each text's length
# and Adler-32 (zlib.adler32).
import zlib

N = 1_000_000
ALU = b"GGCCGGGCGCGGTGGCTCACGCCTGTAATCCCAGCACTTTGGGAGGCCGAGGCGGGCGGATCACCTGAGGTCAGGAGTTCGAGACCAGCCTGGCCAACATGGTGAAACCCCGTCTCTACTAAAAATACAAAAATTAGCCGGGCGTGGTGGCGCGCGCCTGTAATCCCAGCTACTCGGGAGGCTGAGGCAGGAGAATCGCTTGAACCCGGGAGGCGGAGGTTGCAGTGAGCCGAGATCGCGCCACTGCACTCCAGCCTGGGCGACAGAGCGAGACTCCGTCTCAAAAA"
IUB = [("a", 0.27), ("c", 0.12), ("g", 0.12), ("t", 0.27), ("B", 0.02), ("D", 0.02), ("H", 0.02), ("K", 0.02),
       ("M", 0.02), ("N", 0.02), ("R", 0.02), ("S", 0.02), ("V", 0.02), ("W", 0.02), ("Y", 0.02)]
HOMO = [("a", 0.3029549426680), ("c", 0.1979883004921), ("g", 0.1975473066391), ("t", 0.3015094502008)]
COMP = bytes.maketrans(b"ACBDGHKMNSRUTWVYacbdghkmnsrutwvy", b"TGVHCDMKNSYAAWBRTGVHCDMKNSYAAWBR")


def lines(seq):
    return b"".join(seq[i : i + 60] + b"\n" for i in range(0, len(seq), 60))


def fasta(n):
    parts = [b">ONE Homo sapiens alu\n"]
    reps = (2 * n) // len(ALU) + 1
    parts.append(lines((ALU * reps)[: 2 * n]))
    last = 42
    for header, table, count in ((b">TWO IUB ambiguity codes\n", IUB, 3 * n), (b">THREE Homo sapiens frequency\n", HOMO, 5 * n)):
        cum, p = [], 0.0
        for c, q in table:
            p += q
            cum.append((p, c))
        seq = []
        for _ in range(count):
            last = (last * 3877 + 29573) % 139968
            r = last / 139968.0
            for q, c in cum:
                if r < q:
                    break
            seq.append(c)
        parts.append(header)
        parts.append(lines("".join(seq).encode()))
    return b"".join(parts)


def revcomp(text):
    out = []
    for record in text.split(b">")[1:]:
        header, _, body = record.partition(b"\n")
        out.append(b">" + header + b"\n")
        out.append(lines(body.replace(b"\n", b"")[::-1].translate(COMP)))
    return b"".join(out)


def main():
    f = fasta(N)
    r = revcomp(f)
    print(f"fasta {len(f)} {zlib.adler32(f)}\nrevcomp {len(r)} {zlib.adler32(r)}")


main()
