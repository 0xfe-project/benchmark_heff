// mandelbrot-f32: mandelbrot's escape times in single precision over a
// SIZE x SIZE grid of [-1.5, 0.5] x [-1, 1], at most MAXITER iterations;
// prints the sum of the iteration counts.  Koka's float32 is a storage
// type without arithmetic, so each operation is done on float64 and its
// result rounded to float32 (exact for + - * /: the double result rounded
// once more gives the correctly rounded single result).
module main

import std/num/float64

val size = 1600
val maxiter = 200

inline fun add(a : float32, b : float32) : float32
  (a.float64 + b.float64).float32
inline fun sub(a : float32, b : float32) : float32
  (a.float64 - b.float64).float32
inline fun mul(a : float32, b : float32) : float32
  (a.float64 * b.float64).float32
inline fun dvd(a : float32, b : float32) : float32
  (a.float64 / b.float64).float32

val two = 2.0.float32
val zero = 0.0.float32

fun escape(cr : float32, ci : float32, zr : float32, zi : float32, tr : float32, ti : float32, i : int) : div int
  if i < maxiter && add(tr, ti).float64 <= 4.0 then
    val zi1 = add(mul(mul(two, zr), zi), ci)
    val zr1 = add(sub(tr, ti), cr)
    escape(cr, ci, zr1, zi1, mul(zr1, zr1), mul(zi1, zi1), i + 1)
  else i

fun coord(k : int, off : float32) : float32
  sub(dvd(mul(two, k.float32), size.float32), off)

fun row(ci : float32, x : int, acc : int) : div int
  if x >= size then acc
  else row(ci, x + 1, acc + escape(coord(x, 1.5.float32), ci, zero, zero, zero, zero, 0))

fun rows(y : int, acc : int) : div int
  if y >= size then acc
  else rows(y + 1, row(coord(y, 1.0.float32), 0, acc))

pub fun main()
  println(rows(0, 0).show)
