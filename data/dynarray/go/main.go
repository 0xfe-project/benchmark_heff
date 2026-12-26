// dynarray: a Go slice grown by append (no presizing), popped by reslicing.
package main

import "fmt"

const n = 20000000

func main() {
	var a []int
	for i := 0; i < n; i++ {
		a = append(a, i*2654435761%1000003)
	}
	for i := 1; i < len(a); i++ {
		a[i] = (a[i] + a[i-1]) % 1000003
	}
	x, reads := 7, 0
	for i := 0; i < n; i++ {
		x = x * 48271 % 2147483647
		reads += a[x%len(a)]
	}
	popped := 0
	for len(a) > n/2 {
		popped += a[len(a)-1]
		a = a[:len(a)-1]
	}
	fmt.Printf("len %d\nreads %d\npopped %d\nlast %d\n", len(a), reads, popped, a[len(a)-1])
}
