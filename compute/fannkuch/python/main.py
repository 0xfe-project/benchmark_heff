# fannkuch: the benchmarks game's fannkuch-redux, sequential: every
# permutation of 0..N-1 (in the game's order), each one's flips (the prefix
# reversed by a slice assignment until it starts with 0) counted; the
# checksum (flips added for even permutations, subtracted for odd) and the
# most flips.
N = 10


def main():
    perm1 = list(range(N))
    count = [0] * N
    maxflips = checksum = permcount = 0
    r = N
    while True:
        while r != 1:
            count[r - 1] = r
            r -= 1
        perm = perm1[:]
        flips = 0
        k = perm[0]
        while k:
            perm[: k + 1] = perm[k::-1]
            flips += 1
            k = perm[0]
        maxflips = max(maxflips, flips)
        checksum += -flips if permcount % 2 else flips
        while True:
            if r == N:
                print(f"{checksum}\nPfannkuchen({N}) = {maxflips}")
                return
            perm1.insert(r, perm1.pop(0))
            count[r] -= 1
            if count[r] > 0:
                break
            r += 1
        permcount += 1


main()
