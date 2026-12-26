// int-int64-mixed: an int counter hashed into an int64 (FNV-1a style),
// bits of the hash added back to an int sum.
package main

import "fmt"

const steps = 200000000

func main() {
	h := int64(-3750763034362895579)
	acc := 0
	for i := 0; i < steps; i++ {
		h = int64((uint64(h) ^ uint64(int64(i))) * 1099511628211)
		lo := int((h >> 20) & 1023)
		acc = acc + lo + i%7
	}
	fmt.Println(acc, h)
}
