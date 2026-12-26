// resume_nontail: Koka effect handlers.  A loop down from n performs
// op(i) at each step and answers 10 at 0; its handler (a `ctl` clause)
// resumes, then works on what the resumption gave:
// operator(x, resume(())).  The resumptions are not in tail position, so
// they nest n deep.  R runs, at n = N + r % 7, summed.

effect step
  ctl op(x : int) : ()

val n = 10000
val rounds = 20000

fun operator(x : int, y : int) : int
  abs(x - 503 * y + 37) % 1009

fun loop(i : int) : <div,step> int
  if i == 0 then 10
  else
    op(i)
    loop(i - 1)

fun run(count : int) : div int
  with ctl op(x) operator(x, resume(()))
  loop(count)

fun main()
  var total := 0
  for(0, rounds - 1) fn(r)
    total := total + run(n + r % 7)
  println(total)
