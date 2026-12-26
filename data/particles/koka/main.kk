// particles: 1000 particles, immutable records {x, y, vx, vy, hits} of
// fixed-point ints in a list, moved 400000 steps with gravity and bouncing
// walls (a new list each step by map, each change a copy with `(..)` record
// update -- cells reused in place where unique); checksum of
// x + 3y + 7hits + |vx| + |vy|.
module main

struct particle
  x : int
  y : int
  vx : int
  vy : int
  hits : int

val nparticles = 1000
val steps = 400000

// truncating division (Koka's `/` is Euclidean), as the other impls divide
fun tdiv(a : int, b : int) : int
  if a < 0 then 0 - ((0 - a) / b) else a / b

fun move(p0 : particle) : particle
  val nvy = p0.vy - 1
  val p1 = p0(x = p0.x + p0.vx, y = p0.y + nvy, vy = nvy)
  val p2 = if p1.x < 0 then p1(x = 0 - p1.x, vx = 0 - p1.vx, hits = p1.hits + 1)
           elif p1.x >= 100000 then p1(x = 199998 - p1.x, vx = 0 - p1.vx, hits = p1.hits + 1)
           else p1
  if p2.y < 0 then p2(y = 0 - p2.y, vy = tdiv((0 - p2.vy) * 9, 10), hits = p2.hits + 1) else p2

fun run(t : int, ps : list<particle>) : div list<particle>
  if t >= steps then ps else run(t + 1, ps.map(move))

pub fun main()
  val ps0 = list(0, nparticles - 1).map fn(k)
    Particle((k * 7919) % 100000, (k * 104729) % 100000, k % 201 - 100, k % 151 - 75, 0)
  val ps = run(0, ps0)
  val s = ps.foldl(0, fn(a, q) a + q.x + 3 * q.y + 7 * q.hits + q.vx.abs + q.vy.abs)
  println("check " ++ s.show)
