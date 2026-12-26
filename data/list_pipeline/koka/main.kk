// list_pipeline: 100 rounds over the list 0..1M-1: map (x*x+r) % 1000003,
// filter (% 3 != 0), map (*2+1), then sum + length; each stage a list of its
// own (std list, map and filter; a unique input list's cells are reused).
module main

val n = 1000000
val rounds = 100

fun round(r : int) : int
  val xs = list(0, n - 1)
  val ys = xs.map(fn(x) (x * x + r) % 1000003)
  val zs = ys.filter(fn(y) y % 3 != 0)
  val ws = zs.map(fn(z) z * 2 + 1)
  ws.foldl(0, fn(a, b) a + b) + zs.length

pub fun main()
  var total := 0
  for(0, rounds - 1) fn(r)
    total := total + round(r)
  println("total " ++ total.show)
