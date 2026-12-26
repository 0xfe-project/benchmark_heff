// generator: each generator an iter.Seq (a function that yields), pulled
// side by side by iter.Pull (Go's coroutines).
package main

import (
	"fmt"
	"iter"
)

const n = 80000000

func squares(yield func(int) bool) {
	for i := 0; i < n; i++ {
		if !yield((i * i) % 1000) {
			return
		}
	}
}

func randoms(yield func(int) bool) {
	x := 42
	for i := 0; i < n; i++ {
		x = x * 48271 % 2147483647
		if !yield(x % 1000) {
			return
		}
	}
}

func main() {
	var a, b iter.Seq[int] = squares, randoms
	na, stopA := iter.Pull(a)
	defer stopA()
	nb, stopB := iter.Pull(b)
	defer stopB()
	sum, above := 0, 0
	for {
		x, ok1 := na()
		y, ok2 := nb()
		if !ok1 || !ok2 {
			break
		}
		sum += x * y
		if x > y {
			above++
		}
	}
	fmt.Printf("sum %d\nabove %d\n", sum, above)
}
