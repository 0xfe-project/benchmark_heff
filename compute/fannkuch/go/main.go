// fannkuch: the benchmarks game's fannkuch-redux, sequential: every
// permutation of 0..N-1 (in the game's order), each one's flips counted;
// the checksum (flips added for even permutations, subtracted for odd) and
// the most flips.
package main

import "fmt"

const n = 10

func main() {
	var perm, perm1, count [n]int
	maxflips, checksum, permcount, r := 0, 0, 0, n
	for i := range perm1 {
		perm1[i] = i
	}
	for {
		for ; r != 1; r-- {
			count[r-1] = r
		}
		perm = perm1
		flips := 0
		for k := perm[0]; k != 0; k = perm[0] {
			for i, j := 0, k; i < j; i, j = i+1, j-1 {
				perm[i], perm[j] = perm[j], perm[i]
			}
			flips++
		}
		maxflips = max(maxflips, flips)
		if permcount%2 == 0 {
			checksum += flips
		} else {
			checksum -= flips
		}
		for {
			if r == n {
				fmt.Printf("%d\nPfannkuchen(%d) = %d\n", checksum, n, maxflips)
				return
			}
			perm0 := perm1[0]
			copy(perm1[:r], perm1[1:r+1])
			perm1[r] = perm0
			count[r]--
			if count[r] > 0 {
				break
			}
			r++
		}
		permcount++
	}
}
