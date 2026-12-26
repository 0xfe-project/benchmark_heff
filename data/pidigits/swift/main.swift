// pidigits: the benchmarks game's pidigits, N = 5000 digits of pi by the
// unbounded spigot (Gibbons): acc, den and num big integers -- Swift's
// standard library and Foundation have none, so a small one is written
// here (a struct of [UInt32] limbs, the few operations the spigot takes,
// acc's sign apart; the digit, below 10, found by subtracting den); ten
// digits a line, then a tab, ':' and how many so far.
let n = 5000

struct Big { // little-endian, no leading zero limb
    var d: [UInt32]

    init(_ v: UInt32) { d = v == 0 ? [] : [v] }

    mutating func mulSmall(_ m: UInt32) {
        if m == 0 { d.removeAll(); return }
        var carry: UInt64 = 0
        for i in d.indices {
            let t = UInt64(d[i]) * UInt64(m) + carry
            d[i] = UInt32(truncatingIfNeeded: t)
            carry = t >> 32
        }
        if carry > 0 { d.append(UInt32(carry)) }
    }

    mutating func add(_ b: Big) {
        if d.count < b.d.count { d.append(contentsOf: repeatElement(0, count: b.d.count - d.count)) }
        var carry: UInt64 = 0
        for i in d.indices {
            let t = UInt64(d[i]) + (i < b.d.count ? UInt64(b.d[i]) : 0) + carry
            d[i] = UInt32(truncatingIfNeeded: t)
            carry = t >> 32
        }
        if carry > 0 { d.append(UInt32(carry)) }
    }

    mutating func sub(_ b: Big) { // self >= b
        var borrow: Int64 = 0
        for i in d.indices {
            var t = Int64(d[i]) - (i < b.d.count ? Int64(b.d[i]) : 0) - borrow
            borrow = t < 0 ? 1 : 0
            t += borrow << 32
            d[i] = UInt32(t)
        }
        while d.last == 0 { d.removeLast() }
    }

    static func < (a: Big, b: Big) -> Bool {
        if a.d.count != b.d.count { return a.d.count < b.d.count }
        for i in a.d.indices.reversed() where a.d[i] != b.d[i] { return a.d[i] < b.d[i] }
        return false
    }
}

// (acc goes below 0 after a digit is taken out: a sign and a magnitude)
struct Signed {
    var neg = false
    var mag = Big(0)

    mutating func add(_ b: Big) {
        if !neg { mag.add(b) }
        else if !(mag < b) { mag.sub(b); if mag.d.isEmpty { neg = false } }
        else { var t = b; t.sub(mag); mag = t; neg = false }
    }

    mutating func sub(_ b: Big) {
        if neg { mag.add(b) }
        else if !(mag < b) { mag.sub(b) }
        else { var t = b; t.sub(mag); mag = t; neg = true }
    }
}

func main() {
    var acc = Signed()
    var den = Big(1), num = Big(1)
    var k: UInt32 = 0, i = 0
    var line = ""
    var out = ""
    while i < n {
        k += 1
        let k2 = k * 2 + 1
        var t = num
        t.mulSmall(2)
        acc.add(t)
        acc.mag.mulSmall(k2)
        den.mulSmall(k2)
        num.mulSmall(k)
        if acc.neg || acc.mag < num { continue }
        t = num
        t.mulSmall(3)
        t.add(acc.mag)
        var d: UInt32 = 0
        while !(t < den) { t.sub(den); d += 1 }
        t.add(num)
        if !(t < den) { continue }
        line.append(Character(Unicode.Scalar(UInt8(ascii: "0") + UInt8(d))))
        i += 1
        if i % 10 == 0 || i == n {
            out += line.padding(10) + "\t:\(i)\n"
            line = ""
        }
        var u = den
        u.mulSmall(d)
        acc.sub(u)
        acc.mag.mulSmall(10)
        num.mulSmall(10)
    }
    print(out, terminator: "")
}

extension String {
    func padding(_ w: Int) -> String { count >= w ? self : self + String(repeating: " ", count: w - count) }
}

main()
