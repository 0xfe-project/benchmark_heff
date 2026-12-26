// nqueens_amb: the N queens' solutions counted with an amb effect: `pick`
// chooses a row 1..size, `fail` gives up.  `place` places the columns
// before it, picks a row, and checks it against the queens placed so far
// (a list, the latest first); the handler resumes each pick `size` times
// (multi-shot) and sums what the resumptions count, a finished placement
// 1 and a fail 0.
module main

val n = 13

effect amb
  ctl pick(size : int) : int
  ctl fail() : a

fun safe(queen : int, diag : int, xs : list<int>) : bool
  match xs
    Nil -> True
    Cons(q, qs) -> queen != q && queen != q + diag && queen != q - diag && safe(queen, diag + 1, qs)

fun place(size : int, column : int) : <amb,div> list<int>
  if column == 0 then Nil
  else
    val rest = place(size, column - 1)
    val next = pick(size)
    if safe(next, 1, rest) then Cons(next, rest) else fail()

fun count(size : int) : div int
  with handler
    return(_) 1
    ctl fail() 0
    ctl pick(sz)
      fun loop(i : int, acc : int) : _ int
        if i > sz then acc else loop(i + 1, acc + resume(i))
      loop(1, 0)
  place(size, size)

pub fun main()
  println(count(n).show)
