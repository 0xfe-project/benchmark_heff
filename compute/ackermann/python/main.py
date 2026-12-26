# ackermann: Ackermann's function A(3, 10) by its plain recursion (deep:
# some 8000 frames, 44M calls; the recursion limit raised for it).
import sys

sys.setrecursionlimit(100_000)


def ack(m, n):
    if m == 0:
        return n + 1
    if n == 0:
        return ack(m - 1, 1)
    return ack(m - 1, ack(m, n - 1))


print(f"ack(3,10) = {ack(3, 10)}")
