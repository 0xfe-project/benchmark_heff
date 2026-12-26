// numfmt: 1M integers and 1M floats formatted into one String, each on a
// line (String(Int) for the integers; Foundation's String(format: "%.6f")
// for the floats: Swift's standard library has no fixed-point format):
// the integers x - 1073741823, the floats ((x % 2000001) - 1000000) / 64
// with six decimals (each exact in binary and in six decimals, so no
// rounding is asked of any formatter), x drawn from MINSTD (x = x * 48271
// % 2147483647, from 42), an integer and then a float each step; prints
// the text's length and byte sum.
import Foundation

let n = 1_000_000

func main() {
    var out = ""
    out.reserveCapacity(1 << 20)
    var x = 42
    for _ in 0..<n {
        x = x * 48271 % 2147483647
        out += String(x - 1073741823)
        out += "\n"
        x = x * 48271 % 2147483647
        out += String(format: "%.6f\n", Double(x % 2000001 - 1000000) / 64.0)
    }
    let sum = out.utf8.reduce(0) { $0 + Int($1) }
    print("numbers \(2 * n) bytes \(out.utf8.count) sum \(sum)")
}

main()
