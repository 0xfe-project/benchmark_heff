// state_count: the state is a local variable.
package main

import "fmt"

const n = 80000000

func main() {
	s := 1
	for i := 0; i < n; i++ {
		s = (s*31 + i) % 1000003
	}
	fmt.Printf("state %d\n", s)
}
