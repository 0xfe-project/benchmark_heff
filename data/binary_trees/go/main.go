// binary_trees: pointers, garbage collected, one goroutine.
package main

import "fmt"

const maxDepth = 18

type tree struct{ l, r *tree }

func make_(d int) *tree {
	if d == 0 {
		return &tree{}
	}
	return &tree{make_(d - 1), make_(d - 1)}
}

func (t *tree) check() int {
	if t.l == nil {
		return 1
	}
	return 1 + t.l.check() + t.r.check()
}

func main() {
	fmt.Printf("stretch tree of depth %d\t check: %d\n", maxDepth+1, make_(maxDepth+1).check())
	long := make_(maxDepth)
	for d := 4; d <= maxDepth; d += 2 {
		iters, c := 1<<(maxDepth-d+4), 0
		for i := 0; i < iters; i++ {
			c += make_(d).check()
		}
		fmt.Printf("%d\t trees of depth %d\t check: %d\n", iters, d, c)
	}
	fmt.Printf("long lived tree of depth %d\t check: %d\n", maxDepth, long.check())
}
