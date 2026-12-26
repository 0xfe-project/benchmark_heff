// hashmap_int: Swift's Dictionary<Int, Int> (not presized).
func main() {
    let n = 4_000_000
    var m: [Int: Int] = [:]
    var x = 42
    for i in 0..<n {
        x = x * 48271 % 2147483647
        m[x % (2 * n)] = i
    }
    let size = m.count
    var hits = 0, sum = 0
    for _ in 0..<n {
        x = x * 48271 % 2147483647
        if let v = m[x % (2 * n)] {
            hits += 1
            sum += v
        }
    }
    var deleted = 0
    for _ in 0..<n / 2 {
        x = x * 48271 % 2147483647
        if m.removeValue(forKey: x % (2 * n)) != nil { deleted += 1 }
    }
    print("size \(size)\nhits \(hits)\nsum \(sum)\ndeleted \(deleted)\nleft \(m.count)")
}

main()
