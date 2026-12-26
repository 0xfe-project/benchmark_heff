// longlived: a heap of many small long-lived objects: 1M records (id, a
// name String of its own, a score) live for the whole run, each a final
// class instance, and 10 passes each replace every record by a new one
// (the same id and name, the score rehashed; the old one freed by ARC as
// its slot is overwritten) -- 10M records made and dropped while the 1M
// others live.  Prints the count, the names' total length and the scores'
// sum.  (Swift keeps strings of up to 15 UTF-8 bytes inline, so the
// "itemN" names take no heap allocation of their own.)
let n = 1_000_000
let passes = 10

final class Rec {
    let id: Int, name: String, score: Int
    init(id: Int, name: String, score: Int) { self.id = id; self.name = name; self.score = score }
}

func main() {
    var x = 42
    var recs: [Rec] = (0..<n).map { i in
        x = x * 48271 % 2147483647
        return Rec(id: i, name: "item\(i)", score: x % 1000)
    }
    for p in 0..<passes {
        for i in recs.indices {
            let old = recs[i]
            recs[i] = Rec(id: old.id, name: old.name, score: (old.score * 31 + i + p) % 1000003)
        }
    }
    let names = recs.reduce(0) { $0 + $1.name.utf8.count }
    let sum = recs.reduce(0) { $0 + $1.score }
    _ = recs.map(\.id).max()
    print("records \(n) names \(names) checksum \(sum)")
}

main()
