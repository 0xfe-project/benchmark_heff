// graphemes: input.txt split into lines and words (' '), each word's
// Characters (Swift's grapheme clusters, UAX #29) counted and tallied in a
// Dictionary<Character, Int>; each word reversed by Characters
// (String(word.reversed())) into a reversed text, hashed scalar by scalar:
// h = (h * 31 + code point) mod 1000000007.
import Foundation

func main() {
    guard let text = try? String(contentsOfFile: "input.txt", encoding: .utf8) else {
        print("no input.txt")
        exit(1)
    }
    let P = 1000000007
    var lines = 0, words = 0, graphemes = 0, scalars = 0
    var counts: [Character: Int] = [:]
    var reversed = ""
    for line in text.split(separator: "\n") {
        lines += 1
        var first = true
        for word in line.split(separator: " ") {
            words += 1
            for ch in word {
                graphemes += 1
                scalars += ch.unicodeScalars.count
                counts[ch, default: 0] += 1
            }
            if !first { reversed += " " }
            first = false
            reversed += String(word.reversed())
        }
        reversed += "\n"
    }
    var h = 0
    for u in reversed.unicodeScalars {
        h = (h * 31 + Int(u.value)) % P
    }
    print("lines \(lines)")
    print("words \(words)")
    print("graphemes \(graphemes)")
    print("scalars \(scalars)")
    print("distinct \(counts.count)")
    print("maxcount \(counts.values.max() ?? 0)")
    print("hash \(h)")
}

main()
