// exn_loop: 200M times `validate i` under a handler of a user-defined
// `raise` effect (handled by a `final ctl`: it never resumes), the
// handler's answer -e on a raise; validate raises i % 7 when i % 3 == 0
// and is i % 1000 otherwise; the answers summed.
module main

effect raise
  ctl raise(e : int) : a

val n = 200000000

noinline fun validate(i : int) : raise int
  if i % 3 == 0 then raise(i % 7) else i % 1000

fun recover(i : int) : int
  with final ctl raise(e) 0 - e
  validate(i)

fun loop(i : int, acc : int) : div int
  if i >= n then acc else loop(i + 1, acc + recover(i))

pub fun main()
  println("sum " ++ loop(0, 0).show)
