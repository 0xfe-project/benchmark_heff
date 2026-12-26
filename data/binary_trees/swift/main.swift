// binary_trees: an indirect enum per node (each Node case is a
// heap box, freed by ARC when the last reference goes), one thread.
let maxDepth = 18

indirect enum Tree {
    case leaf
    case node(Tree, Tree)
}

func make(_ d: Int) -> Tree {
    d == 0 ? .leaf : .node(make(d - 1), make(d - 1))
}

func check(_ t: Tree) -> Int {
    switch t {
    case .leaf: return 1
    case let .node(l, r): return 1 + check(l) + check(r)
    }
}

func main() {
    print("stretch tree of depth \(maxDepth + 1)\t check: \(check(make(maxDepth + 1)))")
    let long = make(maxDepth)
    var d = 4
    while d <= maxDepth {
        let iters = 1 << (maxDepth - d + 4)
        var c = 0
        for _ in 0..<iters { c += check(make(d)) }
        print("\(iters)\t trees of depth \(d)\t check: \(c)")
        d += 2
    }
    print("long lived tree of depth \(maxDepth)\t check: \(check(long))")
}

main()
