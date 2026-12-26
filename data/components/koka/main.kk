// components: a pipeline of K components of six kinds behind one step
// function, T ticks of a MINSTD value pushed through it.  A component is
// a constructor of one type carrying its state (Delay's ring of 4 kept
// as the queue of its four values, oldest first); step returns the
// output, the next component and the stats, which are pure and threaded
// through (local vars updated in the list map that rebuilds the pipeline
// each tick, cells reused in place where unique).  Threshold holds an
// on-fire function capturing a that returns the new stats, Map an f
// capturing a and b.
module main

val k = 1000
val t = 100000
val m = 1000003

struct stats
  fired : int
  fired-sum : int

type component
  Counter(n : int)
  Scale(a : int)
  Accumulate(acc : int)
  Threshold(limit : int, on-fire : (int, stats) -> stats)
  Delay(d0 : int, d1 : int, d2 : int, d3 : int)
  Map(f : int -> int)

fun next(s : int) : int
  (s * 48271) % 2147483647

fun make(r : int) : component
  val a = (r / 6) % 1000 + 1
  val b = (r / 6000) % 1000
  match r % 6
    0 -> Counter(0)
    1 -> Scale(a)
    2 -> Accumulate(0)
    3 -> Threshold(a * 1000, fn(x, Stats(f, fs)) Stats(f + 1, (fs + x * a) % m))
    4 -> Delay(0, 0, 0, 0)
    _ -> Map(fn(v) (v * a + b) % m)

fun step(c : component, x : int, s : stats) : (int, component, stats)
  match c
    Counter(n) ->
      val n2 = n + 1
      ((x + n2) % m, Counter(n2), s)
    Scale(a) -> ((x * a) % m, c, s)
    Accumulate(acc) ->
      val acc2 = (acc + x) % m
      (acc2, Accumulate(acc2), s)
    Threshold(limit, on-fire) -> (x, c, if x > limit then on-fire(x, s) else s)
    Delay(d0, d1, d2, d3) -> (d0, Delay(d1, d2, d3, x), s)
    Map(f) -> (f(x), c, s)

fun tick(cs : list<component>, x0 : int, s0 : stats) : (list<component>, int, stats)
  var x := x0
  var s := s0
  val cs2 = cs.map fn(c)
    val (y, c2, s2) = c.step(x, s)
    x := y
    s := s2
    c2
  (cs2, x, s)

fun run(i : int, seed : int, total : int, s : stats, cs : list<component>) : div (int, stats)
  if i == t then (total, s)
  else
    val seed2 = next(seed)
    val (cs2, x, s2) = tick(cs, seed2 % m, s)
    run(i + 1, seed2, (total + x) % m, s2, cs2)

pub fun main()
  var seed := 11
  val pipeline = list(1, k).map fn(_)
    seed := next(seed)
    make(seed)
  val (total, Stats(fired, fired-sum)) = run(0, seed, 0, Stats(0, 0), pipeline)
  println("total " ++ total.show)
  println("fired " ++ fired.show)
  println("firedsum " ++ fired-sum.show)
