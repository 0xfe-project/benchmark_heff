// int64-mix: an LCG and a xorshift, all 64 bits used (heff issue #39's mix).
// Koka's int64 + and * wrap; sar is the arithmetic shift right, as heff's
// Int64 shiftR is.
module main

import std/num/int64

val steps = 200_000_000
val mul = 6364136223846793005.int64
val inc = 1442695040888963407.int64

fun mix(x : int64, acc : int64, n : int) : div int64
  if n > 0 then
    val y = x * mul + inc
    mix(y, xor(acc, y.sar(29)), n - 1)
  else x + acc

pub fun main()
  println(mix(1.int64, 0.int64, steps).show)
