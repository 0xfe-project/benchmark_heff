// components: a pipeline of K components of six kinds behind one
// Component protocol, in an [any Component]: the stateful kinds final
// classes, the immutable ones structs; Threshold's onFire an escaping
// closure capturing the one shared Stats instance, Map's f one capturing
// a and b.  T ticks of a MINSTD value pushed through it.
let K = 1000
let T = 100000
let M = 1000003

struct Rng {
    var x: Int
    mutating func next() -> Int {
        x = x * 48271 % 2147483647
        return x
    }
}

final class Stats {
    var fired = 0
    var firedSum = 0
}

protocol Component {
    func step(_ x: Int) -> Int
}

final class Counter: Component {
    var n = 0
    func step(_ x: Int) -> Int {
        n += 1
        return (x + n) % M
    }
}

struct Scale: Component {
    let a: Int
    func step(_ x: Int) -> Int { x * a % M }
}

final class Accumulate: Component {
    var acc = 0
    func step(_ x: Int) -> Int {
        acc = (acc + x) % M
        return acc
    }
}

struct Threshold: Component {
    let limit: Int
    let onFire: (Int) -> Void
    func step(_ x: Int) -> Int {
        if x > limit { onFire(x) }
        return x
    }
}

final class Delay: Component {
    var ring = [0, 0, 0, 0]
    var pos = 0
    func step(_ x: Int) -> Int {
        let out = ring[pos]
        ring[pos] = x
        pos = (pos + 1) % 4
        return out
    }
}

struct Map: Component {
    let f: (Int) -> Int
    func step(_ x: Int) -> Int { f(x) }
}

func main() {
    var rng = Rng(x: 11)
    let stats = Stats()
    var pipeline: [any Component] = []
    for _ in 0..<K {
        let r = rng.next()
        let kind = r % 6
        let a = r / 6 % 1000 + 1
        let b = r / 6000 % 1000
        switch kind {
        case 0: pipeline.append(Counter())
        case 1: pipeline.append(Scale(a: a))
        case 2: pipeline.append(Accumulate())
        case 3:
            pipeline.append(Threshold(limit: a * 1000, onFire: { x in
                stats.fired += 1
                stats.firedSum = (stats.firedSum + x * a) % M
            }))
        case 4: pipeline.append(Delay())
        default: pipeline.append(Map(f: { v in (v * a + b) % M }))
        }
    }
    var total = 0
    for _ in 0..<T {
        var x = rng.next() % M
        for c in pipeline { x = c.step(x) }
        total = (total + x) % M
    }
    print("total \(total)")
    print("fired \(stats.fired)")
    print("firedsum \(stats.firedSum)")
}

main()
