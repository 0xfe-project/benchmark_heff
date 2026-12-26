// handler_stack: the reader, the writer and the state are a context struct
// passed by pointer; the exception an error returned.
package main

import "fmt"

const n = 30000000

type ctx struct{ k, state, told int }

type thrown struct{ v int }

func (t *thrown) Error() string { return "thrown" }

//go:noinline
func guarded(s2 int) (int, error) {
	if s2%13 == 0 {
		return 0, &thrown{s2}
	}
	return 1, nil
}

//go:noinline
func step(c *ctx, i int) int {
	s2 := (c.state*c.k + i) % 1000003
	c.state = s2
	if s2%10 == 0 {
		c.told += s2
	}
	r, err := guarded(s2)
	if t, ok := err.(*thrown); ok {
		r = -(t.v % 5)
	}
	return r
}

func main() {
	c := &ctx{k: 7, state: 1}
	acc := 0
	for i := 0; i < n; i++ {
		acc += step(c, i)
	}
	fmt.Printf("acc %d\nstate %d\ntold %d\n", acc, c.state, c.told)
}
