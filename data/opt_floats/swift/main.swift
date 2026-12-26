// opt_floats: a Double? and an Either<Int64, Double> enum, made and taken
// apart at once.
let steps = 50_000_000

enum Either { case left(Int64), right(Double) }

func next(_ x: Int64) -> Int64 { x &* 6364136223846793005 &+ 1442695040888963407 }

func ratio(_ i: Int) -> Double? {
    i % 7 == 0 ? nil : Double(i % 1000) / Double(i % 7)
}

func pick(_ x: Int64, _ i: Int) -> Either {
    i % 3 == 0 ? .left(x) : .right(Double(i % 512) * 0.25)
}

func main() {
    var x: Int64 = 1, ints: Int64 = 0, nothings = 0
    var floats = 0.0
    for i in 0..<steps {
        x = next(x)
        let e = pick(x, i)
        let m = ratio(i)
        if case let .left(n) = e { ints ^= n }
        floats = floats + (m ?? 0.0)
        if case let .right(f) = e { floats = floats + f }
        if m == nil { nothings += 1 }
    }
    print("check \(ints) \(Int64(floats.rounded(.down))) \(nothings)")
}

main()
