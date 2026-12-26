// tree_explore: every root-to-leaf path of a tree of depth N (its subtrees
// shared, an indirect enum, make(n) = node(t, n, t) with t = make(n-1))
// walked depth first, left (true) first, the direct version of the
// choose/get/put program: at each node the state s becomes operator(s, v),
// not restored when the walk backtracks; a leaf gives the state, and each
// node maps what its subtree gave by operator(v, x).  The results are
// collected into one Array (each node mapping its subtree's range in
// place); its maximum is the state the next of 10 rounds starts from.
indirect enum Tree {
  case leaf
  case node(Tree, Int, Tree)
}

func op(_ x: Int, _ y: Int) -> Int { return abs(x - 503 * y + 37) % 1009 }

func make(_ k: Int) -> Tree {
  if k == 0 { return .leaf }
  let t = make(k - 1)
  return .node(t, k, t)
}

func explore(_ t: Tree, _ state: inout Int, _ out: inout [Int]) {
  switch t {
  case .leaf:
    out.append(state)
  case let .node(l, v, r):
    for b in [true, false] {
      let start = out.count
      state = op(state, v)
      explore(b ? l : r, &state, &out)
      for i in start..<out.count { out[i] = op(v, out[i]) }
    }
  }
}

func main() {
  let n = 21
  var state = 0
  let tree = make(n)
  for _ in 0..<10 {
    var out: [Int] = []
    explore(tree, &state, &out)
    state = out.max()!
  }
  print(state)
}

main()
