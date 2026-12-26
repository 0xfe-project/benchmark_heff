// queens: the N queens' solutions counted by backtracking; the queens placed
// so far are a list of cons cells (the latest first), each column of a row
// checked against all of them.
package main

import "fmt"

const n = 13

type cell struct {
	head int
	tail *cell
}

func safe(c, d int, qs *cell) bool {
	for ; qs != nil; qs, d = qs.tail, d+1 {
		q := qs.head
		if !(c != q && c-q != d && q-c != d) {
			return false
		}
	}
	return true
}

func place(size, row int, qs *cell) int {
	if row == size {
		return 1
	}
	acc := 0
	for c := 0; c <= size-1; c++ {
		if safe(c, 1, qs) {
			acc += place(size, row+1, &cell{c, qs})
		}
	}
	return acc
}

func main() {
	fmt.Println(place(n, 0, nil))
}
