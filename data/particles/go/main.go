// particles: a slice of structs, updated in place.
package main

import "fmt"

const count = 1000
const steps = 400000

type particle struct{ x, y, vx, vy, hits int }

func abs(a int) int {
	if a < 0 {
		return -a
	}
	return a
}

func main() {
	ps := make([]particle, count)
	for k := range ps {
		ps[k] = particle{k * 7919 % 100000, k * 104729 % 100000, k%201 - 100, k%151 - 75, 0}
	}
	for t := 0; t < steps; t++ {
		for k := range ps {
			p := &ps[k]
			p.vy--
			p.x += p.vx
			p.y += p.vy
			if p.x < 0 {
				p.x, p.vx = -p.x, -p.vx
				p.hits++
			} else if p.x >= 100000 {
				p.x, p.vx = 199998-p.x, -p.vx
				p.hits++
			}
			if p.y < 0 {
				p.y, p.vy = -p.y, (-p.vy)*9/10
				p.hits++
			}
		}
	}
	s := 0
	for _, p := range ps {
		s += p.x + 3*p.y + 7*p.hits + abs(p.vx) + abs(p.vy)
	}
	fmt.Printf("check %d\n", s)
}
