// mandelbrot: the escape time of each point of a SIZE x SIZE grid over
// [-1.5, 0.5] x [-1, 1], at most MAXITER iterations of z = z^2 + c while
// |z|^2 <= 4, on float64; prints the sum of the iteration counts.
module main

import std/num/float64

val size = 1600
val maxiter = 200

fun escape(cr : float64, ci : float64, zr : float64, zi : float64, tr : float64, ti : float64, i : int) : div int
  if i < maxiter && tr + ti <= 4.0 then
    val zi1 = 2.0 * zr * zi + ci
    val zr1 = tr - ti + cr
    escape(cr, ci, zr1, zi1, zr1 * zr1, zi1 * zi1, i + 1)
  else i

fun row(y : int, ci : float64, x : int, acc : int) : div int
  if x >= size then acc
  else
    val cr = 2.0 * x.float64 / size.float64 - 1.5
    row(y, ci, x + 1, acc + escape(cr, ci, 0.0, 0.0, 0.0, 0.0, 0))

fun rows(y : int, acc : int) : div int
  if y >= size then acc
  else
    val ci = 2.0 * y.float64 / size.float64 - 1.0
    rows(y + 1, row(y, ci, 0, acc))

pub fun main()
  println(rows(0, 0).show)
