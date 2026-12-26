// fib: the doubly recursive Fibonacci, fib N.
module main

val n = 40

fun fib(k : int) : div int
  if k < 2 then k else fib(k - 1) + fib(k - 2)

pub fun main()
  println(fib(n).show)
