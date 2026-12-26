// nbody: the benchmarks game's n-body (plain scalar version), STEPS steps of
// 0.01.  Prints the energy before and after, each as round(e * 1e9).  Go
// may fuse x*y+z on arm64; each product added is converted explicitly,
// float64(...), which rounds it and so keeps it from being fused, as the
// other implementations do not fuse.
package main

import (
	"fmt"
	"math"
)

const steps = 10000000

type body struct{ x, y, z, vx, vy, vz, mass float64 }

const pi = 3.141592653589793
const solarMass = 4.0 * pi * pi
const daysPerYear = 365.24

// (the constants as float64 variables, so that Go's exact constant
// arithmetic does not compute 4*pi*pi more precisely than the others)
var sm = float64(4.0*float64(pi)) * float64(pi)
var dpy = float64(daysPerYear)

func planet(x, y, z, vx, vy, vz, m float64) body {
	return body{x, y, z, vx * dpy, vy * dpy, vz * dpy, m * sm}
}

func nano(e float64) int64 { return int64(math.Floor(float64(e*1000000000.0) + 0.5)) }

func energy(bs []body) float64 {
	e := 0.0
	for i := range bs {
		b := &bs[i]
		e += float64(0.5 * b.mass * (float64(b.vx*b.vx) + float64(b.vy*b.vy) + float64(b.vz*b.vz)))
		for j := i + 1; j < len(bs); j++ {
			o := &bs[j]
			dx, dy, dz := b.x-o.x, b.y-o.y, b.z-o.z
			e -= float64(b.mass*o.mass) / math.Sqrt(float64(dx*dx)+float64(dy*dy)+float64(dz*dz))
		}
	}
	return e
}

func advance(bs []body, dt float64) {
	for i := range bs {
		b := &bs[i]
		for j := i + 1; j < len(bs); j++ {
			o := &bs[j]
			dx, dy, dz := b.x-o.x, b.y-o.y, b.z-o.z
			d2 := float64(dx*dx) + float64(dy*dy) + float64(dz*dz)
			mag := dt / float64(d2*math.Sqrt(d2))
			b.vx -= float64(dx * o.mass * mag)
			b.vy -= float64(dy * o.mass * mag)
			b.vz -= float64(dz * o.mass * mag)
			o.vx += float64(dx * b.mass * mag)
			o.vy += float64(dy * b.mass * mag)
			o.vz += float64(dz * b.mass * mag)
		}
	}
	for i := range bs {
		b := &bs[i]
		b.x += float64(dt * b.vx)
		b.y += float64(dt * b.vy)
		b.z += float64(dt * b.vz)
	}
}

func main() {
	bs := []body{
		{},
		planet(4.84143144246472090, -1.16032004402742839, -0.103622044471123109, 0.00166007664274403694, 0.00769901118419740425, -0.0000690460016972063023, 0.000954791938424326609),
		planet(8.34336671824457987, 4.12479856412430479, -0.403523417114321381, -0.00276742510726862411, 0.00499852801234917238, 0.0000230417297573763929, 0.000285885980666130812),
		planet(12.8943695621391310, -15.1111514016986312, -0.223307578892655734, 0.00296460137564761618, 0.00237847173959480950, -0.0000296589568540237556, 0.0000436624404335156298),
		planet(15.3796971148509165, -25.9193146099879641, 0.179258772950371181, 0.00268067772490389322, 0.00162824170038242295, -0.0000951592254519715870, 0.0000515138902046611451),
	}
	px, py, pz := 0.0, 0.0, 0.0
	for i := 1; i < len(bs); i++ {
		px += float64(bs[i].vx * bs[i].mass)
		py += float64(bs[i].vy * bs[i].mass)
		pz += float64(bs[i].vz * bs[i].mass)
	}
	bs[0] = body{0, 0, 0, 0.0 - px/sm, 0.0 - py/sm, 0.0 - pz/sm, sm}
	e0 := nano(energy(bs))
	for k := 0; k < steps; k++ {
		advance(bs, 0.01)
	}
	fmt.Println(e0, nano(energy(bs)))
}
