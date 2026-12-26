# resume_nontail: what the handler does after each resumption, written
# direct: run(i) = 10 if i == 0 else operator(i, run(i - 1)), plain non-tail
# recursion N deep (the recursion limit raised); R runs, at depths N + r % 7,
# summed.
import sys

N = 10000
R = 20000

sys.setrecursionlimit(N + 1000)


def operator(x, y):
    return abs(x - 503 * y + 37) % 1009


def run(i):
    if i == 0:
        return 10
    return operator(i, run(i - 1))


def main():
    total = 0
    for r in range(R):
        total += run(N + r % 7)
    print(total)


main()
