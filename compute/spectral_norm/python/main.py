# spectral_norm: the benchmarks game's spectral-norm, N = 2500: 10 rounds
# of u <- AtA v, v <- AtA u from u = 1, A(i,j) = 1 / ((i+j)(i+j+1)/2 + i + 1),
# each sum over j in order; prints round(sqrt(u.v / v.v) * 1e9).
import math

N = 2500


def av(v):
    out = []
    for i in range(N):
        s = 0.0
        for j, x in enumerate(v):
            s += 1.0 / ((i + j) * (i + j + 1) // 2 + i + 1) * x
        out.append(s)
    return out


def atv(v):
    out = []
    for i in range(N):
        s = 0.0
        for j, x in enumerate(v):
            s += 1.0 / ((i + j) * (i + j + 1) // 2 + j + 1) * x
        out.append(s)
    return out


def main():
    u = [1.0] * N
    for _ in range(10):
        v = atv(av(u))
        u = atv(av(v))
    vbv = vv = 0.0
    for x, y in zip(u, v):
        vbv += x * y
        vv += y * y
    print(math.floor(math.sqrt(vbv / vv) * 1000000000.0 + 0.5))


main()
