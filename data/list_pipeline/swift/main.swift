// list_pipeline: Array map / filter / reduce, each stage an Array of its own.
let n = 1_000_000
let rounds = 100

func main() {
    var total = 0
    for r in 0..<rounds {
        let xs = Array(0..<n)
        let ys = xs.map { ($0 * $0 + r) % 1000003 }
        let zs = ys.filter { $0 % 3 != 0 }
        let ws = zs.map { $0 * 2 + 1 }
        total += ws.reduce(0, +) + zs.count
    }
    print("total \(total)")
}

main()
