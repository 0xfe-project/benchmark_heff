// queens: the N queens' solutions counted by backtracking; the queens placed
// so far are a list (the latest first), each column of a row checked
// against all of them (test/programs/cpu-kernels.hf's place/safe).
module main

val n = 13

fun safe(c : int, d : int, qs : list<int>) : bool
  match qs
    Nil -> True
    Cons(q, rest) -> c != q && c - q != d && q - c != d && safe(c, d + 1, rest)

fun place(size : int, row : int, qs : list<int>) : div int
  if row == size then 1
  else
    fun go(c : int, acc : int) : div int
      if c > size - 1 then acc
      elif safe(c, 1, qs) then go(c + 1, acc + place(size, row + 1, Cons(c, qs)))
      else go(c + 1, acc)
    go(0, 0)

pub fun main()
  println(place(n, 0, Nil).show)
