// queens: the N queens' solutions counted by backtracking; the queens placed
// so far are a cons list (an indirect enum, so each cell a reference-counted
// heap box; the latest first), each column of a row checked against all of
// them -- the walk heff's `safe` does on its List.
let N = 13

indirect enum List {
  case empty
  case cons(Int, List)
}

func safe(_ c: Int, _ d0: Int, _ qs0: List) -> Bool {
  var qs = qs0, d = d0
  while case let .cons(q, tail) = qs {
    if !(c != q && c - q != d && q - c != d) { return false }
    qs = tail
    d += 1
  }
  return true
}

func place(_ size: Int, _ row: Int, _ qs: List) -> Int {
  if row == size { return 1 }
  var acc = 0
  for c in 0..<size where safe(c, 1, qs) {
    acc += place(size, row + 1, .cons(c, qs))
  }
  return acc
}

print(place(N, 0, .empty))
