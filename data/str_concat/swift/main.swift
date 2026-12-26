// str_concat: String(Int) and "," appended (+=) to one String s; fields as
// Substrings of s (no copy), found by walking its UTF-8 view; t by
// joined(separator:) of the reversed fields.
let n = 10_000_000

func main() {
    var s = ""
    for i in 0..<n {
        s += String((i * 7919) % 1000003)
        s += ","
    }
    var fields: [Substring] = []
    var h = 0
    let u = s.utf8
    var start = u.startIndex
    var i = u.startIndex
    while i != u.endIndex {
        if u[i] == UInt8(ascii: ",") {
            let f = s[start..<i]
            h = (h * 31 + f.utf8.count + Int(f.utf8.first!)) % 1000000007
            fields.append(f)
            start = u.index(after: i)
        }
        i = u.index(after: i)
    }
    fields.reverse()
    let t = fields.joined(separator: ";")
    var sample = 0
    let tu = t.utf8
    var j = tu.startIndex
    while j != tu.endIndex {
        sample += Int(tu[j])
        j = tu.index(j, offsetBy: 1000, limitedBy: tu.endIndex) ?? tu.endIndex
    }
    print("len_s \(s.utf8.count)\nfields \(fields.count)\nhash \(h)\nlen_t \(t.utf8.count)\nsample \(sample)")
}

main()
