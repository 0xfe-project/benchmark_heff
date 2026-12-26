// generator: two generators of 80M ints each ((i*i) % 1000, and MINSTD
// x % 1000) pulled side by side: the sum of a*b and the count of a > b.
// Each generator performs a user-defined `yield` effect; its handler turns
// it into a lazy stream (the resumption stored in the stream cell, resumed
// when the next element is asked for).
module main

effect yield
  ctl yield(x : int) : ()

type gen
  Done
  More(x : int, next : () -> div gen)

val n = 80000000

fun squares(i : int) : <yield,div> ()
  if i < n then
    yield((i * i) % 1000)
    squares(i + 1)

fun randoms(k : int, x : int) : <yield,div> ()
  if k < n then
    val x2 = (x * 48271) % 2147483647
    yield(x2 % 1000)
    randoms(k + 1, x2)

fun to-gen(f : () -> <yield,div> ()) : div gen
  with handler
    return(_) Done
    ctl yield(x) More(x, fn() resume(()))
  f()

fun go(a : gen, b : gen, sum : int, above : int) : div (int, int)
  match a
    More(x, a2) -> match b
      More(y, b2) -> go(a2(), b2(), sum + x * y, if x > y then above + 1 else above)
      Done -> (sum, above)
    Done -> (sum, above)

pub fun main()
  val (sum, above) = go(to-gen({ squares(0) }), to-gen({ randoms(0, 42) }), 0, 0)
  println("sum " ++ sum.show)
  println("above " ++ above.show)
