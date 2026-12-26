# matmul: C = A x B, N x N matrices of floats, the naive O(N^3) product:
# each C(i,j) the dot product of A's row i and B's column j (B transposed
# by zip, the dot product sum(map(mul, ...))).  A(i,j) = (3i + 5j) % 17 - 8,
# B(i,j) = (7i + 2j) % 13 - 6: small integers, so every sum is exact.
# Prints the sum of C and C(N/2, N/3).
from operator import mul

N = 1000


def main():
    a = [[float((3 * i + 5 * j) % 17 - 8) for j in range(N)] for i in range(N)]
    b = [[float((7 * i + 2 * j) % 13 - 6) for j in range(N)] for i in range(N)]
    bt = list(zip(*b))
    c = [[sum(map(mul, row, col)) for col in bt] for row in a]
    total = sum(map(sum, c))
    print(f"sum {int(total)} center {int(c[N // 2][N // 3])}")


main()
