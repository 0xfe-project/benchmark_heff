// nbody: the benchmarks game's n-body (plain scalar version, no SIMD), STEPS
// steps of 0.01, the bodies an array of structs changed in place.  Prints
// the energy before and after, each as round(e * 1e9) (floor(e * 1e9 + 0.5)).
// swiftc does not fuse a*b+c, as the other implementations do not.
import Foundation

let STEPS = 10_000_000
let PI = 3.141592653589793
let SOLAR_MASS = 4.0 * PI * PI
let DPY = 365.24

struct Body {
  var x, y, z, vx, vy, vz, mass: Double
}

func planet(_ x: Double, _ y: Double, _ z: Double, _ vx: Double, _ vy: Double, _ vz: Double, _ m: Double) -> Body {
  Body(x: x, y: y, z: z, vx: vx * DPY, vy: vy * DPY, vz: vz * DPY, mass: m * SOLAR_MASS)
}

func initBodies() -> [Body] {
  var bs = [
    Body(x: 0, y: 0, z: 0, vx: 0, vy: 0, vz: 0, mass: SOLAR_MASS),
    planet(4.84143144246472090, -1.16032004402742839, -0.103622044471123109, 0.00166007664274403694, 0.00769901118419740425, -0.0000690460016972063023, 0.000954791938424326609),
    planet(8.34336671824457987, 4.12479856412430479, -0.403523417114321381, -0.00276742510726862411, 0.00499852801234917238, 0.0000230417297573763929, 0.000285885980666130812),
    planet(12.8943695621391310, -15.1111514016986312, -0.223307578892655734, 0.00296460137564761618, 0.00237847173959480950, -0.0000296589568540237556, 0.0000436624404335156298),
    planet(15.3796971148509165, -25.9193146099879641, 0.179258772950371181, 0.00268067772490389322, 0.00162824170038242295, -0.0000951592254519715870, 0.0000515138902046611451),
  ]
  // the Sun moving so that the momentum is 0 (the planets' momentum only)
  var px = 0.0, py = 0.0, pz = 0.0
  for i in 1..<bs.count {
    px += bs[i].vx * bs[i].mass
    py += bs[i].vy * bs[i].mass
    pz += bs[i].vz * bs[i].mass
  }
  bs[0].vx = 0.0 - px / SOLAR_MASS
  bs[0].vy = 0.0 - py / SOLAR_MASS
  bs[0].vz = 0.0 - pz / SOLAR_MASS
  return bs
}

func advance(_ bs: inout [Body], _ dt: Double) {
  let n = bs.count
  for i in 0..<n {
    for j in (i + 1)..<n {
      let dx = bs[i].x - bs[j].x, dy = bs[i].y - bs[j].y, dz = bs[i].z - bs[j].z
      let d2 = dx * dx + dy * dy + dz * dz
      let mag = dt / (d2 * d2.squareRoot())
      let mi = bs[i].mass, mj = bs[j].mass
      bs[i].vx -= dx * mj * mag
      bs[i].vy -= dy * mj * mag
      bs[i].vz -= dz * mj * mag
      bs[j].vx += dx * mi * mag
      bs[j].vy += dy * mi * mag
      bs[j].vz += dz * mi * mag
    }
  }
  for i in 0..<n {
    bs[i].x += dt * bs[i].vx
    bs[i].y += dt * bs[i].vy
    bs[i].z += dt * bs[i].vz
  }
}

func energy(_ bs: [Body]) -> Double {
  var e = 0.0
  for i in 0..<bs.count {
    let b = bs[i]
    e += 0.5 * b.mass * (b.vx * b.vx + b.vy * b.vy + b.vz * b.vz)
    for j in (i + 1)..<bs.count {
      let o = bs[j]
      let dx = b.x - o.x, dy = b.y - o.y, dz = b.z - o.z
      e -= b.mass * o.mass / (dx * dx + dy * dy + dz * dz).squareRoot()
    }
  }
  return e
}

func nano(_ e: Double) -> Int { Int(floor(e * 1000000000.0 + 0.5)) }

func main() {
  var bodies = initBodies()
  let e0 = nano(energy(bodies))
  for _ in 0..<STEPS { advance(&bodies, 0.01) }
  print("\(e0) \(nano(energy(bodies)))")
}

main()
