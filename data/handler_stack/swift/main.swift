// handler_stack: the reader, the writer and the state are a context struct
// passed inout; the exception a typed throw caught in step.
let n = 30_000_000

struct Ctx { let k: Int; var state: Int; var told: Int }
struct Guard: Error { let s: Int }

@inline(never)
func guarded(_ s2: Int) throws(Guard) -> Int {
    if s2 % 13 == 0 { throw Guard(s: s2) }
    return 1
}

@inline(never)
func step(_ c: inout Ctx, _ i: Int) -> Int {
    let s2 = (c.state * c.k + i) % 1000003
    c.state = s2
    if s2 % 10 == 0 { c.told += s2 }
    do {
        return try guarded(s2)
    } catch {
        return -(error.s % 5)
    }
}

func main() {
    var c = Ctx(k: 7, state: 1, told: 0)
    var acc = 0
    for i in 0..<n { acc += step(&c, i) }
    print("acc \(acc)\nstate \(c.state)\ntold \(c.told)")
}

main()
