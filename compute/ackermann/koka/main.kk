// ackermann: Ackermann's function A(3, 10) by its plain recursion (deep:
// some 8000 frames, 44M calls).
module main

fun ack(m : int, n : int) : div int
  if m == 0 then n + 1
  elif n == 0 then ack(m - 1, 1)
  else ack(m - 1, ack(m, n - 1))

pub fun main()
  println("ack(3,10) = " ++ ack(3, 10).show)
