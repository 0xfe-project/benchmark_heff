// map_str: a hand-written mutable AVL tree, generic over a Comparable key
// (Swift's standard library has no ordered map), final class nodes; keys
// the Strings "k<decimal>" (String's < is Unicode-aware, byte order on
// these ASCII keys).
final class Node<K: Comparable, V> {
    let k: K
    var v: V
    var h = 1
    var l: Node?, r: Node?
    init(_ k: K, _ v: V) { self.k = k; self.v = v }
}

struct AVL<K: Comparable, V> {
    private var root: Node<K, V>?
    private(set) var count = 0

    private static func ht(_ t: Node<K, V>?) -> Int { t?.h ?? 0 }
    private static func upd(_ t: Node<K, V>) { t.h = 1 + max(ht(t.l), ht(t.r)) }
    private static func rotR(_ y: Node<K, V>) -> Node<K, V> {
        let x = y.l!
        y.l = x.r; x.r = y; upd(y); upd(x)
        return x
    }
    private static func rotL(_ x: Node<K, V>) -> Node<K, V> {
        let y = x.r!
        x.r = y.l; y.l = x; upd(x); upd(y)
        return y
    }
    private static func bal(_ t: Node<K, V>) -> Node<K, V> {
        upd(t)
        let b = ht(t.l) - ht(t.r)
        if b > 1 {
            if ht(t.l!.l) < ht(t.l!.r) { t.l = rotL(t.l!) }
            return rotR(t)
        }
        if b < -1 {
            if ht(t.r!.r) < ht(t.r!.l) { t.r = rotR(t.r!) }
            return rotL(t)
        }
        return t
    }
    private static func insert(_ t: Node<K, V>?, _ k: K, _ v: V, _ added: inout Bool) -> Node<K, V> {
        guard let t else { added = true; return Node(k, v) }
        if k < t.k { t.l = insert(t.l, k, v, &added) }
        else if t.k < k { t.r = insert(t.r, k, v, &added) }
        else { t.v = v; return t }
        return bal(t)
    }

    subscript(k: K) -> V? {
        get {
            var t = root
            while let n = t {
                if k < n.k { t = n.l } else if n.k < k { t = n.r } else { return n.v }
            }
            return nil
        }
        set {
            var added = false
            root = AVL.insert(root, k, newValue!, &added)
            if added { count += 1 }
        }
    }
}

let n = 1_000_000
func main() {
    var m = AVL<String, Int>()
    var x = 42
    for i in 0..<n {
        x = x * 48271 % 2147483647
        m["k\(x % (2 * n))"] = i
    }
    var hits = 0, sum = 0
    for _ in 0..<n {
        x = x * 48271 % 2147483647
        if let v = m["k\(x % (2 * n))"] {
            hits += 1
            sum += v
        }
    }
    print("size \(m.count)\nhits \(hits)\nsum \(sum)")
}

main()
