// simplify: random expression trees (constants, x, +, -, *, negation;
// drawn from MINSTD, x = x * 48271 % 2147483647 from 42), each one's
// derivative by x (raw, sharing its subtrees), then that simplified bottom
// up by rewriting (constant folding mod 1000003, x+0, x*1, x*0, --x); the
// sizes of the three and the simplified one's value at x = 3 summed over
// the trees.  Nodes an indirect enum (boxes shared by ARC), switched on.
let m = 1000003
let trees = 3000
let depth = 14

indirect enum E {
    case const(Int)
    case x
    case add(E, E)
    case sub(E, E)
    case mul(E, E)
    case neg(E)
}

struct Rng {
    var seed: Int
    mutating func next() -> Int { seed = seed * 48271 % 2147483647; return seed }

    mutating func tree(_ d: Int) -> E {
        let x = next()
        if d == 0 || x % 6 == 0 {
            let y = next()
            return y % 3 == 0 ? .x : .const(y % 10)
        }
        let op = x % 4
        if op == 0 { return .neg(tree(d - 1)) }
        let a = tree(d - 1)
        let b = tree(d - 1)
        switch op {
        case 1: return .add(a, b)
        case 2: return .sub(a, b)
        default: return .mul(a, b)
        }
    }
}

func deriv(_ e: E) -> E {
    switch e {
    case .const: return .const(0)
    case .x: return .const(1)
    case let .add(a, b): return .add(deriv(a), deriv(b))
    case let .sub(a, b): return .sub(deriv(a), deriv(b))
    case let .mul(a, b): return .add(.mul(deriv(a), b), .mul(a, deriv(b)))
    case let .neg(a): return .neg(deriv(a))
    }
}

func add(_ a: E, _ b: E) -> E {
    switch (a, b) {
    case let (.const(x), .const(y)): return .const((x + y) % m)
    case (.const(0), _): return b
    case (_, .const(0)): return a
    default: return .add(a, b)
    }
}

func sub(_ a: E, _ b: E) -> E {
    switch (a, b) {
    case let (.const(x), .const(y)): return .const(((x - y) % m + m) % m)
    case (_, .const(0)): return a
    default: return .sub(a, b)
    }
}

func mul(_ a: E, _ b: E) -> E {
    switch (a, b) {
    case let (.const(x), .const(y)): return .const(x * y % m)
    case (.const(0), _), (_, .const(0)): return .const(0)
    case (.const(1), _): return b
    case (_, .const(1)): return a
    default: return .mul(a, b)
    }
}

func neg(_ a: E) -> E {
    switch a {
    case let .const(x): return .const((m - x) % m)
    case let .neg(y): return y
    default: return .neg(a)
    }
}

func simplify(_ e: E) -> E {
    switch e {
    case let .add(a, b): return add(simplify(a), simplify(b))
    case let .sub(a, b): return sub(simplify(a), simplify(b))
    case let .mul(a, b): return mul(simplify(a), simplify(b))
    case let .neg(a): return neg(simplify(a))
    default: return e
    }
}

func size(_ e: E) -> Int {
    switch e {
    case let .add(a, b), let .sub(a, b), let .mul(a, b): return 1 + size(a) + size(b)
    case let .neg(a): return 1 + size(a)
    default: return 1
    }
}

func value(_ e: E) -> Int {
    switch e {
    case let .const(c): return c
    case .x: return 3
    case let .add(a, b): return (value(a) + value(b)) % m
    case let .sub(a, b): return ((value(a) - value(b)) % m + m) % m
    case let .mul(a, b): return value(a) * value(b) % m
    case let .neg(a): return (m - value(a)) % m
    }
}

func main() {
    var rng = Rng(seed: 42)
    var se = 0, sd = 0, ss = 0, ev = 0
    for _ in 0..<trees {
        let e = rng.tree(depth)
        let d = deriv(e)
        let s = simplify(d)
        se += size(e)
        sd += size(d)
        ss += size(s)
        ev = (ev + value(s)) % m
    }
    print("trees \(trees) sizes \(se) \(sd) \(ss) eval \(ev)")
}

main()
