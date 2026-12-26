# graph: a random directed graph of 1M nodes and 5M weighted edges
# (u, v, w drawn from MINSTD, x = x * 48271 % 2147483647 from 42: u and v
# x % V, w x % 100 + 1; adjacency lists in that order), a breadth-first
# search from node 0 (a collections.deque) and Dijkstra's shortest paths
# from node 0 (a binary heap, heapq, stale entries skipped).  Prints for
# each how many nodes it reached, the sum and the largest of their depths
# or distances.
import heapq
from collections import deque

V = 1_000_000
E = 5_000_000


def main():
    x = 42
    adj = [[] for _ in range(V)]
    for _ in range(E):
        x = x * 48271 % 2147483647
        u = x % V
        x = x * 48271 % 2147483647
        v = x % V
        x = x * 48271 % 2147483647
        adj[u].append((v, x % 100 + 1))
    depth = [-1] * V
    depth[0] = 0
    q = deque([0])
    while q:
        u = q.popleft()
        du = depth[u] + 1
        for v, _ in adj[u]:
            if depth[v] < 0:
                depth[v] = du
                q.append(v)
    reached = [d for d in depth if d >= 0]
    print(f"bfs reached {len(reached)} depthsum {sum(reached)} maxdepth {max(reached)}")
    inf = float("inf")
    dist = [inf] * V
    dist[0] = 0
    heap = [(0, 0)]
    while heap:
        d, u = heapq.heappop(heap)
        if d > dist[u]:
            continue
        for v, w in adj[u]:
            nd = d + w
            if nd < dist[v]:
                dist[v] = nd
                heapq.heappush(heap, (nd, v))
    reached = [d for d in dist if d != inf]
    print(f"dijkstra reached {len(reached)} distsum {sum(reached)} maxdist {max(reached)}")


main()
