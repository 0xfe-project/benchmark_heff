// stats_stream: N MINSTD samples folded into running statistics: a Stats
// struct mutated in place through a pointer-receiver method, an array of
// CatStats structs, a histogram array, and a ring buffer for the window.
package main

import "fmt"

const n = 100_000_000
const w = 1000
const p = 1000000007

type Stats struct {
	count, total, sumsq, minv, maxv, run, longest, lastv int64
}

func (s *Stats) add(v int64) {
	s.count++
	s.total += v
	s.sumsq = (s.sumsq + v*v) % p
	s.minv = min(s.minv, v)
	s.maxv = max(s.maxv, v)
	if v > s.lastv {
		s.run++
	} else {
		s.run = 1
	}
	s.longest = max(s.longest, s.run)
	s.lastv = v
}

type CatStats struct {
	n, sum, maxv int64
}

func (c *CatStats) add(v int64) {
	c.n++
	c.sum += v
	c.maxv = max(c.maxv, v)
}

func main() {
	st := Stats{minv: 10000, maxv: -1, lastv: -1}
	var cats [16]CatStats
	for c := range cats {
		cats[c].maxv = -1
	}
	var hist [100]int64
	var ring [w]int64
	head, length := 0, 0
	var wsum, wtotal, wmax int64
	var x int64 = 3
	for i := 0; i < n; i++ {
		x = x * 48271 % 2147483647
		v := x % 10000
		c := x / 10000 % 16
		st.add(v)
		cats[c].add(v)
		hist[v/100]++
		if length == w {
			wsum -= ring[head]
		} else {
			length++
		}
		ring[head] = v
		head = (head + 1) % w
		wsum += v
		if length == w {
			wtotal = (wtotal + wsum) % p
			wmax = max(wmax, wsum)
		}
	}
	var k int64
	for c, cs := range cats {
		k = (k + int64(c+1)*((cs.n+cs.sum%p+cs.maxv)%p)) % p
	}
	var h int64
	for b, cnt := range hist {
		h = (h + int64(b+1)*cnt) % p
	}
	fmt.Printf("count %d\ntotal %d\nsumsq %d\nmin %d\nmax %d\nlongest %d\ncats %d\nhist %d\nwtotal %d\nwmax %d\n",
		st.count, st.total, st.sumsq, st.minv, st.maxv, st.longest, k, h, wtotal, wmax)
}
