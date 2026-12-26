// components: a pipeline of K components of six kinds behind one
// Component interface (struct pointers with a Step method; Threshold's
// onFire a func value capturing the one shared *Stats, Map's f a func
// value capturing a and b), T ticks of a MINSTD value pushed through it.
package main

import "fmt"

const (
	K = 1000
	T = 100000
	M = 1000003
)

type Rng struct{ x int64 }

func (r *Rng) Next() int64 {
	r.x = r.x * 48271 % 2147483647
	return r.x
}

type Stats struct{ Fired, FiredSum int64 }

type Component interface {
	Step(x int64) int64
}

type Counter struct{ n int64 }

func (c *Counter) Step(x int64) int64 {
	c.n++
	return (x + c.n) % M
}

type Scale struct{ a int64 }

func (c *Scale) Step(x int64) int64 { return x * c.a % M }

type Accumulate struct{ acc int64 }

func (c *Accumulate) Step(x int64) int64 {
	c.acc = (c.acc + x) % M
	return c.acc
}

type Threshold struct {
	limit  int64
	onFire func(int64)
}

func (c *Threshold) Step(x int64) int64 {
	if x > c.limit {
		c.onFire(x)
	}
	return x
}

type Delay struct {
	ring [4]int64
	pos  int
}

func (c *Delay) Step(x int64) int64 {
	out := c.ring[c.pos]
	c.ring[c.pos] = x
	c.pos = (c.pos + 1) % 4
	return out
}

type Map struct{ f func(int64) int64 }

func (c *Map) Step(x int64) int64 { return c.f(x) }

func main() {
	rng := &Rng{11}
	stats := &Stats{}
	pipeline := make([]Component, 0, K)
	for j := 0; j < K; j++ {
		r := rng.Next()
		kind := r % 6
		a := r/6%1000 + 1
		b := r / 6000 % 1000
		switch kind {
		case 0:
			pipeline = append(pipeline, &Counter{})
		case 1:
			pipeline = append(pipeline, &Scale{a})
		case 2:
			pipeline = append(pipeline, &Accumulate{})
		case 3:
			pipeline = append(pipeline, &Threshold{a * 1000, func(x int64) {
				stats.Fired++
				stats.FiredSum = (stats.FiredSum + x*a) % M
			}})
		case 4:
			pipeline = append(pipeline, &Delay{})
		default:
			pipeline = append(pipeline, &Map{func(v int64) int64 { return (v*a + b) % M }})
		}
	}
	total := int64(0)
	for t := 0; t < T; t++ {
		x := rng.Next() % M
		for _, c := range pipeline {
			x = c.Step(x)
		}
		total = (total + x) % M
	}
	fmt.Printf("total %d\nfired %d\nfiredsum %d\n", total, stats.Fired, stats.FiredSum)
}
