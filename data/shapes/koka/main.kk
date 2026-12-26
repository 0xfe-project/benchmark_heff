// shapes: 1000 shapes (type shape = Circle | Rect | Tri of float64 fields)
// in a list, 100000 passes: each adds every shape's area then perimeter to
// a running total, then rebuilds every shape scaled by 1.25 (even passes)
// or 0.8 (odd) by a list map (cells reused in place where unique); prints
// floor(total).  -ffp-contract=off so that no multiply-add is fused.
module main

import std/num/float64

type shape
  Circle(r : float64)
  Rect(w : float64, h : float64)
  Tri(a : float64, b : float64, c : float64)

val nshapes = 1000
val passes = 100000
val mypi = 3.141592653589793

fun area(s : shape) : float64
  match s
    Circle(r) -> mypi * r * r
    Rect(w, h) -> w * h
    Tri(a, b, c) ->
      val p = (a + b + c) * 0.5
      sqrt(p * (p - a) * (p - b) * (p - c))

fun perimeter(s : shape) : float64
  match s
    Circle(r) -> 2.0 * mypi * r
    Rect(w, h) -> 2.0 * (w + h)
    Tri(a, b, c) -> a + b + c

fun scale(s : shape, f : float64) : shape
  match s
    Circle(r) -> Circle(r * f)
    Rect(w, h) -> Rect(w * f, h * f)
    Tri(a, b, c) -> Tri(a * f, b * f, c * f)

fun measure(acc : float64, ss : list<shape>) : float64
  match ss
    Nil -> acc
    Cons(s, rest) -> measure(acc + area(s) + perimeter(s), rest)

fun start(k : int) : shape
  if k % 3 == 0 then Circle(1.0 + (k % 17).float64 * 0.25)
  elif k % 3 == 1 then Rect(1.0 + (k % 13).float64 * 0.5, 2.0 + (k % 7).float64 * 0.25)
  else
    val t = (k % 5).float64 * 0.5
    Tri(3.0 + t, 4.0 + t, 5.0 + t)

fun run(p : int, acc : float64, ss : list<shape>) : div float64
  if p == passes then acc
  else
    val acc2 = measure(acc, ss)
    val f = if p % 2 == 0 then 1.25 else 0.8
    run(p + 1, acc2, ss.map(fn(s) scale(s, f)))

pub fun main()
  val acc = run(0, 0.0, list(0, nshapes - 1).map(start))
  println("check " ++ acc.floor.int.show)
