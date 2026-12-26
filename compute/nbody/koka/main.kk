// nbody: the benchmarks game's n-body (the Sun and the four giant planets),
// STEPS steps of 0.01 by the same pairwise update, on float64.  The bodies
// are an immutable list of structs, each step a new one (Perceus reuses the
// cells in place when they are unique): the pairs are visited in the order
// the imperative version's double loop visits them (i < j), so every
// velocity takes its updates in the same order and the floats come out bit
// for bit the same.  Prints the energy before and after, each as
// round(e * 1e9) (floor(e * 1e9 + 0.5)).
module main

import std/num/float64

val steps = 10_000_000

struct body
  x : float64
  y : float64
  z : float64
  vx : float64
  vy : float64
  vz : float64
  mass : float64

val pi-c = 3.141592653589793
val solar-mass = 4.0 * pi-c * pi-c
val days-per-year = 365.24

fun planet(x : float64, y : float64, z : float64, vx : float64, vy : float64, vz : float64, m : float64) : body
  Body(x, y, z, vx * days-per-year, vy * days-per-year, vz * days-per-year, m * solar-mass)

val planets : list<body> = [
  planet(4.84143144246472090, -1.16032004402742839, -0.103622044471123109, 0.00166007664274403694, 0.00769901118419740425, -0.0000690460016972063023, 0.000954791938424326609),
  planet(8.34336671824457987, 4.12479856412430479, -0.403523417114321381, -0.00276742510726862411, 0.00499852801234917238, 0.0000230417297573763929, 0.000285885980666130812),
  planet(12.8943695621391310, -15.1111514016986312, -0.223307578892655734, 0.00296460137564761618, 0.00237847173959480950, -0.0000296589568540237556, 0.0000436624404335156298),
  planet(15.3796971148509165, -25.9193146099879641, 0.179258772950371181, 0.00268067772490389322, 0.00162824170038242295, -0.0000951592254519715870, 0.0000515138902046611451)
]

// the momentum of the planets along one axis
fun momentum(v : body -> float64, bs : list<body>) : float64
  bs.foldl(0.0, fn(p, b) p + v(b) * b.mass)

// the Sun moving so that the momentum is 0
val start : list<body> = Cons(
  Body(0.0, 0.0, 0.0,
       0.0 - momentum(fn(b) b.vx, planets) / solar-mass,
       0.0 - momentum(fn(b) b.vy, planets) / solar-mass,
       0.0 - momentum(fn(b) b.vz, planets) / solar-mass,
       solar-mass),
  planets)

// b and each of the others pulling each other, in order: b after them all,
// and each of them
fun pull(dt : float64, b : body, os : list<body>) : (body, list<body>)
  match os
    Nil -> (b, Nil)
    Cons(o, rest) ->
      val dx = b.x - o.x
      val dy = b.y - o.y
      val dz = b.z - o.z
      val d2 = dx * dx + dy * dy + dz * dz
      val mag = dt / (d2 * sqrt(d2))
      val b2 = b(vx = b.vx - dx * o.mass * mag, vy = b.vy - dy * o.mass * mag, vz = b.vz - dz * o.mass * mag)
      val o2 = o(vx = o.vx + dx * b.mass * mag, vy = o.vy + dy * b.mass * mag, vz = o.vz + dz * b.mass * mag)
      val (b3, rest2) = pull(dt, b2, rest)
      (b3, Cons(o2, rest2))

fun velocities(dt : float64, bs : list<body>) : div list<body>
  match bs
    Nil -> Nil
    Cons(b, rest) ->
      val (b2, rest2) = pull(dt, b, rest)
      Cons(b2, velocities(dt, rest2))

fun move(dt : float64, b : body) : body
  b(x = b.x + dt * b.vx, y = b.y + dt * b.vy, z = b.z + dt * b.vz)

fun advance(dt : float64, bs : list<body>) : div list<body>
  velocities(dt, bs).map(fn(b) move(dt, b))

fun simulate(k : int, bs : list<body>) : div list<body>
  if k <= 0 then bs else simulate(k - 1, advance(0.01, bs))

fun potential(b : body, os : list<body>, before : float64) : float64
  os.foldl(before) fn(e, o)
    val dx = b.x - o.x
    val dy = b.y - o.y
    val dz = b.z - o.z
    e - b.mass * o.mass / sqrt(dx * dx + dy * dy + dz * dz)

fun energy(bs : list<body>, e : float64) : float64
  match bs
    Nil -> e
    Cons(b, rest) -> energy(rest, potential(b, rest, e + 0.5 * b.mass * (b.vx * b.vx + b.vy * b.vy + b.vz * b.vz)))

fun nano(e : float64) : string
  floor(e * 1000000000.0 + 0.5).int.show

pub fun main()
  val e0 = nano(energy(start, 0.0))
  println(e0 ++ " " ++ nano(energy(simulate(steps, start), 0.0)))
