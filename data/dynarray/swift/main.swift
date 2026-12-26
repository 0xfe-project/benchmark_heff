// dynarray: Swift's Array<Int> grown by append (no presizing), popped by
// removeLast.
func main() {
    let n = 20_000_000
    var a: [Int] = []
    for i in 0..<n { a.append(i * 2654435761 % 1000003) }
    for i in 1..<a.count { a[i] = (a[i] + a[i - 1]) % 1000003 }
    var x = 7, reads = 0
    for _ in 0..<n {
        x = x * 48271 % 2147483647
        reads += a[x % a.count]
    }
    var popped = 0
    while a.count > n / 2 { popped += a.removeLast() }
    print("len \(a.count)\nreads \(reads)\npopped \(popped)\nlast \(a[a.count - 1])")
}

main()
