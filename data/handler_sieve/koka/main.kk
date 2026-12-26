// handler_sieve: Koka effect handlers, a handler per prime.  primes(i, n, a)
// asks prime(i); when i is prime it adds i and goes on under one more
// handler, whose (tail-resumptive) `fun prime(e)` clause answers False for
// a multiple of i and otherwise asks prime(e) of the handlers outside it.
// The outermost handler answers True.  The handlers stack pi(N) deep, and
// a query walks them newest first until a divisor.
effect sieve
  fun prime(e : int) : bool

val n = 40000

fun primes(i : int, count : int, a : int) : <div,sieve> int
  if i >= count then a
  elif prime(i) then
    with fun prime(e) if e % i == 0 then False else prime(e)
    primes(i + 1, count, a + i)
  else primes(i + 1, count, a)

fun main()
  val sum =
    with fun prime(e) True
    primes(2, n, 0)
  println(sum)
