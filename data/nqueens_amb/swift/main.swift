// nqueens_amb: the N queens' solutions counted, the direct version of the
// amb (pick/fail) program: for each column, each row 1..N in order is
// picked and checked against the queens placed so far (an immutable cons
// list, an indirect enum, the latest first); a solution counts 1, a failed
// check 0.
indirect enum Queens {
  case empty
  case cons(Int, Queens)
}

func safe(_ queen: Int, _ diag0: Int, _ xs0: Queens) -> Bool {
  var xs = xs0
  var diag = diag0
  while case let .cons(q, qs) = xs {
    if !(queen != q && queen != q + diag && queen != q - diag) { return false }
    xs = qs
    diag += 1
  }
  return true
}

func place(_ size: Int, _ column: Int, _ rest: Queens) -> Int {
  if column == 0 { return 1 }
  var acc = 0
  for i in 1...size {
    if safe(i, 1, rest) { acc += place(size, column - 1, .cons(i, rest)) }
  }
  return acc
}

func main() {
  let n = 13
  print(place(n, n, .empty))
}

main()
