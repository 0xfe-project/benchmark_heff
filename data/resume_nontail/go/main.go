// resume_nontail: what the handler does after each resumption, written
// direct: run(i) = if i == 0 then 10 else operator(i, run(i - 1)), plain
// non-tail recursion N deep; R runs, at depths N + r % 7, summed.
package main

import "fmt"

const n = 10000
const rounds = 20000

func operator(x, y int) int {
	d := x - 503*y + 37
	if d < 0 {
		d = -d
	}
	return d % 1009
}

//go:noinline
func run(i int) int {
	if i == 0 {
		return 10
	}
	return operator(i, run(i-1))
}

func main() {
	total := 0
	for r := 0; r < rounds; r++ {
		total += run(n + r%7)
	}
	fmt.Println(total)
}
