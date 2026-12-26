// handler_sieve: the sum of the primes below N, each prime found adding a
// test in front of the others: a chain of closures, newest first,
// test(e) = e % p != 0 && old(e), the base always true.  Each candidate is
// asked of the newest test.
package main

import "fmt"

const n = 40000

func extend(p int, old func(int) bool) func(int) bool {
	return func(e int) bool { return e%p != 0 && old(e) }
}

func main() {
	test := func(e int) bool { return true }
	a := 0
	for i := 2; i < n; i++ {
		if test(i) {
			test = extend(i, test)
			a += i
		}
	}
	fmt.Println(a)
}
