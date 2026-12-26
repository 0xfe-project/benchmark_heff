// ackermann: Ackermann's function A(3, 10) by its plain recursion (deep:
// some 8000 frames, 44M calls).
package main

import "fmt"

func ack(m, n int) int {
	if m == 0 {
		return n + 1
	}
	if n == 0 {
		return ack(m-1, 1)
	}
	return ack(m-1, ack(m, n-1))
}

func main() { fmt.Printf("ack(3,10) = %d\n", ack(3, 10)) }
