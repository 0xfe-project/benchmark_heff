// int64-mix: an LCG and a xorshift, all 64 bits used (heff issue #39's mix).
package main

import "fmt"

const steps = 200000000

func mix(x, acc, n int64) int64 {
	for n > 0 {
		y := int64(uint64(x)*6364136223846793005 + 1442695040888963407)
		acc ^= y >> 29
		x = y
		n--
	}
	return x + acc
}

func main() {
	fmt.Println(mix(1, 0, steps))
}
