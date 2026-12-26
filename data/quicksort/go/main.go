// quicksort: N Ints (x = x * 48271 % 2147483647 from 5, each x % 1e9)
// sorted in place by a hand-written quicksort: median of three, Hoare
// partition, insertion sort below 16 elements.  Then the first, median and
// last, the number of distinct values and the sum of (i + 1) * a[i] mod
// 1e9+7.  A []int.
package main

import "fmt"

const n = 5000000
const p = 1000000007

func insertion(a []int, lo, hi int) {
	for k := lo + 1; k <= hi; k++ {
		v := a[k]
		m := k - 1
		for m >= lo && a[m] > v {
			a[m+1] = a[m]
			m--
		}
		a[m+1] = v
	}
}

func quicksort(a []int, lo, hi int) {
	if hi-lo < 16 {
		insertion(a, lo, hi)
		return
	}
	mid := lo + (hi-lo)/2
	if a[mid] < a[lo] {
		a[lo], a[mid] = a[mid], a[lo]
	}
	if a[hi] < a[lo] {
		a[lo], a[hi] = a[hi], a[lo]
	}
	if a[hi] < a[mid] {
		a[mid], a[hi] = a[hi], a[mid]
	}
	pivot := a[mid]
	i, j := lo-1, hi+1
	for {
		i++
		for a[i] < pivot {
			i++
		}
		j--
		for a[j] > pivot {
			j--
		}
		if i >= j {
			break
		}
		a[i], a[j] = a[j], a[i]
	}
	quicksort(a, lo, j)
	quicksort(a, j+1, hi)
}

func main() {
	a := make([]int, n)
	x := 5
	for i := range a {
		x = x * 48271 % 2147483647
		a[i] = x % 1000000000
	}
	quicksort(a, 0, n-1)
	distinct, check := 1, 0
	for i, v := range a {
		if i > 0 && v != a[i-1] {
			distinct++
		}
		check = (check + (i+1)*v) % p
	}
	fmt.Printf("n %d\nfirst %d\nmedian %d\nlast %d\ndistinct %d\ncheck %d\n", n, a[0], a[n/2], a[n-1], distinct, check)
}
