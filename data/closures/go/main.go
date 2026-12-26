// closures: R rounds; each makes K fresh closures (func literals
// capturing j and r) in a slice, threads x through them, composes them
// into one g (closures capturing closures) and adds g(r) to the total.
package main

import "fmt"

const (
	K = 1000
	R = 20000
	M = 1000003
)

func main() {
	x, total := int64(1), int64(0)
	for r := int64(0); r < R; r++ {
		fs := make([]func(int64) int64, K)
		for j := int64(0); j < K; j++ {
			fs[j] = func(v int64) int64 { return (v*(j%7+1) + j + r) % M }
		}
		for _, f := range fs {
			x = f(x)
		}
		g := func(v int64) int64 { return v }
		for _, f := range fs {
			prev := g
			g = func(v int64) int64 { return f(prev(v)) }
		}
		total = (total + g(r)) % M
	}
	fmt.Printf("x %d\ntotal %d\n", x, total)
}
