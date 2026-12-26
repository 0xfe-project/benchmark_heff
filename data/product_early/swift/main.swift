// product_early: the product of a list [N, N-1, ..., 1, 0] (an immutable
// cons list, an indirect enum, built once) by non-tail recursion, abandoned
// at the 0: done(0) is a Done error thrown (Swift's typed-error return)
// from N frames deep and caught.  R times, each answer plus r summed.
indirect enum List {
  case empty
  case cons(Int, List)
}

struct Done: Error {
  let v: Int
}

@inline(never) func product(_ xs: List) throws(Done) -> Int {
  switch xs {
  case .empty: return 1
  case let .cons(y, ys):
    if y == 0 { throw Done(v: 0) }
    return y &* (try product(ys))
  }
}

func main() {
  let n = 10000
  let rounds = 10000
  var xs = List.empty
  for i in 0...n { xs = .cons(i, xs) }
  var total = 0
  for r in 0..<rounds {
    let v: Int
    do {
      v = try product(xs)
    } catch {
      v = error.v
    }
    total += v + r
  }
  print(total)
}

main()
