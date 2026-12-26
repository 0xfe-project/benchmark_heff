// mandelbrot: the escape time of each point of a SIZE x SIZE grid over
// [-1.5, 0.5] x [-1, 1], at most MAXITER iterations of z = z^2 + c while
// |z|^2 <= 4, on float64; prints the sum of the iteration counts.  Go may
// fuse x*y+z on arm64; float64(...) around each product keeps it from
// being fused, as the other implementations do not fuse.
package main

import "fmt"

const size = 1600
const maxIter = 200

func escape(cr, ci float64) int {
	zr, zi, tr, ti := 0.0, 0.0, 0.0, 0.0
	i := 0
	for i < maxIter && tr+ti <= 4.0 {
		zi = float64(2.0*zr*zi) + ci
		zr = tr - ti + cr
		tr = zr * zr
		ti = zi * zi
		i++
	}
	return i
}

func main() {
	acc := 0
	for y := 0; y < size; y++ {
		ci := float64(2.0*float64(y))/float64(size) - 1.0
		for x := 0; x < size; x++ {
			cr := float64(2.0*float64(x))/float64(size) - 1.5
			acc += escape(cr, ci)
		}
	}
	fmt.Println(acc)
}
