// graph: a random directed graph of 1M nodes and 5M weighted edges (u, v,
// w drawn from MINSTD, x = x * 48271 % 2147483647 from 42: u and v x % V,
// w x % 100 + 1; adjacency arrays in that order), a breadth-first search
// from node 0 (an array queue with a head index) and Dijkstra's shortest
// paths from node 0 (a hand-written binary min-heap: Swift's standard
// library has none; stale entries skipped).  Prints for each how many
// nodes it reached, the sum and the largest of their depths or distances.
let nv = 1_000_000
let ne = 5_000_000

struct Edge { let to: UInt32, w: UInt32 }

struct MinHeap {
    private var a: [(d: Int, u: Int)] = []
    var isEmpty: Bool { a.isEmpty }

    mutating func push(_ e: (d: Int, u: Int)) {
        a.append(e)
        var i = a.count - 1
        while i > 0 {
            let p = (i - 1) / 2
            if a[p].d <= a[i].d { break }
            a.swapAt(p, i)
            i = p
        }
    }

    mutating func pop() -> (d: Int, u: Int) {
        let top = a[0]
        let last = a.removeLast()
        if !a.isEmpty {
            a[0] = last
            var i = 0
            while true {
                let l = 2 * i + 1, r = l + 1
                var m = i
                if l < a.count && a[l].d < a[m].d { m = l }
                if r < a.count && a[r].d < a[m].d { m = r }
                if m == i { break }
                a.swapAt(m, i)
                i = m
            }
        }
        return top
    }
}

func main() {
    var adj = [[Edge]](repeating: [], count: nv)
    var x = 42
    func next() -> Int { x = x * 48271 % 2147483647; return x }
    for _ in 0..<ne {
        let u = next() % nv
        let v = next() % nv
        let w = next() % 100 + 1
        adj[u].append(Edge(to: UInt32(v), w: UInt32(w)))
    }

    var depth = [Int](repeating: -1, count: nv)
    depth[0] = 0
    var q = [0]
    var head = 0
    while head < q.count {
        let u = q[head]
        head += 1
        for e in adj[u] where depth[Int(e.to)] < 0 {
            depth[Int(e.to)] = depth[u] + 1
            q.append(Int(e.to))
        }
    }
    let rb = depth.filter { $0 >= 0 }
    print("bfs reached \(rb.count) depthsum \(rb.reduce(0, +)) maxdepth \(rb.max()!)")

    var dist = [Int](repeating: .max, count: nv)
    dist[0] = 0
    var heap = MinHeap()
    heap.push((0, 0))
    while !heap.isEmpty {
        let (d, u) = heap.pop()
        if d > dist[u] { continue }
        for e in adj[u] {
            let nd = d + Int(e.w), v = Int(e.to)
            if nd < dist[v] {
                dist[v] = nd
                heap.push((nd, v))
            }
        }
    }
    let rd = dist.filter { $0 != .max }
    print("dijkstra reached \(rd.count) distsum \(rd.reduce(0, +)) maxdist \(rd.max()!)")
}

main()
