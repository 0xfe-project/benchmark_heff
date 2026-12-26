// exn_loop: (int, error) returned, the error a type of its own.
package main

import (
	"errors"
	"fmt"
)

const n = 200000000

type failure struct{ code int }

func (f *failure) Error() string { return "failure" }

//go:noinline
func validate(i int) (int, error) {
	if i%3 == 0 {
		return 0, &failure{i % 7}
	}
	return i % 1000, nil
}

func main() {
	acc := 0
	for i := 0; i < n; i++ {
		v, err := validate(i)
		if err != nil {
			var f *failure
			if errors.As(err, &f) {
				v = -f.code
			}
		}
		acc += v
	}
	fmt.Printf("sum %d\n", acc)
}
