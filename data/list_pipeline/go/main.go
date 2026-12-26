// list_pipeline: each stage a fresh slice.
package main

import "fmt"

const n = 1000000
const rounds = 100

func main() {
	total := 0
	for r := 0; r < rounds; r++ {
		xs := make([]int, n)
		for i := range xs {
			xs[i] = i
		}
		ys := make([]int, 0, len(xs))
		for _, x := range xs {
			ys = append(ys, (x*x+r)%1000003)
		}
		var zs []int
		for _, y := range ys {
			if y%3 != 0 {
				zs = append(zs, y)
			}
		}
		ws := make([]int, 0, len(zs))
		for _, z := range zs {
			ws = append(ws, z*2+1)
		}
		s := 0
		for _, w := range ws {
			s += w
		}
		total += s + len(zs)
	}
	fmt.Printf("total %d\n", total)
}
