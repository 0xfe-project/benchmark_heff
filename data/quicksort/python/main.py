# quicksort: N Ints (x = x * 48271 % 2147483647 from 5, each x % 1e9)
# sorted in place by a hand-written quicksort: median of three, Hoare
# partition, insertion sort below 16 elements.  Then the first, median and
# last, the number of distinct values and the sum of (i + 1) * a[i] mod
# 1e9+7.  A list, plain functions.
N = 5000000
P = 1000000007


def insertion(a, lo, hi):
    for k in range(lo + 1, hi + 1):
        v = a[k]
        m = k - 1
        while m >= lo and a[m] > v:
            a[m + 1] = a[m]
            m -= 1
        a[m + 1] = v


def quicksort(a, lo, hi):
    if hi - lo < 16:
        insertion(a, lo, hi)
        return
    mid = lo + (hi - lo) // 2
    if a[mid] < a[lo]:
        a[lo], a[mid] = a[mid], a[lo]
    if a[hi] < a[lo]:
        a[lo], a[hi] = a[hi], a[lo]
    if a[hi] < a[mid]:
        a[mid], a[hi] = a[hi], a[mid]
    p = a[mid]
    i = lo - 1
    j = hi + 1
    while True:
        i += 1
        while a[i] < p:
            i += 1
        j -= 1
        while a[j] > p:
            j -= 1
        if i >= j:
            break
        a[i], a[j] = a[j], a[i]
    quicksort(a, lo, j)
    quicksort(a, j + 1, hi)


def main():
    a = [0] * N
    x = 5
    for i in range(N):
        x = x * 48271 % 2147483647
        a[i] = x % 1000000000
    quicksort(a, 0, N - 1)
    distinct = 1
    for i in range(1, N):
        if a[i] != a[i - 1]:
            distinct += 1
    check = 0
    for i, v in enumerate(a):
        check = (check + (i + 1) * v) % P
    print(f"n {N}\nfirst {a[0]}\nmedian {a[N // 2]}\nlast {a[N - 1]}\ndistinct {distinct}\ncheck {check}")


main()
