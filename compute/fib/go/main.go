// fib: the doubly recursive Fibonacci, fib N.
package main

import "fmt"

const n = 40

func fib(k int) int {
	if k < 2 {
		return k
	}
	return fib(k-1) + fib(k-2)
}

func main() {
	fmt.Println(fib(n))
}
