// hashmap_int: Go's built-in map[int]int (not presized).
package main

import "fmt"

const n = 4000000

func main() {
	m := map[int]int{}
	x := 42
	for i := 0; i < n; i++ {
		x = x * 48271 % 2147483647
		m[x%(2*n)] = i
	}
	size := len(m)
	hits, sum := 0, 0
	for i := 0; i < n; i++ {
		x = x * 48271 % 2147483647
		if v, ok := m[x%(2*n)]; ok {
			hits++
			sum += v
		}
	}
	deleted := 0
	for i := 0; i < n/2; i++ {
		x = x * 48271 % 2147483647
		k := x % (2 * n)
		if _, ok := m[k]; ok {
			delete(m, k)
			deleted++
		}
	}
	fmt.Printf("size %d\nhits %d\nsum %d\ndeleted %d\nleft %d\n", size, hits, sum, deleted, len(m))
}
