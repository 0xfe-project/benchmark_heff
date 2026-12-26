// str_words: words split at ' ' and '\n', counted in a Dictionary keyed by
// ArraySlices of the input bytes, the keys sorted by bytes.  (Bytes, not
// Strings: Swift's String == and < are Unicode canonical equivalence and
// order, which could merge differently-encoded words.)
import Foundation

func main() {
    guard let data = FileManager.default.contents(atPath: "input.txt") else {
        print("no input.txt")
        exit(1)
    }
    let s = [UInt8](data)
    var counts: [ArraySlice<UInt8>: Int] = [:]
    var words = 0
    var start = 0
    for i in 0...s.count where i == s.count || s[i] == UInt8(ascii: " ") || s[i] == UInt8(ascii: "\n") {
        if start < i {
            counts[s[start..<i], default: 0] += 1
            words += 1
        }
        start = i + 1
    }
    let keys = counts.sorted { $0.key.lexicographicallyPrecedes($1.key) }
    var best = 0, sum = 0
    for (j, kv) in keys.enumerated() {
        best = max(best, kv.value)
        sum = (sum + (j + 1) * kv.value) % 1000000007
    }
    print("words \(words)\ndistinct \(keys.count)\nmax \(best)\ncheck \(sum)")
}

main()
