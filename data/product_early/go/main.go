// product_early: the product of a list [N, N-1, ..., 1, 0] (a linked list
// of structs, built once) by non-tail recursion, abandoned at the 0:
// done(0) is an (int, error) returned up through every frame, the error a
// type of its own, found by errors.As.  R times, each answer plus r summed.
package main

import (
	"errors"
	"fmt"
)

const n = 10000
const rounds = 10000

type cons struct {
	head int
	tail *cons
}

type done struct{ v int }

func (d *done) Error() string { return "done" }

//go:noinline
func product(xs *cons) (int, error) {
	if xs == nil {
		return 1, nil
	}
	if xs.head == 0 {
		return 0, &done{0}
	}
	p, err := product(xs.tail)
	if err != nil {
		return 0, err
	}
	return xs.head * p, nil
}

func main() {
	var xs *cons
	for i := 0; i <= n; i++ {
		xs = &cons{i, xs}
	}
	total := 0
	for r := 0; r < rounds; r++ {
		v, err := product(xs)
		if err != nil {
			var d *done
			if errors.As(err, &d) {
				v = d.v
			}
		}
		total += v + r
	}
	fmt.Println(total)
}
