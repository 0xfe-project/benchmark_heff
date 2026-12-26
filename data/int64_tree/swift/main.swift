// int64_tree: an unbalanced binary search tree of Int64 keys, final class
// nodes (ARC), inserted into in place.
let count = 1_000_000

final class Node {
    var l: Node?, r: Node?
    let k: Int64
    init(_ k: Int64) { self.k = k }
}

func next(_ x: Int64) -> Int64 { x &* 6364136223846793005 &+ 1442695040888963407 }

func insert(_ root: inout Node?, _ k: Int64) {
    guard var n = root else { root = Node(k); return }
    while true {
        if k < n.k {
            guard let l = n.l else { n.l = Node(k); return }
            n = l
        } else if n.k < k {
            guard let r = n.r else { n.r = Node(k); return }
            n = r
        } else { return }
    }
}

func member(_ t: Node?, _ k: Int64) -> Bool {
    var t = t
    while let n = t {
        if k < n.k { t = n.l } else if n.k < k { t = n.r } else { return true }
    }
    return false
}

func sum(_ acc: Int64, _ t: Node?) -> Int64 {
    var acc = acc, t = t
    while let n = t {
        acc = sum(acc, n.l) &+ n.k
        t = n.r
    }
    return acc
}

func found(_ t: Node?, _ x0: Int64) -> Int {
    var n = 0, x = x0
    for _ in 0..<count {
        x = next(x)
        if member(t, x) { n += 1 }
    }
    return n
}

func main() {
    var t: Node? = nil
    var x: Int64 = 1
    for _ in 0..<count { x = next(x); insert(&t, x) }
    let hits = found(t, 1) + found(t, 2)
    print("check \(hits) \(sum(0, t))")
}

main()
