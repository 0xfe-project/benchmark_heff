// cfold: the Perceus paper's cfold benchmark.  An expression tree made by
// mk(D, 1) (mk(0, v) is Var 1 if v == 0 else Val v; else
// Add(mk(n-1, v+1), mk(n-1, max(v-1, 0)))), evaluated (Var as 0); then
// reassociated (the sums and products made right-leaning chains), constant
// folded bottom up, and evaluated again.  Prints both values.  The chains
// are 2^D long and every pass recurses down them, so the work runs in a
// Thread with a large stack.  An indirect enum (ARC), a new node built
// wherever the algorithm builds one.
import Foundation

indirect enum Expr {
  case variable(Int)
  case val(Int)
  case add(Expr, Expr)
  case mul(Expr, Expr)
}

func mk(_ n: Int, _ v: Int) -> Expr {
  if n == 0 { return v == 0 ? .variable(1) : .val(v) }
  let l = mk(n - 1, v + 1)
  return .add(l, mk(n - 1, max(v - 1, 0)))
}

func appendAdd(_ e0: Expr, _ e3: Expr) -> Expr {
  if case let .add(e1, e2) = e0 { return .add(e1, appendAdd(e2, e3)) }
  return .add(e0, e3)
}

func appendMul(_ e0: Expr, _ e3: Expr) -> Expr {
  if case let .mul(e1, e2) = e0 { return .mul(e1, appendMul(e2, e3)) }
  return .mul(e0, e3)
}

func reassoc(_ e: Expr) -> Expr {
  switch e {
  case let .add(e1, e2):
    let a = reassoc(e1)
    return appendAdd(a, reassoc(e2))
  case let .mul(e1, e2):
    let a = reassoc(e1)
    return appendMul(a, reassoc(e2))
  default:
    return e
  }
}

func cfold(_ e: Expr) -> Expr {
  switch e {
  case let .add(e1, e2):
    let a = cfold(e1)
    let b = cfold(e2)
    switch (a, b) {
    case let (.val(x), .val(y)): return .val(x + y)
    case let (.val(x), .add(f, .val(y))): return .add(.val(x + y), f)
    case let (.val(x), .add(.val(y), f)): return .add(.val(x + y), f)
    default: return .add(a, b)
    }
  case let .mul(e1, e2):
    let a = cfold(e1)
    let b = cfold(e2)
    switch (a, b) {
    case let (.val(x), .val(y)): return .val(x * y)
    case let (.val(x), .mul(f, .val(y))): return .mul(.val(x * y), f)
    case let (.val(x), .mul(.val(y), f)): return .mul(.val(x * y), f)
    default: return .mul(a, b)
    }
  default:
    return e
  }
}

func eval(_ e: Expr) -> Int {
  switch e {
  case .variable: return 0
  case let .val(v): return v
  case let .add(a, b): return eval(a) + eval(b)
  case let .mul(a, b): return eval(a) * eval(b)
  }
}

func work() {
  let d = 21
  let e = mk(d, 1)
  print(eval(e))
  print(eval(cfold(reassoc(e))))
}

func main() {
  let done = DispatchSemaphore(value: 0)
  let worker = Thread {
    work()
    done.signal()
  }
  worker.stackSize = 4 << 30
  worker.start()
  done.wait()
}

main()
