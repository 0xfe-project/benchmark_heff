// spectral_norm: the benchmarks game's spectral-norm, N = 2500: 10 rounds
// of u <- AtA v, v <- AtA u from u = 1, A(i,j) = 1 / ((i+j)(i+j+1)/2 + i + 1),
// each sum over j in order; prints round(sqrt(u.v / v.v) * 1e9).  Each
// product converted, float64(...), so that arm64 does not fuse it.
package main

import (
	"fmt"
	"math"
)

const n = 2500

func a(i, j int) float64 { return 1.0 / float64((i+j)*(i+j+1)/2+i+1) }

func av(v, out []float64) {
	for i := range out {
		s := 0.0
		for j, x := range v {
			s += float64(a(i, j) * x)
		}
		out[i] = s
	}
}

func atv(v, out []float64) {
	for i := range out {
		s := 0.0
		for j, x := range v {
			s += float64(a(j, i) * x)
		}
		out[i] = s
	}
}

func atav(v, out, tmp []float64) { av(v, tmp); atv(tmp, out) }

func main() {
	u, v, t := make([]float64, n), make([]float64, n), make([]float64, n)
	for i := range u {
		u[i] = 1.0
	}
	for k := 0; k < 10; k++ {
		atav(u, v, t)
		atav(v, u, t)
	}
	vbv, vv := 0.0, 0.0
	for i := range u {
		vbv += float64(u[i] * v[i])
		vv += float64(v[i] * v[i])
	}
	fmt.Println(int64(math.Floor(float64(math.Sqrt(vbv/vv)*1000000000.0) + 0.5)))
}
