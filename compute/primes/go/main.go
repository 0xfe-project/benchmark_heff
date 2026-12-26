// primes: the primes below N counted by a sieve of Eratosthenes over a
// byte for each number (1, perhaps prime): for each p from 2 while
// p * p < N whose byte is still 1, its multiples from p * p crossed off;
// then the bytes from 2 on counted.
package main

import "fmt"

const limit = 5000000

func main() {
	sieve := make([]byte, limit)
	for i := range sieve {
		sieve[i] = 1
	}
	for p := 2; p*p < limit; p++ {
		if sieve[p] == 1 {
			for j := p * p; j < limit; j += p {
				sieve[j] = 0
			}
		}
	}
	acc := 0
	for i := 2; i < limit; i++ {
		acc += int(sieve[i])
	}
	fmt.Println(acc)
}
