// rbtree: the Perceus paper's rbtree benchmark.  A red-black tree
// (Okasaki's insertion, as Koka's rbtree.kk writes it: ins with
// balanceLeft and balanceRight, the root set black when it was red) from
// Int keys to Bools: the keys N-1, N-2, .., 0 inserted in that order, the
// value of key k being k % 10 == 0; then the nodes holding true counted by
// a fold.  An indirect enum (ARC), a new node built wherever the
// algorithm builds one.

enum Color { case red, black }

indirect enum Tree {
  case leaf
  case node(Color, Tree, Int, Bool, Tree)
}

func isRed(_ t: Tree) -> Bool {
  if case .node(.red, _, _, _, _) = t { return true }
  return false
}

func balanceLeft(_ l: Tree, _ k: Int, _ v: Bool, _ r: Tree) -> Tree {
  switch l {
  case let .node(_, .node(.red, lx, kx, vx, rx), ky, vy, ry):
    return .node(.red, .node(.black, lx, kx, vx, rx), ky, vy, .node(.black, ry, k, v, r))
  case let .node(_, ly, ky, vy, .node(.red, lx, kx, vx, rx)):
    return .node(.red, .node(.black, ly, ky, vy, lx), kx, vx, .node(.black, rx, k, v, r))
  case let .node(_, lx, kx, vx, rx):
    return .node(.black, .node(.red, lx, kx, vx, rx), k, v, r)
  case .leaf:
    return .leaf
  }
}

func balanceRight(_ l: Tree, _ k: Int, _ v: Bool, _ r: Tree) -> Tree {
  switch r {
  case let .node(_, .node(.red, lx, kx, vx, rx), ky, vy, ry):
    return .node(.red, .node(.black, l, k, v, lx), kx, vx, .node(.black, rx, ky, vy, ry))
  case let .node(_, lx, kx, vx, .node(.red, ly, ky, vy, ry)):
    return .node(.red, .node(.black, l, k, v, lx), kx, vx, .node(.black, ly, ky, vy, ry))
  case let .node(_, lx, kx, vx, rx):
    return .node(.black, l, k, v, .node(.red, lx, kx, vx, rx))
  case .leaf:
    return .leaf
  }
}

func ins(_ t: Tree, _ k: Int, _ v: Bool) -> Tree {
  switch t {
  case let .node(.red, l, kx, vx, r):
    if k < kx { return .node(.red, ins(l, k, v), kx, vx, r) }
    if k == kx { return .node(.red, l, k, v, r) }
    return .node(.red, l, kx, vx, ins(r, k, v))
  case let .node(.black, l, kx, vx, r):
    if k < kx {
      return isRed(l) ? balanceLeft(ins(l, k, v), kx, vx, r) : .node(.black, ins(l, k, v), kx, vx, r)
    }
    if k == kx { return .node(.black, l, k, v, r) }
    if isRed(r) { return balanceRight(l, kx, vx, ins(r, k, v)) }
    return .node(.black, l, kx, vx, ins(r, k, v))
  case .leaf:
    return .node(.red, .leaf, k, v, .leaf)
  }
}

func setBlack(_ t: Tree) -> Tree {
  if case let .node(_, l, k, v, r) = t { return .node(.black, l, k, v, r) }
  return t
}

func insert(_ t: Tree, _ k: Int, _ v: Bool) -> Tree {
  isRed(t) ? setBlack(ins(t, k, v)) : ins(t, k, v)
}

func fold<B>(_ t: Tree, _ acc: B, _ f: (Int, Bool, B) -> B) -> B {
  switch t {
  case let .node(_, l, k, v, r): return fold(r, f(k, v, fold(l, acc, f)), f)
  case .leaf: return acc
  }
}

func count(_ t: Tree) -> Int { fold(t, 0) { _, v, r in v ? r + 1 : r } }

func main() {
  let n = 4200000
  var t = Tree.leaf
  for k in stride(from: n - 1, through: 0, by: -1) { t = insert(t, k, k % 10 == 0) }
  print(count(t))
}

main()
