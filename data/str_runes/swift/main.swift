// str_runes: the input made a String once (validated), then its
// unicodeScalars view walked PASSES times (code points, not Characters:
// a Character is a grapheme cluster).
import Foundation

let passes = 8

func main() {
    guard let data = FileManager.default.contents(atPath: "input.txt") else {
        print("no input.txt")
        exit(1)
    }
    let s = String(decoding: data, as: UTF8.self)
    var n = 0, k = 0, sum = 0
    for _ in 0..<passes {
        for c in s.unicodeScalars {
            n += 1
            if c.value >= 128 {
                k += 1
                sum += Int(c.value)
            }
        }
    }
    print("runes \(n)\nnonascii \(k)\ncpsum \(sum)")
}

main()
