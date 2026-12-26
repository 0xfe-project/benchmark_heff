// shapes: a slice of tagged structs, measured and rescaled in place.
// Each product is wrapped in float64(...), which rounds it and so keeps
// Go from fusing it into a multiply-add on arm64.
package main

import (
	"fmt"
	"math"
)

const count = 1000
const passes = 100000

const (
	circle = iota
	rect
	tri
)

type shape struct {
	kind    int
	a, b, c float64
}

const pi = 3.141592653589793

func area(s *shape) float64 {
	switch s.kind {
	case circle:
		return float64(float64(pi*s.a) * s.a)
	case rect:
		return float64(s.a * s.b)
	default:
		h := float64((s.a + s.b + s.c) * 0.5)
		return math.Sqrt(float64(float64(float64(h*(h-s.a))*(h-s.b)) * (h - s.c)))
	}
}

func perimeter(s *shape) float64 {
	switch s.kind {
	case circle:
		return float64(float64(2.0*pi) * s.a)
	case rect:
		return float64(2.0 * (s.a + s.b))
	default:
		return s.a + s.b + s.c
	}
}

func scale(s *shape, f float64) {
	switch s.kind {
	case circle:
		s.a = float64(s.a * f)
	case rect:
		s.a, s.b = float64(s.a*f), float64(s.b*f)
	default:
		s.a, s.b, s.c = float64(s.a*f), float64(s.b*f), float64(s.c*f)
	}
}

func main() {
	ss := make([]shape, count)
	for k := range ss {
		switch k % 3 {
		case 0:
			ss[k] = shape{circle, 1.0 + float64(float64(k%17)*0.25), 0, 0}
		case 1:
			ss[k] = shape{rect, 1.0 + float64(float64(k%13)*0.5), 2.0 + float64(float64(k%7)*0.25), 0}
		default:
			t := float64(float64(k%5) * 0.5)
			ss[k] = shape{tri, 3.0 + t, 4.0 + t, 5.0 + t}
		}
	}
	acc := 0.0
	for p := 0; p < passes; p++ {
		for k := range ss {
			acc = acc + area(&ss[k])
			acc = acc + perimeter(&ss[k])
		}
		f := 0.8
		if p%2 == 0 {
			f = 1.25
		}
		for k := range ss {
			scale(&ss[k], f)
		}
	}
	fmt.Printf("check %d\n", int64(math.Floor(acc)))
}
