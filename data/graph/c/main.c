// graph: a random directed graph of 1M nodes and 5M weighted edges (u, v,
// w drawn from MINSTD, x = x * 48271 % 2147483647 from 42: u and v x % V,
// w x % 100 + 1; adjacency in that order, kept as compressed rows), a
// breadth-first search from node 0 (an array queue) and Dijkstra's
// shortest paths from node 0 (a binary heap written here, stale entries
// skipped).  Prints for each how many nodes it reached, the sum and the
// largest of their depths or distances.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

#define V 1000000
#define E 5000000

typedef struct { long d; int v; } Item;
static Item *heap;
static size_t hn;

static void push(long d, int v) {
  size_t i = hn++;
  while (i > 0) {
    size_t p = (i - 1) / 2;
    if (heap[p].d <= d) break;
    heap[i] = heap[p];
    i = p;
  }
  heap[i] = (Item){d, v};
}

static Item pop(void) {
  Item top = heap[0], last = heap[--hn];
  size_t i = 0;
  for (;;) {
    size_t c = 2 * i + 1;
    if (c >= hn) break;
    if (c + 1 < hn && heap[c + 1].d < heap[c].d) c++;
    if (heap[c].d >= last.d) break;
    heap[i] = heap[c];
    i = c;
  }
  heap[i] = last;
  return top;
}

int main(void) {
  int *eu = malloc(E * sizeof(int)), *ev = malloc(E * sizeof(int)), *ew = malloc(E * sizeof(int));
  long x = 42;
  for (int e = 0; e < E; e++) {
    x = x * 48271 % 2147483647; eu[e] = (int)(x % V);
    x = x * 48271 % 2147483647; ev[e] = (int)(x % V);
    x = x * 48271 % 2147483647; ew[e] = (int)(x % 100 + 1);
  }
  int *start = calloc(V + 1, sizeof(int)), *to = malloc(E * sizeof(int)), *wt = malloc(E * sizeof(int)), *fill = calloc(V, sizeof(int));
  for (int e = 0; e < E; e++) start[eu[e] + 1]++;
  for (int v = 0; v < V; v++) start[v + 1] += start[v];
  for (int e = 0; e < E; e++) { int p = start[eu[e]] + fill[eu[e]]++; to[p] = ev[e]; wt[p] = ew[e]; }
  int *depth = malloc(V * sizeof(int)), *queue = malloc(V * sizeof(int));
  for (int v = 0; v < V; v++) depth[v] = -1;
  int qh = 0, qt = 0;
  depth[0] = 0;
  queue[qt++] = 0;
  while (qh < qt) {
    int u = queue[qh++];
    for (int p = start[u]; p < start[u + 1]; p++)
      if (depth[to[p]] < 0) { depth[to[p]] = depth[u] + 1; queue[qt++] = to[p]; }
  }
  long reached = 0, sum = 0, mx = 0;
  for (int v = 0; v < V; v++) if (depth[v] >= 0) { reached++; sum += depth[v]; if (depth[v] > mx) mx = depth[v]; }
  printf("bfs reached %ld depthsum %ld maxdepth %ld\n", reached, sum, mx);
  long *dist = malloc(V * sizeof(long));
  for (int v = 0; v < V; v++) dist[v] = INT64_MAX;
  heap = malloc((E + 1) * sizeof(Item));
  dist[0] = 0;
  push(0, 0);
  while (hn) {
    Item it = pop();
    if (it.d > dist[it.v]) continue;
    for (int p = start[it.v]; p < start[it.v + 1]; p++) {
      long nd = it.d + wt[p];
      if (nd < dist[to[p]]) { dist[to[p]] = nd; push(nd, to[p]); }
    }
  }
  reached = sum = mx = 0;
  for (int v = 0; v < V; v++) if (dist[v] != INT64_MAX) { reached++; sum += dist[v]; if (dist[v] > mx) mx = dist[v]; }
  printf("dijkstra reached %ld distsum %ld maxdist %ld\n", reached, sum, mx);
  return 0;
}
