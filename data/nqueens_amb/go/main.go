// nqueens_amb: the N queens' solutions counted, the direct version of the
// amb (pick/fail) program: for each column, each row 1..N in order is
// picked and checked against the queens placed so far (an immutable cons
// list, the latest first); a solution counts 1, a failed check 0.
package main

import "fmt"

const n = 13

type cell struct {
	head int
	tail *cell
}

func safe(queen, diag int, xs *cell) bool {
	for ; xs != nil; xs, diag = xs.tail, diag+1 {
		q := xs.head
		if !(queen != q && queen != q+diag && queen != q-diag) {
			return false
		}
	}
	return true
}

func place(size, column int, rest *cell) int {
	if column == 0 {
		return 1
	}
	acc := 0
	for i := 1; i <= size; i++ {
		if safe(i, 1, rest) {
			acc += place(size, column-1, &cell{i, rest})
		}
	}
	return acc
}

func main() {
	fmt.Println(place(n, n, nil))
}
