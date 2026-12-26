// graph: a random directed graph of 1M nodes and 5M weighted edges (u, v,
// w drawn from MINSTD, x = x * 48271 % 2147483647 from 42: u and v x % V,
// w x % 100 + 1; adjacency slices in that order), a breadth-first search
// from node 0 (a slice queue) and Dijkstra's shortest paths from node 0
// (container/heap, stale entries skipped).  Prints for each how many nodes
// it reached, the sum and the largest of their depths or distances.
package main

import (
	"container/heap"
	"fmt"
	"math"
)

const (
	nv = 1000000
	ne = 5000000
)

type edge struct{ v, w int32 }

type item struct {
	d int
	v int32
}

type pq []item

func (h pq) Len() int           { return len(h) }
func (h pq) Less(i, j int) bool { return h[i].d < h[j].d }
func (h pq) Swap(i, j int)      { h[i], h[j] = h[j], h[i] }
func (h *pq) Push(x any)        { *h = append(*h, x.(item)) }
func (h *pq) Pop() any {
	old := *h
	it := old[len(old)-1]
	*h = old[:len(old)-1]
	return it
}

func main() {
	adj := make([][]edge, nv)
	x := 42
	for e := 0; e < ne; e++ {
		x = x * 48271 % 2147483647
		u := x % nv
		x = x * 48271 % 2147483647
		v := x % nv
		x = x * 48271 % 2147483647
		adj[u] = append(adj[u], edge{int32(v), int32(x%100 + 1)})
	}
	depth := make([]int, nv)
	for i := range depth {
		depth[i] = -1
	}
	depth[0] = 0
	queue := []int32{0}
	for len(queue) > 0 {
		u := queue[0]
		queue = queue[1:]
		for _, e := range adj[u] {
			if depth[e.v] < 0 {
				depth[e.v] = depth[u] + 1
				queue = append(queue, e.v)
			}
		}
	}
	reached, sum, mx := 0, 0, 0
	for _, d := range depth {
		if d >= 0 {
			reached++
			sum += d
			mx = max(mx, d)
		}
	}
	fmt.Printf("bfs reached %d depthsum %d maxdepth %d\n", reached, sum, mx)
	dist := make([]int, nv)
	for i := range dist {
		dist[i] = math.MaxInt
	}
	dist[0] = 0
	h := &pq{{0, 0}}
	for h.Len() > 0 {
		it := heap.Pop(h).(item)
		if it.d > dist[it.v] {
			continue
		}
		for _, e := range adj[it.v] {
			if nd := it.d + int(e.w); nd < dist[e.v] {
				dist[e.v] = nd
				heap.Push(h, item{nd, e.v})
			}
		}
	}
	reached, sum, mx = 0, 0, 0
	for _, d := range dist {
		if d != math.MaxInt {
			reached++
			sum += d
			mx = max(mx, d)
		}
	}
	fmt.Printf("dijkstra reached %d distsum %d maxdist %d\n", reached, sum, mx)
}
