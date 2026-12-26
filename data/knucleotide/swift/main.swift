// knucleotide: the benchmarks game's k-nucleotide on input.txt (FASTA):
// the >THREE sequence (upper-cased) and its k-mers counted in a
// Dictionary<ArraySlice<UInt8>, Int> of slices of it for k = 1, 2, 3, 4,
// 6, 12, 18; prints the 1-mers and 2-mers by count (then by name) and the
// counts of five sequences.  (Counts, not the game's percentages: no
// float to round.)
import Foundation

func count(_ seq: [UInt8], _ k: Int) -> [ArraySlice<UInt8>: Int] {
    var m: [ArraySlice<UInt8>: Int] = [:]
    for i in 0...(seq.count - k) {
        m[seq[i..<i + k], default: 0] += 1
    }
    return m
}

func main() {
    guard let data = FileManager.default.contents(atPath: "input.txt") else {
        print("no input.txt")
        exit(1)
    }
    let text = [UInt8](data)
    let nl = UInt8(ascii: "\n")
    let marker = Array(">THREE".utf8)
    var start = 0
    while !text[start..<start + marker.count].elementsEqual(marker) { start += 1 }
    start = text[start...].firstIndex(of: nl)! + 1
    let end = text[start...].firstIndex(of: UInt8(ascii: ">")) ?? text.count
    let seq: [UInt8] = text[start..<end].compactMap { c in
        c == nl ? nil : (c >= UInt8(ascii: "a") && c <= UInt8(ascii: "z") ? c - 32 : c)
    }
    var out = ""
    for k in 1...2 {
        let all = count(seq, k).sorted { a, b in
            a.value != b.value ? a.value > b.value : a.key.lexicographicallyPrecedes(b.key)
        }
        for (name, c) in all { out += "\(String(decoding: name, as: UTF8.self)) \(c)\n" }
        out += "\n"
    }
    for s in ["GGT", "GGTA", "GGTATT", "GGTATTTTAATT", "GGTATTTTAATTTATAGT"] {
        out += "\(count(seq, s.utf8.count)[ArraySlice(s.utf8)] ?? 0)\t\(s)\n"
    }
    print(out, terminator: "")
}

main()
