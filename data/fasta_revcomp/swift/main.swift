// fasta_revcomp: the benchmarks game's fasta of N = 1M made in memory (the
// ALU repeated, IUB codes and Homo sapiens bases drawn by the game's LCG
// against cumulative probabilities, lines of 60), then its
// reverse-complement (each record's sequence reversed and complemented,
// lines of 60); prints each text's length and Adler-32 (written here:
// Foundation has none).
let n = 1_000_000

let alu = Array("GGCCGGGCGCGGTGGCTCACGCCTGTAATCCCAGCACTTTGGGAGGCCGAGGCGGGCGGATCACCTGAGGTCAGGAGTTCGAGACCAGCCTGGCCAACATGGTGAAACCCCGTCTCTACTAAAAATACAAAAATTAGCCGGGCGTGGTGGCGCGCGCCTGTAATCCCAGCTACTCGGGAGGCTGAGGCAGGAGAATCGCTTGAACCCGGGAGGCGGAGGTTGCAGTGAGCCGAGATCGCGCCACTGCACTCCAGCCTGGGCGACAGAGCGAGACTCCGTCTCAAAAA".utf8)
let iub: [(UInt8, Double)] = [("a", 0.27), ("c", 0.12), ("g", 0.12), ("t", 0.27), ("B", 0.02), ("D", 0.02), ("H", 0.02), ("K", 0.02),
    ("M", 0.02), ("N", 0.02), ("R", 0.02), ("S", 0.02), ("V", 0.02), ("W", 0.02), ("Y", 0.02)].map { (UInt8(ascii: $0.0), $0.1) }
let homo: [(UInt8, Double)] = [("a", 0.3029549426680), ("c", 0.1979883004921), ("g", 0.1975473066391), ("t", 0.3015094502008)]
    .map { (UInt8(ascii: $0.0), $0.1) }
let nl = UInt8(ascii: "\n")

struct Rng {
    var seed: UInt32
    mutating func next() -> Double {
        seed = (seed * 3877 + 29573) % 139968
        return Double(seed) / 139968.0
    }
}

func repeatSeq(_ o: inout [UInt8], _ header: String, _ src: [UInt8], _ count: Int) {
    o.append(contentsOf: header.utf8)
    var i = 0
    while i < count {
        let k = min(60, count - i)
        for j in i..<i + k { o.append(src[j % src.count]) }
        o.append(nl)
        i += k
    }
}

func randomly(_ o: inout [UInt8], _ rng: inout Rng, _ header: String, _ t: [(UInt8, Double)], _ count: Int) {
    o.append(contentsOf: header.utf8)
    var p = 0.0
    let cum = t.map { p += $0.1; return p }
    var i = 0
    while i < count {
        let k = min(60, count - i)
        for _ in 0..<k {
            let r = rng.next()
            let j = cum[..<(t.count - 1)].firstIndex { r < $0 } ?? t.count - 1
            o.append(t[j].0)
        }
        o.append(nl)
        i += k
    }
}

func adler32(_ s: [UInt8]) -> UInt32 {
    var a: UInt32 = 1, b: UInt32 = 0
    for c in s {
        a = (a + UInt32(c)) % 65521
        b = (b + a) % 65521
    }
    return b << 16 | a
}

func revcomp(_ s: [UInt8]) -> [UInt8] {
    var comp = (0..<256).map { UInt8($0) }
    for (f, t) in zip("ACBDGHKMNSRUTWVYacbdghkmnsrutwvy".utf8, "TGVHCDMKNSYAAWBRTGVHCDMKNSYAAWBR".utf8) {
        comp[Int(f)] = t
    }
    var o: [UInt8] = []
    o.reserveCapacity(s.count)
    var seq: [UInt8] = []
    var i = 0
    while i < s.count {
        // the header line, copied
        let h = s[i...].firstIndex(of: nl)!
        o.append(contentsOf: s[i...h])
        i = h + 1
        seq.removeAll(keepingCapacity: true)
        while i < s.count && s[i] != UInt8(ascii: ">") {
            let e = s[i...].firstIndex(of: nl)!
            seq.append(contentsOf: s[i..<e])
            i = e + 1
        }
        // reversed and complemented, in lines of 60 from the end
        var end = seq.count
        while end > 0 {
            let start = max(0, end - 60)
            for j in stride(from: end - 1, through: start, by: -1) { o.append(comp[Int(seq[j])]) }
            o.append(nl)
            end = start
        }
    }
    return o
}

func main() {
    var f: [UInt8] = []
    var rng = Rng(seed: 42)
    repeatSeq(&f, ">ONE Homo sapiens alu\n", alu, 2 * n)
    randomly(&f, &rng, ">TWO IUB ambiguity codes\n", iub, 3 * n)
    randomly(&f, &rng, ">THREE Homo sapiens frequency\n", homo, 5 * n)
    let r = revcomp(f)
    print("fasta \(f.count) \(adler32(f))\nrevcomp \(r.count) \(adler32(r))")
}

main()
