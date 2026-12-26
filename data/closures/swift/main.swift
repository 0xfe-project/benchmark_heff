// closures: R rounds; each makes K fresh closures (capturing j and r)
// in an Array, threads x through them, composes them into one g
// (closures capturing closures) and adds g(r) to the total.
func affine(_ j: Int, _ r: Int) -> (Int) -> Int {
    let M = 1000003
    return { v in (v * (j % 7 + 1) + j + r) % M }
}

func compose(_ f: @escaping (Int) -> Int, _ g: @escaping (Int) -> Int) -> (Int) -> Int {
    return { v in f(g(v)) }
}

func main() {
    let K = 1000
    let R = 20000
    let M = 1000003
    var x = 1
    var total = 0
    for r in 0..<R {
        var fs: [(Int) -> Int] = []
        for j in 0..<K { fs.append(affine(j, r)) }
        for f in fs { x = f(x) }
        var g: (Int) -> Int = { v in v }
        for f in fs { g = compose(f, g) }
        total = (total + g(r)) % M
    }
    print("x \(x)")
    print("total \(total)")
}

main()
