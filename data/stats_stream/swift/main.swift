// stats_stream: N MINSTD samples folded into running statistics: a Stats
// struct mutated in place by a mutating method, a [CatStats] array (each
// element mutated through the subscript), an [Int] histogram, and a ring
// buffer (an index-based [Int]) for the sliding window -- Array.removeFirst
// is O(n).  The loop is in a function, not on top-level globals.
let n = 100_000_000
let w = 1000
let p = 1_000_000_007

struct Stats {
    var count = 0, total = 0, sumsq = 0, minv = 10000, maxv = -1, run = 0, longest = 0, lastv = -1

    mutating func add(_ v: Int) {
        count += 1
        total += v
        sumsq = (sumsq + v * v) % p
        minv = min(minv, v)
        maxv = max(maxv, v)
        run = v > lastv ? run + 1 : 1
        longest = max(longest, run)
        lastv = v
    }
}

struct CatStats {
    var n = 0, sum = 0, maxv = -1

    mutating func add(_ v: Int) {
        n += 1
        sum += v
        maxv = max(maxv, v)
    }
}

func main() {
    var st = Stats()
    var cats = [CatStats](repeating: CatStats(), count: 16)
    var hist = [Int](repeating: 0, count: 100)
    var ring = [Int](repeating: 0, count: w)
    var head = 0, len = 0
    var wsum = 0, wtotal = 0, wmax = 0
    var x = 3
    for _ in 0..<n {
        x = x * 48271 % 2147483647
        let v = x % 10000
        let c = x / 10000 % 16
        st.add(v)
        cats[c].add(v)
        hist[v / 100] += 1
        if len == w { wsum -= ring[head] } else { len += 1 }
        ring[head] = v
        head = (head + 1) % w
        wsum += v
        if len == w {
            wtotal = (wtotal + wsum) % p
            wmax = max(wmax, wsum)
        }
    }
    var k = 0
    for (c, cs) in cats.enumerated() { k = (k + (c + 1) * ((cs.n + cs.sum % p + cs.maxv) % p)) % p }
    var h = 0
    for (b, cnt) in hist.enumerated() { h = (h + (b + 1) * cnt) % p }
    print("count \(st.count)\ntotal \(st.total)\nsumsq \(st.sumsq)\nmin \(st.minv)\nmax \(st.maxv)\nlongest \(st.longest)\ncats \(k)\nhist \(h)\nwtotal \(wtotal)\nwmax \(wmax)")
}

main()
