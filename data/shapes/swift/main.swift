// shapes: an Array of enums with associated Doubles, measured and
// rescaled in place (a mutating method reassigning self).  Swift does not
// contract a * b + c into a fused multiply-add, so no guard is needed.
let count = 1000
let passes = 100_000
let pi = 3.141592653589793

enum Shape {
    case circle(Double)
    case rect(Double, Double)
    case tri(Double, Double, Double)

    var area: Double {
        switch self {
        case let .circle(r): return pi * r * r
        case let .rect(w, h): return w * h
        case let .tri(a, b, c):
            let s = (a + b + c) * 0.5
            return (s * (s - a) * (s - b) * (s - c)).squareRoot()
        }
    }

    var perimeter: Double {
        switch self {
        case let .circle(r): return 2.0 * pi * r
        case let .rect(w, h): return 2.0 * (w + h)
        case let .tri(a, b, c): return a + b + c
        }
    }

    mutating func scale(_ f: Double) {
        switch self {
        case let .circle(r): self = .circle(r * f)
        case let .rect(w, h): self = .rect(w * f, h * f)
        case let .tri(a, b, c): self = .tri(a * f, b * f, c * f)
        }
    }
}

func main() {
    var ss: [Shape] = (0..<count).map { k in
        if k % 3 == 0 { return .circle(1.0 + Double(k % 17) * 0.25) }
        if k % 3 == 1 { return .rect(1.0 + Double(k % 13) * 0.5, 2.0 + Double(k % 7) * 0.25) }
        let t = Double(k % 5) * 0.5
        return .tri(3.0 + t, 4.0 + t, 5.0 + t)
    }
    var acc = 0.0
    for p in 0..<passes {
        for s in ss {
            acc = acc + s.area
            acc = acc + s.perimeter
        }
        let f = p % 2 == 0 ? 1.25 : 0.8
        for i in ss.indices { ss[i].scale(f) }
    }
    print("check \(Int64(acc.rounded(.down)))")
}

main()
