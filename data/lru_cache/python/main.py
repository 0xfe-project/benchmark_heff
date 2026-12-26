# lru_cache: an LRU cache of C entries from Int keys to a use count,
# driven by N accesses whose keys come from MINSTD (x = x * 48271 %
# 2147483647, from 7): r % 4 == 0 picks (r // 4) % 1000000, else
# (r // 4) % 100000.  A hit bumps the count and makes the entry the most
# recently used; a miss evicts the least recently used one when full
# (evsum += key * count) and inserts the key with count 1.  At the end
# check = sum over the entries, most recently used first, of
# (rank + 1) * (key + count), mod P.
# The Python idiom: collections.OrderedDict, move_to_end on a hit,
# popitem(last=False) to evict the least recent.
from collections import OrderedDict

C = 200000
N = 10000000
P = 1000000007


def main():
    cache = OrderedDict()
    hits = misses = evictions = evsum = 0
    x = 7
    for _ in range(N):
        x = x * 48271 % 2147483647
        key = (x // 4) % 1000000 if x % 4 == 0 else (x // 4) % 100000
        if key in cache:
            hits += 1
            cache[key] += 1
            cache.move_to_end(key)
        else:
            misses += 1
            if len(cache) == C:
                k, c = cache.popitem(last=False)
                evictions += 1
                evsum = (evsum + k * c) % P
            cache[key] = 1
    check = 0
    for rank, (k, c) in enumerate(reversed(cache.items())):
        check = (check + (rank + 1) * (k + c)) % P
    print("hits", hits)
    print("misses", misses)
    print("evictions", evictions)
    print("evsum", evsum)
    print("check", check)


main()
