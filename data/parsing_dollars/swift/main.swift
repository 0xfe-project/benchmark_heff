// parsing_dollars: a parser of lines of '$'s reading characters (bytes)
// made on demand by a feeder class (its i, j: for i in 1..N, a '\n'
// then i '$'s, then one more '\n'); each line's count emitted to a
// summer class; read gives nil for stop, which leaves the parse loop.
final class Feeder {
    let n: Int
    var i = 0, j = 0
    init(_ n: Int) { self.n = n }
    @inline(never) func read() -> UInt8? {
        let dollar = UInt8(ascii: "$")
        let newline = UInt8(ascii: "\n")
        if i > n { return nil }  // stop
        if j == 0 { i += 1; j = i; return newline }
        j -= 1
        return dollar
    }
}

final class Summer {
    var sum = 0
    @inline(never) func emit(_ a: Int) { sum += a }
}

func parse(_ f: Feeder, _ s: Summer) {
    let dollar = UInt8(ascii: "$")
    let newline = UInt8(ascii: "\n")
    var a = 0
    while true {
        guard let c = f.read() else { return }
        if c == dollar { a += 1 }
        else if c == newline { s.emit(a); a = 0 }
        else { return }
    }
}

func main() {
    let N = 30000
    let s = Summer()
    parse(Feeder(N), s)
    print(s.sum)
}

main()
