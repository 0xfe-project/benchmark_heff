// sort: the library's sorts (sort(), sort(by:)) of 1M ints, 300k strings
// ("s" and a number; String's < orders these ASCII strings by bytes) and
// 500k records (by key, then id descending), all drawn from one MINSTD
// stream (x = x * 48271 % 2147483647, from 42).  Each sorted sequence's
// checksum: the sum of (rank + 1) * value mod 1e9+7 (a string's value its
// number, a record's its id).
let ni = 1_000_000
let ns = 300_000
let nr = 500_000
let m = 1_000_000_007

struct Rec { let key: Int32, id: Int32 }

func main() {
    var x = 42
    func next() -> Int { x = x * 48271 % 2147483647; return x }
    var ints = (0..<ni).map { _ in Int32(next()) }
    var strs = (0..<ns).map { _ in "s\(next())" }
    var recs = (0..<nr).map { i in Rec(key: Int32(next() % 1000), id: Int32(i)) }
    ints.sort()
    strs.sort()
    recs.sort { a, b in a.key != b.key ? a.key < b.key : a.id > b.id }
    let ci = ints.enumerated().reduce(0) { c, e in (c + (e.offset + 1) * Int(e.element)) % m }
    let cs = strs.enumerated().reduce(0) { c, e in (c + (e.offset + 1) * Int(e.element.dropFirst())!) % m }
    let cr = recs.enumerated().reduce(0) { c, e in (c + (e.offset + 1) * Int(e.element.id)) % m }
    print("ints \(ci)\nstrings \(cs)\nrecords \(cr)")
}

main()
