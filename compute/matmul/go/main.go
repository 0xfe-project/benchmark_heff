// matmul: C = A x B, N x N matrices of float64, the naive O(N^3) product
// (loops i, k, j over rows of a flat slice).  A(i,j) = (3i + 5j) % 17 - 8,
// B(i,j) = (7i + 2j) % 13 - 6: small integers, so every sum is exact.
// Prints the sum of C and C(N/2, N/3).
package main

import "fmt"

const n = 1000

func main() {
	a, b, c := make([]float64, n*n), make([]float64, n*n), make([]float64, n*n)
	for i := 0; i < n; i++ {
		for j := 0; j < n; j++ {
			a[i*n+j] = float64((3*i+5*j)%17 - 8)
			b[i*n+j] = float64((7*i+2*j)%13 - 6)
		}
	}
	for i := 0; i < n; i++ {
		ci := c[i*n : i*n+n]
		for k := 0; k < n; k++ {
			aik, bk := a[i*n+k], b[k*n:k*n+n]
			for j := range ci {
				ci[j] += aik * bk[j]
			}
		}
	}
	sum := 0.0
	for _, x := range c {
		sum += x
	}
	fmt.Printf("sum %d center %d\n", int64(sum), int64(c[(n/2)*n+n/3]))
}
