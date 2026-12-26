// product_early: Koka effect handlers.  The product of a list
// [N, N-1, ..., 1, 0] (built once) by non-tail recursion, abandoned at the
// 0: done(0), a `ctl` operation whose handler answers v and never resumes.
// R times, each answer plus r summed.
effect early
  ctl done(v : int) : a

val n = 10000
val rounds = 10000

fun product(xs : list<int>) : <div,early> int
  match xs
    Nil -> 1
    Cons(y, ys) -> if y == 0 then done(0) else y * product(ys)

fun product-of(xs : list<int>) : div int
  with ctl done(v) v
  product(xs)

fun main()
  val xs = list(0, n).reverse
  var total := 0
  for(0, rounds - 1) fn(r)
    total := total + product-of(xs) + r
  println(total)
