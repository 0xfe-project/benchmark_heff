// persistent_map: a persistent (immutable, path-copying) AVL map from int
// to int, written here (Swift's standard library has no persistent map):
// immutable final class nodes shared between versions, refcounted by ARC.
// 300k inserts of MINSTD keys x % 1M (x = x * 48271 % 2147483647, from
// 42), the version kept, then 150k deletes; 300k more keys looked up in
// both versions.  Prints both sizes, both hit counts and the sum of the
// last version's values.
let n = 300_000

final class Node {
    let k: Int, v: Int, h: Int
    let l: Node?, r: Node?
    init(_ l: Node?, _ k: Int, _ v: Int, _ r: Node?) {
        self.l = l; self.k = k; self.v = v; self.r = r
        h = max(height(l), height(r)) + 1
    }
}

func height(_ t: Node?) -> Int { t?.h ?? 0 }

func bal(_ l: Node?, _ k: Int, _ v: Int, _ r: Node?) -> Node {
    let hl = height(l), hr = height(r)
    if hl > hr + 1 {
        let ln = l!
        if height(ln.l) >= height(ln.r) {
            return Node(ln.l, ln.k, ln.v, Node(ln.r, k, v, r))
        }
        let lr = ln.r!
        return Node(Node(ln.l, ln.k, ln.v, lr.l), lr.k, lr.v, Node(lr.r, k, v, r))
    }
    if hr > hl + 1 {
        let rn = r!
        if height(rn.r) >= height(rn.l) {
            return Node(Node(l, k, v, rn.l), rn.k, rn.v, rn.r)
        }
        let rl = rn.l!
        return Node(Node(l, k, v, rl.l), rl.k, rl.v, Node(rl.r, rn.k, rn.v, rn.r))
    }
    return Node(l, k, v, r)
}

func insert(_ t: Node?, _ k: Int, _ v: Int) -> Node {
    guard let t else { return Node(nil, k, v, nil) }
    if k < t.k { return bal(insert(t.l, k, v), t.k, t.v, t.r) }
    if k > t.k { return bal(t.l, t.k, t.v, insert(t.r, k, v)) }
    return Node(t.l, k, v, t.r)
}

func removeMin(_ t: Node) -> Node? {
    guard let l = t.l else { return t.r }
    return bal(removeMin(l), t.k, t.v, t.r)
}

func delete(_ t: Node?, _ k: Int) -> Node? {
    guard let t else { return nil }
    if k < t.k { return bal(delete(t.l, k), t.k, t.v, t.r) }
    if k > t.k { return bal(t.l, t.k, t.v, delete(t.r, k)) }
    guard let l = t.l else { return t.r }
    guard let r = t.r else { return l }
    var m = r
    while let ml = m.l { m = ml }
    return bal(l, m.k, m.v, removeMin(r))
}

func member(_ t: Node?, _ k: Int) -> Bool {
    var t = t
    while let n = t {
        if k < n.k { t = n.l } else if k > n.k { t = n.r } else { return true }
    }
    return false
}

func fold(_ t: Node?, _ size: inout Int, _ sum: inout Int) {
    var t = t
    while let n = t {
        fold(n.l, &size, &sum)
        size += 1
        sum += n.v
        t = n.r
    }
}

func main() {
    var x = 42
    var m: Node? = nil
    for i in 0..<n {
        x = x * 48271 % 2147483647
        m = insert(m, x % 1000000, i)
    }
    let v1 = m
    for _ in 0..<n / 2 {
        x = x * 48271 % 2147483647
        m = delete(m, x % 1000000)
    }
    var h1 = 0, h2 = 0
    for _ in 0..<n {
        x = x * 48271 % 2147483647
        if member(v1, x % 1000000) { h1 += 1 }
        if member(m, x % 1000000) { h2 += 1 }
    }
    var s1 = 0, t1 = 0, s2 = 0, t2 = 0
    fold(v1, &s1, &t1)
    fold(m, &s2, &t2)
    print("size1 \(s1) size2 \(s2) hits1 \(h1) hits2 \(h2) sum \(t2)")
}

main()
