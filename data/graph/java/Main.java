// graph: a random directed graph of 1M nodes and 5M weighted edges (u, v,
// w drawn from MINSTD, x = x * 48271 % 2147483647 from 42: u and v x % V,
// w x % 100 + 1; adjacency kept as compressed rows in int[]s, in that
// order), a breadth-first search from node 0 (an ArrayDeque) and
// Dijkstra's shortest paths from node 0 (java.util.PriorityQueue of long[]
// pairs, stale entries skipped).  Prints for each how many nodes it
// reached, the sum and the largest of their depths or distances.
import java.util.ArrayDeque;
import java.util.Arrays;
import java.util.PriorityQueue;

public class Main {
    static final int V = 1000000, E = 5000000;

    public static void main(String[] args) {
        int[] eu = new int[E], ev = new int[E], ew = new int[E];
        long x = 42;
        for (int e = 0; e < E; e++) {
            x = x * 48271 % 2147483647; eu[e] = (int) (x % V);
            x = x * 48271 % 2147483647; ev[e] = (int) (x % V);
            x = x * 48271 % 2147483647; ew[e] = (int) (x % 100 + 1);
        }
        int[] start = new int[V + 1], to = new int[E], wt = new int[E], fill = new int[V];
        for (int e = 0; e < E; e++) start[eu[e] + 1]++;
        for (int v = 0; v < V; v++) start[v + 1] += start[v];
        for (int e = 0; e < E; e++) { int p = start[eu[e]] + fill[eu[e]]++; to[p] = ev[e]; wt[p] = ew[e]; }
        int[] depth = new int[V];
        Arrays.fill(depth, -1);
        depth[0] = 0;
        ArrayDeque<Integer> q = new ArrayDeque<>();
        q.add(0);
        while (!q.isEmpty()) {
            int u = q.poll();
            for (int p = start[u]; p < start[u + 1]; p++)
                if (depth[to[p]] < 0) { depth[to[p]] = depth[u] + 1; q.add(to[p]); }
        }
        long r = 0, s = 0, m = 0;
        for (int d : depth) if (d >= 0) { r++; s += d; m = Math.max(m, d); }
        System.out.println("bfs reached " + r + " depthsum " + s + " maxdepth " + m);
        long[] dist = new long[V];
        Arrays.fill(dist, Long.MAX_VALUE);
        dist[0] = 0;
        PriorityQueue<long[]> pq = new PriorityQueue<>((a, b) -> Long.compare(a[0], b[0]));
        pq.add(new long[] {0, 0});
        while (!pq.isEmpty()) {
            long[] it = pq.poll();
            int u = (int) it[1];
            if (it[0] > dist[u]) continue;
            for (int p = start[u]; p < start[u + 1]; p++) {
                long nd = it[0] + wt[p];
                if (nd < dist[to[p]]) { dist[to[p]] = nd; pq.add(new long[] {nd, to[p]}); }
            }
        }
        r = s = m = 0;
        for (long d : dist) if (d != Long.MAX_VALUE) { r++; s += d; m = Math.max(m, d); }
        System.out.println("dijkstra reached " + r + " distsum " + s + " maxdist " + m);
    }
}
