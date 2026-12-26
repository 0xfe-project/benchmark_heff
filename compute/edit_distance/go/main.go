// edit_distance: the Levenshtein distance of two strings of L letters of
// "acgt" (each letter x % 4 of a MINSTD stream, x = x * 48271 % 2147483647,
// from 1 and from 2), by the dynamic programming table kept as two rows.
package main

import "fmt"

const l = 15000

func letters(x int) []byte {
	s := make([]byte, l)
	for i := range s {
		x = x * 48271 % 2147483647
		s[i] = "acgt"[x%4]
	}
	return s
}

func main() {
	s, t := letters(1), letters(2)
	prev, cur := make([]int, l+1), make([]int, l+1)
	for j := range prev {
		prev[j] = j
	}
	for i := 1; i <= l; i++ {
		cur[0] = i
		for j := 1; j <= l; j++ {
			d := prev[j-1]
			if s[i-1] != t[j-1] {
				d++
			}
			cur[j] = min(d, prev[j]+1, cur[j-1]+1)
		}
		prev, cur = cur, prev
	}
	fmt.Printf("distance %d\n", prev[l])
}
