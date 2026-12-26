// int64-bits: xorshift64 stream, SWAR popcount and bit reversal by hand
// (no builtins), STEPS values.  Prints the sum of the counts and a hash of
// the reversals (h = h * 31 ^ reverse(x)); int64 used as unsigned (logical
// shifts, printed as unsigned).
module main

import std/num/int64

val steps = 125_000_000

val m1 = 0x5555555555555555.int64
val m2 = 0x3333333333333333.int64
val m4 = 0x0F0F0F0F0F0F0F0F.int64
val m8 = 0x00FF00FF00FF00FF.int64
val m16 = 0x0000FFFF0000FFFF.int64
val h01 = 0x0101010101010101.int64

fun xorshift(x0 : int64) : int64
  val x1 = xor(x0, x0.shl(13))
  val x2 = xor(x1, x1.shr(7))
  xor(x2, x2.shl(17))

fun popcount(x : int64) : int64
  val a = x - and(x.shr(1), m1)
  val b = and(a, m2) + and(a.shr(2), m2)
  val c = and(b + b.shr(4), m4)
  (c * h01).shr(56)

fun reverse(x0 : int64) : int64
  val x1 = or(and(x0.shr(1), m1), and(x0, m1).shl(1))
  val x2 = or(and(x1.shr(2), m2), and(x1, m2).shl(2))
  val x3 = or(and(x2.shr(4), m4), and(x2, m4).shl(4))
  val x4 = or(and(x3.shr(8), m8), and(x3, m8).shl(8))
  val x5 = or(and(x4.shr(16), m16), and(x4, m16).shl(16))
  or(x5.shr(32), x5.shl(32))

fun loop(n : int, x : int64, pop : int64, h : int64) : div (int64, int64)
  if n == 0 then (pop, h)
  else
    val y = xorshift(x)
    loop(n - 1, y, pop + popcount(y), xor(h * 31.int64, reverse(y)))

pub fun main()
  val (pop, h) = loop(steps, 88172645463325252.int64, 0.int64, 0.int64)
  println(pop.uint.show ++ " " ++ h.uint.show)
