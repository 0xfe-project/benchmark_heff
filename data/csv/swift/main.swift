// csv: input.csv (a header, then rows id,name,city,amount,qty,note; fields
// may be quoted, "" a quote inside) parsed by a hand-written RFC 4180
// state machine (Foundation has no CSV reader), and per city: rows, the sum
// of the amounts (in cents), the sum of the quantities and the largest
// amount; the cities in byte order (a Dictionary, keys sorted at the end).
import Foundation

struct City { var rows = 0, cents = 0, qty = 0, max = 0 }

func number(_ s: ArraySlice<UInt8>) -> Int {
    var n = 0
    for c in s where c != UInt8(ascii: ".") { n = n * 10 + Int(c - UInt8(ascii: "0")) }
    return n
}

func add(_ c: inout City, _ cents: Int, _ qty: Int) {
    c.rows += 1
    c.cents += cents
    c.qty += qty
    if cents > c.max { c.max = cents }
}

func main() {
    guard let data = FileManager.default.contents(atPath: "input.csv") else {
        print("no input.csv")
        exit(1)
    }
    let s = [UInt8](data)
    let n = s.count
    let quote = UInt8(ascii: "\""), comma = UInt8(ascii: ","), nl = UInt8(ascii: "\n")
    var i = s.firstIndex(of: nl)! + 1
    var cities: [ArraySlice<UInt8>: City] = [:]
    var rows = 0
    var field: [ArraySlice<UInt8>] = []
    field.reserveCapacity(8)
    while i < n {
        field.removeAll(keepingCapacity: true)
        while true {
            if s[i] == quote {
                var v: [UInt8] = []
                i += 1
                while true {
                    if s[i] == quote {
                        if s[i + 1] == quote { v.append(quote); i += 2; continue }
                        i += 1
                        break
                    }
                    v.append(s[i])
                    i += 1
                }
                field.append(v[...])
            } else {
                let st = i
                while i < n && s[i] != comma && s[i] != nl { i += 1 }
                field.append(s[st..<i])
            }
            if i >= n || s[i] == nl { i += 1; break }
            i += 1
        }
        rows += 1
        let cents = number(field[3]), qty = number(field[4])
        add(&cities[field[2], default: City()], cents, qty)
    }
    var out = "rows \(rows)\n"
    for k in cities.keys.sorted(by: { $0.lexicographicallyPrecedes($1) }) {
        let c = cities[k]!
        out += "\(String(decoding: k, as: UTF8.self)) \(c.rows) \(c.cents) \(c.qty) \(c.max)\n"
    }
    print(out, terminator: "")
}

main()
