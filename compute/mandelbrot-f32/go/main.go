// mandelbrot-f32: mandelbrot's escape times on float32 over a SIZE x SIZE
// grid of [-1.5, 0.5] x [-1, 1], at most MAXITER iterations; prints the sum
// of the iteration counts.  float32(...) around each product keeps Go from
// fusing it into a multiply-add.
package main

import "fmt"

const size = 1600
const maxIter = 200

func escape(cr, ci float32) int {
	var zr, zi, tr, ti float32
	i := 0
	for i < maxIter && tr+ti <= 4.0 {
		zi = float32(2.0*zr*zi) + ci
		zr = tr - ti + cr
		tr = zr * zr
		ti = zi * zi
		i++
	}
	return i
}

func coord(k int, off float32) float32 {
	return float32(2.0*float32(k))/float32(size) - off
}

func main() {
	acc := 0
	for y := 0; y < size; y++ {
		ci := coord(y, 1.0)
		for x := 0; x < size; x++ {
			acc += escape(coord(x, 1.5), ci)
		}
	}
	fmt.Println(acc)
}
