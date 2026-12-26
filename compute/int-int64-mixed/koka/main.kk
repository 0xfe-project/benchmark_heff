// int-int64-mixed: an int counter hashed into an int64 (FNV-1a style,
// h = (h ^ i) * prime), bits of the hash added back to an int sum.
// The counter and the sum are Koka's int (unbounded, small ints unboxed);
// the hash is an int64, so each step converts int -> int64 and back.
module main

import std/num/int64

val steps = 200_000_000
val prime = 1099511628211.int64

fun loop(i : int, h : int64, acc : int) : div (int, int64)
  if i >= steps then (acc, h)
  else
    val h1 = xor(h, i.int64) * prime
    val lo = and(h1.sar(20), 1023.int64).int
    loop(i + 1, h1, acc + lo + i % 7)

pub fun main()
  val (acc, h) = loop(0, -3750763034362895579.int64, 0)
  println(acc.show ++ " " ++ h.show)
