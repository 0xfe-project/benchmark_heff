// opt_floats: an optional float64 and an either-of-int64-or-float64 as
// small structs returned by value, taken apart at once.
package main

import (
	"fmt"
	"math"
)

const steps = 50000000

type maybe struct {
	just bool
	f    float64
}

type either struct {
	left bool
	n    int64
	f    float64
}

func next(x int64) int64 { return int64(uint64(x)*6364136223846793005 + 1442695040888963407) }

func ratio(i int64) maybe {
	if i%7 == 0 {
		return maybe{}
	}
	return maybe{true, float64(i%1000) / float64(i%7)}
}

func pick(x, i int64) either {
	if i%3 == 0 {
		return either{left: true, n: x}
	}
	return either{f: float64(float64(i%512) * 0.25)}
}

func main() {
	x, ints, nothings := int64(1), int64(0), int64(0)
	floats := 0.0
	for i := int64(0); i < steps; i++ {
		x = next(x)
		e := pick(x, i)
		m := ratio(i)
		if e.left {
			ints ^= e.n
		}
		if m.just {
			floats = floats + m.f
		} else {
			floats = floats + 0.0
			nothings++
		}
		if !e.left {
			floats = floats + e.f
		}
	}
	fmt.Printf("check %d %d %d\n", ints, int64(math.Floor(floats)), nothings)
}
