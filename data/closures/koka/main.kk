// closures: R rounds; each makes K fresh closures (a list of fn(v)
// capturing j and r), threads x through them, composes them into one g
// (closures capturing closures) and adds g(r) to the total.
val k = 1000
val rounds = 20000
val m = 1000003

fun round(r : int, x0 : int) : (int, int)
  val fs = list(0, k - 1).map(fn(j) fn(v : int) (v * (j % 7 + 1) + j + r) % m)
  val x = fs.foldl(x0, fn(x, f) f(x))
  val g = fs.foldl(fn(v : int) v, fn(g, f) fn(v) f(g(v)))
  (x, g(r))

fun main()
  var x := 1
  var total := 0
  for(0, rounds - 1) fn(r)
    val (x2, y) = round(r, x)
    x := x2
    total := (total + y) % m
  println("x " ++ x.show)
  println("total " ++ total.show)
