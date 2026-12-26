// exn_loop: Swift's typed throws -- validate throws an Invalid error
// struct, caught with do/catch (Swift errors travel in a register as a
// second return, no unwinding tables).
let n = 200_000_000

struct Invalid: Error { let code: Int }

@inline(never)
func validate(_ i: Int) throws(Invalid) -> Int {
    if i % 3 == 0 { throw Invalid(code: i % 7) }
    return i % 1000
}

func main() {
    var acc = 0
    for i in 0..<n {
        do {
            acc += try validate(i)
        } catch {
            acc += -error.code
        }
    }
    print("sum \(acc)")
}

main()
