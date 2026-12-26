// int64-bits: xorshift64 stream, SWAR popcount and bit reversal by hand
// (not math/bits), STEPS values.
package main

import "fmt"

const steps = 125000000

func xorshift(x uint64) uint64 {
	x ^= x << 13
	x ^= x >> 7
	x ^= x << 17
	return x
}

func popcount(x uint64) uint64 {
	a := x - ((x >> 1) & 0x5555555555555555)
	b := (a & 0x3333333333333333) + ((a >> 2) & 0x3333333333333333)
	c := (b + (b >> 4)) & 0x0F0F0F0F0F0F0F0F
	return (c * 0x0101010101010101) >> 56
}

func reverse(x uint64) uint64 {
	x = ((x >> 1) & 0x5555555555555555) | ((x & 0x5555555555555555) << 1)
	x = ((x >> 2) & 0x3333333333333333) | ((x & 0x3333333333333333) << 2)
	x = ((x >> 4) & 0x0F0F0F0F0F0F0F0F) | ((x & 0x0F0F0F0F0F0F0F0F) << 4)
	x = ((x >> 8) & 0x00FF00FF00FF00FF) | ((x & 0x00FF00FF00FF00FF) << 8)
	x = ((x >> 16) & 0x0000FFFF0000FFFF) | ((x & 0x0000FFFF0000FFFF) << 16)
	return (x >> 32) | (x << 32)
}

func main() {
	x, pop, h := uint64(88172645463325252), uint64(0), uint64(0)
	for n := 0; n < steps; n++ {
		x = xorshift(x)
		pop += popcount(x)
		h = (h * 31) ^ reverse(x)
	}
	fmt.Println(pop, h)
}
